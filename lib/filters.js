// Template filters. Each is a top-level function registered by name in
// eleventy.config.js.

import { createMarkdown, expandTerms, loadGlossary } from "./markdown.js";

const md = createMarkdown();

// Markdown block (paragraphs) to HTML.
export function markdown(text) {
  return md.render(expandTerms(String(text ?? ""), loadGlossary()));
}

// Markdown inline (no surrounding <p>) to HTML.
export function markdownInline(text) {
  return md.renderInline(expandTerms(String(text ?? ""), loadGlossary()));
}
