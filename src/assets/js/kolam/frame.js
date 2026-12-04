// Entry point: draws a kolam around the page title (h1) in the section
// colour (--page). Clicking between two pulli opens or closes a gate there,
// and a ball rides the strand. The pulli spacing matches the home page.

import { frameShape, buildPieces, incidence, traceLoops, loopPath, svgElement } from "./geometry.js";
import { seedFrom, frameGates, gateNear, showGateMarker } from "./gates.js";
import { BALL_SPEED, BALL_DELAY_MS, startingBall, createBallDots, advanceBall, relinkBall, showBall } from "./ball.js";

// The strand and pulli sizes in pulli spacings, as on the home page.
const FRAME_STRAND = 0.13;
const FRAME_PULLI = 0.035;

let frameTimer = null;
let frame = null;
let lastFrame = null;

// Rings of pulli around the title: one on phones, so the title keeps room.
function frameRings() {
  return document.documentElement.clientWidth < 600 ? 1 : 2;
}

// The pulli spacing of the home page at this window width: its field fills
// the window less 24px of padding and has 48, 40, 24 or 14 pulli across.
function frameUnit() {
  const width = document.documentElement.clientWidth;
  let across = 14;
  if (width >= 1280) across = 48;
  else if (width >= 980) across = 40;
  else if (width >= 600) across = 24;
  return (width - 24) / across;
}

function drawIn(path, delay) {
  const length = path.getTotalLength();
  path.style.strokeDasharray = length + " " + length;
  path.style.strokeDashoffset = length;
  path.getBoundingClientRect();
  path.style.transition = "stroke-dashoffset 1600ms cubic-bezier(0.32, 0.72, 0, 1) " + delay + "ms";
  path.style.strokeDashoffset = 0;
}

function svgPoint(svg, event) {
  const point = new DOMPoint(event.clientX, event.clientY).matrixTransform(svg.getScreenCTM().inverse());
  return [point.x, point.y];
}

function drawLoops(b, animate) {
  b.pieces = buildPieces(b.shape, b.open);
  b.byPort = incidence(b.pieces);
  b.pathOfPiece = new Array(b.pieces.length);
  const loops = traceLoops(b.pieces);
  b.layer.replaceChildren();
  loops.forEach(function drawLoop(loop, i) {
    const path = svgElement("path", { class: "strand", d: loopPath(b.pieces, loop), "stroke-width": FRAME_STRAND });
    b.layer.appendChild(path);
    for (const step of loop) b.pathOfPiece[step.piece] = path;
    if (animate) drawIn(path, Math.round(600 * i / loops.length));
  });
}


function createFrame(title, animate) {
  const text = title.querySelector(".kolam-text");
  const svg = title.querySelector("svg");
  const unit = frameUnit();
  const rings = frameRings();
  const margin = 2 * rings + 1;
  const parent = title.parentElement;
  const style = getComputedStyle(parent);
  const inner = parent.clientWidth - parseFloat(style.paddingLeft) - parseFloat(style.paddingRight);
  const room = (Math.floor(inner / unit) - margin) * unit;
  text.style.maxWidth = Math.max(room, 4 * unit) + "px";
  title.style.width = "auto";
  title.style.height = "auto";
  const box = text.getBoundingClientRect();
  const cols = Math.ceil(box.width / unit) + margin;
  const rows = Math.ceil(box.height / unit) + 2 * rings;
  title.style.width = cols * unit + "px";
  title.style.height = rows * unit + "px";

  const shape = frameShape(cols, rows, rings);
  svg.setAttribute("viewBox", "0 0 " + cols + " " + rows);
  svg.replaceChildren();
  const layer = svgElement("g", {});
  svg.appendChild(layer);
  for (const key of shape.cells) {
    const [c, r] = key.split(",").map(Number);
    svg.appendChild(svgElement("circle", { class: "pulli", cx: c + 0.5, cy: r + 0.5, r: FRAME_PULLI }));
  }
  const ballLayer = svgElement("g", { class: "ball" });
  svg.appendChild(ballLayer);
  const marker = svgElement("line", { class: "marker", "stroke-width": 0.1 });
  svg.appendChild(marker);
  const b = {
    title, svg, shape, layer, marker, cols, rows,
    open: frameGates(shape, seedFrom(document.title + cols + "x" + rows)), pieces: [],
  };
  drawLoops(b, animate);
  b.ball = startingBall(b);
  b.ballDots = createBallDots(ballLayer);
  b.trail = [];
  b.ridden = null;
  b.movesAt = performance.now() + BALL_DELAY_MS;
  return b;
}

function onFrameMove(event) {
  if (!frame) return;
  const [x, y] = svgPoint(frame.svg, event);
  showGateMarker(frame, gateNear(frame, x, y));
}

function onFrameLeave() {
  if (frame) showGateMarker(frame, null);
}

function onFrameClick(event) {
  if (!frame) return;
  const [x, y] = svgPoint(frame.svg, event);
  const gate = gateNear(frame, x, y);
  if (!gate) return;
  if (frame.open.has(gate.key)) frame.open.delete(gate.key);
  else frame.open.add(gate.key);
  const oldPieces = frame.pieces;
  drawLoops(frame, false);
  frame.ball = relinkBall(frame, oldPieces);
  frame.ridden = null;
}

function tick(now) {
  const dt = lastFrame === null ? 0 : Math.min(now - lastFrame, 100);
  lastFrame = now;
  if (frame) {
    const still = window.matchMedia("(prefers-reduced-motion: reduce)").matches;
    if (!still && now >= frame.movesAt) frame.ball = advanceBall(frame, BALL_SPEED * dt / 1000);
    showBall(frame);
  }
  requestAnimationFrame(tick);
}

function setupFrame() {
  const title = document.querySelector("h1");
  if (!title) return;
  const text = document.createElement("span");
  text.className = "kolam-text";
  text.append(...title.childNodes);
  // Decorative, and inside the h1: hidden from assistive technology so the
  // heading reads as its text alone.
  const svg = svgElement("svg", { "aria-hidden": "true" });
  title.append(svg, text);
  title.classList.add("kolam-title");
  svg.addEventListener("mousemove", onFrameMove);
  svg.addEventListener("mouseleave", onFrameLeave);
  svg.addEventListener("click", onFrameClick);
  const still = window.matchMedia("(prefers-reduced-motion: reduce)").matches;
  frame = createFrame(title, !still && document.visibilityState === "visible");
  window.addEventListener("resize", onFrameResize);
  requestAnimationFrame(tick);
}

// Rebuild only when the window crosses to a different pulli size or title width.
function onFrameResize() {
  clearTimeout(frameTimer);
  frameTimer = setTimeout(redrawFrame, 200);
}

function redrawFrame() {
  frame = createFrame(frame.title, false);
}

if (document.fonts) document.fonts.ready.then(setupFrame);
else setupFrame();
