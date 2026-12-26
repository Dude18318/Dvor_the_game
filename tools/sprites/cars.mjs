import sharp from 'sharp'
import {mkdir} from 'node:fs/promises'
const base='assets/cars'
await mkdir(base,{recursive:true})
const file='references/cars.png'
const {width,height}=await sharp(file).metadata()
for(let i=0;i<8;i++){
 const w=width/4,h=height/2
 const data=await sharp(file).extract({left:i%4*w,top:Math.floor(i/4)*h,width:w,height:h}).ensureAlpha().raw().toBuffer()
 for(let j=0;j<data.length;j+=4){
 const max=Math.max(data[j],data[j+2])
 if(data[j+1]>max+36)data[j+3]=0
 data[j+1]=Math.min(data[j+1],max+5)
 }
 await sharp(data,{raw:{width:w,height:h,channels:4}}).trim({threshold:10}).png().toFile(base+'/car-'+i+'.png')
}
