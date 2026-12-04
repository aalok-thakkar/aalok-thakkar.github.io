// Runs html-validate on every HTML page in the built site.
//   node scripts/validate-html.mjs

import { readdirSync } from "node:fs";
import { join } from "node:path";
import { execFileSync } from "node:child_process";

const OUTPUT = "_site";

function htmlFiles(dir) {
  const files = [];
  for (const entry of readdirSync(dir, { withFileTypes: true })) {
    const path = join(dir, entry.name);
    if (entry.isDirectory()) files.push(...htmlFiles(path));
    else if (entry.name.endsWith(".html")) files.push(path);
  }
  return files;
}

function main() {
  const pages = htmlFiles(OUTPUT);
  try {
    execFileSync("npx", ["html-validate", ...pages], { stdio: "inherit" });
  } catch {
    process.exit(1);
  }
  console.log(`html-validate: ${pages.length} pages valid.`);
}

main();
