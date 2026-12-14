extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	var v=load("res://Vila.tscn").instantiate()
	root.add_child(v)
	await process_frame
	var ui=v.presentation
	# Um texto longo precisa estar disponível por inteiro, sem invadir as opções.
	var text="O povo da vila precisa de novas estradas. A assembleia reuniu os moradores para uma decisão.\n".repeat(12)
	v.panel("Conselho",text,[["Escolher A","close"],["Escolher B","close"],["Escolher C","close"],["Escolher D","close"]])
	assert(ui.lines.size()>ui.page_size)
	var pages=0
	var combined=""
	while true:
		combined+=ui.page_text()
		pages+=1
		assert(ui.button(0).position.y>114+(ui.page_size-1)*15)
		ui.reveal()
		if (ui.page+1)*ui.page_size>=ui.lines.size(): break
		ui.next()
	assert(pages>3 and combined.count("assembleia")==12)
	var coins=v.d.coins
	var event=InputEventKey.new()
	event.pressed=true
	event.keycode=KEY_SPACE
	v._unhandled_input(event)
	assert(v.d.coins==coins and not v.title.is_empty())
	# As expressões mudam com o contexto.
	v.d.event=1
	v.near="Nina"
	v.interact()
	assert(ui.person==1 and ui.reaction)
	v.d.pending=true
	v.near="Duque"
	v.interact()
	assert(ui.person==2 and ui.reaction)
	# Cada lugar escolhe a trilha apropriada.
	var score=v.score
	score.update(.1,0,false,false,true,false,Vector2.ZERO,false)
	assert(score.current==6)
	score.update(.1,0,true,false,true,false,Vector2.ZERO,false)
	assert(score.current==1)
	score.update(.1,0,false,true,true,false,Vector2.ZERO,false)
	assert(score.current==5)
	v.choose("close")
	v.journey.travel(1)
	v.journey.route("Veio 1")
	assert(v.tool=="minerar" and v.swing>0)
	v.swing=0
	v.journey.route("Veio 1")
	assert(v.swing==0)
	for zone in 4:
		score.update(.1,zone,false,false,false,false,Vector2.ZERO,false)
		assert(score.current==[0,2,3,4][zone])
	score.update(.1,0,true,false,false,false,Vector2.ZERO,false)
	assert(score.current==1)
	score.update(.1,0,false,true,false,false,Vector2.ZERO,false)
	assert(score.current==5)
	v.d.hen=true
	v.d.cow=true
	v.d.well=true
	v.d.house=3
	for zone in 4:
		v.choose("close")
		v.journey.travel(zone)
		await process_frame
		v.queue_redraw()
		await process_frame
	v.panel("Teste de som","Texto.",[])
	event.keycode=KEY_F8
	v._unhandled_input(event)
	assert(score.muted)
	for i in 20:
		score.update(.1,0,false,false,false,true,Vector2(560,200),false)
	for player in score.players+score.ambience.values():
		assert(is_zero_approx(player.volume_linear))
	v.set_physics_process(false)
	score.shutdown()
	await create_timer(.3).timeout
	print("APRESENTAÇÃO OK")
	quit()
