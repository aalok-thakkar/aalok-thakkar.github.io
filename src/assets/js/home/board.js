// Home page (design C): the page's boxes sit on a pulli grid and a kolam runs through
// the free cells around them. Loops that touch a box take its colour, and
// hovering a box brings its loops forward. In the wide and full layouts,
// clicking between two pulli opens or closes the gate there, and a ball
// rides the strand; opening and closing gates changes the loop it is on and
// so where it goes. Shares the kolam
// geometry, gates and ball with the title frame (../kolam/).

import {
  SIDES, STEP, allGates, buildPieces, incidence, loopPath, rectangleShape, svgElement, svgPoint, tileKey, traceLoops, drawIn,
} from "../kolam/geometry.js";
import { gateNear, showGateMarker } from "../kolam/gates.js";
import { BALL_SPEED, BALL_DELAY_MS, startingBall, createBallDots, advanceBall, relinkBall, showBall } from "../kolam/ball.js";
import { FULL_LAYOUT, WIDE_LAYOUT, layoutFor } from "./layouts.js";

const STRAND_C = 0.13;
// Layouts in box units; the kolam's pulli are FINE times closer together.
const FINE = 2;
// Boxes drawn as a diamond or a circle: the kolam also runs through the
// corners of their rectangle that the shape leaves free. The circle's radius
// is CIRCLE_SCALE of half its box; the .circle .face margin in home.css must
// be (1 - CIRCLE_SCALE) / 2 of the box to match.
const DIAMONDS = ["publications"];
const CIRCLES = ["teaching"];
const CIRCLE_SCALE = 0.94;
// How far the strand reaches from its pulli, with the stroke.
const STRAND_REACH = 0.3;

// Layouts in which the kolam can be played (gates and the ball): the wide
// and full ones, from 980 px. home.css hides the ball and marker below that.
const PLAY_LAYOUTS = [WIDE_LAYOUT, FULL_LAYOUT];

// The boxes whose loops take their colour; the rest of the kolam stays tan.
const COLOURED_BOXES = ["research", "publications", "teaching", "grants"];

// The top-left 2 x 2 block of pulli is a small closed kolam of its own, one
// loop through all four, where the ball starts.
const CORNER_OPEN = ["0,0,E", "0,0,S", "1,0,S"];
const CORNER_CLOSED = ["0,1,E", "1,0,E", "1,1,E", "0,1,S", "1,1,S"];

let board = null;
let lastFrame = null;
let resizeTimerC = null;

// ----- the shape: the grid without the cells under the boxes -------------------

function boxCells(box) {
  const [c0, r0, w, h] = box;
  const cells = [];
  for (let r = r0; r < r0 + h; r++) for (let c = c0; c < c0 + w; c++) cells.push(tileKey(c, r));
  return cells;
}

// The cells a box hides. A diamond hides only the cells whose square meets
// it: the point of the square nearest the centre must lie inside.
function coveredCells(id, box) {
  if (CIRCLES.includes(id)) return circleCells(box);
  if (!DIAMONDS.includes(id)) return boxCells(box);
  const [c0, r0, w, h] = box;
  const cx = c0 + w / 2;
  const cy = r0 + h / 2;
  return boxCells(box).filter(function meetsDiamond(key) {
    const [c, r] = key.split(",").map(Number);
    const x = Math.min(Math.max(cx, c), c + 1);
    const y = Math.min(Math.max(cy, r), r + 1);
    return Math.abs(x - cx) / (w / 2) + Math.abs(y - cy) / (h / 2) < 0.98;
  });
}

// The cells of a circle's box whose strand would reach into the circle.
function circleCells(box) {
  const [c0, r0, w] = box;
  const centre = c0 + w / 2;
  const middle = r0 + w / 2;
  const radius = CIRCLE_SCALE * w / 2;
  return boxCells(box).filter(function meetsCircle(key) {
    const [c, r] = key.split(",").map(Number);
    return Math.hypot(c + 0.5 - centre, r + 0.5 - middle) < radius + STRAND_REACH;
  });
}

// The layout on the pulli grid: every box unit becomes FINE x FINE cells.
function fineLayout(layout) {
  const boxes = {};
  for (const [id, box] of Object.entries(layout.boxes)) boxes[id] = box.map(function scale(v) { return v * FINE; });
  return { cols: layout.cols * FINE, rows: layout.rows * FINE, boxes };
}

