// Markdown for content files: HTML allowed, no indented code blocks (so
// indented HTML is never turned into code), external links open in a new tab,
// [[term]] expands to a tooltip from src/_data/glossary.yaml, LaTeX between
// single dollars is inline math and a block between lines that read $$ is
// display math (both MathML, by KaTeX), and ^[text] is a margin note.

import { readFileSync } from "node:fs";
import { load as loadYaml, JSON_SCHEMA } from "js-yaml";
import katex from "katex";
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

function lineText(state, line) {
  return state.src.slice(state.bMarks[line] + state.tShift[line], state.eMarks[line]);
}

// Block rule: a line "$$", LaTeX lines, a line "$$".
function mathBlock(state, startLine, endLine, silent) {
  if (lineText(state, startLine).trim() !== "$$") return false;
  let end = startLine + 1;
  while (end < endLine && lineText(state, end).trim() !== "$$") end += 1;
  if (end >= endLine) return false;
  if (silent) return true;
  const token = state.push("math_block", "math", 0);
  token.content = state.getLines(startLine + 1, end, state.tShift[startLine], false).trim();
  token.map = [startLine, end + 1];
  state.line = end + 1;
  return true;
}

function renderMathBlock(tokens, index) {
  return `<div class="math">${katex.renderToString(tokens[index].content, { displayMode: true, output: "mathml", throwOnError: true })}</div>\n`;
}

// Inline rule: $LaTeX$ on one line.
function mathInline(state, silent) {
  if (state.src[state.pos] !== "$") return false;
  const start = state.pos + 1;
  const end = state.src.indexOf("$", start);
  if (end <= start || state.src.slice(start, end).includes("\n")) return false;
  if (!silent) state.push("math_inline", "math", 0).content = state.src.slice(start, end);
  state.pos = end + 1;
  return true;
}

function renderMathInline(tokens, index) {
  return katex.renderToString(tokens[index].content, { displayMode: false, output: "mathml", throwOnError: true });
}

// Inline rule: ^[note text] becomes a numbered margin note; the text may
// hold Markdown, math and links.
function sidenote(state, silent) {
  if (state.src[state.pos] !== "^" || state.src[state.pos + 1] !== "[") return false;
  const labelEnd = state.md.helpers.parseLinkLabel(state, state.pos + 1, false);
  if (labelEnd < 0) return false;
  if (!silent) {
    const children = [];
    state.md.inline.parse(state.src.slice(state.pos + 2, labelEnd), state.md, state.env, children);
    state.push("sidenote", "", 0).children = children;
  }
  state.pos = labelEnd + 1;
  return true;
}

function renderSidenote(tokens, index, options, env, self) {
  const text = self.renderInline(tokens[index].children, options, env);
  return `<span class="sidenote-ref" aria-hidden="true"></span><span class="sidenote" role="note">${text}</span>`;
}

export function createMarkdown() {
  const md = markdownIt({ html: true, typographer: false, linkify: false });
  md.disable("code");
  md.renderer.rules.link_open = openExternalInNewTab;
  md.block.ruler.before("fence", "math_block", mathBlock);
  md.renderer.rules.math_block = renderMathBlock;
  md.inline.ruler.after("escape", "math_inline", mathInline);
  md.renderer.rules.math_inline = renderMathInline;
  md.inline.ruler.after("math_inline", "sidenote", sidenote);
  md.renderer.rules.sidenote = renderSidenote;
  return md;
}
