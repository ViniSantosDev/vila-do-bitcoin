extends RefCounted

const REGIONS = ["Vila", "Gruta de Âmbar", "Porto Livre", "Serra da Prata"]
const SEASONS = ["Primavera","Verão","Outono","Inverno"]
const FISH = ["Lambari","Truta","Dourado"]
const GOODS = ["eggs","milk","fish","ore"]
const LABELS = ["ovos","leites","peixes","minérios"]
const VALUES = [[3,6,4,3],[3,6,4,3],[6,9,2,6],[3,4,10,2]]
const SPOTS = [
	{"Curral":Vector2(112,345),"Pescar":Vector2(494,204),"Banco":Vector2(691,190),"Conselho":Vector2(720,530)},
	{"Veio 1":Vector2(108,117),"Veio 2":Vector2(316,222),"Veio 3":Vector2(515,101),"Forja":Vector2(500,263)},
	{"Pescar":Vector2(497,236),"Mercado":Vector2(304,163),"Capitã":Vector2(121,206)},
	{"Mercado":Vector2(437,141),"Prefeita":Vector2(200,183),"Forja":Vector2(527,274)}
]
var d
var fishing = false
var clock = 0.0
var mark = 0.5
var species = 0

func _init(state):
	d = state
	d.merge({"zone":0,"hen":false,"cow":false,"fed":false,"eggs":0,"milk":0,"fish":0,
		"ore":0,"album":[],"mined":[],"pick":0,"hunger":3,"bank":0,"bank_locked":false,
		"port":false,"peak":false,"charter":"","decor":[],"sheds":[],"well":false})

func season():
	return int((d.day-1)/4.0)%4

func season_note():
	return ["Peixes mordem mais devagar.","Seca • chuva não rega sem poço.","A colheita dá um alimento extra.","Frio • gasta 2 de saciedade por noite."][season()]

func goal():
	if not d.port:
		return "Leve 2 ovos e 2 minérios à capitã do Porto."
	if not d.peak:
		return "Leve 2 peixes e 1 leite à prefeita da Serra."
	if not d.charter:
		return "Escolha o destino da vila no Conselho."
	return "Pacto • "+d.charter+"   |   Peixes %d/3" % d.album.size()

func market():
	var total = 0
	for i in GOODS.size():
		total += d[GOODS[i]]*VALUES[d.zone][i]
	return total*d.scale

func bag():
	return "%d ovos   %d leites   %d peixes   %d minérios\nSaciedade %d/3   •   Banco %d sats" % [d.eggs,d.milk,d.fish,d.ore,d.hunger,d.bank]

func dawn():
	d.mined.clear()
	var log = ""
	if d.fed:
		d.eggs += 2 if d.hen else 0
		d.milk += 1 if d.cow else 0
		d.fed = false
		log += "Confira a produção do curral. "
	d.hunger = maxi(0,d.hunger-(2 if season()==3 else 1))
	if not d.hunger:
		d.energy -= 2
		log += "Fome • −2 energia. Coma em V. "
	d.bank_locked = d.day%5==0
	if d.bank_locked:
		log += "Banco fechado hoje. Só os sats depositados estão bloqueados. "
	if d.well or (season()==1 and d.event==0):
		for bed in d.beds:
			if bed!=null:
				bed.wet=d.well
	if d.charter=="Vila livre" and d.event in [2,4,5]:
		d.pending=false
		log += "O conselho rejeitou o decreto. "
	if d.charter=="Coroa":
		d.coins+=3*d.scale
		log += "Subsídio real recebido. "
	return log

func pointer():
	return pingpong(clock*(0.75 if season()==0 else 1.0)+species*clock*0.23,1.0)

func width():
	return [0.145,0.105,0.075][species]

func spend():
	d.energy-=1
	d.hour=mini(21,d.hour+2)

func cast():
	if d.energy<1:
		return "Durma antes de pescar."
	spend()
	fishing=true
	clock=0
	species=randi_range(0,2)
	mark=randf_range(0.22,0.78)
	return ""

func reel():
	if not fishing:
		return ""
	fishing=false
	if clock>6 or absf(pointer()-mark)>width():
		return "Escapou! Acerte a faixa verde com E."
	var name=FISH[species]
	if name not in d.album:
		d.album.append(name)
		d.xp+=20
	d.fish+=1
	d.xp+=5
	if d.album.size()==3 and not d.get("angler",false):
		d.angler=true
		d.sats+=100
		return "Álbum completo! Prêmio de 100 sats."
	return name+" na cesta! +5 XP"

