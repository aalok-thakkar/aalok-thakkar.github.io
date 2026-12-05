// The home board's layouts, in box units: each box is [column, row, width,
// height] on a grid of cols x rows. Used by board.js in the browser and by
// lib/home-layout-css.js at build time, which writes the same positions as
// CSS so the page does not move when board.js runs.
// Half units are allowed: name, intro and contact are stacked one pulli apart.
export const WIDE_LAYOUT = {
  cols: 20, rows: 9,
  boxes: {
    name: [1, 1, 7, 2], intro: [1, 3.5, 7, 3], contact: [1, 7, 7, 1],
    grants: [9, 1, 10, 2],
    research: [9, 3.5, 2, 2], publications: [12, 3.5, 4, 2], teaching: [17, 3.5, 2, 2],
  },
};
// Full screen: three columns (name, intro, contact and grants; the three
// links stacked; the news), all ending on the same row.
// text: font sizes in pulli spacings (--u) where they differ from home.css.
export const FULL_LAYOUT = {
  cols: 24, rows: 13,
  text: { link: 0.27, grants: 0.3, "grants-title": 0.36, "grants-date": 0.24 },
  boxes: {
    name: [1, 1, 8, 2], intro: [1, 4, 8, 3], contact: [1, 8, 8, 1], grants: [1, 10, 8, 2],
    research: [11, 1, 3, 3], publications: [10, 5, 5, 3], teaching: [11, 9, 3, 3],
    news: [16, 1, 7, 11],
  },
};
export const MEDIUM_LAYOUT = {
  cols: 12, rows: 14,
  boxes: {
    name: [1, 1, 10, 2], intro: [1, 3.5, 10, 2], contact: [1, 6, 10, 1],
    research: [1, 8, 2, 2], publications: [4, 8, 4, 2], teaching: [9, 8, 2, 2],
    grants: [1, 11, 10, 2],
  },
};
export const NARROW_LAYOUT = {
  cols: 7, rows: 19,
  boxes: {
    name: [1, 1, 5, 2], intro: [1, 3.5, 5, 4], contact: [1, 8, 5, 1],
    publications: [1, 10, 5, 2], research: [1, 13, 2, 2], teaching: [4, 13, 2, 2],
    grants: [1, 16, 5, 2],
  },
};

// The layout for each width of .hero (its clientWidth, padding included),
// widest first.
export const LAYOUT_STEPS = [
  [1280, FULL_LAYOUT],
  [980, WIDE_LAYOUT],
  [600, MEDIUM_LAYOUT],
  [0, NARROW_LAYOUT],
];

export function layoutFor(width) {
  return LAYOUT_STEPS.find(([min]) => width >= min)[1];
}
