// Builds the stylesheets from the files in this folder. Each source file is
// wrapped in a cascade layer, so a later layer overrides an earlier one
// whatever the selector specificity:
//   tokens < base < theme-elements < components < pages < theme < print
// theme-elements holds the kolam element styles (links, headings), so
// component rules still beat them; theme holds kolam component overrides.
// Output is minified with lightningcss.

import { readFileSync } from "node:fs";
import { transform } from "lightningcss";
import { homeLayoutCss } from "../../../lib/home-layout-css.js";

const SOURCE_DIR = new URL(".", import.meta.url);
const LAYER_ORDER = "@layer tokens, base, theme-elements, components, pages, theme, print;";

const CLASSIC = [
  ["tokens", "fonts.css"],
  ["tokens", "tokens.css"],
  ["base", "base.css"],
  ["components", "components.css"],
  ["components", "publications.css"],
  ["pages", "pages.css"],
];
const KOLAM = [...CLASSIC, ["theme-elements", "palette.css"], ["theme-elements", "kolam-elements.css"], ["pages", "post.css"], ["theme", "kolam-theme.css"]];
// The home page: the kolam board, on its own stylesheet. A part may be a
// function that returns CSS: the board layouts are generated from layouts.js.
const HOME = [["tokens", "fonts.css"], ["tokens", "palette.css"], ["pages", "home.css"], ["pages", homeLayoutCss]];
// The Public Domain Day page, on its own stylesheet.
const PUBLIC_DOMAIN = [["tokens", "fonts.css"], ["tokens", "palette.css"], ["pages", "public-domain.css"]];

const BUNDLES = [
  { output: "/assets/css/classic.css", parts: CLASSIC },
  { output: "/assets/css/kolam.css", parts: KOLAM },
  { output: "/assets/css/home.css", parts: HOME },
  { output: "/assets/css/public-domain.css", parts: PUBLIC_DOMAIN },
];

function layerBlock([layer, file]) {
  const css = typeof file === "function" ? file() : readFileSync(new URL(file, SOURCE_DIR), "utf8");
  return `@layer ${layer} {\n${css}\n}`;
}

// Work Sans is loaded by a <link> in partials/head.njk, not imported here,
// so the browser fetches it alongside the stylesheet.
function buildBundle(parts) {
  const source = [LAYER_ORDER, ...parts.map(layerBlock)].join("\n");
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
