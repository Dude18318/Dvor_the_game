import { expect, it } from "vitest";
import { world, grid, cell, key, yard } from "../src/world";
import { Navigation, Walker, unit, speed } from "../src/navigation";
import { direction, facing } from "../src/animation";
it("projects east axis", () =>
  expect(world({ x: 1, y: 0 })).toEqual({ x: 32, y: 16 }));
it("inverts fractional positions", () => {
  const p = { x: 3.75, y: -1.125 };
  expect(grid(world(p))).toEqual(p);
});
it("rounds to nearest center", () =>
  expect(cell({ x: 0.6, y: 0.49 })).toEqual({ x: 1, y: 0 }));
it("normalizes diagonal", () => {
  const p = unit(1, 1);
  expect(Math.hypot(p.x, p.y)).toBeCloseTo(1);
});
const nav = new Navigation(new Set(["1,1"]), 4);
const start = { x: 0, y: 0 },
  goal = { x: 2, y: 2 };
it("rejects walls and borders", () => {
  expect(nav.free({ x: 1, y: 1 })).toBe(false);
  expect(nav.free({ x: 4, y: 0 })).toBe(false);
});
it("routes around wall without clipping", () => {
  const path = nav.path(start, goal);
  expect(path.at(-1)).toEqual(goal);
  expect(path.map(key)).not.toContain("1,1");
  expect(path.length).toBe(5);
});
it("rejects closed diagonal", () =>
  expect(new Navigation(new Set(["0,1", "1,0"]), 3).path(start, goal)).toEqual(
    [],
  ));
it("follows path to fractional point", () => {
  const w = new Walker(start, nav),
    target = { x: 2.3, y: 2.1 };
  w.route = nav.path(start, target);
  w.move(start, 2);
  expect(w.position).toEqual(target);
});
it("stops at a wall even in a long frame", () => {
  const w = new Walker(start, nav);
  w.move({ x: 0, y: 1 }, 1);
  expect(w.position.x + w.position.y).toBeLessThan(1.01);
});
it("travels equal distances at different frame rates", () => {
  for (const fps of [30, 120]) {
    const w = new Walker({ x: 20, y: 20 }, new Navigation(new Set()));
    for (let i = 0; i < fps; i++) w.move({ x: 1, y: 0 }, 1 / fps);
    expect(world(w.position).x).toBeCloseTo(speed);
  }
});
it("chooses mirrored fallback", () => {
  expect(direction({ x: -2, y: -2 })).toBe("NW");
  expect(facing("W")).toEqual({ name: "SE", flip: true });
});
it("reproduces yard", () => expect(yard()).toEqual(yard()));
