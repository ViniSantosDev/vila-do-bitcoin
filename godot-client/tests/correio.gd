extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	var v = load("res://Vila.tscn").instantiate()
	root.add_child(v)
	await physics_frame
	v.set_physics_process(false)
	var r = v.race
	var d = v.d
	assert(r.can_earn(d))
	for track in 3:
		v.choose("rota"+str(track))
		v.choose("largar")
		assert(r.active)
		r.paused = true
		r.update(2.0,v.hero.position)
		assert(r.countdown==3)
		r.paused = false
		var status = ""
		# Condução em oito direções, com desvios em torno das casas e árvores.
		var detours = [{4:[Vector2(1019,339),Vector2(1006,487)]}, {2:[Vector2(274,554)],4:[Vector2(507,515),Vector2(507,335)]}, {4:[Vector2(1019,339),Vector2(1005,495)],6:[Vector2(641,395)],5:[Vector2(828,542),Vector2(683,546)]}][track]
		for frame in 2700:
			var target = r.target()
			var via = detours.get(r.index,[])
			if via.size():
				target = via[0]
				if v.hero.position.distance_to(target)<7:
					via.pop_front()
			if r.countdown<=0:
				var angle = snappedf(v.hero.position.direction_to(target).angle(),PI/4)
				var step = Vector2.RIGHT.rotated(angle)*r.speed(v.hero.position)/60
				v.hero.move_and_collide(step)
			status = r.update(1.0/60,v.hero.position)
			if not r.active:
				break
		print(track, " ", status, " ", r.elapsed, " ", v.hero.position, " ",r.index)
		assert(status=="finish")
		var coins = d.coins
		var result = r.finish(d)
		print(result)
		assert(d.coins>coins)
		assert(d.ghosts[track].size()>10)
		assert(r.elapsed<=r.TRACKS[track][1])
		coins = d.coins
		r.finish(d)
		assert(d.coins==coins)
		v.game.sleep_day(0)
		if track==0:
			assert(not r.can_earn(d))
			r.buy(d)
			assert(r.can_earn(d))
	assert(r.level(d)==3)
	v.game.sleep_day(2)
	assert(r.expired(d))
	assert(not r.can_earn(d))
	r.buy(d)
	assert(r.can_earn(d))
	r.start(0)
	r.countdown=0
	assert(r.update(80,r.START)=="timeout")
	assert(r.speed(r.MUD[0])<r.speed(r.START))
	await create_timer(.4).timeout
	print("CORREIO OK")
	v.set_physics_process(false)
	v.score.shutdown()
	await create_timer(.2).timeout
	quit()
