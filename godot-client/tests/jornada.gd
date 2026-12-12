extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	var v = load("res://Vila.tscn").instantiate()
	root.add_child(v)
	await physics_frame
	await physics_frame
	# Verifica o bloqueio do rio e a passagem na ponte.
	v.hero.position = Vector2(500,200)
	assert(v.hero.test_move(v.hero.global_transform,Vector2(150,0)))
	v.hero.position = Vector2(500,277)
	assert(not v.hero.test_move(v.hero.global_transform,Vector2(150,0)))
	walk(v,v.plot(0))
	v.interact()
	v.choose("trigo")
	v.interact()
	assert(v.d.beds[0].wet)
	walk(v,v.npc(0))
	v.interact()
	v.choose("trabalho")
	assert(v.d.coins==17)
	walk(v,Vector2(300,231))
	v.interact()
	assert(v.inside)
	walk(v,Vector2(1460,205))
	v.interact()
	v.choose("sleep")
	v.choose("close")
	assert(v.d.day==2 and v.d.energy==6)
	walk(v,Vector2(1600,280))
	v.interact()
	assert(not v.inside)
	walk(v,v.plot(0))
	v.interact()
	assert(v.d.wheat==2)
	walk(v,v.npc(1))
	v.choose("vender")
	if v.d.coins<v.d.rate:
		walk(v,v.npc(0))
		v.choose("trabalho")
		walk(v,v.npc(1))
	v.choose("guardar")
	assert(v.d.sats==100)
	if OS.get_environment("VILA_TEST_SAVE")=="1":
		v.test_mode=false
		v.save_game()
		v.d.sats=0
		v.load_game()
		assert(v.d.sats==100)
		v.test_mode=true
	for i in 6:
		v.d.coins=10000
		v.game.sleep_day(i)
		assert(v.d.pending==(i in [2,4,5]))
		if v.d.pending:
			v.game.act("serviço")
			assert(not v.d.pending)
	for i in 3:
		v.game.act("ampliar")
	for i in 9:
		v.game.act("guardar")
	assert(v.d.trophy)
	await create_timer(0.4).timeout
	print("JORNADA OK")
	v.set_physics_process(false)
	v.score.shutdown()
	await create_timer(.2).timeout
	quit()

func walk(v,pos):
	v.hero.position=pos
	v.find_near()
