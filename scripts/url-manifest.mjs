// Writes tests/urls.txt: every public file of the old static site at a git
// ref (default static-final), one URL path per line. The Eleventy build must
// produce each of these paths.
//   node scripts/url-manifest.mjs [ref]

import { execFileSync } from "node:child_process";
import { writeFileSync } from "node:fs";

// Files in the old tree that were never meant to be public pages.
const PRIVATE = [
  /^\.github\//, /^\.vscode\//, /^\.gitignore$/, /^\.yamllint\.yml$/,
  /^lint\.py$/, /^lychee\.toml$/, /^DESIGN-CLASSIC\.md$/, /^grants\/SOURCES\.md$/,
  /^webpage_files\/cv\//, /^webpage_files\/footer(-kolam)?\.html$/,
];

function isPublic(path) {
  return !PRIVATE.some((pattern) => pattern.test(path));
}

function trackedFiles(ref) {
  const out = execFileSync("git", ["ls-tree", "-r", "--name-only", ref], { encoding: "utf8" });
  return out.split("\n").filter(Boolean);
}

function main() {
  const ref = process.argv[2] || "static-final";
  const urls = trackedFiles(ref).filter(isPublic).map((path) => "/" + path).sort();
  writeFileSync("tests/urls.txt", urls.join("\n") + "\n");
  console.log(`${urls.length} URLs from ${ref} written to tests/urls.txt`);
}

main();
