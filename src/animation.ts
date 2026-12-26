import type { Point } from "./world";
const dirs = ["E", "SE", "S", "SW", "W", "NW", "N", "NE"] as const;
type Direction = (typeof dirs)[number];
export const direction = (p: Point) =>
  dirs[(Math.round((Math.atan2(p.y, p.x) * 4) / Math.PI) + 8) % 8];
export const hero = {
  fps: 8,
  order: [0, 1, 2, 3, 4, 5, 6, 7],
  idle: 2,
  scale: 1,
  offset: { x: 0, y: 0 },
  origin: { x: 0.5, y: 69 / 72 },
  ring: [46, 22],
};
export const sheets: Partial<Record<Direction, string>> = {
  SE: "assets/characters/obrygan/walk.png",
};
export function facing(dir: Direction) {
  for (let i = 0; i <= 4; i++)
    for (const sign of [1, -1]) {
      const candidate = dirs[(dirs.indexOf(dir) + sign * i + 8) % 8];
      if (sheets[candidate]) return { name: candidate, flip: false };
      const mirror = dirs[(12 - dirs.indexOf(candidate)) % 8];
      if (sheets[mirror]) return { name: mirror, flip: true };
    }
  throw Error("Missing animations");
}
