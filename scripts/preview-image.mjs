// Renders the link-preview image (Open Graph, 1200 x 630) from the built
// site: the name and the Gujarati name in a kolam frame, drawn by the
// section pages' own stylesheet and frame script. Run after a build when
// the design changes, and commit the PNG:
//   npm run build && node scripts/preview-image.mjs

import { readFile } from "node:fs/promises";
import { extname, join } from "node:path";
import { chromium } from "playwright";

const SITE = "_site";
const OUT = "src/webpage_files/preview.png";
const ORIGIN = "http://preview.local";
const WIDTH = 1200;
const HEIGHT = 630;
const TYPES = { ".css": "text/css", ".js": "text/javascript", ".svg": "image/svg+xml", ".woff2": "font/woff2" };

const CARD = `<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Work+Sans:wght@300;400;500;700&amp;display=block">
<link rel="stylesheet" href="/assets/css/kolam.css">
<style>
  html, body { width: ${WIDTH}px; height: ${HEIGHT}px; overflow: hidden; }
  body { display: grid; place-items: center; margin: 0; }
  main#content { width: 1100px; margin: 0; padding: 0; }
  h1 { font-size: 80px; margin: 0; white-space: nowrap; }
  h1 .gu { display: block; font-size: 48px; margin-top: 16px; }
  h1 svg circle:not(.pulli) { display: none; }
</style>
</head>
<body data-accent="teal">
<main id="content" class="single"><h1>Aalok Thakkar<span class="gu" lang="gu">આલોક ઠક્કર</span></h1></main>
<script type="module" src="/assets/js/kolam/frame.js"></script>
</body>
</html>`;

async function fulfil(route) {
  const path = new URL(route.request().url()).pathname;
  if (path === "/") return route.fulfill({ contentType: "text/html; charset=utf-8", body: CARD });
  try {
    const body = await readFile(join(SITE, path));
    return route.fulfill({ contentType: TYPES[extname(path)] || "application/octet-stream", body });
  } catch {
    return route.fulfill({ status: 404, body: "not found" });
  }
}

/* global document */
async function main() {
  const browser = await chromium.launch();
  const page = await browser.newPage({ viewport: { width: WIDTH, height: HEIGHT }, reducedMotion: "reduce", colorScheme: "light" });
  await page.route(`${ORIGIN}/**`, fulfil);
  await page.goto(`${ORIGIN}/`, { waitUntil: "load" });
  await page.evaluate(() => document.fonts.ready);
  await page.waitForSelector("h1 svg path.strand");
  await page.waitForTimeout(500);
  await page.screenshot({ path: OUT });
  await browser.close();
  console.log(`Wrote ${OUT}`);
}

main();