function shapeAround(layout) {
  const shape = rectangleShape(layout.cols, layout.rows);
  for (const [id, box] of Object.entries(layout.boxes)) {
    for (const cell of coveredCells(id, box)) shape.cells.delete(cell);
  }
  return shape;
}

// For each coloured box, the closed sides of free cells that face it.
function sidesFacing(layout, shape) {
  const facing = new Map();
  for (const [id, box] of Object.entries(layout.boxes)) {
    if (!COLOURED_BOXES.includes(id)) continue;
    const inside = new Set(coveredCells(id, box));
    for (const key of shape.cells) {
      const [c, r] = key.split(",").map(Number);
      for (const side of SIDES) {
        if (inside.has(tileKey(c + STEP[side][0], r + STEP[side][1]))) facing.set(c + "," + r + "," + side, id);
      }
    }
  }
  return facing;
}

// Random gates whose largest loop takes at most a quarter of the strand, so
// that colouring a box's loops does not colour the whole kolam.
function randomGatesC(shape) {
  const gates = allGates(shape);
  let best = null;
  for (let attempt = 0; attempt < 200; attempt++) {
    const share = 0.4 + 0.25 * Math.random();
    const open = new Set(gates.filter(function coin() { return Math.random() < share; }));
    const pieces = buildPieces(shape, open);
    const largest = Math.max(...traceLoops(pieces).map(function size(loop) { return loop.length; }));
    if (largest <= 0.25 * pieces.length) return open;
    if (!best || largest < best.largest) best = { open, largest };
  }
  return best.open;
}

// ----- drawing --------------------------------------------------------------------

// The box a loop belongs to: the first box one of its arcs faces.
function loopOwner(b, loop) {
  for (const step of loop) {
    const piece = b.pieces[step.piece];
    if (piece.kind !== "arc") continue;
    const owner = b.facing.get(piece.c + "," + piece.r + "," + piece.side);
    if (owner) return owner;
  }
  return null;
}

function drawLoops(b, animate) {
  b.pieces = buildPieces(b.shape, b.open);
  b.byPort = incidence(b.pieces);
  b.pathOfPiece = new Array(b.pieces.length);
  const loops = traceLoops(b.pieces);
  b.layer.replaceChildren();
  loops.forEach(function drawLoop(loop, i) {
    const owner = loopOwner(b, loop);
    const path = svgElement("path", {
      class: "strand", d: loopPath(b.pieces, loop), "stroke-width": STRAND_C,
    });
    if (owner) {
      path.dataset.box = owner;
      path.style.setProperty("--box-colour", boxColour(owner));
    }
    b.layer.appendChild(path);
    for (const step of loop) b.pathOfPiece[step.piece] = path;
    if (animate) drawIn(path, 120 + Math.round(1200 * i / loops.length));
  });
}

function boxColour(id) {
  const element = document.querySelector('.box[data-box="' + id + '"]');
  return element ? getComputedStyle(element).getPropertyValue("--colour").trim() : "var(--charcoal)";
}


// The news list sits in the news box when the layout has one, and below the
// field otherwise.
function placeNews(layout) {
  const news = document.getElementById("news");
  const home = layout.boxes.news ? document.querySelector('.box[data-box="news"] .face') : document.getElementById("news-below");
  if (news.parentElement !== home) home.appendChild(news);
}

function placeBoxes(layout) {
  placeNews(layout);
  for (const element of document.querySelectorAll(".box")) {
    const box = layout.boxes[element.dataset.box];
    element.hidden = !box;
    if (!box) continue;
    const [c, r, w, h] = box;
    element.style.left = (100 * c / layout.cols) + "%";
    element.style.top = (100 * r / layout.rows) + "%";
    element.style.width = (100 * w / layout.cols) + "%";
    element.style.height = (100 * h / layout.rows) + "%";
  }
}

