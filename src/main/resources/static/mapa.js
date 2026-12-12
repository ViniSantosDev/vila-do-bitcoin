import {farmPlaces,objective,ready} from './safra.js'
import {houses,trees,items,goal} from './aventura.js'

export function paint(c,s,hero,t,trail){
  function box(x,y,w,h,color){
    c.fillStyle=color
    c.fillRect(Math.round(x),Math.round(y),w,h)
  }
  function label(x,y,str,bg='#213144'){
    c.font='bold 11px system-ui'
    c.textAlign='center'
    const w=Math.ceil(c.measureText(str).width/2)+5
    box(x-w,y-11,2*w,15,bg)
    c.fillStyle='#fff5cb'
    c.fillText(str,x,y)
  }
  function tree(x,y){
    box(x-13,y+7,26,7,'#477447')
    box(x-4,y,8,12,'#694636')
    for(let k=0;k<3;k++){
      const w=16-k*4
      box(x-w,y-10-k*9,2*w,14,'#215649')
      box(x-w+2,y-12-k*9,2*w-4,11,'#33805a')
      box(x-w+3,y-12-k*9,w,6,'#61ae5e')
    }
  }
  function house(x,y,i){
    const roof=['#cc5034','#387584','#bd6431','#64508a'][i]
    box(x-46,y+7,92,11,'#597739')
    box(x-40,y-25,80,40,'#734533')
    box(x-36,y-20,72,31,'#ffe1a2')
    box(x-9,y-11,18,26,'#55353a')
    box(x+3,y+2,3,3,'#ffc856')
    for(const dx of [-30,18]){
      box(x+dx-2,y-12,16,17,'#a55b39')
      box(x+dx,y-10,12,10,'#533c44')
      box(x+dx+2,y-9,4,8,'#ffc857')
      box(x+dx+8,y-9,3,8,'#ffefaa')
    }
    box(x+22,y-50,9,24,'#744939')
    for(let j=0;j<3;j++) box(x+24+Math.sin(t+j)*4,y-55-((t*9+j*6)%18),5,5,'#fff8df88')
    for(let j=0;j<5;j++){
      const w=46-j*5
      box(x-w,y-26-j*6,w*2,10,'#6a3b38')
      box(x-w+1,y-26-j*6,w*2-2,7,roof)
      box(x-w+3,y-26-j*6,2*w-6,2,'#ffffff38')
    }
    if(s.farm && i===0){
      for(let j=0;j<s.house;j++){
        box(x-28+j*22,y-40,12,13,'#633e36')
        box(x-26+j*22,y-38,8,9,'#ffdc66')
      }
    }
    if(i===2 || s.end && i===0){
      for(let j=0;j<10;j++) box(x-40+j*8,y-20,8,11,j%2?'#f6d894':'#d35245')
    }
    if(i===3){
      box(x-1,y-71,3,22,'#533b42')
      box(x+2,y-71,16,11,s.end==='Feira livre'?'#1ead88':'#a32e4d')
    }
  }
  function actor(x,y,color,walk,crown){
    const step=walk?Math.round(3*Math.sin(t*18)):0
    box(x-11,y+8,22,6,'#27304355')
    for(const d of [-1,1]) box(x+d*4-3,y+5+d*step,6,8,'#332637')
    y-=Math.abs(step)
    box(x-10,y-4,20,13,'#37283d')
    box(x-8,y-4,16,11,color)
    box(x-8,y+2,16,3,'#74412d')
    box(x-2,y+2,4,3,'#ffe17c')
    box(x-10,y-19,20,16,'#392637')
    box(x-7,y-16,14,12,'#ffbf85')
    for(const dx of [-4,3]) box(x+dx,y-12,2,4,'#302735')
    box(x-9,y-22,18,6,color)
    box(x-12,y-18,24,4,color)
    box(x-7,y-21,10,2,'#ffffff66')
    if(crown) for(let k=-1;k<2;k++) box(x+k*7-2,y-26,4,7,'#ffd344')
  }
  box(0,0,480,384,'#8fbe57')
  for(let i=0;i<1700;i++){
    const x=i*157%480,y=(i*i*7+i*73)%384
    box(x,y,3,2,['#76ac50','#a7d25e','#86b04c'][i%3])
    if(i%43===0)box(x,y-3,4,4,i%2?'#fff8c7':'#ff9e77')
  }
  const road='#e2b66c'
  box(90,104,36,87,road)
  box(94,156,146,35,road)
  box(241,190,170,36,road)
  box(232,155,42,133,road)
  box(191,254,65,34,road)
  box(382,106,34,102,road)
  box(324,197,30,120,road)
  box(330,289,92,30,road)
  for(let i=0;i<384;i+=8){
    const x=286+Math.round(3*Math.sin(i/18))
    box(x-4,i,44,8,'#ebcf89')
    box(x,i,36,8,'#4bbac3')
    box(x+5,i,26,8,'#368eb3')
    box(x+8+(i*5%17),i+(t*12%8),7,2,'#97e1da')
  }
  for(let j=0;j<9;j++){
    if(s.step<3 && j>1 && j<7)continue
    box(273+7*j,189,7,38,'#774635')
    box(274+7*j,191,6,32,'#ce8c4c')
    box(275+7*j,194,4,2,'#ffe6a1')
  }
  for(let j=0;j<15;j++) if(j!==9)tree(j*32+16,19)
  for(let j=1;j<12;j++)for(const x of [0,479])tree(x,j*32+16)
  for(const [x,y] of trees)tree(x*32+16,y*32+16)
  houses.forEach(([x,y],i)=>house(x*32+16,y*32+16,i))
  for(let j=0;j<15;j++) if(j!==9)tree(j*32+16,389)
  for(const p of trail)box(p.x*32+14,p.y*32+14,5,5,'#fffcbd')
  const target=s.farm?objective(s):goal(s)[0]
  for(const {name,x:a,y:b,index} of s.farm?farmPlaces:items(s)){
    const x=a*32+16,y=b*32+16
    if(name==='Casa'){
      label(x,y-34,'Casa',target===name?'#93411e':'#213144')
      continue
    }
    if(name==='Horta'){
      const bed=s.beds[index]
      box(x-15,y-12,30,25,'#855333')
      for(let row=-1;row<=1;row++)box(x-13,y+row*7-2,26,5,bed?.water?'#5a3834':'#bb7640')
      if(bed){
        for(let k=-1;k<=1;k++){
          box(x+k*8-2,y-4,4,10,'#428344')
          box(x+k*8-4,y-6,7,4,'#a4d647')
          if(ready(bed))box(x+k*8-4,y-11,8,10,bed.kind?'#ff802c':'#ffdf54')
        }
        if(!ready(bed))label(x,y-9,bed.water?'✓':'H₂O')
      }
      continue
    }
    if(name==='Trigo'){
      box(x-13,y-7,26,19,'#aa7237')
      for(let k=-1;k<=1;k++){
        box(x+k*8-2,y-13,4,22,'#f5ad21')
        box(x+k*8-3,y-11,6,10,'#ffe476')
      }
    }else if(name==='Madeira'){
      for(let k=0;k<2;k++){
        box(x-10+k*3,y-8+k*8,20,8,'#754633')
        box(x-9+k*3,y-7+k*8,6,6,'#f4bf79')
      }
    }else if(name==='Relíquia'){
      box(x-8,y-7,16,16,'#c87c23')
      box(x-6,y-9,12,16,'#ffde57')
      box(x-2,y-5,4,8,'#fc9131')
    }else{
      actor(x,y,({Lia:'#e95b54',Nina:'#367cb6',Bento:'#6d452c',Duque:'#9750a7'})[name],false,name==='Duque')
      label(x,y-31,(name===target?'!  ':'')+name,name===target?'#93411e':undefined)
      continue
    }
    if(name===target) label(x,y-19+Math.round(2*Math.sin(t*4)),'!','#99452b')
  }
  if(s.farm && !s.energy)box(0,0,480,384,'#39245944')
  actor(hero.x,hero.y,['#126258','#843897','#bd3f33','#174ba5'][s.coat],trail.length>0,false)
  box(hero.x-5,hero.y-30,10,3,'#fff')
  box(hero.x-2,hero.y-27,4,3,'#fff')
}
