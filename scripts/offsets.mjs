// Finds where the layout of a page moves between two builds: prints the
// vertical position of each text block (headings, paragraphs, list items,
// table cells, captions, images) in the old and new build, and each point
// where the offset between them changes. Used with screens.mjs to explain
// a screenshot difference.
//   node scripts/offsets.mjs <oldDir> <newDir> <url> [width]

import { createServer } from "node:http";
import { readFile, stat } from "node:fs/promises";
import { extname, join } from "node:path";
import { chromium } from "playwright";

const TYPES = {
  ".html": "text/html; charset=utf-8", ".css": "text/css", ".js": "text/javascript",
  ".json": "application/json", ".svg": "image/svg+xml", ".png": "image/png",
  ".jpg": "image/jpeg", ".jpeg": "image/jpeg", ".webp": "image/webp", ".woff2": "font/woff2", ".gif": "image/gif",
};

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

// Runs in the page.
/* global document, scrollY */
function textBlocks() {
  const selector = "#content :is(p, li, td, th, h1, h2, h3, h4, figcaption, img, table, pre, dt, dd)";
  return [...document.querySelectorAll(selector)]
    .map((e) => [e.tagName, Math.round(e.getBoundingClientRect().top + scrollY),
      (e.textContent || e.getAttribute("src") || "").trim().replace(/\s+/g, " ").slice(0, 50)])
    .filter((block) => block[2] || block[0] === "IMG" || block[0] === "TABLE");
}

function blockKey(block) {
  return block[0] + "|" + block[2];
}

function printChanges(before, after) {
  const positions = new Map();
  for (const block of after) if (!positions.has(blockKey(block))) positions.set(blockKey(block), block[1]);
  let last = 0;
  for (const block of before) {
    const y = positions.get(blockKey(block));
    const delta = y === undefined ? "missing" : y - block[1];
    if (delta !== last) {
      console.log(`${block[0]} ${block[1]} -> ${y} (offset ${delta}) ${block[2]}`);
      last = delta;
    }
  }
  if (last === 0) console.log("No offsets.");
}

async function main() {
  const [oldDir, newDir, url, width = "1280"] = process.argv.slice(2);
  if (!oldDir || !newDir || !url) {
    console.error("usage: node scripts/offsets.mjs <oldDir> <newDir> <url> [width]");
    process.exit(2);
  }
  const servers = [await startServer(oldDir, 8795), await startServer(newDir, 8796)];
  const browser = await chromium.launch();
  const page = await browser.newPage({ viewport: { width: Number(width), height: 900 } });
  await page.goto("http://localhost:8795" + url, { waitUntil: "networkidle" });
  const before = await page.evaluate(textBlocks);
  await page.goto("http://localhost:8796" + url, { waitUntil: "networkidle" });
  const after = await page.evaluate(textBlocks);
  printChanges(before, after);
  await browser.close();
  for (const server of servers) server.close();
}

main();
