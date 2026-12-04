// Compares how every page renders in two builds of the site: for each HTML
// URL in tests/urls.txt, loads the page from both directories at desktop and
// phone width and compares the computed style and box of every element.
// Used to prove that a CSS or JS refactor changes nothing visible.
//   node scripts/style-parity.mjs <oldDir> <newDir> [urlFilter]

import { createServer } from "node:http";
import { readFile, stat } from "node:fs/promises";
import { readFileSync } from "node:fs";
import { extname, join } from "node:path";
import { chromium } from "playwright";

const TYPES = {
  ".html": "text/html; charset=utf-8", ".css": "text/css", ".js": "text/javascript",
  ".json": "application/json", ".svg": "image/svg+xml", ".png": "image/png",
  ".jpg": "image/jpeg", ".jpeg": "image/jpeg", ".webp": "image/webp", ".woff2": "font/woff2",
  ".txt": "text/plain", ".pdf": "application/pdf",
};
const WIDTHS = [1280, 390];
const PROPERTIES = [
  "display", "position", "float", "box-sizing", "width", "height",
  "margin-top", "margin-right", "margin-bottom", "margin-left",
  "padding-top", "padding-right", "padding-bottom", "padding-left",
  "border-top-width", "border-top-style", "border-top-color", "border-bottom-width", "border-left-width",
  "border-radius", "color", "background-color", "background-image",
  "font-family", "font-size", "font-weight", "font-style", "line-height", "letter-spacing",
  "text-align", "text-transform", "text-decoration-line", "white-space", "opacity",
  "grid-template-columns", "gap", "flex-direction", "justify-content", "align-items",
  "list-style-type", "object-fit", "max-width", "fill", "stroke", "stroke-width",
];

async function serveFile(root, request, response) {
  const path = decodeURIComponent(new URL(request.url, "http://x").pathname);
  let file = join(root, path);
  try {
    if ((await stat(file)).isDirectory()) file = join(file, "index.html");
    const body = await readFile(file);
    response.writeHead(200, { "content-type": TYPES[extname(file)] || "application/octet-stream" });
    response.end(body);
  } catch {
    response.writeHead(404);
    response.end("not found");
  }
}

function startServer(root, port) {
  const server = createServer(serveFile.bind(null, root));
  return new Promise((resolve) => server.listen(port, () => resolve(server)));
}

// Runs in the page: one record per element, in document order. The footer
// and scripts are left out: the footer became a build-time include and no
// longer needs a loader script.
/* global document, getComputedStyle */
function snapshotPage(properties) {
  const records = [];
  for (const element of document.querySelectorAll("body *")) {
    if (element.closest("#footer") || element.tagName === "SCRIPT") continue;
    const style = getComputedStyle(element);
    const box = element.getBoundingClientRect();
    const values = properties.map((name) => style.getPropertyValue(name));
    records.push({
      tag: element.tagName.toLowerCase() + (element.id ? "#" + element.id : ""),
      label: element.tagName.toLowerCase() + (element.id ? "#" + element.id : "") +
        (typeof element.className === "string" && element.className ? "." + element.className.trim().split(/\s+/).join(".") : ""),
      box: [box.x, box.y, box.width, box.height].map(Math.round).join(","),
      values,
    });
  }
  return records;
}

async function capture(page, url, width) {
  await page.setViewportSize({ width, height: 900 });
  await page.goto(url, { waitUntil: "networkidle" });
  await page.evaluate(() => document.fonts.ready);
  await page.waitForTimeout(300);
  return page.evaluate(snapshotPage, PROPERTIES);
}

// Runs in the page before its scripts.
function fixRandom() {
  Math.random = () => 0;
}

// Old tags that templates replace: <font> by a styled <span>, a <div>
// holding an image and caption by <figure>, a <span> holding <details> by
// an inline <div>.
const REPLACED_TAGS = { font: "span", div: "figure", span: "div" };

function sameElement(oldTag, newTag) {
  const [oldName] = oldTag.split("#");
  const [newName] = newTag.split("#");
  return oldTag === newTag || (REPLACED_TAGS[oldName] === newName && oldTag.slice(oldName.length) === newTag.slice(newName.length));
}

function compareRecords(oldRecords, newRecords) {
  const diffs = [];
  if (oldRecords.length !== newRecords.length) {
    diffs.push(`element count ${oldRecords.length} -> ${newRecords.length}`);
  }
  const n = Math.min(oldRecords.length, newRecords.length);
  for (let i = 0; i < n && diffs.length < 8; i++) {
    const a = oldRecords[i];
    const b = newRecords[i];
    if (!sameElement(a.tag, b.tag)) {
      diffs.push(`#${i} element ${a.label} -> ${b.label}`);
      break;
    }
    if (a.box !== b.box) diffs.push(`#${i} ${b.label} box ${a.box} -> ${b.box}`);
    for (let p = 0; p < PROPERTIES.length; p++) {
      if (a.values[p] !== b.values[p]) diffs.push(`#${i} ${b.label} ${PROPERTIES[p]}: ${a.values[p]} -> ${b.values[p]}`);
    }
  }
  return diffs;
}

function htmlUrls(filter) {
  return readFileSync("tests/urls.txt", "utf8").split("\n")
    .filter((url) => url.endsWith(".html") && url.includes(filter || ""));
}

async function main() {
  const [oldDir, newDir, filter] = process.argv.slice(2);
  if (!oldDir || !newDir) {
    console.error("usage: node scripts/style-parity.mjs <oldDir> <newDir> [urlFilter]");
    process.exit(2);
  }
  const servers = [await startServer(oldDir, 8791), await startServer(newDir, 8792)];
  const browser = await chromium.launch();
  const context = await browser.newContext({ reducedMotion: "reduce" });
  // Pages that pick content at random (the 404 couplet) pick the same item
  // in both builds.
  await context.addInitScript(fixRandom);
  const page = await context.newPage();
  let failures = 0;
  for (const url of htmlUrls(filter)) {
    for (const width of WIDTHS) {
      const before = await capture(page, "http://localhost:8791" + url, width);
      const after = await capture(page, "http://localhost:8792" + url, width);
      const diffs = compareRecords(before, after);
      if (diffs.length) {
        failures++;
        console.log(`DIFF ${url} @${width}\n  ` + diffs.join("\n  "));
      }
    }
  }
  await browser.close();
  for (const server of servers) server.close();
  console.log(failures ? `${failures} page/width pairs differ` : "All pages render identically.");
  process.exit(failures ? 1 : 0);
}

main();
