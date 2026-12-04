// The ball that rides the strand of the title frame, with a short trail.
// When a gate changes, the ball moves to the new loop and keeps its direction.

import { svgElement, number, RADIUS, CORNER, SIDE_ARC, portKey, portPoint } from "./geometry.js";

export const BALL_SPEED = 3.4;
export const BALL_DELAY_MS = 1600;
const TRAIL = 7;

// The ball sits on piece `piece`, a fraction t of the way from port `from`.
// It starts on the top side of the top-left pulli.
export function startingBall(b) {
  const piece = b.pieces.findIndex(function topLeft(p) { return p.kind === "arc" && p.c === 0 && p.r === 0 && p.side === "N"; });
  return { piece, from: b.pieces[piece].ends[0], t: 0 };
}

export function createBallDots(ballLayer) {
  const dots = [];
  for (let i = TRAIL; i >= 0; i--) {
    const dot = svgElement("circle", { r: number(0.15 * (1 - i / (TRAIL + 2))), opacity: number(1 - i / (TRAIL + 1)) });
    ballLayer.appendChild(dot);
    dots.unshift(dot);
  }
  return dots;
}

export function otherEnd(piece, port) {
  return piece.ends[0] === port ? piece.ends[1] : piece.ends[0];
}

export function pieceLength(piece) {
  return piece.kind === "arc" ? RADIUS * Math.PI / 2 : Math.SQRT1_2;
}

// The side of its tile a piece runs along at one of its ports.
export function pieceSideAt(piece, port) {
  if (piece.kind === "arc") return piece.side;
  const half = piece.halves.find(function atPort(h) { return portKey(h.c, h.r, h.corner) === port; });
  return half.side;
}

export function piecePoint(piece, from, t) {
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

export function advanceBall(b, distance) {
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
export function relinkBall(b, oldPieces) {
  const old = oldPieces[b.ball.piece];
  const sameEnds = b.pieces.findIndex(function same(piece) {
    return piece.kind === old.kind && piece.ends[0] === old.ends[0] && piece.ends[1] === old.ends[1];
  });
  if (sameEnds >= 0) return { piece: sameEnds, from: b.ball.from, t: b.ball.t };
  const side = pieceSideAt(old, b.ball.from);
  const next = b.byPort.get(b.ball.from).find(function onSide(i) { return pieceSideAt(b.pieces[i], b.ball.from) === side; });
  return { piece: next, from: b.ball.from, t: b.ball.t };
}

export function showBall(b) {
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
