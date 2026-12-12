extends RefCounted

const EVENTS = ["Chuva", "Emissão real", "Imposto", "Festival", "Pedágio", "Confisco"]
const NOTES = [
	"A chuva rega todos os canteiros hoje.",
	"O rei cunhou moedas. Nina e Bento dobraram preços e salários. Seu caixa compra metade das sementes.",
	"O duque exige imposto pela casa. Resolva antes de dormir ou ele recolherá o valor disponível.",
	"A feira está cheia. Nina paga em dobro!",
	"O duque fica com um terço de cada venda. Negocie antes de vender.",
	"Entregue um alimento ou negocie com o duque. À noite ele recolherá uma unidade disponível."
]
const HOMES = ["Cabana", "Chalé", "Fazenda", "Solar"]
var data = {
	"day":1, "energy":6, "coins":12, "sats":0, "rate":10, "scale":1,
	"house":0, "wheat":0, "pumpkin":0, "seeds":4, "event":-1, "pending":false,
	"beds":[null,null,null,null,null,null], "xp":0, "hour":6, "last":"", "trophy":false
}

func capacity():
	return 6 + 2 * data.house

func cost():
	return (3 + 2 * data.house) * data.scale

func upgrade():
	return [35,90,180,0][data.house] * data.scale

func sale():
	var total = (data.wheat * 3 + data.pumpkin * 5) * data.scale
	if data.event == 3:
		total *= 2
	if data.pending and data.event == 4:
		total -= ceili(total / 3.0)
	return total

func note():
	if data.get("charter","")=="Vila livre" and data.event in [2,4,5]:
		return "O duque tentou aprovar uma cobrança. A assembleia vetou a proposta."
	if data.event==0 and data.has("well") and int((data.day-1)/4.0)%4==1:
		return "A chuva foi fraca demais para irrigar a horta."
	return NOTES[data.event] if data.event >= 0 else "Plante e regue ao sul da cabana. Durma na cama para a lavoura crescer."

func sleep_day(event = -1):
	var d = data
	d.last = ""
	if d.pending and d.event == 2:
		d.last = "A Coroa levou %d moedas. " % min(d.coins,cost())
		d.coins = max(0,d.coins-cost())
	if d.pending and d.event == 5 and d.wheat+d.pumpkin>0:
		d["wheat" if d.wheat else "pumpkin"] -= 1
		d.last = "O duque levou um alimento. "
	var pool = [0,1,2,3,4,5]
	pool.erase(d.event)
	if d.scale >= 8:
		pool.erase(1)
	d.event = pool.pick_random() if event == -1 else event
	d.pending = d.event in [2,4,5]
	if d.event == 1:
		d.scale *= 2
	d.rate = randi_range(7,14)*d.scale
	d.day += 1
	d.hour = 6
	d.energy = capacity()
	for bed in d.beds:
		if bed != null:
			if bed.wet:
				bed.left = max(0,bed.left-1)
			bed.wet = d.event == 0

func act(action, slot = 0):
	var d = data
	var effort = 0
	var result = ""
	var bed = d.beds[slot]
	if action in ["trigo","abóbora","regar","colher"]:
		effort = 1
	if action in ["trabalho","serviço"]:
		effort = 2
	if effort > d.energy:
		return "Sem energia. Volte para a cama na cabana."
	match action:
		"trigo","abóbora":
			if bed != null or not d.seeds:
				return "Use um canteiro vazio e uma semente."
			d.seeds -= 1
			d.beds[slot] = {"wheat":action=="trigo","left":1 if action=="trigo" else 2,"wet":d.event==0}
			result = "Semente plantada. Regue antes de dormir." if d.event!=0 else "A chuva regou a muda."
		"regar":
			if bed == null or bed.wet or not bed.left:
				return "Esse canteiro não precisa de água."
			bed.wet = true
			result = "Solo úmido. A planta vai crescer à noite."
		"colher":
			if bed == null or bed.left:
				return "Ainda não está maduro."
			if bed.wheat:
				d.wheat += 2
			else:
				d.pumpkin += 3
			d.beds[slot] = null
			result = "Colheita guardada! Procure Nina a leste."
		"trabalho":
			d.coins += 5*d.scale
			result = "Turno na oficina • +%d moedas" % (5*d.scale)
		"vender":
			if sale()==0:
				return "Nada para vender."
			result = "Venda • +%d moedas" % sale()
			d.coins += sale()
			d.wheat = 0
			d.pumpkin = 0
		"semente","guardar","ampliar","pagar":
			if action=="ampliar" and d.house>=3:
				return "Solar completo."
			if action=="pagar" and not d.pending:
				return "Nenhuma cobrança em aberto."
			var price = {"semente":d.scale,"guardar":d.rate,"ampliar":upgrade(),"pagar":cost()}[action]
			if d.coins<price:
				return "Moedas insuficientes."
			d.coins -= price
			match action:
				"semente": d.seeds += 1
				"guardar": d.sats += 100
				"ampliar": d.house += 1
				"pagar": d.pending = false
			result = "Feito • −%d moedas" % price
		"trocar":
			if d.sats<100:
				return "Precisa de 100 sats."
			d.sats -= 100
			d.coins += d.rate
			result = "Troca • +%d moedas" % d.rate
		"serviço":
			if not d.pending:
				return "Nenhuma cobrança em aberto."
			d.pending = false
			result = "Serviço comunitário concluído. Cobrança encerrada."
		_:
			return "Ação inválida."
	d.energy -= effort
	d.hour = min(21,d.hour+effort*2)
	d.xp += effort*5
	if d.house==3 and d.sats>=1000 and not d.trophy:
		d.trophy = true
		return "Conquista • Guardião da vila! Seu solar recebeu uma bandeira."
	return result
