import {play} from './reino.js'

const board = document.querySelector('#board')
const record = document.querySelector('#record')
const sound = document.querySelector('#sound')
const key = 'vila-rei-v1'
let moves = [], best = 0, titles = [], audio, muted = true
const endings = {
  'Falência da Coroa':'O tesouro zerou. Os trabalhadores largaram as obras. Tente guardar moedas para o inverno.',
  'Revolta na praça':'Sem confiança, até a guarda se juntou ao povo. Ouça Lia antes de assinar outro decreto.',
  'Reino de ferro':'O duque manda na feira e até o rei precisa de licença. Experimente devolver escolhas aos moradores.',
  'Coroa de papel':'A Coroa resistiu, mas as economias de Bento compram menos pão. Tente governar sem cunhar.',
  'Paz frágil':'A vila resistiu por um fio. Procure reforçar o medidor mais baixo na próxima partida.',
  'Vila soberana':'Lia abre a feira, o tesouro tem reservas e as moedas ainda compram o mesmo pão. A vila ganhou a própria voz!'
}
try {
  const save = JSON.parse(localStorage.getItem(key))
  if (save && Array.isArray(save.moves) && Array.isArray(save.titles)) {
    play(save.moves)
    moves = save.moves
    best = Number.isSafeInteger(save.best) ? save.best : 0
    titles = Object.keys(endings).filter(t => save.titles.includes(t))
  }
} catch { /* Permite jogar sem armazenamento. */ }

function chime() {
  if (muted) return
  const note = audio.createOscillator()
  const volume = audio.createGain()
  note.frequency.value = 330 + 44*moves.length
  volume.gain.setValueAtTime(.08,audio.currentTime)
  volume.gain.exponentialRampToValueAtTime(.001,audio.currentTime+.28)
  note.connect(volume).connect(audio.destination)
  note.start()
  note.stop(audio.currentTime+.3)
}
sound.hidden = !window.AudioContext
sound.onclick = () => {
  audio ??= new AudioContext()
  muted = !muted
  sound.textContent = muted ? 'Som desligado' : 'Som ligado'
  chime()
}
const names = ['Tesouro','Confiança','Liberdade']
const signed = n => n>0 ? '+'+n : String(n)
function render(focus=false) {
  const {stats,bread,ending,score,report,turn} = play(moves)
  if (ending) {
    best = Math.max(best,score)
    if (!titles.includes(ending)) titles.push(ending)
  }
  let status = 'Salvo neste navegador'
  try { localStorage.setItem(key,JSON.stringify({moves,best,titles})) }
  catch { status = 'Sem salvamento local' }
  const meters = stats.map((v,i)=>`<div>${names[i]}<br><b>${v}</b> ${report?signed(report.delta[i]):''}
    <div class="track"><div style="width:${v}%;background:${v<25?'#ff796b':['#ffc854','#f695a9','#68debf'][i]}"></div></div></div>`).join('')
  const news = report ? `<aside><strong>${report.label}.</strong> ${report.story} ${report.news}</aside>` : ''
  board.innerHTML = `<div class="meters">${meters}</div>
    <article><small>DIA ${Math.min(7,moves.length+1)} / 7　 ·　 PÃO 🥖 × 1 = ${bread} MOEDAS</small>
    ${news}<h2 tabindex="-1">${ending || turn[0]}</h2>
    <p>${ending ? endings[ending] : turn[1]}</p>
    ${ending ? `<h3>${score} pontos</h3><button>Jogar de novo ↻</button>` :
    turn[2].map(([label,delta])=>`<button>${label}<span>${delta.map((n,i)=>names[i]+' '+signed(n)).join(' · ')}</span></button>`).join('') }
    ${ending?'':'<small>Os números mostram o efeito direto. A vila também reage às suas decisões.</small>'}</article>`
  board.querySelectorAll('button').forEach((button,i)=>{
    button.onclick = () => {
      if (ending) moves = []
      else moves.push(i)
      render(true)
      chime()
    }
  })
  record.innerHTML = `Recorde ${best} · Finais ${titles.length}/6 · ${status}<p>${titles.join(' • ')}</p>
    <details><summary>Como ganhar pontos?</summary>100 por dia jogado, mais a soma dos medidores e três vezes o menor deles. Cada moeda acima do preço inicial do pão desconta 25 pontos. Preços e efeitos são fictícios.</details>`
  if (focus) board.querySelector('h2').focus()
}
render()
