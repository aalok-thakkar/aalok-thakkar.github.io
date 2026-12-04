// Builds the stylesheets from the files in this folder. Each source file is
// wrapped in a cascade layer, so a later layer overrides an earlier one
// whatever the selector specificity:
//   tokens < base < theme-elements < components < pages < theme < print
// theme-elements holds the kolam element styles (links, headings), so
// component rules still beat them; theme holds kolam component overrides.
// Output is minified with lightningcss. The bundles are also written to the
// old /webpage_files/ paths that hand-written pages still load.

import { readFileSync } from "node:fs";
import { transform } from "lightningcss";

const SOURCE_DIR = new URL(".", import.meta.url);
const LAYER_ORDER = "@layer tokens, base, theme-elements, components, pages, theme, print;";
const FONT_IMPORT = "@import url('https://fonts.googleapis.com/css2?family=Work+Sans:wght@300;400;500;700&display=swap');";

const CLASSIC = [
  ["tokens", "tokens.css"],
  ["base", "base.css"],
  ["components", "components.css"],
  ["components", "publications.css"],
  ["pages", "grants.css"],
  ["pages", "pages.css"],
];
const KOLAM = [...CLASSIC, ["theme-elements", "kolam-elements.css"], ["theme", "kolam-theme.css"]];

const BUNDLES = [
  { output: "/assets/css/classic.css", parts: CLASSIC },
  { output: "/assets/css/kolam.css", parts: KOLAM },
  { output: "/webpage_files/style.css", parts: CLASSIC },
  { output: "/webpage_files/kolam.css", parts: KOLAM },
];

function layerBlock([layer, file]) {
  const css = readFileSync(new URL(file, SOURCE_DIR), "utf8");
  return `@layer ${layer} {\n${css}\n}`;
}

function buildBundle(parts) {
  const source = [LAYER_ORDER, FONT_IMPORT, ...parts.map(layerBlock)].join("\n");
  const { code } = transform({ filename: "bundle.css", code: Buffer.from(source), minify: true });
  return code.toString();
}

export const data = {
  pagination: { data: "bundles", size: 1, alias: "bundle" },
  bundles: BUNDLES,
  permalink: (data) => data.bundle.output,
  eleventyExcludeFromCollections: true,
};

export function render(data) {
  return buildBundle(data.bundle.parts);
}
