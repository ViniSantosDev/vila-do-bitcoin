extends Node2D

const Economy = preload("res://economia.gd")
const Art = preload("res://arte.gd")
const SAVE = "user://jornada.save"
const PEOPLE = ["Bento","Nina","Duque"]
const COLORS = ["a35937","c44b49","765195"]
const TREES = [Vector2(100,270),Vector2(155,215),Vector2(200,115),Vector2(408,174),Vector2(440,334),Vector2(477,378),Vector2(146,424),Vector2(700,339),Vector2(950,229),Vector2(754,485),Vector2(200,520),Vector2(980,470)]
@onready var hero = $Morador
@onready var cam = $Morador/Camera2D
var race = preload("res://rotas.gd").new()
var game = Economy.new()
var d = game.data
var front
var journey
var inside = false
var hud = Control.new()
var t = 0.0
var facing = Vector2.DOWN
var near = ""
var slot = 0
var title = ""
var body = ""
var choices = []
var cursor = 0
var toast = ""
var duration = 0.0
var swing = 0.0
var tool = ""
var audio = AudioStreamPlayer.new()
var stock=StaticBody2D.new()
var town=preload("res://bairros.gd").new()
var art = Art.new()
var presentation
var score
var scene_age=0.0
var test_mode = "--test" in OS.get_cmdline_user_args()

func wall(pos, size, parent = null):
	var shape = CollisionShape2D.new()
	shape.shape = RectangleShape2D.new()
	shape.shape.size = size
	if parent == null:
		parent = StaticBody2D.new()
		parent.position = pos
		add_child(parent)
	parent.add_child(shape)

func _ready():
	get_tree().auto_accept_quit=false
	stock.position=Vector2(1471,279)
	add_child(stock)
	wall(stock.position,Vector2(106,31),stock)
	wall(Vector2.ZERO,Vector2(14,9),hero)
	for r in [Rect2(0,0,1120,55),Rect2(0,606,1120,54),Rect2(0,0,48,660),Rect2(1072,0,48,660),Rect2(240,132,120,79),Rect2(335,460,120,68),Rect2(740,145,120,63),Rect2(841,388,120,67),Rect2(1390,64,420,48),Rect2(1390,297,420,35),Rect2(1390,80,25,222),Rect2(1785,80,25,222),Rect2(1430,120,62,68),Rect2(1660,125,89,48),Rect2(1540,186,105,39)]:
		wall(r.get_center(),r.size)
	wall(Vector2(1743,272),Vector2(51,24))
	for y in range(0,660,10):
		if y>=240 and y<310: continue
		wall(Vector2(569+art.bend(y),y+5),Vector2(86,10))
	for tree in TREES:
		wall(tree,Vector2(24,15))
	hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	$Interface.add_child(hud)
	hud.draw.connect(draw_hud)
	front=preload("res://fronteiras.gd").new(d)
	journey=preload("res://viagem.gd").new(self)
	enter(false,Vector2(300,248))
	if not test_mode:
		load_game()
	add_child(audio)
	d.merge(race.defaults())
	town.update(d,0)
	art.init(self)
	score=preload("res://trilha.gd").new()
	add_child(score)
	presentation=preload("res://apresentacao.gd").new(self)
	if not test_mode:
		var prefs=ConfigFile.new()
		if prefs.load("user://texto.cfg")==OK: presentation.quiet=prefs.get_value("text","instant",false)
	find_near()

func enter(room, pos, shop=-1):
	town.room=shop if room else -1
	stock.collision_layer=1 if town.room in [0,1] else 0
	inside = room
	hero.position = pos
	cam.limit_left = 1280 if room else 0
	cam.limit_right = 1920 if room else 1120
	cam.limit_top = 0
	cam.limit_bottom = 360 if room else 660
	if d.zone:
		cam.limit_left=2000+700*d.zone
		cam.limit_right=cam.limit_left+640
		cam.limit_bottom=360
	cam.reset_smoothing()
	cam.force_update_scroll()
	scene_age=0

func exit_game():
	save_game()
	set_physics_process(false)
	score.shutdown()
	audio.stop()
	audio.stream=null
	await get_tree().create_timer(.2).timeout
	get_tree().quit()

func save_game():
	if test_mode:
		return
	var file = FileAccess.open(SAVE+".tmp",FileAccess.WRITE)
	if file:
		file.store_var([d,inside,hero.position,town.room])
		file.close()
		if DirAccess.rename_absolute(ProjectSettings.globalize_path(SAVE+".tmp"),ProjectSettings.globalize_path(SAVE)) == OK:
			return
	message("Falha ao salvar. Confira o espaço em disco.")

