// The small kolam beside the title: the homepage board without its boxes.
// It opens with a fixed pattern. A loop that passes a corner takes that
// section's colour, and hovering a section brings its loops forward. Clicking
// between two pulli opens or closes the gate there, and a ball rides the strand.

import {
  buildPieces, incidence, loopPath, rectangleShape, svgElement, svgPoint, tileKey, traceLoops, drawIn,
} from "./kolam/geometry.js";
import { gateNear, showGateMarker } from "./kolam/gates.js";
import { BALL_SPEED, BALL_DELAY_MS, startingBall, createBallDots, advanceBall, relinkBall, showBall } from "./kolam/ball.js";

const STRAND = 0.13;
const TALL = { cols: 4, rows: 6 };
const WIDE = { cols: 6, rows: 4 };
const SECTIONS = ["writing", "art", "films", "lyrics"];
const wideQuery = window.matchMedia("(max-width: 759px)");
const stillQuery = window.matchMedia("(prefers-reduced-motion: reduce)");
let board = null;
let lastFrame = null;

// The opening pattern on the tall board: the same after a half turn, with a
// loop of its own at each corner and no loop around one pulli.
const OPENING = [
  "1,0,E", "2,0,E", "0,1,E", "0,2,E", "1,2,E", "2,2,E", "0,3,E",
  "1,3,E", "2,3,E", "2,4,E", "0,5,E", "1,5,E", "0,0,S", "3,0,S",
  "1,1,S", "2,1,S", "0,2,S", "1,2,S", "2,2,S", "3,2,S", "1,3,S",
  "2,3,S", "0,4,S", "3,4,S",
];

// The wide board is the tall one reflected in its diagonal.
function reflectGate(key) {
  const [c, r, side] = key.split(",");
  return r + "," + c + "," + (side === "E" ? "S" : "E");
}

function openingGates(size) {
  return new Set(size === WIDE ? OPENING.map(reflectGate) : OPENING);
}

// The corner pulli of each section, clockwise from the top left.
function cornerCells(shape) {
  const right = shape.cols - 1;
  const bottom = shape.rows - 1;
  return [tileKey(0, 0), tileKey(right, 0), tileKey(right, bottom), tileKey(0, bottom)];
}

function loopSection(b, loop) {
  for (const step of loop) {
    const piece = b.pieces[step.piece];
    const corner = piece.kind === "arc" ? b.corners.indexOf(tileKey(piece.c, piece.r)) : -1;
    if (corner >= 0) return SECTIONS[corner];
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
    const path = svgElement("path", { class: "strand", d: loopPath(b.pieces, loop), "stroke-width": STRAND });
    const section = loopSection(b, loop);
    if (section) path.dataset.section = section;
    b.layer.appendChild(path);
    for (const step of loop) b.pathOfPiece[step.piece] = path;
    if (animate) drawIn(path, 120 + Math.round(900 * i / loops.length));
  });
}

function createBoard(size) {
  const svg = document.getElementById("kolam");
  const shape = rectangleShape(size.cols, size.rows);
  svg.setAttribute("viewBox", "0 0 " + size.cols + " " + size.rows);
  svg.replaceChildren();
  const layer = svgElement("g", {});
  svg.appendChild(layer);
  for (const key of shape.cells) {
    const [c, r] = key.split(",").map(Number);
    svg.appendChild(svgElement("circle", { class: "pulli", cx: c + 0.5, cy: r + 0.5, r: 0.035 }));
  }
  const ballLayer = svgElement("g", { class: "ball" });
  const marker = svgElement("line", { class: "marker", "stroke-width": 0.1 });
  svg.append(ballLayer, marker);
  const b = { svg, shape, layer, marker, corners: cornerCells(shape), open: openingGates(size), pieces: [], trail: [], ridden: null };
  drawLoops(b, !stillQuery.matches && document.visibilityState === "visible");
  b.ball = startingBall(b);
  b.ballDots = createBallDots(ballLayer);
  b.movesAt = performance.now() + BALL_DELAY_MS;
  return b;
}

function onMove(event) {
  const [x, y] = svgPoint(board.svg, event);
  showGateMarker(board, gateNear(board, x, y));
}

function onLeave() {
  showGateMarker(board, null);
}

function onClick(event) {
  const [x, y] = svgPoint(board.svg, event);
  const gate = gateNear(board, x, y);
  if (!gate) return;
  if (board.open.has(gate.key)) board.open.delete(gate.key);
  else board.open.add(gate.key);
  const oldPieces = board.pieces;
  drawLoops(board, false);
  board.ball = relinkBall(board, oldPieces);
  board.ridden = null;
}

function lightSection(name) {
  for (const path of board.layer.querySelectorAll(".strand")) path.classList.toggle("lit", path.dataset.section === name);
}

function onSectionOver(event) {
  lightSection(event.currentTarget.className);
}

function onSectionOut() {
  lightSection("");
}

function tick(now) {
  const dt = lastFrame === null ? 0 : Math.min(now - lastFrame, 100);
  lastFrame = now;
  if (!stillQuery.matches && now >= board.movesAt) board.ball = advanceBall(board, BALL_SPEED * dt / 1000);
  showBall(board);
  requestAnimationFrame(tick);
}

function setup() {
  board = createBoard(wideQuery.matches ? WIDE : TALL);
}

setup();
board.svg.addEventListener("mousemove", onMove);
board.svg.addEventListener("mouseleave", onLeave);
board.svg.addEventListener("click", onClick);
for (const name of SECTIONS) {
  const section = document.querySelector("section." + name);
  section.addEventListener("mouseenter", onSectionOver);
  section.addEventListener("mouseleave", onSectionOut);
}
wideQuery.addEventListener("change", setup);
requestAnimationFrame(tick);
