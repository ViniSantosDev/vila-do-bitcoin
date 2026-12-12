import {act,capacity,cost,crops,gross,houseCost,objective,price,proceeds,ready,value} from './safra.js'

const homes=['Cabana','Chalé','Fazenda','Solar']
export function daily(s,show,update,reset){
  const coins=n=>n+' moedas'
  const choice=(label,action,index)=>[label,()=>{
    const message=act(s,action,index)
    if(action==='sleep'){
      reset()
      update('Você acordou em casa.')
      morning()
    }else update(message)
  }]
  function morning(){
    const harvest=s.beds.filter(ready).length
    show('DIA '+s.day+' • '+homes[s.house],'Bom dia, vizinho!',(s.day===1?
      'Você herdou uma cabana, quatro sementes e um terreno do outro lado da montanha. Cultive os seis canteiros marrons ao sul de casa. Transforme a cabana em um solar e guarde 1.000 sats.\n\nPlante, regue e durma para colher. Cada ação na horta custa 1 de energia.':
      s.overnight+'\n\n'+s.news+'\n\n'+harvest+' canteiro(s) para colher. Energia recuperada.')+'\n\n100 sats = '+coins(s.rate)+' • Simulação fictícia.',s.pending?[['Resolver decreto',duke]]:[])
    document.querySelector('dialog').classList.add('morning')
  }
  function duke(){
    const actions=[]
    if(s.pending){
      actions.push(choice('Pagar '+coins(cost(s)),'pay'),choice(s.event==='store'?'Esconder a produção • 2 energia':'Fazer mutirão • 2 energia','serve'))
      if(s.event==='store' && s.food.some(Boolean))actions.push(choice('Entregar 1 alimento','give'))
    }
    show('PRAÇA REAL','Boletim do dia',s.news+(s.pending?'':'\n\nNenhuma cobrança pendente.'),actions)
  }
  function journal(){
    const done=s.house===3 && s.sats>=1000
    show('DIA '+s.day+' • '+homes[s.house],done?'Guardião da vila':'Meu patrimônio',
      (done?'Solar completo e reserva de 1.000 sats alcançada! Continue cultivando.':'Meta • Casa '+s.house+'/3 e '+s.sats+'/1.000 sats')+
      '\n\n'+s.seeds+' sementes • '+s.food[0]+' trigo • '+s.food[1]+' abóboras\nSalário hoje • '+coins(s.wage)+'\nVendas concluídas • '+s.daysSold+
      '\n\nCaixa + reserva + alimentos a preço base\n'+coins(value(s))+' ≈ '+Math.floor(value(s)/s.scale)+' sementes. Casa e lavoura excluídas.\n\n'+s.log.join('\n'),
      [['Boletim do dia',duke],['Retomar A Feira Livre',()=>location.assign('/vila.html')]])
  }
  function interact({name,index}){
    if(name==='Duque')return duke()
    if(name==='Casa'){
      const actions=[choice('Dormir até o dia '+(s.day+1),'sleep')]
      if(s.house<3)actions.push(choice('Construir '+homes[s.house+1]+' • '+coins(houseCost(s)),'build'))
      actions.push(['Ver patrimônio',journal])
      return show('LAR • '+capacity(s)+' ENERGIA POR DIA',homes[s.house],
        'Dormir faz o tempo passar. Só crescem as plantas regadas. Cada melhoria dá +2 de energia por dia.'+
        (s.pending?'\n\nAtenção! '+s.news:'')+(s.beds.some(b=>b && !ready(b) && !b.water)?'\n\nHá plantas sem água.':''),actions)
    }
    if(name==='Bento')return show('OFICINA','Bento, o carpinteiro','Preciso de ajuda com os móveis da vila. Cada turno custa 2 de energia.',[choice('Trabalhar • +'+coins(5*s.scale),'work')])
    if(name==='Nina'){
      const actions=[]
      if(gross(s))actions.push(choice('Vender tudo • +'+coins(proceeds(s)),'sell'))
      actions.push(choice('Comprar semente • '+coins(s.scale),'seed'),choice('Guardar 100 sats • −'+coins(s.rate),'save'),choice('Trocar 100 sats • +'+coins(s.rate),'exchange'))
      return show('FEIRA • NINA','Banca do rio','Preços base por unidade\nTrigo '+price(s,0)+' • Abóbora '+price(s,1)+' moedas\n'+
        (s.pending && s.event==='toll'?'Pedágio de ⅓, arredondado para cima.':s.event==='fair'?'Hoje pago o dobro!':'')+
        '\n\n100 sats = '+coins(s.rate)+'. A cotação muda a cada manhã e pode cair. Todos os valores são fictícios.',actions)
    }
    const bed=s.beds[index]
    if(!bed)return show('HORTA • '+s.seeds+' SEMENTES','Canteiro livre','Plantar e regar custam 1 energia cada. A chuva rega de graça.',[
      choice('Trigo • 1 noite • rende 2','plant',index),choice('Abóbora • 2 noites • rende 3','pumpkin',index)])
    const crop=crops[bed.kind]
    show('HORTA • '+bed.growth+'/'+crop.days+' NOITES',crop.name,ready(bed)?'Pronto para colher!':bed.water?'Regado. Volte amanhã.':'O solo está seco.',ready(bed)?[choice('Colher • 1 energia','harvest',index)]:bed.water?[]:[choice('Regar • 1 energia','water',index)])
  }
  function hint(){
    const target=objective(s)
    return ({Casa:'Volte para dormir',Horta:'Cuide da horta',Duque:'Confira o decreto',Nina:'Visite a feira',Bento:'Trabalhe na oficina'})[target]
  }
  return {morning,journal,interact,hint}
}