func load_game():
	if not FileAccess.file_exists(SAVE):
		return
	var file = FileAccess.open(SAVE,FileAccess.READ)
	if file:
		var saved = file.get_var()
		if saved is Array and saved.size() in [3,4] and saved[0] is Dictionary and saved[0].has_all(["day","house","energy","beds","coins","sats"]) and saved[2] is Vector2:
			d.merge(saved[0],true)
			var pos=saved[2]
			if not saved[1] and not d.zone and (pos.y<245 or pos.y>305):
				var river=569+art.bend(pos.y)
				if abs(pos.x-river)<53: pos.x=river+(-54 if pos.x<river else 54)
			enter(saved[1],pos,clampi(saved[3],-1,2) if saved.size()==4 else -1)

func _notification(what):
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and is_node_ready() and race.active and title.is_empty():
		race.paused = true
		panel("Pausa","A janela perdeu o foco.",[["Continuar","close"]])
	if what == NOTIFICATION_WM_CLOSE_REQUEST and is_node_ready():
		exit_game()

func plot(i):
	return Vector2(214+(i%3)*54,365+floori(i/3.0)*46)

func npc(i):
	return town.location(i)

func find_near():
	var sites = {"Entrar":Vector2(300,207),"Correio":Vector2(325,309)}
	if d.zone:
		sites=journey.sites()
	elif town.room>=0:
		sites=town.sites(self)
	elif inside:
		sites = {"Sair":Vector2(1600,289),"Dormir":Vector2(1461,189),"Reformar":Vector2(1700,175),"Diário":Vector2(1590,226)}
	else:
		sites.merge(journey.sites())
		for i in 3:
			sites[town.ROOMS[i]]=town.DOORS[i]
			if not town.indoors(i): sites[PEOPLE[i]] = npc(i)
		for i in 6:
			sites[str(i)] = plot(i)
	near = ""
	var best = 41.0
	for key in sites:
		var dist = sites[key].distance_to(hero.position)
		if dist<best:
			best = dist
			near = key
	if near.is_valid_int():
		slot = int(near)
		near = "Canteiro"

func _physics_process(delta):
	t += delta
	scene_age+=delta
	if presentation:
		presentation.advance(delta)
		score.update(delta,d.zone,inside,race.active,d.hour>=17,hero.velocity.length()>5,hero.position,not title.is_empty())
		audio.volume_linear=0.0 if score.muted else score.effects_volume
	if title.is_empty(): town.update(d,delta)
	duration -= delta
	swing -= delta
	var axis = Vector2.ZERO
	if front.fishing:
		front.clock+=delta
		if front.clock>6:
			message(front.reel())
	if not front.fishing and title.is_empty() and (not race.active or race.countdown<=0):
		axis = Input.get_vector("ui_left","ui_right","ui_up","ui_down")
		axis += Vector2(int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A)),int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W)))
	if axis.length()>0:
		facing = axis.normalized()
	hero.velocity = axis.normalized()*(180 if Input.is_key_pressed(KEY_SHIFT) else 105)
	if race.active:
		hero.velocity = axis.normalized()*race.speed(hero.position)
	hero.move_and_slide()
	if race.active:
		match race.update(delta,hero.position):
			"check": chime(760)
			"timeout": race_result("Tempo esgotado. A carga voltou para a oficina.")
			"finish":
				var result = race.finish(d)
				race_result(result)
	find_near()
	queue_redraw()
	hud.queue_redraw()

func chime(freq):
	var wav = AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = 22050
	var samples = PackedByteArray()
	samples.resize(8820)
	for i in 4410:
		var amp = 3200.0 * (1-i/4410.0)
		samples.encode_s16(i*2,int(amp*sin(TAU*freq*i/22050.0)))
	wav.data = samples
	audio.stream = wav
	audio.play()

func garage():
	var status = "Primeira entrega com charrete emprestada."
	var options = []
	if d.cart:
		status = "Licença até o dia %d. Imposto no dia %d." % [d.due-1,d.due]
		if race.expired(d):
			status = "Licença vencida. Treinos continuam gratuitos."
			options.append(["Renovar por 3 dias • %d moedas" % race.tax(d),"comprar"])
	elif d.rides:
		status = "Charrete própria • imposto de %d a cada 3 dias." % race.tax(d)
		options.append(["Comprar charrete • %d moedas" % race.price(d),"comprar"])
	var mode = "Entrega paga" if race.can_earn(d) else "Treino"
	for i in race.level(d):
		var best = "%.2f s" % (d.best[i]/1000.0) if d.best[i] else "sem tempo"
		options.append(["%s    •    %s" % [race.TRACKS[i][0],best],"rota"+str(i)])
	panel("Correio   •   Reputação %d" % d.rep,status+"\n"+mode+" • 1 prêmio/dia. Rotas novas em 3 e 6.",options)

