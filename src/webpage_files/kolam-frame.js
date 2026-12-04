// A kolam frame around the page title, in the page's colour (--page).
// The geometry is copied from kolam-page.html; when the home page moves to
// index.html the two should share one file.

const COLOURS = {
  cream: "#EFE0CC", tan: "#CBAE7C", teal: "#0BA08D",
  charcoal: "#383634", cobalt: "#335C9B", vermilion: "#D75A3D",
};
const RADIUS = Math.SQRT2 / 4;
const SVG_NS = "http://www.w3.org/2000/svg";

const CORNER = { NE: [0.25, -0.25], NW: [-0.25, -0.25], SE: [0.25, 0.25], SW: [-0.25, 0.25] };
const SIDES = ["N", "E", "S", "W"];
const STEP = { N: [0, -1], E: [1, 0], S: [0, 1], W: [-1, 0] };
const OPPOSITE = { N: "S", E: "W", S: "N", W: "E" };
const MIDPOINT = { N: [0, -0.5], E: [0.5, 0], S: [0, 0.5], W: [-0.5, 0] };
// A closed side, drawn clockwise from the first corner to the second.
const SIDE_ARC = { N: ["NW", "NE"], E: ["NE", "SE"], S: ["SE", "SW"], W: ["SW", "NW"] };
// An open gate on the E or S side: each track runs from a corner of this
// tile to a corner of the neighbour.
const GATE_TRACKS = { E: [["NE", "SW"], ["SE", "NW"]], S: [["SE", "NW"], ["SW", "NE"]] };

// ----- the kolam as a graph on ports ----------------------------------------

function tileKey(c, r) {
  return c + "," + r;
}

function portKey(c, r, corner) {
  return c + "," + r + "," + corner;
}

function gateKey(c, r, side) {
  if (side === "N") return c + "," + (r - 1) + ",S";
  if (side === "W") return (c - 1) + "," + r + ",E";
  return c + "," + r + "," + side;
}

// A shape is the set of pulli: a cols x rows box and the cells of it that
// hold a pulli.
function rectangleShape(cols, rows) {
  const cells = new Set();
  for (let r = 0; r < rows; r++) for (let c = 0; c < cols; c++) cells.add(tileKey(c, r));
  return { cols, rows, cells };
}

// The cells within `thickness` of the edge of the box: a frame.
function frameShape(cols, rows, thickness) {
  const cells = new Set();
  for (let r = 0; r < rows; r++) {
    for (let c = 0; c < cols; c++) {
      const edge = Math.min(c, r, cols - 1 - c, rows - 1 - r);
      if (edge < thickness) cells.add(tileKey(c, r));
    }
  }
  return { cols, rows, cells };
}

function inShape(shape, c, r) {
  return shape.cells.has(tileKey(c, r));
}

function hasNeighbour(shape, c, r, side) {
  return inShape(shape, c, r) && inShape(shape, c + STEP[side][0], r + STEP[side][1]);
}

function isOpen(shape, open, c, r, side) {
  return hasNeighbour(shape, c, r, side) && open.has(gateKey(c, r, side));
}

function allGates(shape) {
  const gates = [];
  for (let r = 0; r < shape.rows; r++) {
    for (let c = 0; c < shape.cols; c++) {
      if (hasNeighbour(shape, c, r, "E")) gates.push(gateKey(c, r, "E"));
      if (hasNeighbour(shape, c, r, "S")) gates.push(gateKey(c, r, "S"));
    }
  }
  return gates;
}

// Every piece of strand: closed sides (arcs) and tracks of open gates.
// Each port meets exactly two pieces, so the pieces form closed loops.
function buildPieces(shape, open) {
  const pieces = [];
  for (let r = 0; r < shape.rows; r++) {
    for (let c = 0; c < shape.cols; c++) {
      if (!inShape(shape, c, r)) continue;
      for (const side of SIDES) {
        if (!isOpen(shape, open, c, r, side)) {
          const [a, b] = SIDE_ARC[side];
          pieces.push({ kind: "arc", c, r, side, ends: [portKey(c, r, a), portKey(c, r, b)] });
        } else if (side === "E" || side === "S") {
          const c2 = c + STEP[side][0];
          const r2 = r + STEP[side][1];
          GATE_TRACKS[side].forEach(function addTrack([a, b], index) {
            pieces.push({
              kind: "track", gate: gateKey(c, r, side), index,
              halves: [{ c, r, corner: a, side }, { c: c2, r: r2, corner: b, side: OPPOSITE[side] }],
              ends: [portKey(c, r, a), portKey(c2, r2, b)],
            });
          });
        }
      }
    }
  }
  return pieces;
}

function incidence(pieces) {
  const byPort = new Map();
  pieces.forEach(function addEnds(piece, i) {
    for (const port of piece.ends) {
      if (!byPort.has(port)) byPort.set(port, []);
      byPort.get(port).push(i);
    }
  });
  return byPort;
}

