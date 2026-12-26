import { world, grid, cell, key, map, type Point } from "./world";
export const speed = 168;
export function unit(x: number, y: number) {
  const d = Math.hypot(x, y) || 1;
  return { x: x / d, y: y / d };
}
export class Navigation {
  constructor(
    readonly walls: Set<string>,
    readonly size: number = map.size,
  ) {}
  free(p: Point) {
    const c = cell(p);
    return (
      c.x >= 0 &&
      c.y >= 0 &&
      c.x < this.size &&
      c.y < this.size &&
      !this.walls.has(key(c))
    );
  }
  step(a: Point, b: Point) {
    return (
      this.free(b) &&
      this.free({ x: a.x, y: b.y }) &&
      this.free({ x: b.x, y: a.y })
    );
  }
  path(start: Point, end: Point) {
    const a = cell(start),
      goal = cell(end);
    if (!this.free(end)) return [];
    const distance = (p: Point) => Math.hypot(goal.x - p.x, goal.y - p.y);
    const open = [a],
      cost = new Map([[key(a), 0]]),
      prev = new Map<string, Point>();
    const score = (p: Point) => cost.get(key(p))! + distance(p);
    while (open.length) {
      open.sort((a, b) => score(b) - score(a));
      const p = open.pop()!;
      if (distance(p) === 0) {
        const route = [end];
        for (let q: Point | undefined = p; q; q = prev.get(key(q)))
          route.unshift(q);
        if (route.length === 2 || this.step(start, route[1])) route.shift();
        return route;
      }
      for (let x = -1; x <= 1; x++)
        for (let y = -1; y <= 1; y++) {
          const q = { x: p.x + x, y: p.y + y },
            id = key(q),
            g = cost.get(key(p))! + Math.hypot(x, y);
          if (g >= (cost.get(id) ?? Infinity) || !this.step(p, q)) continue;
          prev.set(id, p);
          cost.set(id, g);
          open.push(q);
        }
    }
    return [];
  }
}
export class Walker {
  route: Point[] = [];
  constructor(
    public position: Point,
    public nav: Navigation,
  ) {}
  move(input: Point, seconds: number) {
    if (input.x || input.y) this.route = [];
    let left = speed * seconds;
    const before = world(this.position);
    while (left > 0.00001) {
      const p = world(this.position),
        t = this.route[0],
        dest = t && world(t);
      const v = dest ? { x: dest.x - p.x, y: dest.y - p.y } : input;
      const len = Math.hypot(v.x, v.y);
      if (!dest && !len) break;
      const d = Math.min(left, map.h / 8, dest ? len : Infinity),
        u = unit(v.x, v.y);
      const next = grid({ x: p.x + d * u.x, y: p.y + d * u.y });
      if (!this.nav.step(this.position, next)) {
        this.route = [];
        break;
      } else if (t && d === len) {
        this.position = t;
        this.route.shift();
      } else this.position = next;
      left -= d;
    }
    const after = world(this.position);
    return { x: after.x - before.x, y: after.y - before.y };
  }
}