func race_result(result):
	hero.position = race.START
	cam.reset_smoothing()
	save_game()
	panel("Correio   •   "+race.TRACKS[race.track][0],result,[["Correr de novo","largar"],["Ver rotas e recordes","garagem"]])

func message(text):
	toast = text
	duration = 3.0

func panel(heading, text, buttons=[]):
	chime(440)
	title = heading
	body = text
	choices = buttons + [["Voltar","close"]]
	cursor = 0
	if presentation: presentation.opened()

func diary():
	panel("Mochila   •   %d XP" % d.xp,
		"Enxada, regador e foice automáticos\n%d sementes   •   %d trigo   •   %d abóboras\n%d moedas   •   %d sats   •   100 sats = %d moedas\n%s\n%s" % [d.seeds,d.wheat,d.pumpkin,d.coins,d.sats,d.rate,
		"Guardião da vila" if d.trophy else "Meta: Solar + 1.000 sats. Saldos fictícios.",game.note()],
		[["Som e apresentação","settings"],["Mapa e controles","help"],["Salvar e sair","quit"]])

func interact():
	if near in front.SPOTS[d.zone] and not inside:
		journey.route(near)
		return
	if near in town.ROOMS:
		var index=town.ROOMS.find(near)
		enter(true,Vector2(1600,266),index)
		message(near+" • R mostra a rotina dos moradores")
		return
	if near in town.DESKS:
		town.read_book(self)
		return
	match near:
		"Banco de espera":
			panel("Esperar aqui?","O relógio avança até o próximo turno. A espera não recupera energia.",[["Esperar até %dh" % town.HOURS[town.period(d.hour)+1],"wait"]] if d.hour<18 else [])
		"Correio": garage()
		"Entrar": enter(true,Vector2(1600,257))
		"Sair": enter(false,town.DOORS[town.room]+Vector2(0,25) if town.room>=0 else Vector2(300,240))
		"Diário": diary()
		"Reformar":
			if d.house<3:
				panel("Bancada de obras","Cada reforma dá +2 de energia por dia e aumenta o imposto sobre a casa.",[["Construir %s • %d moedas" % [game.HOMES[d.house+1],game.upgrade()],"ampliar"]])
			else:
				panel("Solar","Sua casa chegou ao nível máximo.")
		"Dormir":
			panel("Encerrar o dia?", "Plantas regadas crescem durante a noite. A energia volta ao máximo.\n"+(game.note() if d.pending else ""),[["Dormir até amanhã","sleep"]])
		"Bento":
			panel("Bento   •   Carpintaria","Essa tábua pode esperar. Vá descansar, que eu termino o armário." if d.energy<=1 else "Segura essa ponta pra mim? A última cadeira da encomenda ainda está sem pé.",[["Correio e provas de charrete","garagem"],["Trabalhar   −2 energia   +%d moedas" % (5*d.scale),"trabalho"]])
		"Nina":
			panel("Nina   •   Feira do rio",("Remarquei o trigo duas vezes hoje. Como é que eu explico isso pra freguesia?" if d.event==1 else "Separei um canto da banca pra sua colheita.")+"\nTrigo %d   •   Abóbora %d   •   100 sats = %d moedas\nA cotação fictícia muda diariamente. Pode cair." % [3*d.scale,5*d.scale,d.rate], [
				["Vender a colheita   +%d moedas" % game.sale(),"vender"],["Comprar semente   −%d" % d.scale,"semente"],["Guardar 100 sats   −%d" % d.rate,"guardar"],["Trocar 100 sats   +%d" % d.rate,"trocar"]])
		"Duque":
			panel("Duque   •   Decreto real",("A Coroa quer a parte dela. Em moedas ou no seu tempo." if d.pending else "Pode guardar a bolsa. Hoje o selo fica na gaveta.")+"\n"+game.note(),[["Pagar %d moedas" % game.cost(),"pagar"],["Serviço comunitário   −2 energia","serviço"]] if d.pending else [])
		"Canteiro":
			var bed = d.beds[slot]
			if bed==null:
				panel("Canteiro %d   •   %d sementes" % [slot+1,d.seeds],"Plantar, regar ou colher custa 1 energia. Use E outra vez para regar após o plantio.",[["Trigo   •   1 noite   •   rende 2","trigo"],["Abóbora   •   2 noites   •   rende 3","abóbora"]])
			elif bed.left==0:
				do_action("colher")
			elif bed.wet:
				message("Regado • %d noite(s) até colher." % bed.left)
			else:
				do_action("regar")
		_: message("Aproxime-se para interagir. M abre o mapa.")

