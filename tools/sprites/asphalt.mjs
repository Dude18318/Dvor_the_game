import sharp from "sharp";

// The lower row of the reference contains flat, orthographic tiles.
const source = "references/asphalt.png";
const size = 288;
const raw = { width:size, height:size, channels:3 };
async function tile(left) {
  return sharp(source).extract({left, top:424, width:size, height:size})
    .removeAlpha().raw().toBuffer();
}
const road = await tile(80);
const pit = await tile(528);
const rug = await tile(976);
const variants = [];
// Use different transforms and wear patterns to break up repetition.
// Feather the border to a common asphalt colour to avoid square seams.
for (let i=0; i<16; i++) {
  const pixels = Buffer.alloc(road.length);
  for(let y=0; y<size; y++) for(let x=0; x<size; x++){
    const p = (y*size+x)*3;
    const margin = Math.min(x,y,size-1-x,size-1-y);
    const fade = Math.min(1,margin/22);
    const wear = Math.max(0, Math.min(1,(137-y)/40));
    const mix = [0.12,0.35,0.92,0.60][i%4]*wear;
    for(let k=0;k<3;k++){
      const value = road[p+k]*(1-mix)+pit[p+k]*mix;
      const strength = fade * [1,0.64,0.94,0.78,0.4][i%5];
      pixels[p+k] = Math.round([165,160,151][k]*(1-strength)+value*strength);
    }
  }
  const image = sharp(pixels,{raw}).rotate(90*([0,1,3,1,3,2,0,2,2,1,3,0,1,0,2,3][i]));
  if (i%3 === 0) image.flop();
  variants.push({input:await image.png().toBuffer(),left:i%4*size,top:Math.floor(i/4)*size});
}
await sharp({create:{width:size*4,height:size*4,channels:3,background:"#a5a097"}})
  .composite(variants).removeAlpha().png().toFile("assets/textures/road.png");
// Keep the woven rug and exposed gravel together. The feathered perimeter
// blends the gravel into the surface without repeating the rug on every tile.
const alpha = Buffer.alloc(size*size);
for(let y=0; y<size; y++) for(let x=0; x<size; x++){
  const dx = (x-144)/136, dy = (y-146)/143;
  const border = Math.min(x,y,size-1-x,size-1-y);
  alpha[y*size+x] = Math.round(255*Math.max(0,Math.min(1,border/17,(1.5-dx*dx-dy*dy)*3)));
}
await sharp(rug,{raw}).joinChannel(alpha,{raw:{...raw,channels:1}})
  .png().toFile("assets/textures/rug-pothole.png");

