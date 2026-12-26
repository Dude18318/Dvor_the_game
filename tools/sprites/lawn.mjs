import sharp from "sharp";
const size = 288;
const raw = {width:size,height:size,channels:3};
const tiles = await Promise.all([80,528,976].map(left =>
  sharp("references/lawn.png").extract({left,top:424,width:size,height:size})
    .removeAlpha().raw().toBuffer()));
// Share a quiet, dry edge between patches. Limit litter to the worn lawns.
for (const [name,pattern] of Object.entries({
  grass:[0,1,0,0, 0,0,1,0, 1,0,0,1, 0,1,0,0],
  "grass-worn":[1,0,2,0, 2,1,0,1, 0,1,2,0, 1,0,1,2],
})) {
  const patches = [];
  for(const [i,t] of pattern.entries()){
    const pixels = Buffer.from(tiles[t]);
    for(let y=0;y<size;y++) for(let x=0;x<size;x++){
      const margin = Math.min(x,y,size-1-x,size-1-y);
      const k = Math.min(1,margin/26);
      for(let j=0;j<3;j++){
        const p = (y*size+x)*3+j;
        pixels[p] = Math.round(pixels[p]*k + [153,143,79][j]*(1-k));
      }
    }
    const image = sharp(pixels,{raw});
    if(i%3===0) image.flop();
    if(i%5===0) image.flip();
    patches.push({input:await image.png().toBuffer(), left:i%4*size, top:Math.floor(i/4)*size});
  }
  await sharp({create:{width:4*size,height:4*size,channels:3,background:"#998f4f"}})
    .composite(patches).removeAlpha().png().toFile("assets/textures/"+name+".png");
}
