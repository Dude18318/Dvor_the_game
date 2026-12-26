import sharp from "sharp";
import { mkdir } from "node:fs/promises";
const rear = process.argv[2] === "--rear";
const prefix = rear ? "walk-ne" : "walk";
const input = rear ? "references/obrygan-ne.png" : process.argv[2] ?? "references/obrygan.png",
  dir = "assets/characters/obrygan";
await mkdir(dir, { recursive: true });
const { width, height } = await sharp(input).metadata();
console.log(width, height);
await mkdir("tmp",{recursive:true}); const layers = [];
for (let i = 0; i < 8; i++) {
  const left = Math.round(((i % 4) * width) / 4),
    top = Math.round(((i >> 2) * height) / 2);
  const w = Math.round((((i % 4) + 1) * width) / 4) - left,
    h = Math.round((((i >> 2) + 1) * height) / 2) - top;
  const data = await sharp(input)
    .extract({ left, top, width: w, height: h })
    .ensureAlpha()
    .raw()
    .toBuffer();
  const mask = new Set();
  for (let p = 0; p < w * h; p++) {
    let [r, g, b, a] = data.subarray(p * 4, p * 4 + 4);
    if (a < 125 || g > Math.max(r, b) + 38) continue;
    data[p * 4 + 1] = Math.min(g, Math.max(r, b) + 4);
    mask.add(p);
  }
  // Keep the connected silhouette and discard isolated specks.
  let body = [];
  for (const p of mask) {
    const q = [p];
    mask.delete(p);
    for (const t of q)
      for (const n of [t - 1, t + 1, t - w, t + w])
        if (mask.delete(n)) q.push(n);
    if (q.length > body.length) body = q;
  }
  if (!body.length) throw Error("Empty frame " + i);
  let bottom = 0,
    first = h;
  for (const t of body) {
    bottom = Math.max(bottom, Math.floor(t / w));
    first = Math.min(first, Math.floor(t / w));
  }
  const head = body
    .filter((t) => t / w < first + (bottom - first) * 0.19)
    .map((t) => t % w);
  const center = Math.round((Math.min(...head) + Math.max(...head)) / 2);
  const out = Buffer.alloc(w * h * 4);
  for (const t of body) {
    const x = (t % w) - center + Math.floor(w / 2),
      y = Math.floor(t / w) - bottom + Math.floor(h * 0.96);
    if (x < 0 || x >= w || y < 0) throw Error("Clipped frame " + i);
    data.copy(out, (y * w + x) * 4, t * 4, t * 4 + 3);
    out[(y * w + x) * 4 + 3] = 255;
  }
  const file = dir + "/" + prefix + "-" + i + ".png";
  await sharp(out, { raw: { width: w, height: h, channels: 4 } })
    .resize(64, 72, { kernel: "nearest", fit: "fill" })
    .png()
    .toFile(file);
  layers.push({ input: file, left: i * 64, top: 0 });
}
await sharp({
  create: { width: 512, height: 72, channels: 4, background: "#00000000" },
})
  .composite(layers)
  .png()
  .toFile("tmp/" + prefix + ".png");
