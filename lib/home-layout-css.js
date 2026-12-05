// Writes the home board's layouts (src/assets/js/home/layouts.js) as CSS:
// for each width of .hero, the field's aspect ratio and grid size, where each
// box sits, and which boxes and text sizes the layout uses. board.js sets the
// same values when it runs, so the page does not move as the script loads.
// The rules apply only with the "js" class on html; without JavaScript
// home.css shows the boxes as a plain grid.

import { LAYOUT_STEPS } from "../src/assets/js/home/layouts.js";

// The rules query body (home.css), which has no margin or padding, so its
// width equals the .hero clientWidth that board.js measures.
function percent(value) {
  return `${+(100 * value).toFixed(4)}%`;
}

function allBoxIds() {
  return [...new Set(LAYOUT_STEPS.flatMap(([, layout]) => Object.keys(layout.boxes)))];
}

function boxRule(id, layout) {
  const box = layout.boxes[id];
  const selector = `:root.js .box[data-box="${id}"]`;
  if (!box) return `${selector} { display: none; }`;
  const [c, r, w, h] = box;
  return `${selector} { display: flex; left: ${percent(c / layout.cols)}; top: ${percent(r / layout.rows)}; ` +
    `width: ${percent(w / layout.cols)}; height: ${percent(h / layout.rows)}; }`;
}

function fieldRule(layout) {
  const text = Object.entries(layout.text || {}).map(([name, size]) => ` --text-${name}: ${size};`).join("");
  return `:root.js .field { aspect-ratio: ${layout.cols} / ${layout.rows}; --cols: ${layout.cols};${text} }`;
}

function layoutRules(layout, ids) {
  const newsBox = Boolean(layout.boxes.news);
  return [fieldRule(layout), ...ids.map((id) => boxRule(id, layout)),
    `:root.js #news-below { display: ${newsBox ? "none" : "block"}; }`].join("\n");
}

export function homeLayoutCss() {
  const ids = allBoxIds();
  // Narrowest first, so a wider layout's rules come later and win.
  return [...LAYOUT_STEPS].reverse().map(([min, layout]) => {
    const rules = layoutRules(layout, ids);
    return min === 0 ? rules : `@container board (min-width: ${min}px) {\n${rules}\n}`;
  }).join("\n");
}