// The loops, each a list of steps {piece, from}: the piece is walked from
// the port `from` to its other end.
function traceLoops(pieces) {
  const byPort = incidence(pieces);
  const seen = new Array(pieces.length).fill(false);
  const loops = [];
  for (let start = 0; start < pieces.length; start++) {
    if (!seen[start]) loops.push(traceLoop(pieces, byPort, seen, start));
  }
  return loops;
}

function traceLoop(pieces, byPort, seen, start) {
  const loop = [];
  let piece = start;
  let from = pieces[start].ends[0];
  while (!seen[piece]) {
    seen[piece] = true;
    loop.push({ piece, from });
    const ends = pieces[piece].ends;
    const to = ends[0] === from ? ends[1] : ends[0];
    const [p, q] = byPort.get(to);
    piece = p === piece ? q : p;
    from = to;
  }
  return loop;
}

function loopCount(shape, open) {
  return traceLoops(buildPieces(shape, open)).length;
}

// ----- loop geometry ----------------------------------------------------------

function portPoint(port) {
  const [c, r, corner] = port.split(",");
  return [Number(c) + 0.5 + CORNER[corner][0], Number(r) + 0.5 + CORNER[corner][1]];
}

// One closed svg path for a loop: arcs for closed sides, lines for tracks.
function loopPath(pieces, loop) {
  const start = portPoint(loop[0].from);
  let d = "M" + number(start[0]) + " " + number(start[1]);
  for (const step of loop) {
    const piece = pieces[step.piece];
    const forward = step.from === piece.ends[0];
    const end = portPoint(forward ? piece.ends[1] : piece.ends[0]);
    if (piece.kind === "arc") {
      d += " A" + number(RADIUS) + " " + number(RADIUS) + " 0 0 " + (forward ? 1 : 0) + " ";
    } else {
      d += " L";
    }
    d += number(end[0]) + " " + number(end[1]);
  }
  return d + " Z";
}

// ----- svg helpers ------------------------------------------------------------

function svgElement(name, attributes) {
  const element = document.createElementNS(SVG_NS, name);
  for (const key of Object.keys(attributes)) element.setAttribute(key, attributes[key]);
  return element;
}

function number(x) {
  return String(Math.round(x * 10000) / 10000);
}

function arcPath(side) {
  const [a, b] = SIDE_ARC[side];
  const p = CORNER[a];
  const q = CORNER[b];
  return "M" + number(p[0]) + " " + number(p[1]) + " A" + number(RADIUS) + " " + number(RADIUS) +
    " 0 0 1 " + number(q[0]) + " " + number(q[1]);
}

// ----- the frame around the title -----------------------------------------------

// The strand and pulli sizes in pulli spacings, as on the home page.
const FRAME_STRAND = 0.13;
const FRAME_PULLI = 0.035;
const FRAME_ATTEMPTS = 400;

let frameTimer = null;

// The pulli spacing of the home page at this window width: its field fills
// the window less 24px of padding and has 48, 40, 24 or 14 pulli across.
// Rings of pulli around the title: one on phones, so the title keeps room.
function frameRings() {
  return document.documentElement.clientWidth < 600 ? 1 : 2;
}

function frameUnit() {
  const width = document.documentElement.clientWidth;
  let across = 14;
  if (width >= 1280) across = 48;
  else if (width >= 980) across = 40;
  else if (width >= 600) across = 24;
  return (width - 24) / across;
}

// A small seeded generator, so that a page draws the same kolam every visit.
function seedFrom(text) {
  let h = 2166136261;
  for (let i = 0; i < text.length; i++) h = Math.imul(h ^ text.charCodeAt(i), 16777619);
  return { s: h >>> 0 };
}

function nextRandom(state) {
  state.s = (state.s + 0x6D2B79F5) >>> 0;
  let t = state.s;
  t = Math.imul(t ^ (t >>> 15), t | 1);
  t ^= t + Math.imul(t ^ (t >>> 7), t | 61);
  return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
}

// The gates that a gate is sent to by the two mirror symmetries of the frame.
function gateOrbit(shape, key) {
  const [c, r, side] = key.split(",");
  const x = Number(c);
  const y = Number(r);
  const flipX = side === "E" ? shape.cols - 2 - x : shape.cols - 1 - x;
  const flipY = side === "S" ? shape.rows - 2 - y : shape.rows - 1 - y;
  return [key, flipX + "," + y + "," + side, x + "," + flipY + "," + side, flipX + "," + flipY + "," + side];
}

