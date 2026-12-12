extends RefCounted

# Os pontos ficam fora das colisões. Cada trecho tem uma margem de 25 pixels.
const TRACKS = [
	["Correio da Ponte", 6.5, [Vector2(392,278),Vector2(570,278),Vector2(805,273),Vector2(980,290),Vector2(980,498),Vector2(862,498)]],
	["Volta do Pomar", 8.0, [Vector2(165,303),Vector2(212,477),Vector2(300,550),Vector2(489,537),Vector2(486,278),Vector2(300,245)]],
	["Expresso Real", 12.5, [Vector2(303,241),Vector2(565,278),Vector2(805,260),Vector2(1000,308),Vector2(987,512),Vector2(680,484),Vector2(654,275),Vector2(391,281)]]
]
const START = Vector2(387,393)
const MUD = [Vector2(470,277),Vector2(719,272),Vector2(984,395),Vector2(244,516),Vector2(489,450),Vector2(687,386)]
const BOOST = [Vector2(388,331),Vector2(625,277),Vector2(979,334),Vector2(305,553),Vector2(779,481)]
const MEDALS = ["Ouro","Prata","Bronze"]
var active = false
var track = 0
var index = 0
var elapsed = 0.0
var countdown = 0.0
var boost = 0.0
var used = []
var trail = []
var paused = false

func defaults():
	return {"ghosts":[[],[],[]],"cart":false,"due":0,"best":[0,0,0],"delivery_day":0,"rep":0,"rides":0}

func price(d):
	return 18*d.scale

func tax(d):
	return 4*d.scale

func expired(d):
	return d.cart and d.day>=d.due

func level(d):
	return min(3,1+int(d.rep/3.0))

func can_earn(d):
	return d.delivery_day!=d.day and (d.rides==0 or (d.cart and not expired(d)))

func buy(d):
	var charge = tax(d) if d.cart else price(d)
	if d.cart and not expired(d):
		return "Licença já está em dia."
	if d.coins<charge:
		return "Faltam %d moedas. Trabalhe com Bento ou venda na feira." % (charge-d.coins)
	d.coins -= charge
	d.cart = true
	d.due = d.day+3
	return "Charrete liberada. Próximo imposto no dia %d." % d.due

func start(which):
	track = which
	active = true
	paused = false
	index = 0
	elapsed = 0.0
	countdown = 3.0
	boost = 0.0
	used.clear()
	trail = [START]

func target():
	return TRACKS[track][2][index]

func speed(pos):
	for p in MUD:
		if pos.distance_to(p)<19:
			return 105.0
	return 330.0 if boost>0 else 203.0

func update(delta,pos):
	if not active or paused:
		return ""
	if countdown>0:
		countdown = max(0.0,countdown-delta)
		return ""
	elapsed += delta
	if elapsed>=trail.size()*0.1:
		trail.append(pos)
	boost = max(0.0,boost-delta)
	if elapsed>=TRACKS[track][1]*2.0:
		active = false
		return "timeout"
	for p in BOOST:
		if p not in used and pos.distance_to(p)<20:
			used.append(p)
			boost = 0.76
	if pos.distance_to(target())<=25:
		index += 1
		if index==TRACKS[track][2].size():
			active = false
			return "finish"
		return "check"
	return ""

func finish(d):
	var gold = TRACKS[track][1]
	var medal = 0 if elapsed<=gold else (1 if elapsed<=gold*1.4 else 2)
	var ms = maxi(1,roundi(elapsed*1000))
	var record = d.best[track]==0 or ms<d.best[track]
	if record:
		d.best[track]=ms
		d.ghosts[track]=trail.duplicate()
	var result = "%s   •   %.2f s%s" % [MEDALS[medal],elapsed,"   •   Recorde!" if record else ""]
	if can_earn(d):
		var reward = (12-3*medal+track*3)*d.scale
		var old = level(d)
		d.rep += 3-medal
		d.coins += reward
		d.xp += 15
		d.delivery_day = d.day
		d.rides += 1
		result += "\n+%d moedas   +15 XP   +%d reputação" % [reward,3-medal]
		if level(d)>old:
			result += "\nNova rota • "+TRACKS[level(d)-1][0]
		elif not d.cart:
			result += "\nVolte com uma charrete amanhã para ganhar mais."
	else:
		result += "\nTreino • apenas o recorde pessoal conta."
	return result
