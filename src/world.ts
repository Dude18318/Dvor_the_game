export type Point = { x: number; y: number };
export const map = { size: 48, w: 64, h: 32, seed: 1729 };
export const world = ({ x, y }: Point) => ({
  x: ((x - y) * map.w) / 2,
  y: ((x + y) * map.h) / 2,
});
export const grid = ({ x, y }: Point) => ({
  x: x / map.w + y / map.h,
  y: y / map.h - x / map.w,
});
export const cell = ({ x, y }: Point) => ({
  x: Math.round(x),
  y: Math.round(y),
});
export const key = (p: Point) => p.x + "," + p.y;
export function random(seed: number) {
  return () =>
    (seed = (Math.imul(seed, 1664525) + 1013904223) >>> 0) / 4294967296;
}
export const footprints = {
  tree: [1, 1],
  bench: [2, 1],
  lamp: [1, 1],
  bin: [1, 1],
  car: [4, 2],
  house: [6, 3],
  swing: [3, 2],
  sand: [3, 3],
};
export type Kind = keyof typeof footprints;
export type Prop = Point & { kind: Kind; flip: boolean };
export function ground(x: number, y: number) {
  if (x >= 14 && x <= 20 && y >= 24 && y <= 31) return "dirt";
  if (
    [12, 23, 35].some((n) => Math.abs(x - n) <= 2 || Math.abs(y - n) <= 2) ||
    Math.min(x, y) < 6 ||
    Math.max(x, y) > 42
  )
    return "road";
  return "grass";
}
export function yard() {
  const props: Prop[] = [],
    walls = new Set<string>(),
    rand = random(map.seed);
  function place(kind: Kind, x: number, y: number, flip = false) {
    const [w, h] = flip ? [...footprints[kind]].reverse() : footprints[kind];
    const cells = [];
    for (let a = x; a < x + w; a++)
      for (let b = y; b < y + h; b++) {
        const p = key({ x: a, y: b });
        if (walls.has(p) || a >= map.size || b >= map.size) return;
        cells.push(p);
      }
    cells.forEach((c) => walls.add(c));
    props.push({ kind, x: x + (w - 1) / 2, y: y + (h - 1) / 2, flip });
  }
  for (let i = 3; i <= map.size - 6; i += 6) {
    place("house", i, 0);
    place("house", 0, i, true);
  }
  for (const x of [9, 15, 21, 27]) place("house", x, 12);
  place("swing", 15, 25);
  place("sand", 17, 28);
  place("bench", 15, 30, true);
  place("lamp", 21, 26);
  place("car", 24, 16);
  place("car", 29, 16);
  place("car", 27, 27, true);
  place("bench", 20, 20);
  place("bench", 26, 24, true);
  place("bench", 22, 27);
  place("bin", 18, 18);
  place("bin", 19, 18);
  for (const [x, y] of [
    [16, 20],
    [21, 15],
    [29, 22],
    [31, 29],
    [20, 32],
    [25, 31],
    [32, 19],
  ])
    place("tree", x, y);
  for (const x of [9, 20, 32, 42])
    for (const y of [9, 20, 32, 42]) {
      if (x !== y) place("lamp", x + 1, y + 1);
      place("bench", x - 3, y);
      place("bin", x, y - 3);
    }
  for (let i = 0; i < 100; i++) {
    const x = Math.floor(rand() * map.size),
      y = Math.floor(rand() * map.size);
    if (ground(x, y) === "grass" && Math.hypot(x - 23, y - 23) > 8)
      place("tree", x, y);
  }
  for (let i = 5; i < map.size - 4; i += 7) {
    place("car", i, 4);
    place("car", 4, i, true);
    place("car", i, 43);
  }
  return { props, walls };
}