// Symmetric random gates; keep the choice with the fewest loops.
function frameGates(shape, state) {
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

// ----- the board: the frame, its gates and the ball ------------------------------

// Play, as on the home page: clicking between two pulli opens or closes the
// gate there, and a ball rides the strand.
const BALL_SPEED = 3.4;
const BALL_DELAY_MS = 1600;
const TRAIL = 7;

let frame = null;
let lastFrame = null;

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

// Size the title to a whole number of pulli and build the board in it.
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

// ----- play: opening and closing gates ----------------------------------------

function gateNear(b, x, y) {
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

function showGateMarker(b, gate) {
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

// ----- the ball ------------------------------------------------------------------

// The ball sits on piece `piece`, a fraction t of the way from port `from`.
// It starts on the top side of the top-left pulli.
function startingBall(b) {
  const piece = b.pieces.findIndex(function topLeft(p) { return p.kind === "arc" && p.c === 0 && p.r === 0 && p.side === "N"; });
  return { piece, from: b.pieces[piece].ends[0], t: 0 };
}

function createBallDots(ballLayer) {
  const dots = [];
  for (let i = TRAIL; i >= 0; i--) {
    const dot = svgElement("circle", { r: number(0.15 * (1 - i / (TRAIL + 2))), opacity: number(1 - i / (TRAIL + 1)) });
    ballLayer.appendChild(dot);
    dots.unshift(dot);
  }
  return dots;
}

function otherEnd(piece, port) {
  return piece.ends[0] === port ? piece.ends[1] : piece.ends[0];
}

function pieceLength(piece) {
  return piece.kind === "arc" ? RADIUS * Math.PI / 2 : Math.SQRT1_2;
}

// The side of its tile a piece runs along at one of its ports.
function pieceSideAt(piece, port) {
  if (piece.kind === "arc") return piece.side;
  const half = piece.halves.find(function atPort(h) { return portKey(h.c, h.r, h.corner) === port; });
  return half.side;
}

function piecePoint(piece, from, t) {
  if (piece.kind === "track") {
    const p = portPoint(from);
    const q = portPoint(otherEnd(piece, from));
    return [p[0] + (q[0] - p[0]) * t, p[1] + (q[1] - p[1]) * t];
  }
  const start = CORNER[SIDE_ARC[piece.side][0]];
  const forward = from === piece.ends[0];
  const angle = Math.atan2(start[1], start[0]) + (forward ? t : 1 - t) * Math.PI / 2;
  return [piece.c + 0.5 + RADIUS * Math.cos(angle), piece.r + 0.5 + RADIUS * Math.sin(angle)];
}

function advanceBall(b, distance) {
  let ball = b.ball;
  for (;;) {
    const piece = b.pieces[ball.piece];
    const left = (1 - ball.t) * pieceLength(piece);
    if (distance < left) return { piece: ball.piece, from: ball.from, t: ball.t + distance / pieceLength(piece) };
    distance -= left;
    const port = otherEnd(piece, ball.from);
    const [p, q] = b.byPort.get(port);
    ball = { piece: p === ball.piece ? q : p, from: port, t: 0 };
  }
}

// After a gate changes, put the ball on the new piece that leaves its port
// along the same side of the tile, so it keeps going the way it was.
function relinkBall(b, oldPieces) {
  const old = oldPieces[b.ball.piece];
  const sameEnds = b.pieces.findIndex(function same(piece) {
    return piece.kind === old.kind && piece.ends[0] === old.ends[0] && piece.ends[1] === old.ends[1];
  });
  if (sameEnds >= 0) return { piece: sameEnds, from: b.ball.from, t: b.ball.t };
  const side = pieceSideAt(old, b.ball.from);
  const next = b.byPort.get(b.ball.from).find(function onSide(i) { return pieceSideAt(b.pieces[i], b.ball.from) === side; });
  return { piece: next, from: b.ball.from, t: b.ball.t };
}

function showBall(b) {
  const point = piecePoint(b.pieces[b.ball.piece], b.ball.from, b.ball.t);
  b.trail.unshift(point);
  if (b.trail.length > TRAIL * 3 + 1) b.trail.pop();
  b.ballDots.forEach(function place(dot, i) {
    const p = b.trail[Math.min(i * 3, b.trail.length - 1)];
    dot.setAttribute("cx", number(p[0]));
    dot.setAttribute("cy", number(p[1]));
  });
  const path = b.pathOfPiece[b.ball.piece];
  if (path !== b.ridden) {
    if (b.ridden) b.ridden.classList.remove("ridden");
    path.classList.add("ridden");
    b.ridden = path;
  }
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

// ----- setup ---------------------------------------------------------------------

function setupFrame() {
  const title = document.querySelector("h1");
  if (!title) return;
  const text = document.createElement("span");
  text.className = "kolam-text";
  text.append(...title.childNodes);
  const svg = svgElement("svg", { "aria-label": "A kolam around the title. Clicking between two dots opens or closes a gate." });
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
