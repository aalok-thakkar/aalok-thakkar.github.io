// Compares full-page screenshots of two builds of the site, for pages whose
// markup changes but whose look should not (the course pages, whose old HTML
// nests tables and lists inside <p>). For each HTML URL in tests/urls.txt
// matching the filter, takes a screenshot of both builds at desktop and
// phone width, light and dark, and counts differing pixels. Writes a diff
// image to tmp/screens/ for each pair that differs.
//   node scripts/screens.mjs <oldDir> <newDir> [urlFilter]

import { createServer } from "node:http";
import { readFile, stat, mkdir, writeFile } from "node:fs/promises";
import { readFileSync } from "node:fs";
import { extname, join } from "node:path";
import { chromium } from "playwright";
import { PNG } from "pngjs";
import pixelmatch from "pixelmatch";

const TYPES = {
  ".html": "text/html; charset=utf-8", ".css": "text/css", ".js": "text/javascript",
  ".json": "application/json", ".svg": "image/svg+xml", ".png": "image/png",
  ".jpg": "image/jpeg", ".jpeg": "image/jpeg", ".webp": "image/webp", ".woff2": "font/woff2",
  ".gif": "image/gif", ".txt": "text/plain", ".pdf": "application/pdf",
};
const WIDTHS = [1280, 390];
const SCHEMES = ["light", "dark"];
const OUT_DIR = "tmp/screens";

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

// Runs in the page before its scripts: same random choices in both builds.
function fixRandom() {
  Math.random = () => 0;
}

/* global document */
async function screenshot(page, url, width) {
  await page.setViewportSize({ width, height: 900 });
  await page.goto(url, { waitUntil: "networkidle" });
  await page.evaluate(() => document.fonts.ready);
  await page.waitForTimeout(200);
  return PNG.sync.read(await page.screenshot({ fullPage: true }));
}

// Pads an image with white to the given size so two pages of different
// heights can still be compared.
function padTo(image, width, height) {
  if (image.width === width && image.height === height) return image;
  const padded = new PNG({ width, height });
  padded.data.fill(255);
  PNG.bitblt(image, padded, 0, 0, image.width, image.height, 0, 0);
  return padded;
}

function compareImages(before, after) {
  const width = Math.max(before.width, after.width);
  const height = Math.max(before.height, after.height);
  const a = padTo(before, width, height);
  const b = padTo(after, width, height);
  const diff = new PNG({ width, height });
  const pixels = pixelmatch(a.data, b.data, diff.data, width, height, { threshold: 0.1 });
  return { pixels, diff, sameSize: before.width === after.width && before.height === after.height, heights: [before.height, after.height] };
}

function htmlUrls(filter) {
  return readFileSync("tests/urls.txt", "utf8").split("\n")
    .filter((url) => url.endsWith(".html") && url.includes(filter || ""));
}

function diffFileName(url, width, scheme) {
  return join(OUT_DIR, `${url.replace(/^\//, "").replace(/\//g, "_")}-${width}-${scheme}.png`);
}

async function main() {
  const [oldDir, newDir, filter] = process.argv.slice(2);
  if (!oldDir || !newDir) {
    console.error("usage: node scripts/screens.mjs <oldDir> <newDir> [urlFilter]");
    process.exit(2);
  }
  await mkdir(OUT_DIR, { recursive: true });
  const servers = [await startServer(oldDir, 8793), await startServer(newDir, 8794)];
  const browser = await chromium.launch();
  let failures = 0;
  for (const scheme of SCHEMES) {
    const context = await browser.newContext({ reducedMotion: "reduce", colorScheme: scheme });
    await context.addInitScript(fixRandom);
    const page = await context.newPage();
    for (const url of htmlUrls(filter)) {
      for (const width of WIDTHS) {
        const before = await screenshot(page, "http://localhost:8793" + url, width);
        const after = await screenshot(page, "http://localhost:8794" + url, width);
        const result = compareImages(before, after);
        if (result.pixels || !result.sameSize) {
          failures++;
          const file = diffFileName(url, width, scheme);
          await writeFile(file, PNG.sync.write(result.diff));
          console.log(`DIFF ${url} @${width} ${scheme}: ${result.pixels} pixels, heights ${result.heights.join(" -> ")} (${file})`);
        }
      }
    }
    await context.close();
  }
  await browser.close();
  for (const server of servers) server.close();
  console.log(failures ? `${failures} screenshots differ` : "All screenshots match.");
  process.exit(failures ? 1 : 0);
}

main();
