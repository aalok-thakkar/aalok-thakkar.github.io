// Eleventy configuration. Content lives in src/_data and in page bodies
// (Markdown); design lives in src/_includes and src/assets. See
// docs/EDITING.md.

import { load as loadYaml, JSON_SCHEMA } from "js-yaml";
import { createMarkdown, expandTerms, loadGlossary } from "./lib/markdown.js";
import { absoluteUrl, canonicalUrl, coauthors, courseJsonLd, fullDate, imageDimensions, longDate, markdown, markdownInline, newsByYear, paperJsonLd, personJsonLd } from "./lib/filters.js";
import { loadPapers, paperUrl } from "./lib/papers.js";

// Files copied to the site unchanged, at the same path. Pages are built
// from templates only, so .html is not copied.
const PASSTHROUGH_EXTENSIONS = [
  "pdf", "key", "bib", "txt", "json", "v",
  "jpg", "jpeg", "png", "webp", "gif", "svg", "ico", "woff2",
];

// Every page keeps its old URL: src/contact/index.md -> /contact/index.html.
function htmlPermalink(data) {
  return `${data.page.filePathStem}.html`;
}

function htmlPermalinkFactory() {
  return htmlPermalink;
}

function parseYaml(contents) {
  return loadYaml(contents, { schema: JSON_SCHEMA });
}

// [[term]] in Markdown pages expands to a glossary tooltip.
function expandGlossaryTerms(data, content) {
  return expandTerms(content, loadGlossary());
}

export default function configure(eleventyConfig) {
  // src/_data and src/_includes are build inputs, not site files.
  const extensions = PASSTHROUGH_EXTENSIONS.join(",");
  eleventyConfig.addPassthroughCopy(`src/*.{${extensions}}`);
  eleventyConfig.addPassthroughCopy(`src/!(_data|_includes)/**/*.{${extensions}}`);
  // Browser scripts; *.11ty.js files are build templates, not site files.
  eleventyConfig.addPassthroughCopy("src/!(_data|_includes)/**/!(*.11ty).js");
  // Rocq project file for the Rocq & Roll student files (no extension).
  eleventyConfig.addPassthroughCopy("src/rocq-roll/_RocqProject");
  // Self-contained static site (draft for Akhilesh Balaji), copied whole.
  eleventyConfig.addPassthroughCopy("src/lanky");
  eleventyConfig.setServerPassthroughCopyBehavior("passthrough");

  eleventyConfig.addDataExtension("yaml", parseYaml);
  // One page per paper with authors: src/publications/paper.njk.
  eleventyConfig.addGlobalData("papers", loadPapers);
  eleventyConfig.addGlobalData("permalink", htmlPermalinkFactory);
  // Drop the indentation before a block tag on its own line, so the output
  // has no whitespace-only lines.
  eleventyConfig.setNunjucksEnvironmentOptions({ lstripBlocks: true });
  eleventyConfig.setLibrary("md", createMarkdown());
  eleventyConfig.addPreprocessor("glossary", "md", expandGlossaryTerms);

  eleventyConfig.addFilter("markdown", markdown);
  eleventyConfig.addFilter("markdownInline", markdownInline);
  eleventyConfig.addFilter("coauthors", coauthors);
  eleventyConfig.addFilter("longDate", longDate);
  eleventyConfig.addFilter("fullDate", fullDate);
  eleventyConfig.addFilter("newsByYear", newsByYear);
  eleventyConfig.addFilter("canonicalUrl", canonicalUrl);
  eleventyConfig.addFilter("personJsonLd", personJsonLd);
  eleventyConfig.addFilter("imageDimensions", imageDimensions);
  eleventyConfig.addFilter("absoluteUrl", absoluteUrl);
  eleventyConfig.addFilter("paperUrl", paperUrl);
  eleventyConfig.addFilter("paperJsonLd", paperJsonLd);
  eleventyConfig.addFilter("courseJsonLd", courseJsonLd);
}

export const config = {
  dir: { input: "src", output: "_site", includes: "_includes", data: "_data" },
  templateFormats: ["njk", "md", "11ty.js"],
  markdownTemplateEngine: false,
  htmlTemplateEngine: "njk",
};
