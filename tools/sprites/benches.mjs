import sharp from "sharp";
const input = "references/benches.png";
const {width,height} = await sharp(input).metadata();
const w = width/2, h = height/2;
for (let i=0;i<4;i++) {
  const data = await sharp(input)
    .extract({left:i%2*w,top:Math.floor(i/2)*h,width:w,height:h})
    .ensureAlpha().raw().toBuffer();
  for(let j=0;j<data.length;j+=4){
    const limit = Math.max(data[j],data[j+2]);
    if(data[j+1]>limit+25) data.fill(0,j,j+4);
    else data[j+1]=Math.min(data[j+1],limit+3);
  }
  await sharp(data,{raw:{width:w,height:h,channels:4}})
    .trim({threshold:8}).resize({width:160,kernel:"nearest"})
    .png().toFile("assets/textures/bench-"+i+".png");
}