func do_action(action):
	var old_energy = d.energy
	var old_bed=d.beds[slot]
	message(game.act(action,slot))
	if old_energy>d.energy:
		if action=="colher" and front.season()==2:
			d["wheat" if old_bed.wheat else "pumpkin"]+=1
			message("Outono • +1 alimento extra")
		if action in ["trigo","abóbora"]:
			if front.season()==1: d.beds[slot].wet=false
			if d.well: d.beds[slot].wet=true
			message("Solo regado." if d.beds[slot].wet else "Regue antes de dormir.")
	chime(660 if action!="regar" else 520)
	if old_energy>d.energy:
		tool = action
		swing = 0.64 if tool=="regar" else 0.42
	save_game()

func audio_menu():
	panel("Som e apresentação","Música %d%%   Ambiente %d%%   Efeitos %d%%\nF8 silencia tudo. F9 abre este menu.\nTexto instantâneo: %s" % [score.music_volume*100,score.ambience_volume*100,score.effects_volume*100,"sim" if presentation.quiet else "não"],[
		["Música • alternar volume","music"],["Ambiente • alternar volume","ambient"],["Efeitos • alternar volume","effects"],["Texto instantâneo • alternar","instant"]])

func choose(action):
	title = ""
	if action.begins_with(":"):
		journey.route(action.substr(1))
		return
	match action:
		"wait":
			if d.hour<18:
				d.hour=town.HOURS[town.period(d.hour)+1]
				town.update(d,0)
				save_game()
				message("O relógio marcou %dh • R para localizar os moradores" % d.hour)
		"settings": audio_menu()
		"music","ambient","effects","instant":
			if action=="instant":
				presentation.quiet=not presentation.quiet
				var prefs=ConfigFile.new()
				prefs.set_value("text","instant",presentation.quiet)
				if not test_mode: prefs.save("user://texto.cfg")
			else:
				var property={"music":"music_volume","ambient":"ambience_volume","effects":"effects_volume"}[action]
				score.set(property,0.0 if score.get(property)>=0.99 else minf(1,score.get(property)+.25))
				if not test_mode: score.persist()
			audio_menu()
		"garagem": garage()
		"comprar":
			var result = race.buy(d)
			save_game()
			panel("Oficina",result,[["Ver rotas","garagem"]])
		"rota0","rota1","rota2":
			race.track = int(action.right(1))
			var gold = race.TRACKS[race.track][1]
			panel(race.TRACKS[race.track][0],"Passe pelos arcos dourados na ordem. Siga a seta.\nVerde dá impulso, lama reduz velocidade.\nOuro até %.1f s • Prata até %.1f s • Limite %.1f s\nSombra azul = recorde. Esc pausa ou abandona." % [gold,gold*1.4,gold*2],[["Largar","largar"]])
		"largar":
			race.start(race.track)
			enter(false,race.START)
			duration = 0
		"abandonar":
			race.active = false
			race_result("Entrega cancelada. Nenhum custo.")
		"close": race.paused = false
		"quit":
			exit_game()
		"help":
			panel("Guia da vila","WASD ou setas • Shift corre • E interage • C correio\nV fronteiras • I mochila • M guia • R rotinas • Esc volta\n\nOeste • curral   |   Norte • casa   |   Rio • pesca\nSul • horta e oficina de Bento\nLeste • feira e banco   |   Sul da feira • conselho\nSudeste • duque e impostos")
		"sleep":
			game.sleep_day()
			var overnight=front.dawn()
			enter(true,Vector2(1464,205))
			panel("Dia %d   •   %s" % [d.day,game.EVENTS[d.event]],d.last+game.note()+"\n"+overnight+"\n"+front.season_note())
			save_game()
		_: do_action(action)

