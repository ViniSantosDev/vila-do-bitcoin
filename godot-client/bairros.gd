extends RefCounted

const ROOMS=["Carpintaria","Feira do rio","Salão da Coroa"]
const DOORS=[Vector2(395,536),Vector2(800,216),Vector2(901,463)]
const DESKS=["Livro de obras","Caderno de preços","Registro de tributos"]
const HOURS=[6,10,14,18]
const STOPS=[
	["Correio","horta","pátio da oficina","Carpintaria"],
	["feira","ponte leste","Banco","Feira do rio"],
	["Conselho","estrada real","ponte leste","Salão da Coroa"]
]
# Cada percurso começa na porta e pode ser percorrido nos dois sentidos.
const PATHS=[
	[Vector2(395,536),Vector2(468,548),Vector2(469,444),Vector2(390,426),Vector2(332,392),Vector2(325,337)],
	[Vector2(800,216),Vector2(752,234),Vector2(712,218),Vector2(690,256),Vector2(648,277)],
	[Vector2(901,463),Vector2(823,499),Vector2(794,523),Vector2(770,393),Vector2(758,298),Vector2(667,298)]
]
const DEST=[[5,4,3,0],[1,4,2,0],[2,3,5,0]]
var curves=[]
var offsets=[0.0,0.0,0.0]
var moving=[false,false,false]
var room=-1
var day=0

func _init():
	for route in PATHS:
		var curve=Curve2D.new()
		for p in route: curve.add_point(p)
		curves.append(curve)

func period(hour):
	return clampi(int((hour-6)/4.0),0,3)

func update(d,delta):
	for i in 3:
		var index=DEST[i][period(d.hour)]
		var target=curves[i].get_closest_offset(PATHS[i][index])
		if day!=d.day: offsets[i]=target
		offsets[i]=move_toward(offsets[i],target,delta*[49,57,43][i])
		moving[i]=offsets[i]!=target
	day=d.day

func indoors(i):
	return offsets[i]==0 and not moving[i]

func location(i):
	return curves[i].sample_baked(offsets[i])

func agenda(g):
	var time=period(g.d.hour)
	var lines=[]
	for i in 3:
		var line=g.PEOPLE[i]+" • "+("a caminho de " if moving[i] else "")+STOPS[i][time]
		if time<3: line+="   /   %dh • %s" % [HOURS[time+1],STOPS[i][time+1]]
		lines.append(line)
	lines.append("Às 18h todos voltam para dentro. A hora avança com as tarefas.")
	g.panel("Rotina dos moradores", "\n".join(lines))

func sites(g):
	var points={"Sair":Vector2(1600,289), "Banco de espera":Vector2(1460,190)}
	points[DESKS[room]]=Vector2(1590,226)
	if indoors(room): points[g.PEOPLE[room]]=Vector2(1700,201)
	return points

func read_book(g):
	var d=g.d
	var pages=[
		"Próxima reforma • %d moedas.\nTenho %d. Faltam %d.\nA obra aumenta a energia diária e o imposto." % [g.game.upgrade(),d.coins,maxi(0,g.game.upgrade()-d.coins)] if d.house<3 else "Solar concluído. A casa chegou ao nível máximo.",
		"Minha colheita • %d moedas.\n100 sats custam %d moedas hoje.\nCom a venda e o dinheiro na bolsa, posso comprar %d lotes de 100 sats. Cotação fictícia." % [g.game.sale(),d.rate,int((d.coins+g.game.sale())/d.rate)],
		g.game.note()+"\n"+("Cobrança em aberto • %d moedas ou 2 de energia." % g.game.cost() if d.pending else "Nenhuma cobrança pendente.")
	]
	g.panel(DESKS[room],pages[room])
