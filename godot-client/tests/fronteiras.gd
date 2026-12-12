extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	var v=load("res://Vila.tscn").instantiate()
	root.add_child(v)
	await physics_frame
	await physics_frame
	var f=v.front
	var d=v.d
	for z in 4:
		v.journey.travel(z)
		for key in v.journey.sites():
			v.hero.position=v.journey.sites()[key]
			v.find_near()
			assert(v.near==key)
	v.journey.travel(0)
	f.act("hen")
	f.act("feed")
	assert(d.fed)
	v.journey.travel(1)
	for i in 3:
		f.act("ore"+str(i))
	assert(d.ore==4)
	f.act("ore0")
	assert(d.ore==4)
	v.journey.travel(0)
	v.choose("sleep")
	v.choose("close")
	assert(d.eggs==2 and not d.fed and d.mined.is_empty())
	v.journey.travel(2)
	v.choose(":port")
	assert(d.port and d.eggs==0 and d.ore==2)
	assert(not d.peak)
	f.act("Vila livre")
	assert(not d.charter)
	v.journey.travel(0)
	v.game.act("trabalho")
	f.act("cow")
	f.act("feed")
	assert(d.cow and d.fed)
	v.choose("sleep")
	v.choose("close")
	assert(d.milk==1)
	v.journey.travel(2)
	for i in 3:
		f.cast()
		f.species=i
		f.clock=f.mark/(0.75+i*0.23)
		f.reel()
	assert(d.fish==3 and d.album.size()==3 and d.sats==100)
	f.cast()
	f.clock=6.1
	f.reel()
	assert(d.fish==3)
	v.journey.travel(3)
	assert(f.market()>10*d.scale)
	f.act("peak")
	assert(d.peak and d.milk==0 and d.fish==1)
	v.journey.travel(0)
	var alt=load("res://fronteiras.gd").new(d.duplicate(true))
	alt.act("Coroa")
	var old=alt.d.coins
	alt.dawn()
	assert(alt.d.coins>old)
	f.act("Vila livre")
	f.act("Coroa")
	assert(d.charter=="Vila livre")
	f.act("deposit")
	assert(d.bank==100 and d.sats==0)
	for i in 2:
		v.game.sleep_day(2)
		f.dawn()
	assert(d.day==5 and d.bank_locked and not d.pending and f.season()==1)
	f.act("withdraw")
	assert(d.bank==100)
	v.game.sleep_day(0)
	f.dawn()
	f.act("withdraw")
	assert(d.sats==100)
	assert(d.hunger==0)
	f.act("eat")
	assert(d.hunger==3)
	f.furnish("lamp",Vector2(222,222))
	assert(d.sheds.size()==1)
	f.furnish("remove",Vector2(222,222))
	assert(d.sheds.is_empty())
	for i in 10:
		v.game.sleep_day(i%6)
		f.dawn()
	assert(f.season()==3)
	await create_timer(.5).timeout
	print("FRONTEIRAS OK")
	v.set_physics_process(false)
	v.score.shutdown()
	await create_timer(.2).timeout
	quit()
