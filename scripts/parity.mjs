// Compares the content of two builds of the site: for each HTML URL in
// tests/urls.txt, the visible text, link targets and image sources must
// match after whitespace is normalised. The footer and scripts are left out.
// Accepted differences are listed with a reason in tests/parity-allow.yaml.
//   node scripts/parity.mjs <oldDir> <newDir> [urlFilter]

import { readFileSync, existsSync } from "node:fs";
import { join } from "node:path";
import { load as loadYaml, JSON_SCHEMA } from "js-yaml";
import { chromium } from "playwright";

const ALLOW_FILE = "tests/parity-allow.yaml";

function fileFor(root, url) {
  return join(root, url.endsWith("/") ? url + "index.html" : url);
}

function resolveUrl(pageUrl, href) {
  if (/^(https?:|mailto:|data:|#)/.test(href)) return href;
  return new URL(href, "http://site" + pageUrl).pathname + (href.includes("#") ? "#" + href.split("#")[1] : "");
}

/* global document */
// Runs in the browser page.
function readBody() {
  for (const el of document.querySelectorAll("script, style, #footer")) el.remove();
  return {
    text: document.body.textContent,
    links: Array.from(document.querySelectorAll("body a[href]"), (a) => a.getAttribute("href")),
    images: Array.from(document.querySelectorAll("body img[src]"), (img) => img.getAttribute("src")),
  };
}

async function pageContent(page, root, url) {
  await page.setContent(readFileSync(fileFor(root, url), "utf8"), { waitUntil: "commit" });
  const body = await page.evaluate(readBody);
  return {
    text: body.text.replace(/\s+/g, " ").trim(),
    links: body.links.map((href) => resolveUrl(url, href)),
    images: body.images.map((src) => resolveUrl(url, src)),
  };
}

function firstDifference(a, b) {
  let i = 0;
  while (i < a.length && a[i] === b[i]) i++;
  return `at ${i}: "${a.slice(Math.max(0, i - 40), i + 60)}" -> "${b.slice(Math.max(0, i - 40), i + 60)}"`;
}

function listDifference(a, b) {
  const missing = a.filter((x) => !b.includes(x));
  const added = b.filter((x) => !a.includes(x));
  if (missing.length || added.length) return `missing [${missing.join(", ")}] added [${added.join(", ")}]`;
  return a.join("\n") === b.join("\n") ? null : "same items, different order";
}

async function compare(page, oldDir, newDir, url) {
  const before = await pageContent(page, oldDir, url);
  const after = await pageContent(page, newDir, url);
  const diffs = {};
  if (before.text !== after.text) diffs.text = firstDifference(before.text, after.text);
  const links = listDifference(before.links, after.links);
  if (links) diffs.links = links;
  const images = listDifference(before.images, after.images);
  if (images) diffs.images = images;
  return diffs;
}

function loadAllowList() {
  if (!existsSync(ALLOW_FILE)) return [];
  return loadYaml(readFileSync(ALLOW_FILE, "utf8"), { schema: JSON_SCHEMA }) || [];
}

function isAllowed(allow, url, kind) {
  return allow.some((entry) => entry.url === url && entry.kind === kind);
}

async function main() {
  const [oldDir, newDir, filter] = process.argv.slice(2);
  if (!oldDir || !newDir) {
    console.error("usage: node scripts/parity.mjs <oldDir> <newDir> [urlFilter]");
    process.exit(2);
  }
  const allow = loadAllowList();
  const urls = readFileSync("tests/urls.txt", "utf8").split("\n")
    .filter((url) => url.endsWith(".html") && url.includes(filter || ""));
  const browser = await chromium.launch();
  const context = await browser.newContext({ javaScriptEnabled: false });
  await context.route("**/*", (route) => route.abort());
  const page = await context.newPage();
  let failures = 0;
  for (const url of urls) {
    const diffs = await compare(page, oldDir, newDir, url);
    for (const [kind, detail] of Object.entries(diffs)) {
      if (isAllowed(allow, url, kind)) continue;
      failures++;
      console.log(`DIFF ${url} ${kind}\n  ${detail}`);
    }
  }
  await browser.close();
  console.log(failures ? `${failures} differences` : `Content matches on ${urls.length} pages.`);
  process.exit(failures ? 1 : 0);
}

await main();
