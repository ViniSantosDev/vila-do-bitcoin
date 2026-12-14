# Demonstração visual. Use --write-movie visita.avi --fixed-fps 30 e -- --test.
extends SceneTree

func _initialize():
	run.call_deferred()

func wait(seconds):
	await create_timer(seconds).timeout

func run():
	var v=load("res://Vila.tscn").instantiate()
	root.add_child(v)
	v.presentation.quiet=true
	v.d.hen=true
	v.d.cow=true
	v.d.well=false
	v.d.event=2
	await wait(.6)
	Input.action_press("ui_down")
	await wait(.7)
	Input.action_release("ui_down")
	v.hero.position=v.plot(0)
	v.find_near()
	v.interact()
	await wait(1)
	v.choose("trigo")
	await wait(.45)
	v.interact()
	await wait(.8)
	v.enter(false,Vector2(479,278))
	Input.action_press("ui_right")
	await wait(1.4)
	Input.action_release("ui_right")
	v.hero.position=v.journey.sites()["Pescar"]
	v.journey.route("cast")
	await wait(1.5)
	v.front.reel()
	v.d.event=2
	v.hero.position=v.npc(1)-Vector2(26,0)
	await wait(.5)
	v.find_near()
	v.interact()
	await wait(2.5)
	v.choose("close")
	v.d.event=1
	v.interact()
	await wait(2)
	v.choose("close")
	v.journey.travel(1)
	Input.action_press("ui_left")
	await wait(.8)
	Input.action_release("ui_left")
	v.hero.position=v.journey.sites()["Veio 2"]-Vector2(24,0)
	await wait(.6)
	v.find_near()
	v.interact()
	await wait(1.3)
	v.journey.travel(2)
	v.hero.position=v.journey.sites()["Capitã"]
	v.find_near()
	v.interact()
	await wait(2.2)
	v.choose("close")
	v.journey.travel(3)
	Input.action_press("ui_right")
	await wait(.6)
	Input.action_release("ui_right")
	v.hero.position=v.journey.sites()["Prefeita"]
	v.find_near()
	v.interact()
	await wait(2.2)
	v.choose("close")
	v.journey.travel(0)
	v.d.hour=20
	v.enter(false,Vector2(480,278))
	await wait(3.2)
	v.enter(true,Vector2(1600,257))
	await wait(1.7)
	v.exit_game()
