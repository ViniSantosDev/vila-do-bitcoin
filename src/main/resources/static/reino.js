// Deltas na ordem tesouro, confiança, liberdade.
const council = [
  ['O banquete', 'O duque exige uma festa de coroação. “Bata mais moedas, majestade. Ninguém vai perceber.”', [
    ['Cunhar moedas', [28, 4, 0], 'A festa lotou. A padaria ainda tem a mesma quantidade de farinha.', 'mint'],
    ['Servir sopa na praça', [-16, 14, 4], 'Lia, a padeira, trouxe as tigelas. O duque saiu de nariz empinado.'],
    ['Cobrar entrada na praça', [14,-6,-12], 'Os convidados pagaram. As famílias sem moedas ficaram do lado de fora.']
  ]],
  ['A ponte partida', 'A chuva levou a ponte. Sem ela, o trigo precisa dar a volta na montanha.', [
    ['Pagar os carpinteiros', [-24,18,4], 'As carroças voltaram a cruzar o rio.'],
    ['Dar o pedágio ao duque', [15,-8,-15], 'Ele consertou a ponte e agora decide quem passa.'],
    ['Organizar um mutirão', [-8,-6,12], 'A vila ganhou sua própria ponte, mas perdeu um dia de colheita.']
  ]],
  ['A moeda da feira', 'Lia aceita frações de bitcoin, chamadas sats. O duque quer proibir a novidade.', [
    ['Deixar a feira escolher', [-12,6,22], 'Cada banca escolhe o que aceita. O castelo perdeu taxas de câmbio.', 'open'],
    ['Exigir a moeda real', [20,-12,-24], 'Os cambistas pagaram ao rei. Lia fechou a banca em protesto.', 'ban'],
    ['Aceitar sats com licença', [8,2,-6], 'Só os comerciantes que pagaram pela licença puderam participar.', 'permit']
  ]],
  ['O imposto das rodas', 'Bento já pagou pela charrete. Agora o duque propõe cobrar todo ano de quem tem rodas.', [
    ['Taxar cada charrete', [24,-14,-10], 'Bento vendeu a charrete para pagar a taxa. Ter algo pode custar mais do que comprar.'],
    ['Cobrar por viagem na estrada', [9,-5,2], 'Quem usa mais paga mais. Bento incluiu o custo no frete.'],
    ['Usar o caixa da Coroa', [-18,12,6], 'A estrada está pronta. Sobrou menos dinheiro para emergências.']
  ]],
  ['O cofre do palácio', 'O duque pede as palavras secretas das carteiras para “proteger” os moradores.', [
    ['Criar um cofre obrigatório', [18,-8,-25], 'Agora o duque pode movimentar os fundos de todos. Quem controla as chaves controla o gasto.', 'vault'],
    ['Ensinar a guardar cópias em segredo', [-20,10,18], 'Lia ensaiou recuperar uma carteira de brincadeira. Perder todas as cópias pode custar os fundos.', 'backup'],
    ['Deixar cada um se virar', [0,-8,8], 'Bento não sabe como recuperar sua carteira se perder o aparelho.', 'alone']
  ]],
  ['O inverno', 'O celeiro está congelado. Lia pede ajuda para manter os fornos acesos.', [
    ['Comprar lenha', [-25,20,0], 'O cheiro de pão voltou à praça.'],
    ['Cunhar para pagar a lenha', [18,6,-4], 'Os lenhadores receberam primeiro. O resto da vila ainda tem as moedas antigas.', 'mint'],
    ['Tomar a lenha de Bento', [6,-16,-18], 'A padaria abriu. A casa de Bento ficou gelada.']
  ]],
  ['A última assinatura', 'O duque oferece ouro em troca do direito de fechar qualquer banca. A praça espera sua decisão.', [
    ['Vender o privilégio', [30,-22,-55], 'O duque fechou a primeira banca antes mesmo de sair do palácio.'],
    ['Assinar a carta da vila livre', [-20,10,20], 'Agora até o rei precisa respeitar o direito de troca.'],
    ['Convocar uma assembleia', [0,6,6], 'Lia e Bento vão dividir as próximas decisões com a Coroa.']
  ]]
]

export function play(history = []) {
  const stats = [65,55,50]
  const flags = new Set()
  let bread = 2, ending, report, score = 0
  history.forEach((choice, day) => {
    const option = council[day]?.[2][choice]
    if (ending || !Number.isInteger(choice) || !option) throw Error('Partida inválida')
    const [label, changes, story, flag] = option
    const before = [...stats]
    const apply = deltas => deltas.forEach((d,i) => stats[i] += d)
    apply(changes)
    flags.add(flag)
    report = {label, story, news: ''}
    function event(message, deltas) {
      report.news = message
      apply(deltas)
    }
    if (flag === 'mint') {
      bread += 2
      event('Mais moedas disputam os mesmos pães nesta simulação. Com 6 moedas você compra ' + Math.floor(6/bread) + ' pão inteiro. Antes da primeira emissão eram 3.', [0,-16,0])
    }
    if (day === 3) {
      if (flags.has('ban')) event('Sem a banca de Lia, a feira arrecadou menos.', [-18,-6,0])
      if (flags.has('open')) event('Novos feirantes chegaram e alugaram barracas.', [12,4,0])
      if (flags.has('permit')) event('Dois feirantes desistiram da licença.', [-4,0,0])
    }
    if (day === 5) {
      const winter = report.news
      if (flags.has('vault')) event('O duque trancou o cofre e saiu de férias. Ninguém consegue pagar!', [-12,-20,0])
      if (flags.has('backup')) event('O aparelho de Lia quebrou. Com a cópia secreta ela recuperou o acesso.', [0,8,0])
      if (flags.has('alone')) event('Bento perdeu o aparelho e não tinha cópia. A vila fez uma coleta.', [-8,-8,0])
      report.news = [winter,report.news].filter(Boolean).join(' ')
    }
    stats.forEach((v,i) => stats[i] = Math.max(0,Math.min(100,v)))
    report.delta = stats.map((v,i) => v-before[i])
    const failed = stats.indexOf(0)
    if (failed >= 0) ending = ['Falência da Coroa','Revolta na praça','Reino de ferro'][failed]
    else if (day === council.length-1) ending = stats[2]<40 ? 'Reino de ferro'
      : Math.min(...stats)>=50 && bread===2 ? 'Vila soberana'
      : bread>2 ? 'Coroa de papel' : 'Paz frágil'
    score = 100*(day+1) + stats.reduce((a,b)=>a+b) + 3*Math.min(...stats) - 25*(bread-2)
  })
  return {stats, bread, report, ending, score, turn: ending ? null : council[history.length]}
}
