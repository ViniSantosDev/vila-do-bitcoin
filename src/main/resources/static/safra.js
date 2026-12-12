// Valores inteiros e fictícios. Uma cotação representa 100 sats.
export const crops = [
  {name:'Trigo',days:1,yield:2,price:3},
  {name:'Abóbora',days:2,yield:3,price:5}
]
export const plots=[[1,6],[3,6],[1,8],[3,8],[2,10],[4,10]]
export const farmPlaces=[
  {name:'Casa',x:3,y:4},{name:'Bento',x:7,y:8},
  {name:'Nina',x:12,y:4},{name:'Duque',x:12,y:9},
  ...plots.map(([x,y],index)=>({name:'Horta',x,y,index}))
]
export const capacity=s=>6+s.house*2
export const newFarm=()=>({
  farm:true,x:3,y:4,step:3,coat:0,day:1,house:0,energy:6,coins:12,sats:0,
  seeds:4,food:[0,0],beds:Array(6).fill(null),wage:0,scale:1,rate:10,
  event:'',news:'Bento oferece trabalho. Nina compra a colheita e vende sementes.',
  pending:false,overnight:"",log:[],daysSold:0
})
export const ready=bed=>bed && bed.growth>=crops[bed.kind].days
export const price=(s,i)=>crops[i].price*s.scale
export const value=s=>s.coins+s.sats/100*s.rate+s.food.reduce((sum,n,i)=>sum+n*price(s,i),0)
export const houseCost=s=>[35,90,180][s.house]*s.scale
export const events={
  mint:'O rei cunhou moedas para sua festa. Nina dobrou os preços e Bento reajustou o salário. O dinheiro guardado compra metade das sementes de ontem.',
  tax:'O duque cobra imposto sobre a casa. Pague em moedas ou trabalhe para a Coroa. Se dormir sem resolver, o duque recolhe moedas até o valor devido.',
  toll:'Pedágio na ponte! O duque fica com um terço do valor de cada venda. Pague pela passagem, faça um mutirão ou espere até amanhã.',
  store:'O duque exige um saco de comida. Entregue um, pague em moedas ou guarde tudo em casa e perca tempo de trabalho.',
  rain:'Chuva na serra! Todos os canteiros plantados amanheceram regados.',
  fair:'A feira de primavera atraiu visitantes. Nina paga o dobro pelas colheitas hoje.'
}
export const cost=s=>s.event==='tax'?(3+s.house*2)*s.scale:4*s.scale
export const gross=s=>s.food.reduce((n,v,i)=>n+v*price(s,i),0)*(s.event==='fair'?2:1)
export const proceeds=s=>gross(s)-(s.pending && s.event==='toll'?Math.ceil(gross(s)/3):0)
export function objective(s){
  if(s.pending)return 'Duque'
  if(s.food.some(Boolean))return 'Nina'
  if(!s.energy)return 'Casa'
  if(s.beds.some(ready) || s.beds.some(b=>b && !b.water) || (s.seeds && s.beds.includes(null)))return 'Horta'
  if(!s.seeds && s.coins>=s.scale && s.beds.includes(null))return 'Nina'
  return s.energy>=2?'Bento':'Casa'
}
export function nextBed(s){
  const i=s.beds.findIndex(ready)
  if(i>=0)return i
  const j=s.beds.findIndex(b=>b && !b.water)
  return j>=0?j:s.beds.indexOf(null)
}
function sleep(s,random){
  const before=value(s), cash=s.coins, stock=s.food.join(), oldRate=s.rate
  if(s.pending && s.event==='tax')s.coins=Math.max(0,s.coins-cost(s))
  if(s.pending && s.event==='store' && s.food.some(Boolean))s.food[s.food.findIndex(Boolean)]--
  for(const bed of s.beds){
    if(bed && bed.water && !ready(bed))bed.growth++
    if(bed)bed.water=false
  }
  s.log.unshift('Dia '+s.day+' • '+before+' moedas em bens líquidos • '+s.sats+' sats')
  s.log.length=Math.min(7,s.log.length)
  s.day++
  s.energy=capacity(s)
  s.wage=0
  // A cotação varia também para baixo. Emissão limitada para conter a escala.
  const pool=Object.keys(events).filter(k=>k!==s.event && (k!=='mint'||s.scale<8))
  s.event=pool[Math.floor(random()*pool.length)]
  s.pending=['tax','store','toll'].includes(s.event)
  if(s.event==='mint')s.scale*=2
  if(s.event==='rain')for(const b of s.beds)if(b && !ready(b))b.water=true
  s.rate=(7+Math.floor(random()*8))*s.scale
  s.overnight=(cash>s.coins?'O duque recolheu '+(cash-s.coins)+' moedas. ':stock!==s.food.join()?'A Coroa levou 1 alimento. ':'')+
    'Cotação anterior • '+oldRate+' moedas por 100 sats.'
  s.news=events[s.event]
  s.x=3
  s.y=4
  return 'Dia '+s.day+' • '+s.news
}
// Uma ação inválida não consome recursos.
export function act(s,action,index,random=Math.random){
  const bed=s.beds[index]
  if(action==='sleep')return sleep(s,random)
  if(action==='plant' || action==='pumpkin'){
    if(!s.seeds || bed!==null || !s.energy)return 'Precisa de semente, energia e canteiro vazio.'
    s.seeds--
    s.energy--
    s.beds[index]={kind:Number(action==='pumpkin'),growth:0,water:s.event==='rain'}
    return s.event==='rain'?'A chuva regou sua muda.':'Plantado! Regue antes de dormir.'
  }
  if(action==='water'){
    if(!bed || bed.water || ready(bed)|| !s.energy)return 'Sem energia ou sem necessidade de regar.'
    bed.water=true
    s.energy--
    return 'Solo úmido. A planta cresce durante a noite.'
  }
  if(action==='harvest'){
    if(!ready(bed) || !s.energy)return 'Precisa de energia e uma planta madura.'
    const crop=crops[bed.kind]
    s.food[bed.kind]+=crop.yield
    s.beds[index]=null
    s.energy--
    return '+'+crop.yield+' de '+crop.name+'. Venda na feira ou guarde.'
  }
  if(action==='work'){
    if(s.energy<2)return 'Descanse em casa para recuperar energia.'
    s.energy-=2
    s.coins+=5*s.scale
    s.wage+=5*s.scale
    return 'Turno concluído • +'+5*s.scale+' moedas'
  }
  if(action==='sell'){
    const total=proceeds(s)
    if(!total)return 'Sua despensa está vazia.'
    s.coins+=total
    s.food=[0,0]
    s.daysSold++
    return 'Colheita vendida • +'+total+' moedas'
  }
  if(action==='seed' && s.coins>=s.scale){
    s.coins-=s.scale
    s.seeds++
    return '+1 semente'
  }
  if(action==='save' && s.coins>=s.rate){
    s.coins-=s.rate
    s.sats+=100
    return 'Você guardou 100 sats.'
  }
  if(action==='exchange' && s.sats>=100){
    s.coins+=s.rate
    s.sats-=100
    return 'Você trocou 100 sats.'
  }
  if(action==='build' && s.house<3 && s.coins>=houseCost(s)){
    s.coins-=houseCost(s)
    s.house++
    return 'Casa ampliada! +2 de energia a partir de amanhã.'
  }
  if(s.pending){
    if(action==='pay' && s.coins>=cost(s))s.coins-=cost(s)
    else if(action==='serve' && s.energy>=2)s.energy-=2
    else if(action==='give' && s.event==='store' && s.food.some(Boolean))s.food[s.food.findIndex(Boolean)]--
    else return 'Recursos insuficientes para essa ação.'
    s.pending=false
    return 'Decreto resolvido. A vila segue em frente.'
  }
  return 'Recursos insuficientes.'
}
