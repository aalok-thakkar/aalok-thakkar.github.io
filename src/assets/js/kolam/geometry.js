// Kolam geometry: pulli on a grid, gates between them, and the strand as
// closed loops. Follows kolam-tikz: ports on the diagonals of a circle of
// radius sqrt(2)/4 around each pulli; a closed side is a quarter arc; an open
// gate is two tracks crossing at the midpoint of the edge. Coordinates are in
// pulli spacings, y pointing down. Pure functions plus two SVG helpers.

export const RADIUS = Math.SQRT2 / 4;
export const SVG_NS = "http://www.w3.org/2000/svg";

export const CORNER = { NE: [0.25, -0.25], NW: [-0.25, -0.25], SE: [0.25, 0.25], SW: [-0.25, 0.25] };
export const SIDES = ["N", "E", "S", "W"];
export const STEP = { N: [0, -1], E: [1, 0], S: [0, 1], W: [-1, 0] };
export const OPPOSITE = { N: "S", E: "W", S: "N", W: "E" };
export const MIDPOINT = { N: [0, -0.5], E: [0.5, 0], S: [0, 0.5], W: [-0.5, 0] };
// A closed side, drawn clockwise from the first corner to the second.
export const SIDE_ARC = { N: ["NW", "NE"], E: ["NE", "SE"], S: ["SE", "SW"], W: ["SW", "NW"] };
// An open gate on the E or S side: each track runs from a corner of this
// tile to a corner of the neighbour.
export const GATE_TRACKS = { E: [["NE", "SW"], ["SE", "NW"]], S: [["SE", "NW"], ["SW", "NE"]] };

// ----- the kolam as a graph on ports ----------------------------------------

export function tileKey(c, r) {
  return c + "," + r;
}

export function portKey(c, r, corner) {
  return c + "," + r + "," + corner;
}

export function gateKey(c, r, side) {
  if (side === "N") return c + "," + (r - 1) + ",S";
  if (side === "W") return (c - 1) + "," + r + ",E";
  return c + "," + r + "," + side;
}

// A shape is the set of pulli: a cols x rows box and the cells of it that
// hold a pulli.
export function rectangleShape(cols, rows) {
  const cells = new Set();
  for (let r = 0; r < rows; r++) for (let c = 0; c < cols; c++) cells.add(tileKey(c, r));
  return { cols, rows, cells };
}

// The cells within `thickness` of the edge of the box: a frame.
export function frameShape(cols, rows, thickness) {
  const cells = new Set();
  for (let r = 0; r < rows; r++) {
    for (let c = 0; c < cols; c++) {
      const edge = Math.min(c, r, cols - 1 - c, rows - 1 - r);
      if (edge < thickness) cells.add(tileKey(c, r));
    }
  }
  return { cols, rows, cells };
}

export function inShape(shape, c, r) {
  return shape.cells.has(tileKey(c, r));
}

export function hasNeighbour(shape, c, r, side) {
  return inShape(shape, c, r) && inShape(shape, c + STEP[side][0], r + STEP[side][1]);
}

export function isOpen(shape, open, c, r, side) {
  return hasNeighbour(shape, c, r, side) && open.has(gateKey(c, r, side));
}

export function allGates(shape) {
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
export function buildPieces(shape, open) {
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

export function incidence(pieces) {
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
export function traceLoops(pieces) {
  const byPort = incidence(pieces);
  const seen = new Array(pieces.length).fill(false);
  const loops = [];
  for (let start = 0; start < pieces.length; start++) {
    if (!seen[start]) loops.push(traceLoop(pieces, byPort, seen, start));
  }
  return loops;
}

export function traceLoop(pieces, byPort, seen, start) {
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

export function loopCount(shape, open) {
  return traceLoops(buildPieces(shape, open)).length;
}

// ----- loop geometry ----------------------------------------------------------

export function portPoint(port) {
  const [c, r, corner] = port.split(",");
  return [Number(c) + 0.5 + CORNER[corner][0], Number(r) + 0.5 + CORNER[corner][1]];
}

// One closed svg path for a loop: arcs for closed sides, lines for tracks.
export function loopPath(pieces, loop) {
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

export function svgElement(name, attributes) {
  const element = document.createElementNS(SVG_NS, name);
  for (const key of Object.keys(attributes)) element.setAttribute(key, attributes[key]);
  return element;
}

export function number(x) {
  return String(Math.round(x * 10000) / 10000);
}

// Draws a strand in: its dash offset runs from its length to zero.
export function drawIn(path, delay) {
  const length = path.getTotalLength();
  path.style.strokeDasharray = length + " " + length;
  path.style.strokeDashoffset = length;
  path.getBoundingClientRect();
  path.style.transition = "stroke-dashoffset 1600ms cubic-bezier(0.32, 0.72, 0, 1) " + delay + "ms";
  path.style.strokeDashoffset = 0;
}

// A mouse event's position in the SVG's own coordinates.
export function svgPoint(svg, event) {
  const point = new DOMPoint(event.clientX, event.clientY).matrixTransform(svg.getScreenCTM().inverse());
  return [point.x, point.y];
}
