// Markdown for content files: HTML allowed, no indented code blocks (so
// indented HTML is never turned into code), external links open in a new tab,
// and [[term]] expands to a tooltip from src/_data/glossary.yaml.

import { readFileSync } from "node:fs";
import { load as loadYaml, JSON_SCHEMA } from "js-yaml";
import markdownIt from "markdown-it";

const GLOSSARY_FILE = new URL("../src/_data/glossary.yaml", import.meta.url);
const TERM = /\[\[([^\]|]+)(?:\|([^\]]+))?\]\]/g;

export function loadGlossary() {
  return loadYaml(readFileSync(GLOSSARY_FILE, "utf8"), { schema: JSON_SCHEMA });
}

function escapeHtml(text) {
  return text.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;").replace(/"/g, "&quot;");
}

// [[term]] or [[shown text|term]] -> the tooltip markup used across the site.
export function expandTerms(text, glossary) {
  return text.replace(TERM, function tooltip(match, shown, key) {
    const term = (key || shown).trim();
    const definition = glossary[term];
    if (!definition) throw new Error(`Glossary has no entry for "${term}"`);
    return `<span class="tooltip" tabindex="0">${shown.trim()}<span class="tooltiptext">${escapeHtml(definition)}</span></span>`;
  });
}

function openExternalInNewTab(tokens, index, options, env, self) {
  const href = tokens[index].attrGet("href") || "";
  if (/^https?:\/\//.test(href)) {
    tokens[index].attrSet("target", "_blank");
    tokens[index].attrSet("rel", "noopener");
  }
  return self.renderToken(tokens, index, options);
}

export function createMarkdown() {
  const md = markdownIt({ html: true, typographer: false, linkify: false });
  md.disable("code");
  md.renderer.rules.link_open = openExternalInNewTab;
  return md;
}