func _unhandled_input(e):
	if not title.is_empty() and e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT:
		for i in choices.size():
			if button(i).has_point(get_viewport().get_mouse_position()):
				choose(choices[i][1])
				break
		return
	if not e is InputEventKey or not e.pressed or e.echo:
		return
	if e.keycode==KEY_F8:
		score.muted=not score.muted
		if not test_mode: score.persist()
		message("Som desligado" if score.muted else "Som ligado")
		return
	if e.keycode==KEY_F9 and not front.fishing:
		if race.active: race.paused=true
		audio_menu()
		return
	if front.fishing:
		if e.keycode in [KEY_E,KEY_SPACE]:
			message(front.reel())
			save_game()
		elif e.keycode==KEY_ESCAPE:
			front.fishing=false
		return
	if not title.is_empty():
		match e.keycode:
			KEY_SPACE,KEY_PAGEDOWN: presentation.next()
			KEY_PAGEUP: presentation.back()
			KEY_ESCAPE,KEY_I: choose("close")
			KEY_UP,KEY_W:
				cursor = posmod(cursor-1,choices.size())
				score.tick()
			KEY_DOWN,KEY_S:
				cursor = (cursor+1)%choices.size()
				score.tick()
			KEY_E,KEY_ENTER: choose(choices[cursor][1])
		return
	if race.active:
		if e.keycode==KEY_ESCAPE:
			race.paused = true
			panel("Pausa","A entrega está suspensa.",[["Continuar","close"],["Abandonar entrega","abandonar"]])
		return
	match e.keycode:
		KEY_V: journey.route("menu")
		KEY_C:
			if not inside and not d.zone: garage()
		KEY_E,KEY_SPACE: interact()
		KEY_I,KEY_ESCAPE: diary()
		KEY_R: town.agenda(self)
		KEY_M: choose("help")

func _draw():
	art.paint()

func text_at(x,y,text,size=13,color="fff1ce"):
	hud.draw_string(ThemeDB.fallback_font,Vector2(x,y),text,HORIZONTAL_ALIGNMENT_LEFT,-1,size,Color(color))

func button(i):
	return presentation.button(i)

func draw_hud():
	var ink = Color("14323ced")
	art.lighting()
	hud.draw_rect(Rect2(10,9,620,30),ink)
	hud.draw_rect(Rect2(10,38,620,2),Color("c49b5a"))
	text_at(21,29,"DIA %02d   %02d:00     %s    •    Energia %d/%d" % [d.day,d.hour,game.HOMES[d.house],d.energy,game.capacity()])
	text_at(432,29,"%d moedas    %d sats" % [d.coins,d.sats],14,"ffce68")
	var hint = "WASD mover   Shift correr   E ação   C correio   I mochila   V viagens   R rotinas"
	if d.day==1 and d.xp==0 and not inside and not d.zone:
		hint = "V • Fronteiras    C • Corrida    WASD • Mover    E • Ação    R • Rotinas"
	if near!="":
		hint = "[E]  "+near+"       [I]  Mochila       [V]  Viagens"
	if duration>0:
		hint = toast
	hud.draw_rect(Rect2(10,324,620,27),ink)
	text_at(22,343,hint)
	if race.active:
		hud.draw_rect(Rect2(10,9,620,30),ink)
		text_at(20,29,"%s   •   %d/%d   •   %.2f s" % [race.TRACKS[race.track][0],race.index+1,race.TRACKS[race.track][2].size(),race.elapsed],15)
		text_at(483,29,"Limite %.0f s" % (race.TRACKS[race.track][1]*2),14,"ffce68")
		hud.draw_rect(Rect2(10,324,620,27),ink)
		text_at(22,343,"WASD / setas    •    Esc pausa    •    "+("Impulso!" if race.boost>0 else "Atravesse o arco dourado"))
		if race.countdown>0:
			hud.draw_rect(Rect2(275,202,90,48),ink)
			text_at(309,239,str(ceili(race.countdown)),36,"ffce68")
	elif d.pending:
		hud.draw_rect(Rect2(453,44,177,22),Color("923d37"))
		text_at(462,60,"Decreto • "+game.EVENTS[d.event],12)
	if not race.active:
		hud.draw_rect(Rect2(10,42,256,21),ink)
		text_at(16,57,"%s  •  %s  •  Fome %d/3" % [town.ROOMS[town.room] if town.room>=0 else front.REGIONS[d.zone],front.SEASONS[front.season()],3-d.hunger],11)
	if front.fishing:
		hud.draw_rect(Rect2(110,236,420,76),ink)
		text_at(130,257,"Pesca  •  E na faixa verde     %.1f s" % (6-front.clock))
		hud.draw_rect(Rect2(130,270,380,17),Color("745969"))
		hud.draw_rect(Rect2(130+380*(front.mark-front.width()),270,760*front.width(),17),Color("68c990"))
		hud.draw_rect(Rect2(128+380*front.pointer(),266,4,25),Color.WHITE)
	if title.is_empty():
		return
	presentation.frame()
