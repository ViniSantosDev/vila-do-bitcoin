extends SceneTree

func _initialize():
	run.call_deferred()

func visit(v,pos,key):
	v.hero.position=pos
	v.find_near()
	assert(v.near==key,str([pos,v.near,key]))
	v.interact()

func run():
	var v=load("res://Vila.tscn").instantiate()
	root.add_child(v)
	await physics_frame
	await physics_frame
	v.set_physics_process(false)
	var town=v.town
	for i in 3:
		visit(v,town.DOORS[i]+Vector2(0,12),town.ROOMS[i])
		assert(v.inside and town.room==i)
		visit(v,Vector2(1590,237),town.DESKS[i])
		assert(not v.body.is_empty())
		v.choose("close")
		visit(v,Vector2(1600,280),"Sair")
		assert(v.hero.position==town.DOORS[i]+Vector2(0,25) and town.room==-1)
	# Cada passo dos moradores deve caber nas colisões do mapa.
	for hour in [6,10,14,18]:
		v.d.hour=hour
		for step in 260:
			town.update(v.d,.05)
			for i in 3:
				var transform=Transform2D(0,v.npc(i))
				assert(not v.hero.test_move(transform,Vector2.ZERO,null,.08,true),str([i,v.npc(i)]))
		for i in 3:
			assert(not town.moving[i])
			assert(town.indoors(i)==(hour==18))
			if hour<18:
				visit(v,v.npc(i),v.PEOPLE[i])
				v.choose("close")
	for i in 3:
		visit(v,town.DOORS[i]+Vector2(0,12),town.ROOMS[i])
		visit(v,Vector2(1700,206),v.PEOPLE[i])
		v.choose("close")
		v.enter(false,Vector2(300,248))
	v.d.day+=1
	v.d.hour=6
	town.update(v.d,0)
	assert(not town.indoors(0))
	visit(v,town.DOORS[0]+Vector2(0,12),town.ROOMS[0])
	visit(v,Vector2(1460,200),"Banco de espera")
	v.choose("wait")
	assert(v.d.hour==10 and town.moving[0])
	if OS.get_environment("VILA_TEST_SAVE")=="1":
		v.test_mode=false
		v.save_game()
		v.enter(false,Vector2(300,240))
		v.load_game()
		assert(v.inside and town.room==0)
		var file=FileAccess.open(v.SAVE,FileAccess.WRITE)
		file.store_var([v.d,true,Vector2(1600,280)])
		file.close()
		v.load_game()
		assert(v.inside and town.room==-1)
		v.test_mode=true
	v.journey.travel(2)
	assert(not v.inside and town.room==-1)
	print("BAIRROS OK")
	v.exit_game()
