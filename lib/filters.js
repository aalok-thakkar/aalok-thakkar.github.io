// Template filters. Each is a top-level function registered by name in
// eleventy.config.js.

import { readFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { imageSize } from "image-size";
import { createMarkdown, expandTerms, loadGlossary } from "./markdown.js";
import { plainText } from "./papers.js";

const md = createMarkdown();

// Markdown block (paragraphs) to HTML.
export function markdown(text) {
  return md.render(expandTerms(String(text ?? ""), loadGlossary()));
}

// Markdown inline (no surrounding <p>) to HTML.
export function markdownInline(text) {
  return md.renderInline(expandTerms(String(text ?? ""), loadGlossary()));
}

function escapeHtml(text) {
  return String(text).replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;").replace(/"/g, "&quot;");
}

function personHtml(name, people) {
  const url = people[name];
  return url ? `<a href="${escapeHtml(url)}" target="_blank">${escapeHtml(name)}</a>` : escapeHtml(name);
}

// Coauthor names to HTML, linked to their home pages where known:
// "A", "A and B", "A, B, and C".
export function coauthors(names, people) {
  const items = names.map((name) => personHtml(name, people));
  if (items.length < 3) return items.join(" and ");
  return items.slice(0, -1).join(", ") + ", and " + items.at(-1);
}

const WEEKDAY_SHORT = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"];
const MONTH_SHORT = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"];

// "2026-12-02" -> "Wed, 2 Dec 2026".
export function longDate(iso) {
  const [year, month, day] = String(iso).split("-").map(Number);
  const date = new Date(Date.UTC(year, month - 1, day));
  return `${WEEKDAY_SHORT[date.getUTCDay()]}, ${day} ${MONTH_SHORT[month - 1]} ${year}`;
}

function newsYear(groups, year) {
  let group = groups.at(-1);
  if (!group || group.year !== year) {
    group = { year, archived: false, items: [] };
    groups.push(group);
  }
  return group;
}

// News items (date YYYY-MM, text, archived) to groups by year, in order:
// [{ year, archived, items: [{ month: "Jan", text }] }].
export function newsByYear(items) {
  const groups = [];
  for (const item of items) {
    const [year, month] = String(item.date).split("-");
    const group = newsYear(groups, year);
    group.archived = group.archived || Boolean(item.archived);
    group.items.push({ month: MONTH_SHORT[Number(month) - 1], text: item.text });
  }
  return groups;
}

// Page URL to its canonical absolute URL. Eleventy already gives
// /research/ for /research/index.html; any other trailing index.html is
// dropped too, since GitHub Pages serves both forms.
export function canonicalUrl(url, base) {
  return base + String(url).replace(/index\.html$/, "");
}

// Home-page JSON-LD for a Person, from site.yaml. "<" is escaped so the
// JSON cannot close the surrounding <script>.
export function personJsonLd(site) {
  const data = {
    "@context": "https://schema.org",
    "@type": "Person",
    name: site.author,
    alternateName: site.person.alternateName,
    url: site.url + "/",
    image: site.url + site.image,
    email: "mailto:" + site.email,
    jobTitle: site.person.jobTitle,
    affiliation: site.person.affiliation.map((org) => ({ "@type": "Organization", name: org.name, url: org.url })),
    sameAs: site.person.sameAs,
    knowsAbout: site.person.knowsAbout,
  };
  return jsonForScript(data);
}

// JSON for a <script> element: "<" is escaped so it cannot close the element.
function jsonForScript(data) {
  return JSON.stringify(data).replace(/</g, "\\u003c");
}

// Site path or URL to an absolute URL.
export function absoluteUrl(url, base) {
  return String(url).startsWith("/") ? base + url : String(url);
}

function personNode(name, site, people) {
  if (name === site.author) return { "@type": "Person", name, url: site.url + "/" };
  return people[name] ? { "@type": "Person", name, url: people[name] } : { "@type": "Person", name };
}

// JSON-LD for a paper page (paper from lib/papers.js): a ScholarlyArticle,
// or a Thesis.
export function paperJsonLd(paper, site, people) {
  const data = {
    "@context": "https://schema.org",
    "@type": paper.kind === "thesis" ? "Thesis" : "ScholarlyArticle",
    name: paper.plainTitle,
    headline: paper.plainTitle,
    author: paper.authors.map((name) => personNode(name, site, people)),
    datePublished: paper.year,
    url: site.url + paper.url,
  };
  if (paper.kind === "thesis") {
    data.inSupportOf = "PhD";
    data.sourceOrganization = { "@type": "CollegeOrUniversity", name: paper.venue.name };
  } else {
    data.isPartOf = { "@type": paper.kind === "journal" ? "Periodical" : "CreativeWork", name: paper.venue.name };
  }
  if (paper.abstract) data.abstract = plainText(paper.abstract);
  if (paper.doi) data.sameAs = "https://doi.org/" + paper.doi;
  if (paper.pdfUrl) data.encoding = { "@type": "MediaObject", encodingFormat: "application/pdf", contentUrl: absoluteUrl(paper.pdfUrl, site.url) };
  return jsonForScript(data);
}

// JSON-LD for a course home page, from its directory data (course: title,
// code, term, institution) and the page description. The institution's URL
// comes from the affiliations in site.yaml.
export function courseJsonLd(course, description, site) {
  const institution = site.person.affiliation.find((org) => org.name === course.institution);
  const provider = { "@type": "CollegeOrUniversity", name: course.institution };
  if (institution) provider.sameAs = institution.url;
  const data = {
    "@context": "https://schema.org",
    "@type": "Course",
    name: course.title,
    courseCode: course.code,
    description,
    provider,
    hasCourseInstance: {
      "@type": "CourseInstance",
      name: `${course.title} (${course.term})`,
      courseMode: "Onsite",
      instructor: { "@type": "Person", name: site.author, url: site.url + "/" },
    },
  };
  return jsonForScript(data);
}

// Width and height of an image for its <img> attributes, so the browser
// reserves the space before the image loads. src is site-absolute or
// relative to the page; with width given, height is scaled to match.
export function imageDimensions(src, inputPath, width) {
  const file = src.startsWith("/") ? join("src", src) : join(dirname(inputPath), src);
  const size = imageSize(readFileSync(file));
  if (!width) return { width: size.width, height: size.height };
  return { width: Number(width), height: Math.round(size.height * Number(width) / size.width) };
}

const MONTH_LONG = ["January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December"];

// "2026-12-02" -> "2 December 2026".
export function fullDate(iso) {
  const [year, month, day] = String(iso).split("-").map(Number);
  return `${day} ${MONTH_LONG[month - 1]} ${year}`;
}