function createBoard(layout) {
  const svg = document.getElementById("kolam-c");
  // The field's size and the box positions are also set by CSS generated
  // from layouts.js (lib/home-layout-css.js), so nothing moves when this runs.
  const field = document.querySelector(".field");
  field.style.aspectRatio = layout.cols + " / " + layout.rows;
  field.style.setProperty("--cols", layout.cols);
  const grid = fineLayout(layout);
  svg.setAttribute("viewBox", "0 0 " + grid.cols + " " + grid.rows);
  svg.replaceChildren();
  const shape = shapeAround(grid);
  const layer = svgElement("g", {});
  svg.appendChild(layer);
  for (const key of shape.cells) {
    const [c, r] = key.split(",").map(Number);
    svg.appendChild(svgElement("circle", { class: "pulli", cx: c + 0.5, cy: r + 0.5, r: 0.035 }));
  }
  const ballLayer = svgElement("g", { class: "ball" });
  svg.appendChild(ballLayer);
  const marker = svgElement("line", { class: "marker", "stroke-width": 0.1 });
  svg.appendChild(marker);
  placeBoxes(layout);
  const b = { layout, svg, shape, layer, marker, facing: sidesFacing(grid, shape), open: withSmallCorner(randomGatesC(shape)), pieces: [] };
  drawLoops(b, true);
  b.ball = startingBall(b);
  b.ballDots = createBallDots(ballLayer);
  b.trail = [];
  b.ridden = null;
  b.movesAt = performance.now() + BALL_DELAY_MS;
  return b;
}

// ----- play: opening and closing gates ----------------------------------------



function playable() {
  return Boolean(board) && PLAY_LAYOUTS.includes(board.layout);
}

function onFieldMove(event) {
  if (!playable()) return;
  const [x, y] = svgPoint(board.svg, event);
  showGateMarker(board, gateNear(board, x, y));
}

function onFieldLeave() {
  if (board) showGateMarker(board, null);
}

function onFieldClick(event) {
  if (!playable()) return;
  const [x, y] = svgPoint(board.svg, event);
  const gate = gateNear(board, x, y);
  if (!gate) return;
  if (board.open.has(gate.key)) board.open.delete(gate.key);
  else board.open.add(gate.key);
  const oldPieces = board.pieces;
  drawLoops(board, false);
  board.ball = relinkBall(board, oldPieces);
  board.ridden = null;
  const hovered = document.querySelector(".box.hover");
  if (hovered) setBoxHover(hovered.dataset.box);
}

// ----- the ball ------------------------------------------------------------------

function withSmallCorner(open) {
  for (const gate of CORNER_OPEN) open.add(gate);
  for (const gate of CORNER_CLOSED) open.delete(gate);
  return open;
}

// The ball sits on piece `piece`, a fraction t of the way from port `from`.
// It starts on the top side of the top-left pulli.




// The side of its tile a piece runs along at one of its ports.



// After a gate changes, put the ball on the new piece that leaves its port
// along the same side of the tile, so it keeps going the way it was.


function tick(now) {
  const dt = lastFrame === null ? 0 : Math.min(now - lastFrame, 100);
  lastFrame = now;
  if (playable()) {
    const still = window.matchMedia("(prefers-reduced-motion: reduce)").matches;
    if (!still && now >= board.movesAt) board.ball = advanceBall(board, BALL_SPEED * dt / 1000);
    showBall(board);
  }
  requestAnimationFrame(tick);
}

// ----- boxes -----------------------------------------------------------------------

function setBoxHover(id) {
  if (!board) return;
  for (const path of board.layer.querySelectorAll(".strand")) {
    path.classList.toggle("lit", Boolean(id) && path.dataset.box === id);
  }
  for (const path of board.layer.querySelectorAll(".strand.lit")) board.layer.appendChild(path);
  for (const element of document.querySelectorAll(".box")) element.classList.toggle("hover", element.dataset.box === id);
}

function onBoxOver(event) {
  setBoxHover(event.currentTarget.dataset.box);
}

function onBoxOut() {
  setBoxHover(null);
}

// ----- setup ------------------------------------------------------------------------

function setupC() {
  const layout = layoutFor(document.querySelector(".hero").clientWidth);
  if (board && board.layout === layout) return;
  board = createBoard(layout);
}

function onResizeC() {
  clearTimeout(resizeTimerC);
  resizeTimerC = setTimeout(setupC, 200);
}

function initC() {
  const svg = document.getElementById("kolam-c");
  svg.addEventListener("mousemove", onFieldMove);
  svg.addEventListener("mouseleave", onFieldLeave);
  svg.addEventListener("click", onFieldClick);
  for (const element of document.querySelectorAll(".box")) {
    element.addEventListener("mouseenter", onBoxOver);
    element.addEventListener("mouseleave", onBoxOut);
    element.addEventListener("focusin", onBoxOver);
    element.addEventListener("focusout", onBoxOut);
  }
  window.addEventListener("resize", onResizeC);
  setupC();
  requestAnimationFrame(tick);
}

document.addEventListener("DOMContentLoaded", initC);
