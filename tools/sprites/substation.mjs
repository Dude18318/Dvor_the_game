import sharp from "sharp";
const {data,info} = await sharp("references/substation.png").removeAlpha().raw()
  .toBuffer({resolveWithObject:true});
if (info.width !== 1344 || info.height !== 756) throw Error("Expected 1344 × 756");

// Rectify the two opposing isometric views into four wall textures.
for (const [name,left,end,top,slope] of [
  ["front",45,435,251,0.5],["east",437,640,446,-0.5],
  ["back",909,1299,446,-0.5],["west",704,906,344,0.5],
]){
  const width = end-left, height = 205;
  const rgb = Buffer.alloc(width*height*3);
  for(let x=0;x<width;x++){
    const y0 = Math.round(top+slope*x);
    for(let y=0;y<height;y++){
      const i = ((y0+y)*info.width+left+x)*3;
      const j = (y*width+x)*3;
      data.copy(rgb,j,i,i+3);
      rgb[j+1]=Math.min(rgb[j+1],Math.max(rgb[j],rgb[j+2])+8);
    }
  }
  await sharp(rgb,{raw:{width,height,channels:3}}).png()
    .toFile("assets/textures/substation-"+name+".png");
}
// The flat central portion of the roof is clear of the raised rim.
await sharp("references/substation.png").extract({left:268,top:213,width:130,height:70})
  .png().toFile("assets/textures/substation-roof.png");
