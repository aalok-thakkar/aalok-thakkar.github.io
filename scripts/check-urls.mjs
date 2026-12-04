// Checks the built site: every URL of the old static site (tests/urls.txt)
// still exists, and no private file (.md, .tex, task notes) is published.
//   node scripts/check-urls.mjs [siteDir]

import { existsSync, readFileSync, readdirSync, statSync } from "node:fs";
import { join } from "node:path";

const PRIVATE_FILE = /\.(md|tex|aux|log)$|(^|\/)(tasks|node_modules|_data|_includes)\//;

function missingUrls(siteDir) {
  const urls = readFileSync("tests/urls.txt", "utf8").split("\n").filter(Boolean);
  return urls.filter((url) => !existsSync(join(siteDir, url)));
}

function listFiles(dir, prefix = "") {
  const files = [];
  for (const name of readdirSync(dir)) {
    const path = join(dir, name);
    const rel = prefix + name;
    if (statSync(path).isDirectory()) files.push(...listFiles(path, rel + "/"));
    else files.push(rel);
  }
  return files;
}

function main() {
  const siteDir = process.argv[2] || "_site";
  const missing = missingUrls(siteDir);
  const leaked = listFiles(siteDir).filter((path) => PRIVATE_FILE.test(path));
  for (const url of missing) console.error(`missing: ${url}`);
  for (const path of leaked) console.error(`private file published: /${path}`);
  if (missing.length || leaked.length) process.exit(1);
  console.log("All manifest URLs present; no private files published.");
}

main();
