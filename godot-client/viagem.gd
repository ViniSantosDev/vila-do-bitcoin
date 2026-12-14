extends RefCounted
var root
var g:
	get: return root.get_ref()
var f
var d

func _init(node):
	root=weakref(node)
	f=node.front
	d=node.d
	for z in range(1,4):
		var x=2000+700*z
		for r in [Rect2(x,0,640,82),Rect2(x,298,640,62),Rect2(x,0,46,360),Rect2(x+594,0,46,360)]:
			node.wall(r.get_center(),r.size)
		if z==2:
			for a in [Vector2(110,154),Vector2(435,163)]: node.wall(Vector2(x+a.x,a.y-19),Vector2(80,38))
		if z==3:
			for a in [Vector2(108,162),Vector2(321,147)]: node.wall(Vector2(x+a.x,a.y-19),Vector2(80,38))
		if z==1:
			for r in [Rect2(x+181,80,41,109),Rect2(x+398,176,34,127)]:
				node.wall(r.get_center(),r.size)

func travel(z):
	d.zone=z
	g.enter(false,Vector2(300,248) if z==0 else Vector2(2000+700*z+310,268))
	g.duration=0
	g.save_game()
	g.message(f.REGIONS[z]+" • V para viajar")

func sites():
	var result={}
	for key in f.SPOTS[d.zone]:
		var offset=Vector2.ZERO if not d.zone else Vector2(2000+700*d.zone,0)
		result[key]=f.SPOTS[d.zone][key]+offset
	return result

func panel(name,desc,actions=[]):
	for opt in actions:
		opt[1]=":"+opt[1]
	g.panel(name,desc,actions)

func route(key):
	var n=d.scale
	match key:
		"menu":
			panel("%s   •   %s" % [f.REGIONS[d.zone],f.SEASONS[f.season()]],f.goal()+"\n"+f.bag(),[["Viajar entre reinos","map"],["Comer • usa 1 alimento","eat"],["Álbum e estações","album"],["Construir e decorar","decor"]])
		"map":
			panel("Estradas da vila","Viagem gratuita. Use V para retornar.\nOs preços variam de um reino para outro.",[["Vila • curral, banco e conselho","go0"],["Gruta de Âmbar • mineração","go1"],["Porto Livre • capitã e pesca","go2"],["Serra da Prata • prefeita e forja","go3"]])
		"go0","go1","go2","go3":
			travel(int(key.right(1)))
		"album":
			panel("Diário das fronteiras",f.SEASONS[f.season()]+" • dia %d/4\n" % (1+(d.day-1)%4)+f.season_note()+"\n\nPeixes %d/3 • prêmio de 100 sats\n" % d.album.size()+", ".join(d.album)+"\n\n"+f.goal())
		"decor":
			if g.town.room>=0:
				g.message("Só é possível decorar sua casa e o terreno da vila.")
				return
			if d.zone:
				g.message("Volte à vila para construir.")
				return
			var options=[["Poltrona","chair"],["Vaso","plant"],["Estante","shelf"]] if g.inside else [["Cerca","fence"],["Floreira","flowers"],["Lampião","lamp"]]
			options.append(["Recolher peça próxima","remove"])
			panel("Oficina livre • %d minérios" % d.ore,"Uma peça custa 1 minério. Ela fica aos seus pés.\nDecorações não bloqueiam o caminho.",options)
		"chair","plant","shelf","fence","flowers","lamp","remove":
			g.message(f.furnish(key,g.hero.position))
			g.save_game()
		"Curral":
			var stock=[]
			if not d.hen: stock.append(["Galinha • %d moedas" % (6*n),"hen"])
			if not d.cow: stock.append(["Vaca • %d moedas" % (18*n),"cow"])
			if not d.fed: stock.append(["Alimentar • 1 trigo ou %d moedas" % (2*n),"feed"])
			stock.append(["Vender produtos extras","Mercado"])
			panel("Curral • "+("alimentado" if d.fed else "sem ração"),"Uma ração para todos. Galinha produz 2 ovos e vaca produz 1 leite por noite alimentada.",stock)
		"Pescar":
			panel("Remanso","Quando o marcador passar pela faixa verde, aperte E. Cada tentativa custa 1 energia.\nEsc encerra a tentativa.",[["Lançar a linha","cast"]])
		"cast":
			var result=f.cast()
			g.message(result)
			g.save_game()
		"Banco":
			panel("Banco da Coroa","Carteira %d sats • Banco %d sats\n" % [d.sats,d.bank]+("O banco congelou os fundos por hoje." if d.bank_locked else "O banco controla o saldo depositado. Uma crise pode impedir saques. Valores fictícios."),[["Depositar 100 sats","deposit"],["Retirar 100 sats","withdraw"]])
		"Veio 1","Veio 2","Veio 3":
			route("ore"+str(key.right(1).to_int()-1))
		"Forja":
			panel("Forja • %d minérios" % d.ore,"Melhorias aumentam a extração. O poço irriga a horta, mesmo na seca.",[["Picareta +1 • %d minérios" % (4+4*d.pick),"pick"],["Construir poço • 8 minérios","well"]])
		"Mercado":
			var prices=[]
			for i in 4:
				prices.append("%s %d" % [f.LABELS[i],f.VALUES[d.zone][i]*n])
			panel("Mercado • "+f.REGIONS[d.zone],"Preço por unidade\n"+"  •  ".join(prices)+"\n"+f.bag(),[["Vender os quatro produtos • +%d" % f.market(),"market"]])
		"Capitã":
			panel("Capitã • Porto Livre","Vê aquela luz? Ontem meu irmão entrou na baía guiado por ela. Obrigada." if d.port else "“O farol apagou. Precisamos de metal para a torre e de comida para os marinheiros.”",[["Entregar 2 ovos e 2 minérios","port"]] if not d.port else [])
		"Prefeita":
			panel("Prefeita • Serra da Prata","Tem sopa no fogão e lugar à mesa. A serra está com você." if d.peak else "“A neve fechou o passo. Ajude a alimentar as famílias e terá nosso voto.”",[["Entregar 2 peixes e 1 leite","peak"]] if not d.peak else [])
		"Conselho":
			if not d.port or not d.peak or d.charter:
				panel("Conselho da vila",f.goal())
			else:
				panel("O destino da vila","Decisão permanente. Independência rejeita os decretos de cobrança. A Coroa oferece subsídio e preserva seus poderes.",[["Proclamar independência","Vila livre"],["Aceitar o subsídio do rei","Coroa"]])
		_:
			var ore_before=d.ore
			var result=f.act(key)
			if key in ["ore0","ore1","ore2"] and d.ore>ore_before:
				g.tool="minerar"
				g.swing=.64
				g.facing=Vector2.LEFT if g.hero.position.x>sites()["Veio "+str(int(key.right(1))+1)].x else Vector2.RIGHT
			if key in ["Vila livre","Coroa"]:
				panel(key,result)
			else:
				g.message(result)
			g.save_game()
