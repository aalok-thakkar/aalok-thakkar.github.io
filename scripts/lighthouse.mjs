// Runs Lighthouse (SEO, accessibility, best practices) on pages of the
// built site, served locally, with Playwright's Chromium. Prints each
// category score and every audit that does not pass. Exits 1 if a score
// is below MIN_SCORE.
//   node scripts/lighthouse.mjs [url ...]

import { createServer } from "node:http";
import { readFile, stat } from "node:fs/promises";
import { extname, join } from "node:path";
import * as chromeLauncher from "chrome-launcher";
import lighthouse from "lighthouse";
import { chromium } from "playwright";

const ROOT = "_site";
const PORT = 8796;
const MIN_SCORE = 95;
const CATEGORIES = ["seo", "accessibility", "best-practices"];
const DEFAULT_URLS = ["/", "/publications/index.html", "/teaching/monsoon2026/dsa/index.html"];
const TYPES = {
  ".html": "text/html; charset=utf-8", ".css": "text/css", ".js": "text/javascript",
  ".json": "application/json", ".svg": "image/svg+xml", ".png": "image/png",
  ".jpg": "image/jpeg", ".jpeg": "image/jpeg", ".webp": "image/webp", ".woff2": "font/woff2",
  ".txt": "text/plain", ".xml": "application/xml", ".pdf": "application/pdf",
};

async function serveFile(request, response) {
  let file = join(ROOT, decodeURIComponent(new URL(request.url, "http://x").pathname));
  try {
    if ((await stat(file)).isDirectory()) file = join(file, "index.html");
    const body = await readFile(file);
    response.writeHead(200, { "content-type": TYPES[extname(file)] || "application/octet-stream" });
    response.end(body);
  } catch {
    response.writeHead(404, { "content-type": "text/html; charset=utf-8" });
    response.end(await readFile(join(ROOT, "404.html")));
  }
}

function failingAudits(result) {
  return Object.values(result.audits).filter((audit) =>
    audit.score !== null && audit.score < 1 && !["informative", "notApplicable", "manual"].includes(audit.scoreDisplayMode));
}

async function audit(url, port) {
  const { lhr } = await lighthouse(url, { port, onlyCategories: CATEGORIES, output: "json", logLevel: "error" });
  const scores = Object.values(lhr.categories).map((category) => [category.id, Math.round(category.score * 100)]);
  console.log(`${url}  ${scores.map(([id, score]) => `${id} ${score}`).join("  ")}`);
  for (const item of failingAudits(lhr)) console.log(`  - ${item.id}: ${item.title}${item.displayValue ? ` (${item.displayValue})` : ""}`);
  return scores.every(([, score]) => score >= MIN_SCORE);
}

async function main() {
  const urls = process.argv.slice(2).length ? process.argv.slice(2) : DEFAULT_URLS;
  const server = createServer(serveFile);
  await new Promise((resolve) => server.listen(PORT, resolve));
  const chrome = await chromeLauncher.launch({ chromePath: chromium.executablePath(), chromeFlags: ["--headless=new"] });
  let ok = true;
  try {
    for (const url of urls) ok = (await audit(`http://localhost:${PORT}${url}`, chrome.port)) && ok;
  } finally {
    await chrome.kill();
    server.close();
  }
  console.log(ok ? `All scores at least ${MIN_SCORE}.` : `Some scores below ${MIN_SCORE}.`);
  process.exit(ok ? 0 : 1);
}

main();
