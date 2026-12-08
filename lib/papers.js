// Paper pages: every publication with an authors list gets a page at
// /publications/<slug>.html, with Google Scholar tags and JSON-LD. The
// data is publications.yaml; this module flattens it and adds what the
// tags need (slug, year, journal volume and pages, PDF, DOI) and a meta
// description.

import { readFileSync } from "node:fs";
import { load as loadYaml, JSON_SCHEMA } from "js-yaml";

const PUBLICATIONS_FILE = "src/_data/publications.yaml";
const SELF = "Aalok Thakkar";

// "Relational Query Synthesis ⋈ Decision Tree Learning" ->
// "relational-query-synthesis-decision-tree-learning".
export function slugify(text) {
  return String(text)
    .normalize("NFKD")
    .replace(/[̀-ͯ]/g, "")
    .toLowerCase()
    .replace(/[’']/g, "")
    .replace(/[^a-z0-9]+/g, "-")
    .replace(/^-|-$/g, "");
}

// Site path of an entry's page, or "" if it has none.
export function paperUrl(entry) {
  if (!entry.authors) return "";
  return `/publications/${entry.slug || slugify(plainText(entry.title))}.html`;
}

// Markdown emphasis removed: "*Agni*" -> "Agni".
export function plainText(text) {
  return String(text).replace(/[*_]/g, "");
}

function lastYear(text) {
  const years = String(text ?? "").match(/\b(19|20)\d{2}\b/g);
  return years ? years.at(-1) : null;
}

// Journal details "125:8, 745-749 (2018)" -> volume, issue, first and last
// page. The issue may be a range: "46:1-2, 35-62 (2024)".
function journalParts(details) {
  const match = String(details ?? "").match(/^(\d+)(?::(\d+(?:-\d+)?))?, (\d+)(?:-(\d+))? \(\d{4}\)$/);
  if (!match) return null;
  return { volume: match[1], issue: match[2], firstPage: match[3], lastPage: match[4] };
}

function linkOfType(entry, type) {
  return (entry.links || []).find((link) => link.type === type);
}

// A PDF for citation_pdf_url: the site copy, else the arXiv PDF.
function pdfUrl(entry) {
  const pdf = linkOfType(entry, "pdf");
  if (pdf) return pdf.url;
  const arxiv = linkOfType(entry, "arxiv");
  return arxiv ? arxiv.url.replace("/abs/", "/pdf/") : null;
}

function doi(entry) {
  const link = linkOfType(entry, "doi");
  return link ? link.url.replace(/^https?:\/\/(dx\.)?doi\.org\//, "") : null;
}

function sameNames(a, b) {
  return a.length === b.length && [...a].sort().join("|") === [...b].sort().join("|");
}

function paperFrom(entry, kind, where) {
  const year = lastYear(entry.details) || lastYear(entry.venue.name);
  if (!year) throw new Error(`${where}: no year in details or venue name`);
  const coauthors = entry.authors.filter((name) => name !== SELF);
  if (!entry.authors.includes(SELF)) throw new Error(`${where}: authors must include ${SELF}`);
  if (!sameNames(coauthors, entry.with || [])) throw new Error(`${where}: authors and with name different people`);
  const journal = kind === "journal" ? journalParts(entry.details) : null;
  if (kind === "journal" && !journal) throw new Error(`${where}: journal details must read "volume[:issue], pages (year)"`);
  const plainTitle = plainText(entry.title);
  const venue = entry.venue.name + (entry.details ? " " + entry.details : "");
  const description = `${plainTitle}. ${entry.authors.join(", ")}. ${venue}.`;
  return { ...entry, kind, url: paperUrl(entry), plainTitle, description, year, journal, pdfUrl: pdfUrl(entry), doi: doi(entry) };
}

// Paper list from publications data, in page order. Fails on a missing
// year, an authors list that disagrees with "with", or a repeated URL.
export function papersFrom(sections) {
  const papers = [];
  const urls = new Set();
  for (const section of sections) {
    for (const entry of section.entries) {
      if (!entry.authors) continue;
      const paper = paperFrom(entry, section.kind, `publications.yaml "${entry.title}"`);
      if (urls.has(paper.url)) throw new Error(`publications.yaml: two papers at ${paper.url}; give one a slug`);
      urls.add(paper.url);
      papers.push(paper);
    }
  }
  return papers;
}

// Global data "papers", read from the same file Eleventy reads.
export function loadPapers() {
  return papersFrom(loadYaml(readFileSync(PUBLICATIONS_FILE, "utf8"), { schema: JSON_SCHEMA }));
}
