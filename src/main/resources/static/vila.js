import {daily} from './cotidiano.js'
import {newFarm,farmPlaces,objective,nextBed} from './safra.js'
const farm=location.search.includes('fazenda')
import {initial,items,path,count,goal} from './aventura.js'
import {paint} from './mapa.js'

const $=id=>document.getElementById(id)
const canvas=document.querySelector('canvas'), c=canvas.getContext('2d')
const dialog=document.querySelector('dialog')
const key=farm?'vila-safra-1':'vila-feira-1'
let s=farm?newFarm():initial(),trail=[],arrival,stamp=0
try{
  const saved=JSON.parse(localStorage.getItem(key))
  if(farm && saved?.farm && saved.beds?.length===6)s=saved
  else if(!farm && saved && Array.isArray(saved.taken) && Number.isInteger(saved.step) && saved.step>=0 && saved.step<=5) s=saved
}catch{}
const hero={x:s.x*32+16,y:s.y*32+16}
const spots=()=>farm ? farmPlaces : items(s)
const day=farm && daily(s,show,update,()=>{trail=[];arrival=null;hero.x=112;hero.y=144})
function level(){return 1+Math.floor(s.xp/50)}
function update(message=''){
  if(farm){
    $('stats').textContent='Dia '+s.day+' · ⚡ '+s.energy+' · '+s.coins+' moedas · '+s.sats+' sats'
    $('chapter').textContent='Casa '+s.house+'/3 • '+s.seeds+' sementes • '+s.food.reduce((a,b)=>a+b)+' alimentos'
    $('goal').textContent=day.hint()
  }else{
  $('stats').textContent='Nv. '+level()+'  ·  '+s.xp+' XP  ·  '+s.coins+' moedas  ·  '+s.sats+' sats'
  $('chapter').textContent=['I • A padaria','I • O forno','II • A travessia','III • A feira','IV • O decreto',s.end][s.step]
  $('goal').textContent=goal(s)[1]
  }
  $('hint').textContent=message
  try{localStorage.setItem(key,JSON.stringify(s))}catch{$('hint').textContent+=' • Jogo sem salvamento'}
}
function show(who,title,text,choices=[]){
  dialog.classList.remove('morning')
  $('who').textContent=who
  $('title').textContent=title
  $('story').textContent=text
  $('actions').replaceChildren()
  for(const [label,fn] of choices){
    const button=document.createElement('button')
    button.textContent=label
    button.onclick=()=>{dialog.close();fn()}
    $('actions').append(button)
  }
  dialog.showModal()
}
$('close').onclick=()=>dialog.close()
function advance(message){
  s.step++
  s.xp+=25
  update(message+'  +25 XP')
}
function bake(){
  const ingredients=['Água','Trigo','Sal']
  const recipe=Array.from({length:4},()=>ingredients[Math.floor(Math.random()*3)])
  function mix(i){
    show('LIA • FORNO','Misture na ordem','Receita de família. Acerte de primeira para ganhar 2 moedas extras.\n\n'+recipe.join(' → ')+'\nPasso '+(i+1)+' de 4',ingredients.map(name=>[name,()=>{
      if(name!==recipe[i]){
        s.retry=true
        update()
        return show('LIA','Essa massa desandou…','Ainda temos farinha. Vamos de novo?', [['Tentar outra receita',bake]])
      }
      if(i<3)return mix(i+1)
      s.bread=3
      s.coins+=s.retry?4:6
      advance('Você recebeu 3 pães e '+(s.retry?4:6)+' moedas.')
      show('LIA • DECRETO REAL','A festa do rei','O rei cunhou moedas para o banquete. Aqui na vila, a mesma fornada passou de 2 para 4 moedas por pão. Suas 6 moedas antigas agora compram só 1 pão inteiro.\n\nLeve a fornada até Nina. Bento pode consertar a ponte por 7 moedas ou 3 madeiras.')
    }]))
  }
  mix(0)
}
function finish(end,story){
  s.end=end
  advance(end)
  show('EPÍLOGO • '+s.xp+' XP',end,story+'\n\n'+(s.route==='wood'?'Bento gravou seu nome na ponte comunitária.':'Bento contratou mais dois aprendizes com seu pagamento.')+'\n\nExplore os selos restantes ou veja o outro lado da história.',[['Assumir o trono',()=>location.assign('/rei.html')]])
}
function interact(item){
  if(!item)return update('Aproxime-se de alguém ou toque num recurso.')
  if(farm)return day.interact(item)
  const {name,id}=item
  if(['Trigo','Madeira','Relíquia'].includes(name)){
    if(s.taken.includes(id))return
    s.taken.push(id)
    s.xp+=5
    if(name==='Relíquia' && count(s,name)===3){
      s.coat=3
      update('Capa azul desbloqueada!')
      return show('MISSÃO SECUNDÁRIA','Os três selos','Você recuperou os selos da antiga guilda. A capa azul já é sua! Troque de cor na mochila.')
    }
    return update(name+' coletada • +5 XP')
  }
  if(name==='Lia'){
    if(!s.step)return show('LIA • PADEIRA','A feira está isolada','O rei fechou a ponte para cobrar pedágio. Precisamos levar pão às famílias do outro lado. Consegue colher três feixes de trigo?',[['Aceitar missão',()=>advance('Toque nos feixes dourados para colher.')]])
    if(s.step===1 && count(s,'Trigo')>=3)return bake()
    return show('LIA','A padaria',s.end?'A fornada de hoje vai ter o seu nome! '+s.end+'.':goal(s)[1])
  }
  if(name==='Bento'){
    if(s.step!==2)return show('BENTO • CARPINTEIRO','À beira do rio',s.step<2?'Lia está te procurando.':'A ponte é de todos agora.')
    const build=route=>{
      s.route=route
      if(route==='paid')s.coins-=7
      advance('Ponte restaurada. Atravesse até Nina!')
    }
    const choices=[['Contratar equipe • 7 moedas',()=>build('paid')]]
    if(count(s,'Madeira')>=3)choices.push(['Construir juntos • 3 madeiras',()=>build('wood')])
    return show('BENTO • CARPINTEIRO','Uma passagem livre','Podemos fazer outra ponte. Traga três pilhas de madeira ou pague a equipe para fornecer as tábuas.',choices)
  }
  if(name==='Nina'){
    if(s.step!==3)return show('NINA • FEIRANTE','Bancas do rio','O duque fica ao sul. A vila inteira quer saber o que ele vai decidir.')
    function trade(sats){
      s.bread=0
      if(sats)s.sats+=300
      else s.coins+=12
      advance('Venda concluída. O duque convocou você.')
    }
    return show('NINA • FEIRANTE','A primeira venda','Ofereço 12 moedas ou 300 sats pelos 3 pães. Sats são frações de bitcoin. São valores de brincadeira.\n\nO duque cobra 15 moedas pela licença. A guilda abre uma feira independente com 300 sats ou 20 moedas.',[['Receber 300 sats',()=>trade(true)],['Receber 12 moedas',()=>trade(false)]])
  }
  if(s.step!==4)return show('DUQUE','O decreto',s.end?'Já escolheu seu caminho.':'Primeiro venda a fornada para Nina.')
  const choices=[]
  if(s.coins>=15)choices.push(['Comprar licença • 15 moedas',()=>{
    s.coins-=15
    finish('Selo da Coroa','Sua banca prosperou, mas Lia não conseguiu pagar a licença dela. O duque ainda escolhe quem pode vender.')
  }])
  if(s.sats>=300 || s.coins>=20)choices.push(['Fundar a guilda • '+(s.sats?'300 sats':'20 moedas'),()=>{
    if(s.sats)s.sats-=300
    else s.coins-=20
    finish('Feira livre','Nina abriu as barracas junto à nova ponte. Cada comerciante escolhe o que aceita. Lia fez a primeira venda!')
  }])
  choices.push(['Partir com a caravana',()=>finish('Estrada aberta','Você levou suas economias para outra vila. Bento ficou cuidando da ponte e Nina prometeu escrever.')])
  show('DUQUE • ÚLTIMA ESCOLHA','Uma licença para vender','“Pague 15 moedas pelo meu selo ou saia da praça!”\n\nNina propõe uma feira em terras da guilda. Ela precisa de 20 moedas ou 300 sats para começar.',choices)
}
function walk(x,y,item){
  const route=path(s,x,y)
  if(!route)return update(x>=9 && s.step<3?'A ponte está fechada. Procure Bento depois da fornada.':'Caminho bloqueado.')
  trail=route
  arrival=item
  if(!trail.length && arrival){arrival=null;interact(item)}
}
canvas.onclick=e=>{
  const rect=canvas.getBoundingClientRect()
  const x=Math.floor((e.clientX-rect.left)*15/rect.width)
  const y=Math.floor((e.clientY-rect.top)*12/rect.height)
  const target=spots().find(p=>p.x===x && (p.y===y || p.y===y+1 && ['Casa','Lia','Bento','Nina','Duque'].includes(p.name)))
  walk(x,target?.y??y,target)
}
$('guide').onclick=()=>{
  const next=spots().find(p=>farm ? p.name===objective(s) && (p.name!=='Horta' || p.index===nextBed(s)) : p.name===goal(s)[0])
  if(next)walk(next.x,next.y,next)
}
$('bag').onclick=()=>{
  if(farm)return day.journal()
  const colors=['Verde','Violeta','Vermelha','Azul'].slice(0,count(s,'Relíquia')===3?4:3)
  show('MOCHILA • NÍVEL '+level(),'Diário de viagem',
    'Trigo '+(count(s,'Trigo')-(s.step>=2?3:0))+' • Madeira '+(count(s,'Madeira')-(s.route==='wood'?3:0))+' • Pães '+s.bread+'\nSelos da guilda '+count(s,'Relíquia')+'/3 • Capa '+colors[s.coat]+'\n\n'+goal(s)[1],
    [['Trocar de capa',()=>{s.coat=(s.coat+1)%colors.length;update()}],
    ['Nova jornada',()=>show('RECOMEÇAR','Apagar esta jornada?','O progresso desta aventura será perdido.',[['Sim, recomeçar',()=>{
      s=initial();trail=[];arrival=null;hero.x=176;hero.y=176;update()
    }]])]])
}
document.addEventListener('keydown',e=>{
  if(dialog.open)return
  const key=e.key.toLowerCase()
  if(key==='m')return $('bag').click()
  if(key==='e' && !trail.length)return interact(spots().find(p=>p.x===s.x && p.y===s.y))
  const delta=({arrowleft:[-1,0],a:[-1,0],arrowright:[1,0],d:[1,0],arrowup:[0,-1],w:[0,-1],arrowdown:[0,1],s:[0,1]})[key]
  if(delta){
    e.preventDefault()
    if(!trail.length)walk(s.x+delta[0],s.y+delta[1])
  }
})
function frame(now){
  const speed=Math.min(12,(now-stamp)*.2)
  stamp=now
  if(!dialog.open && trail.length){
    const p=trail[0]
    for(const axis of ['x','y']){
      const diff=p[axis]*32+16-hero[axis]
      hero[axis]+=Math.sign(diff)*Math.min(speed,Math.abs(diff))
    }
    if(hero.x===p.x*32+16 && hero.y===p.y*32+16){
      Object.assign(s,trail.shift())
      if(!trail.length){
        const item=arrival
        arrival=null
        update(spots().some(i=>i.x===s.x && i.y===s.y)?'Pressione E ou toque no personagem para interagir.':'')
        if(item)interact(item)
      }
    }
  }
  paint(c,s,hero,now/1000,trail)
  requestAnimationFrame(frame)
}
if(farm){
  document.title='Minha fazenda • Vila do Bitcoin'
  document.querySelector('h1').textContent='Minha fazenda'
  $('bag').textContent='Patrimônio'
  $('shortcut').textContent='Voltar para casa'
  $('shortcut').onclick=()=>walk(3,4,farmPlaces[0])
  if(s.x===3 && s.y===4)day.morning()
}else{
  $('shortcut').onclick=()=>location.assign('/vila.html?fazenda')
}
update(farm?'Toque nos canteiros marrons para plantar.':'Siga o marcador ! ou use “Ir até lá”.')
requestAnimationFrame(frame)
