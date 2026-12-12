export const places = {
  Lia:[3,4], Bento:[7,8], Nina:[12,4], Duque:[12,9],
  Trigo:[[1,6],[3,7],[2,9],[4,6]],
  Madeira:[[6,2],[8,5],[5,10]],
  Relíquia:[[1,2],[8,10],[13,6]]
}
export const houses = [[3,2],[6,7],[12,2],[12,8]]
export const trees = [[1,1],[5,1],[8,1],[6,4],[4,8],[1,10],[8,7],[11,10],[13,1],[13,5]]
export const initial = () => ({x:5,y:5,step:0,coins:6,sats:0,bread:0,xp:0,taken:[],route:'',end:'',coat:0})
export function items(s){
  return Object.entries(places).flatMap(([name,loc]) =>
    (Array.isArray(loc[0]) ? loc : [loc]).map(([x,y])=>({name,x,y,id:x+15*y})))
    .filter(i=>!s.taken.includes(i.id))
}
export function passable(x,y,s){
  return x>0 && x<14 && y>0 && y<11 && (x!==9 || y===6 && s.step>=3)
    && !trees.some(([a,b])=>a===x && b===y)
    && !houses.some(([a,b])=>Math.abs(a-x)<=1 && (b===y || b-1===y))
}
export function path(s,x,y){
  const queue=[[]], seen=new Set([s.x+15*s.y])
  for(const route of queue){
    const pos=route.at(-1) || s
    if(pos.x===x && pos.y===y) return route
    for(const [dx,dy] of [[1,0],[-1,0],[0,1],[0,-1]]){
      const a=pos.x+dx,b=pos.y+dy,id=a+15*b
      if(!seen.has(id) && passable(a,b,s)){
        seen.add(id)
        queue.push([...route,{x:a,y:b}])
      }
    }
  }
  return null
}
export const count=(s,name)=>places[name].filter(([x,y])=>s.taken.includes(x+15*y)).length
export function goal(s){
  if(s.step===0) return ['Lia','Conheça Lia na padaria']
  if(s.step===1) return count(s,'Trigo')<3 ? ['Trigo','Colha trigo • '+count(s,'Trigo')+'/3'] : ['Lia','Entregue o trigo à Lia']
  if(s.step===2) return count(s,'Madeira')<3 ? ['Madeira','Junte madeira ou pague Bento • '+count(s,'Madeira')+'/3'] : ['Bento','Reconstrua a ponte com Bento']
  if(s.step===3) return ['Nina','Negocie na feira do outro lado do rio']
  if(s.step===4) return ['Duque','Enfrente o decreto do duque']
  return count(s,'Relíquia')<3 ? ['Relíquia','Encontre os três selos • '+count(s,'Relíquia')+'/3'] : ['Lia','Volte à padaria para celebrar']
}
