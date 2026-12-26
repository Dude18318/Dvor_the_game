import sharp from "sharp";

const input = "references/dovecote.png";
for (const [name, left] of [["front", 0], ["back", 672]]) {
  const raw = {width: 672, height: 756, channels: 4};
  const data = await sharp(input)
    .extract({left, top: 0, width: raw.width, height: raw.height})
    .ensureAlpha().raw().toBuffer();
  for (let i=0; i<data.length; i+=4) {
    const limit = Math.max(data[i],data[i+2]);
    if (data[i+1] > limit+40) data.fill(0,i,i+4);
    else data[i+1] = Math.min(data[i+1],limit+5);
  }
  await sharp(data,{raw}).trim({threshold: 10})
    .resize({height: 384, kernel: "nearest"})
    .png().toFile("assets/textures/dovecote-"+name+".png");
}
