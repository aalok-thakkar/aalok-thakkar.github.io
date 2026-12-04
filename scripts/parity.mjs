// Compares the content of two builds of the site: for each HTML URL in
// tests/urls.txt, the visible text, link targets and image sources must
// match after whitespace is normalised. The footer and scripts are left out.
// Accepted differences are listed with a reason in tests/parity-allow.yaml.
//   node scripts/parity.mjs <oldDir> <newDir> [urlFilter]

import { readFileSync, existsSync } from "node:fs";
import { join } from "node:path";
import { load as loadHtml } from "cheerio";
import { load as loadYaml, JSON_SCHEMA } from "js-yaml";

const ALLOW_FILE = "tests/parity-allow.yaml";

function fileFor(root, url) {
  return join(root, url.endsWith("/") ? url + "index.html" : url);
}

function resolveUrl(pageUrl, href) {
  if (/^(https?:|mailto:|data:|#)/.test(href)) return href;
  return new URL(href, "http://site" + pageUrl).pathname + (href.includes("#") ? "#" + href.split("#")[1] : "");
}

function pageContent(root, url) {
  const $ = loadHtml(readFileSync(fileFor(root, url), "utf8"));
  $("script, style, #footer").remove();
  return {
    text: $("body").text().replace(/\s+/g, " ").trim(),
    links: $("body a[href]").map((i, a) => resolveUrl(url, $(a).attr("href"))).get(),
    images: $("body img[src]").map((i, img) => resolveUrl(url, $(img).attr("src"))).get(),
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

function compare(oldDir, newDir, url) {
  const before = pageContent(oldDir, url);
  const after = pageContent(newDir, url);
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

function main() {
  const [oldDir, newDir, filter] = process.argv.slice(2);
  if (!oldDir || !newDir) {
    console.error("usage: node scripts/parity.mjs <oldDir> <newDir> [urlFilter]");
    process.exit(2);
  }
  const allow = loadAllowList();
  const urls = readFileSync("tests/urls.txt", "utf8").split("\n")
    .filter((url) => url.endsWith(".html") && url.includes(filter || ""));
  let failures = 0;
  for (const url of urls) {
    const diffs = compare(oldDir, newDir, url);
    for (const [kind, detail] of Object.entries(diffs)) {
      if (isAllowed(allow, url, kind)) continue;
      failures++;
      console.log(`DIFF ${url} ${kind}\n  ${detail}`);
    }
  }
  console.log(failures ? `${failures} differences` : `Content matches on ${urls.length} pages.`);
  process.exit(failures ? 1 : 0);
}

main();
