// Runs html-validate on every page built from a template (.md or .njk
// under src/). Hand-written .html pages copied as-is are not checked until
// they are converted.
//   node scripts/validate-html.mjs

import { readdirSync } from "node:fs";
import { join, relative } from "node:path";
import { execFileSync } from "node:child_process";

const SOURCE = "src";
const OUTPUT = "_site";
const SKIP_DIRS = new Set(["_includes", "_data", "assets"]);
const TEMPLATE = /\.(md|njk)$/;

function templateFiles(dir) {
  const files = [];
  for (const entry of readdirSync(dir, { withFileTypes: true })) {
    const path = join(dir, entry.name);
    if (entry.isDirectory()) {
      if (!SKIP_DIRS.has(entry.name)) files.push(...templateFiles(path));
    } else if (TEMPLATE.test(entry.name)) {
      files.push(path);
    }
  }
  return files;
}

function outputPath(source) {
  return join(OUTPUT, relative(SOURCE, source).replace(TEMPLATE, ".html"));
}

function main() {
  const pages = templateFiles(SOURCE).map(outputPath);
  try {
    execFileSync("npx", ["html-validate", ...pages], { stdio: "inherit" });
  } catch {
    process.exit(1);
  }
  console.log(`html-validate: ${pages.length} pages valid.`);
}

main();
