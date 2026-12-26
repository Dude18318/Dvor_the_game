import sharp from "sharp";

// Extract upright panels from the supplied 2:1 isometric view. Each
// column follows a vertical edge. Top/bottom limits omit the green matte.
const { data, info } = await sharp("references/oskol.png")
  .removeAlpha().raw().toBuffer({ resolveWithObject: true });
if (info.width !== 864 || info.height !== 1152) throw Error("Expected 864x1152");

async function panel(name, left, right, top, end, height = 729) {
  const width = right - left;
  const rgb = Buffer.alloc(width * height * 3);
  for (let x = 0; x < width; x++) {
    const y0 = Math.round(top + (end - top) * x / (width - 1));
    for (let y = 0; y < height; y++) {
      const i = ((y0+y)*info.width+left+x)*3;
      const j = (y*width+x)*3;
      data.copy(rgb, j, i, i+3);
      rgb[j+1] = Math.min(rgb[j+1], Math.max(rgb[j],rgb[j+2])+6);
    }
  }
  if (name === "center") {
    // The canopy hides the landing window. Repeat the intact panel above it.
    const pixel = (x, y) => (y * width + x) * 3;
    for (let y = 0; y < height; y++) {
      for (let x = 0; x < 28; x++) {
        const src = pixel(width - x - 1, y);
        rgb.copy(rgb, pixel(x, y), src, src + 3);
      }
      if (y >= 579) {
        const src = pixel(32, y - 74);
        rgb.copy(rgb, pixel(32, y), src, src + 76 * 3);
      }
    }
  }
  await sharp(rgb, {raw:{width,height,channels:3}})
    .png().toFile("assets/textures/oskol-"+name+".png");
}
await panel("left",302,453,392,319,727);
await panel("right",639,789,232,159,729);
await panel("side",76,299,278,392,728);
await panel("center",455,615,295,215,635);