func act(action):
	match action:
		"hen","cow":
			var cost=(6 if action=="hen" else 18)*d.scale
			if d[action]: return "Você já tem esse animal."
			if d.fed: return "Aguarde a produção da manhã antes de ampliar o curral."
			if d.coins<cost: return "Faltam moedas."
			d.coins-=cost
			d[action]=true
			return "Animal no curral. Alimente antes de dormir."
		"feed":
			if not d.hen and not d.cow: return "Compre um animal primeiro."
			if d.fed: return "O curral já recebeu ração hoje."
			if d.wheat: d.wheat-=1
			elif d.coins>=2*d.scale: d.coins-=2*d.scale
			else: return "Precisa de 1 trigo ou moedas para ração."
			d.fed=true
			return "Ração servida. A produção chega amanhã."
		"eat":
			if d.hunger==3: return "Você já está satisfeito."
			for food in ["eggs","wheat","fish","milk","pumpkin"]:
				if d[food]:
					d[food]-=1
					if not d.hunger: d.energy=mini(6+2*d.house,d.energy+2)
					d.hunger=3
					return "Refeição feita. Saciedade cheia."
			return "Você precisa de comida. Pesque ou colha algo."
		"market":
			var total=market()
			if not total: return "Não há produtos extras para vender."
			d.coins+=total
			for key in GOODS: d[key]=0
			return "Venda concluída • +%d moedas" % total
		"ore0","ore1","ore2":
			var n=action.right(1).to_int()
			if n in d.mined: return "Veio esgotado. Retorne amanhã."
			if not d.energy: return "Descanse em casa."
			spend()
			d.mined.append(n)
			var amount=1+d.pick+int(n==(d.day%3))
			d.ore+=amount
			d.xp+=5
			return "+%d minérios • +5 XP" % amount
		"pick","well":
			if action=="pick" and d.pick>=2: return "Ferramenta no nível máximo."
			if action=="well" and d.well: return "O poço já está pronto."
			var needed=8 if action=="well" else 4+4*d.pick
			if d.ore<needed: return "Faltam %d minérios." % (needed-d.ore)
			d.ore-=needed
			if action=="well":
				d.well=true
				for bed in d.beds:
					if bed!=null: bed.wet=true
				return "Poço construído. Irrigação automática."
			d.pick+=1
			return "Picareta melhorada • +1 por veio."
		"deposit","withdraw":
			if d.bank_locked: return "Saques e depósitos suspensos até amanhã."
			var n=100 if action=="deposit" else -100
			if d.sats<n or d.bank< -n: return "Saldo insuficiente."
			d.sats-=n
			d.bank+=n
			return "Carteira %d sats • Banco %d sats" % [d.sats,d.bank]
		"port","peak":
			if d[action]: return "Você já conquistou esse apoio."
			if action=="port":
				if d.eggs<2 or d.ore<2: return "A capitã precisa de 2 ovos e 2 minérios."
				d.eggs-=2
				d.ore-=2
			else:
				if d.fish<2 or not d.milk: return "A prefeita precisa de 2 peixes e 1 leite."
				d.fish-=2
				d.milk-=1
			d[action]=true
			d.xp+=50
			d.coins+=15*d.scale
			return "Aliança firmada! +50 XP e %d moedas." % (15*d.scale)
		"Vila livre","Coroa":
			if not d.port or not d.peak or d.charter: return "O conselho exige o apoio dos dois reinos."
			d.charter=action
			d.xp+=100
			if action=="Vila livre":
				d.pending=false
				return "A praça ergueu sua bandeira. A vila rejeita tributos e confiscos do duque. A licença da charrete continua local."
			return "O rei envia três moedas-base por dia. O duque mantém o poder de cobrar e confiscar."
	return ""

func furnish(kind,pos):
	var outside=d.zone==0 and pos.x<1120
	var group=d.sheds if outside else d.decor
	if kind=="remove":
		var nearest=null
		for obj in group:
			if obj.at.distance_to(pos)<46:
				nearest=obj
				break
		if nearest==null: return "Aproxime-se do objeto."
		group.erase(nearest)
		d.ore+=1
		return "Objeto recolhido. Minério devolvido."
	if d.ore<1: return "Traga 1 minério da gruta."
	if group.size()>=12: return "Limite de 12 peças por área."
	for obj in group:
		if obj.at.distance_to(pos)<26: return "Escolha outro espaço."
	d.ore-=1
	group.append({"at":pos,"kind":kind})
	return "Peça colocada. Você pode recolher e mover."
