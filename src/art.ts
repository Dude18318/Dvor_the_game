import { map, ground, world, random, type Kind } from "./world";
const ink = "#25232a",
  cream = "#f8dfac";
type XY = [number, number];
function painter(w: number, h: number, seed: number) {
  const canvas = document.createElement("canvas");
  canvas.width = w;
  canvas.height = h;
  const c = canvas.getContext("2d")!,
    rand = random(seed);
  const n = (limit: number) => Math.floor(rand() * limit);
  const pick = (colors: string) =>
    colors.split(" ")[n(colors.split(" ").length)];
  function rect(x: number, y: number, w: number, h: number, color: string) {
    c.fillStyle = color;
    c.fillRect(Math.round(x), Math.round(y), Math.round(w), Math.round(h));
  }
  function line(
    x: number,
    y: number,
    X: number,
    Y: number,
    color: string,
    width = 1,
  ) {
    const steps = Math.ceil(Math.max(Math.abs(X - x), Math.abs(Y - y), 1));
    for (let i = 0; i <= steps; i++)
      rect(
        x + ((X - x) * i) / steps,
        y + ((Y - y) * i) / steps,
        width,
        width,
        color,
      );
  }
  function oval(x: number, y: number, a: number, b: number, col: string) {
    for (let j = -b; j <= b; j++) {
      const r = Math.round(a * Math.sqrt(1 - (j / b) ** 2));
      rect(x - r, y + j, r * 2 + 1, 1, col);
    }
  }
  function poly(col: string, ...points: XY[]) {
    const ys = points.map((p) => p[1]);
    for (let y = Math.min(...ys); y < Math.max(...ys); y++) {
      const xs: number[] = [];
      points.forEach(([x1, y1], i) => {
        const [x2, y2] = points[(i + 1) % points.length];
        if (y1 <= y != y2 <= y)
          xs.push(x1 + ((y - y1) * (x2 - x1)) / (y2 - y1));
      });
      const x = Math.min(...xs);
      rect(x, y, Math.max(...xs) - x + 1, 1, col);
    }
  }
  return { canvas, c, n, pick, rect, line, oval, poly };
}
export function terrain() {
  const { size, w, h, seed } = map;
  const { canvas, c, n, pick, rect, line, poly, oval } = painter(
    (size * w) / 2,
    (size * h) / 2,
    seed,
  );
  const a = w / 4,
    b = h / 4;
  for (let i = 0; i < size; i++)
    for (let j = 0; j < size; j++) {
      const p = world({ x: i, y: j }),
        x = canvas.width / 2 + p.x / 2,
        y = b + p.y / 2;
      const type = ground(i, j),
        grass = type === "grass",
        road = type === "road";
      const base = grass
        ? "#707743 #747846 #697342"
        : road
          ? "#857e78 #827c78 #847d77"
          : "#a18765 #a58b66";
      poly(pick(base), [x - a, y], [x, y - b], [x + a, y], [x, y + b]);
      for (let k = 0; k < (grass ? 46 : 22); k++) {
        const u = n(a),
          v = n(a),
          X = x + u - v,
          Y = y - b + ((u + v) * b) / a;
        rect(
          X,
          Y,
          1 + n(3),
          1,
          pick(
            grass
              ? "#545e37 #89904c #98a352 #606838"
              : road
                ? "#746e6b #968c80 #797470 #a19688"
                : "#887056 #c6ab7e",
          ),
        );
        if (grass && !n(6)) {
          line(X, Y, X - 1, Y - 2, "#4c5736");
          line(X + 1, Y, X + 2, Y - 3, "#acaf58");
          if (!n(6)) rect(X, Y - 3, 2, 1, cream);
        }
      }
      if (road && !n(6)) {
        let X = x - 8,
          Y = y;
        for (let k = 0; k < 5; k++) {
          const dx = n(6),
            dy = n(7) - 3;
          line(X, Y + 1, X + dx, Y + dy + 1, "#9a9084");
          line(X, Y, (X += dx), (Y += dy), "#565255");
        }
      }
      if (!n(44)) {
        oval(x, y, 3, 1, "#514d46");
        rect(x - 2, y - 2, 5, 2, pick("#dac6a4 #8f4030 #365849"));
        rect(x + 1, y - 2, 1, 1, cream);
      }
    }
  for (let i = 0; i < size; i++)
    for (let j = 0; j < size; j++) {
      if (ground(i, j) !== "road") continue;
      const x = canvas.width / 2 + (i - j) * a,
        y = b + (i + j) * b;
      for (const s of [-1, 1])
        for (const t of [-1, 1]) {
          if (ground(i + (s === t ? s : 0), j + (s !== t ? t : 0)) === "road")
            continue;
          for (const [dy, col] of [
            [1, "#544f48"],
            [0, "#696056"],
            [-1, "#c1af98"],
          ] as const)
            line(x + s * a, y + dy, x + s, y + t * b + dy, col);
        }
    }
  c.globalAlpha = 1;
  return canvas;
}
export function objectArt(kind: Kind, variant: number) {
  const { canvas, c, n, pick, rect, line, oval, poly } = painter(
    240,
    240,
    1234 + variant * 37,
  );
  c.translate(120, 210);
  // Local axes follow the two streets. Heights are measured from the footprint.
  const pt = (u: number, v: number, z: number): XY => [u - v, (u + v) / 2 - z];
  function box(
    u: number,
    v: number,
    z: number,
    w: number,
    d: number,
    h: number,
    palette: string,
  ) {
    const [top, left, right] = palette.split(" ");
    const A = pt(u, v, z + h),
      B = pt(u + w, v, z + h),
      C = pt(u + w, v + d, z + h),
      D = pt(u, v + d, z + h);
    poly(left, D, C, pt(u + w, v + d, z), pt(u, v + d, z));
    poly(right, C, B, pt(u + w, v, z), pt(u + w, v + d, z));
    poly(top, A, B, C, D);
  }
  const metal = "#a5a093 #5c6060 #38383d",
    wood = "#eca760 #aa5330 #6b3626",
    black = "#43414a #242229 #16171e",
    red = "#ed7550 #bb3e2e #792b28",
    blue = "#6bb2b8 #337086 #244755";
  if (kind === "tree") {
    for (let j = 0; j < 8; j++) {
      const x = n(41) - 20;
      line(0, -16, x, -45 - n(10), "#372d2a", 3);
    }
    for (let j = 0; j < 6; j++)
      line(
        j - 3,
        0,
        j - 2,
        -39,
        ["#352b29", "#986847", "#705039", "#533c30", "#472f29", "#302627"][j],
        1,
      );
    for (let j = 0; j < 6; j++) line(0, -4, n(17) - 8, 2, "#4f392c");
    const colors =
      variant === 2
        ? ["#3e402a", "#69602e", "#968134", "#c3a044", "#f2c85f"]
        : ["#22362c", "#34492d", "#52652f", "#74883d", "#a4ac52"];
    for (let j = 0; j < 36; j++) {
      const x = n(43) - 21,
        y = -37 - Math.floor(j * 0.96) + Math.floor(Math.abs(x) * 0.5);
      oval(x, y, 10, 9, colors[0]);
      oval(x - 1, y - 2, 9, 8, colors[1]);
      for (let k = 0; k < 45; k++) {
        const dx = n(16) - 9,
          dy = n(13) - 10;
        rect(
          x + dx,
          y + dy,
          n(4) + 1,
          n(3) + 1,
          colors[
            Math.min(
              4,
              Math.max(0, 1 + n(2) + Math.floor((-dx - dy + j * 0.3) / 10)),
            )
          ],
        );
      }
    }
  } else if (kind === "house") {
    box(-48, -24, 0, 96, 48, 13, "#998876 #71695f #4d4b4b");
    box(-48, -24, 13, 96, 48, 127, "#83766b #b29d88 #786963");
    for (let z = 0; z < 140; z += 28)
      line(...pt(48, -24, z), ...pt(48, 24, z), "#5b5150");
    for (let j = 0; j < 280; j++) {
      const u = n(96) - 48;
      rect(...pt(u, 24, n(134) + 1), n(3) + 1, 2, pick("#59463933 #ffecbd33"));
    }
    for (let z = 0; z < 140; z += 28) {
      line(...pt(-48, 24, z), ...pt(48, 24, z), "#675c56");
      line(...pt(-48, 24, z + 1), ...pt(48, 24, z + 1), "#ccb69c");
      for (let u = -48; u < 48; u += 24) {
        line(...pt(u, 24, z), ...pt(u, 24, z + 28), "#867468");
        if (z === 0 && u === 0) continue;
        box(u + 4, 24, z + 7, 15, 1, 15, black);
        box(u + 5, 25, z + 8, 13, 1, 13, "#eee0bd #deceb3 #928273");
        for (const dx of [6, 12])
          box(
            u + dx,
            26,
            z + 9,
            5,
            1,
            11,
            "#272832 " + pick("#344151 #4e5b63 #30303b #edb15d") + " #7b7169",
          );
        box(u + 4, 24, z + 6, 16, 4, 1, metal);
        if (z > 0 && u === -48) {
          box(u, 24, z + 2, 23, 8, 9, variant === 1 ? blue : metal);
          for (let k = 1; k < 22; k += 4) box(u + k, 32, z + 2, 1, 1, 9, black);
        }
      }
    }
    box(-49, -25, 139, 98, 50, 4, metal);
    box(2, 24, 0, 16, 2, 21, black);
    box(4, 26, 1, 12, 1, 17, "#415657 #344c49 #1c3433");
    rect(...pt(13, 27, 9), 2, 3, cream);
    for (let k = 0; k < 3; k++) box(0, 24, k, 21, 12 - k * 3, 1, metal);
    box(-2, 24, 21, 25, 12, 3, metal);
    rect(...pt(-8, 24, 14), 5, 7, "#e2ccaa");
    rect(...pt(-7, 24, 13), 3, 1, "#964d37");
  } else if (kind === "bench") {
    for (const u of [-13, 11]) {
      box(u, -4, 0, 2, 8, 8, black);
      box(u, -5, 7, 2, 2, 11, metal);
    }
    for (let i = 0; i < 3; i++) {
      box(-16, i * 3 - 4, 8, 32, 2, 2, wood);
      box(-16, -5, 11 + i * 3, 32, 2, 2, wood);
    }
  } else if (kind === "lamp") {
    box(-3, -3, 0, 6, 6, 10, black);
    box(-1, -1, 9, 2, 2, 53, metal);
    line(0, -62, -12, -68, ink, 2);
    box(-17, -3, 65, 10, 6, 3, metal);
    rect(-17, -64, 10, 2, "#ffdc81");
    oval(-12, -63, 10, 7, "#ffd25b23");
  } else if (kind === "bin") {
    box(-7, -7, 0, 14, 14, 3, black);
    box(-7, -7, 3, 14, 14, 14, "#698370 #386051 #23443e");
    box(-8, -8, 16, 16, 16, 2, black);
    box(-7, -7, 18, 14, 2, 7, metal);
    rect(-10, -14, 4, 3, cream);
  } else if (kind === "car") {
    const paint = [red, blue, "#e4d6b9 #aca090 #766b66"][variant];
    box(-31, -13, 2, 62, 26, 7, black);
    box(-31, -13, 6, 62, 26, 9, paint);
    box(-15, -12, 15, 30, 24, 12, paint);
    for (const u of [-14, 1])
      box(u, 12, 17, 13, 1, 9, "#9eb3b7 #263747 #202432");
    poly(
      "#293242",
      pt(15, -11, 26),
      pt(15, 11, 26),
      pt(23, 11, 15),
      pt(23, -11, 15),
    );
    line(...pt(17, 7, 23), ...pt(20, 7, 19), "#83969a");
    for (const u of [-20, 20]) {
      const [x, y] = pt(u, 13, 6);
      oval(x, y, 6, 7, ink);
      oval(x, y, 3, 4, "#9d948a");
      oval(x, y, 1, 2, "#595259");
    }
    box(31, -14, 4, 2, 28, 3, metal);
    box(31, -12, 9, 1, 24, 5, black);
    for (const v of [-12, 6])
      box(32, v, 10, 1, 6, 4, "#fdebb2 #ded6a6 #f9da92");
    rect(30, 7, 6, 2, cream);
    rect(-43, -19, 3, 4, "#ff6943");
  } else if (kind === "swing") {
    for (const u of [-18, 18])
      for (const v of [-12, 12])
        line(...pt(u, v, 0), ...pt(u, 0, 38), "#9a3925", 3);
    box(-21, -1, 37, 42, 3, 3, red);
    for (const u of [-10, 9]) {
      for (const k of [-5, 5])
        line(...pt(u + k, 0, 38), ...pt(u + k, 1, 10), ink);
      box(u - 6, -3, 8, 12, 8, 2, blue);
    }
  } else {
    box(-20, -20, 0, 40, 40, 3, "#d3ae75 #785743 #524039");
    for (let i = 0; i < 80; i++)
      rect(...pt(n(36) - 18, n(36) - 18, 3), 2, 1, pick("#b8925f #efd095"));
    for (const u of [-21, 19]) {
      box(u, -21, 0, 2, 42, 6, red);
      box(-21, u, 0, 42, 2, 6, blue);
    }
    box(-6, 1, 3, 5, 5, 6, red);
  }
  return canvas;
}
