# Visita guiada para --write-movie passeio.avi --fixed-fps 30 -- --test
extends SceneTree

func _initialize():
	run.call_deferred()

func wait(seconds):
	await create_timer(seconds).timeout

func run():
	var v=load("res://Vila.tscn").instantiate()
	root.add_child(v)
	v.presentation.quiet=true
	await wait(.6)
	Input.action_press("ui_right")
	await wait(2.4)
	Input.action_release("ui_right")
	v.d.hour=10
	await wait(2.3)
	v.town.agenda(v)
	await wait(2.2)
	v.choose("close")
	v.enter(false,Vector2(395,565))
	await wait(.9)
	v.interact()
	await wait(.8)
	Input.action_press("ui_up")
	await wait(.31)
	Input.action_release("ui_up")
	v.interact()
	await wait(2.1)
	v.choose("close")
	v.enter(false,Vector2(762,279))
	v.d.hour=14
	await wait(2.3)
	v.d.hour=18
	await wait(2.8)
	for i in [1,2,0]:
		v.enter(false,v.town.DOORS[i]+Vector2(0,25))
		await wait(.85)
		v.interact()
		await wait(.9)
		Input.action_press("ui_right")
		await wait(.91)
		Input.action_release("ui_right")
		Input.action_press("ui_up")
		await wait(.43)
		Input.action_release("ui_up")
		await wait(.5)
		if i==1:
			v.interact()
			await wait(2)
			v.choose("close")
	v.exit_game()
