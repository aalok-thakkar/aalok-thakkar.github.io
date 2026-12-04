// Gates of the title frame: a seeded choice of open gates, symmetric under
// both mirror reflections, and finding the gate nearest the pointer.

import { allGates, loopCount, inShape, hasNeighbour, gateKey, MIDPOINT, STEP, number } from "./geometry.js";

const FRAME_ATTEMPTS = 400;

// A small seeded generator, so that a page draws the same kolam every visit.
export function seedFrom(text) {
  let h = 2166136261;
  for (let i = 0; i < text.length; i++) h = Math.imul(h ^ text.charCodeAt(i), 16777619);
  return { s: h >>> 0 };
}

export function nextRandom(state) {
  state.s = (state.s + 0x6D2B79F5) >>> 0;
  let t = state.s;
  t = Math.imul(t ^ (t >>> 15), t | 1);
  t ^= t + Math.imul(t ^ (t >>> 7), t | 61);
  return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
}

// The gates that a gate is sent to by the two mirror symmetries of the frame.
export function gateOrbit(shape, key) {
  const [c, r, side] = key.split(",");
  const x = Number(c);
  const y = Number(r);
  const flipX = side === "E" ? shape.cols - 2 - x : shape.cols - 1 - x;
  const flipY = side === "S" ? shape.rows - 2 - y : shape.rows - 1 - y;
  return [key, flipX + "," + y + "," + side, x + "," + flipY + "," + side, flipX + "," + flipY + "," + side];
}

// Symmetric random gates; keep the choice with the fewest loops.
export function frameGates(shape, state) {
  const gates = allGates(shape);
  let best = null;
  for (let attempt = 0; attempt < FRAME_ATTEMPTS; attempt++) {
    const share = 0.35 + 0.4 * nextRandom(state);
    const open = new Set();
    const decided = new Set();
    for (const gate of gates) {
      if (decided.has(gate)) continue;
      const orbit = gateOrbit(shape, gate);
      const isOpenGate = nextRandom(state) < share;
      for (const g of orbit) {
        decided.add(g);
        if (isOpenGate) open.add(g);
      }
    }
    const loops = loopCount(shape, open);
    if (!best || loops < best.loops) best = { open, loops };
    if (loops === 1) break;
  }
  return best.open;
}

export function gateNear(b, x, y) {
  const c = Math.floor(x);
  const r = Math.floor(y);
  if (!inShape(b.shape, c, r)) return null;
  const lx = x - c - 0.5;
  const ly = y - r - 0.5;
  if (Math.max(Math.abs(lx), Math.abs(ly)) < 0.18) return null;
  let side;
  if (Math.abs(lx) > Math.abs(ly)) side = lx > 0 ? "E" : "W";
  else side = ly > 0 ? "S" : "N";
  if (!hasNeighbour(b.shape, c, r, side)) return null;
  return { c, r, side, key: gateKey(c, r, side) };
}

export function showGateMarker(b, gate) {
  if (!gate) {
    b.marker.style.opacity = 0;
    b.svg.style.cursor = "default";
    return;
  }
  const mx = gate.c + 0.5 + MIDPOINT[gate.side][0];
  const my = gate.r + 0.5 + MIDPOINT[gate.side][1];
  const dx = STEP[gate.side][0];
  const dy = STEP[gate.side][1];
  b.marker.setAttribute("x1", number(mx - dy * 0.3));
  b.marker.setAttribute("y1", number(my - dx * 0.3));
  b.marker.setAttribute("x2", number(mx + dy * 0.3));
  b.marker.setAttribute("y2", number(my + dx * 0.3));
  b.marker.style.opacity = 1;
  b.svg.style.cursor = "pointer";
}
