extends Node

const TITLES = ["Manhã de Cedro","À luz do lar","Ecos de Âmbar","Velas ao vento","Neve na janela","Correio ao pôr do sol","Luar sobre o rio"]
const SONGS = ["vila","casa","gruta","porto","serra","correio","luar"]
var current = -1
var closing=false
var active = 0
var music_volume = 0.65
var ambience_volume = 0.6
var effects_volume = 0.7
var muted = false
var players = []
var streams = []
var ambience = {}
var targets = {}
var step_timer = 0.0
var footsteps = AudioStreamPlayer.new()
var clicks = AudioStreamPlayer.new()
var step_stream
var tick_stream

func _ready():
	for song in SONGS:
		var stream = load("res://audio/"+song+".ogg")
		stream.loop = true
		streams.append(stream)
	for i in 2:
		var player = AudioStreamPlayer.new()
		add_child(player)
		player.volume_linear = 0
		players.append(player)
	for name in ["vento","rio","aves","lareira"]:
		var player = AudioStreamPlayer.new()
		player.stream = load("res://audio/"+name+".ogg")
		player.stream.loop = true
		player.volume_linear = 0
		add_child(player)
		player.play()
		ambience[name] = player
		targets[name] = 0.0
	add_child(footsteps)
	add_child(clicks)
	step_stream = sound(145,.04)
	tick_stream = sound(710,.024)
	var config = ConfigFile.new()
	if not get_parent().test_mode and config.load("user://audio.cfg")==OK:
		music_volume = clampf(float(config.get_value("volume","music",.65)),0,1)
		ambience_volume = clampf(float(config.get_value("volume","ambience",.6)),0,1)
		effects_volume = clampf(float(config.get_value("volume","effects",.7)),0,1)
		muted = bool(config.get_value("volume","muted",false))

func sound(hz,length):
	var wav = AudioStreamWAV.new()
	wav.mix_rate = 22050
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	var data = PackedByteArray()
	data.resize(roundi(length*22050)*2)
	for i in data.size()/2:
		var t=float(i)/22050
		data.encode_s16(i*2,roundi(3300*exp(-t*95)*sin(TAU*(hz*t+90*t*t))))
	wav.data=data
	return wav

func persist():
	var config=ConfigFile.new()
	config.set_value("volume","music",music_volume)
	config.set_value("volume","ambience",ambience_volume)
	config.set_value("volume","effects",effects_volume)
	config.set_value("volume","muted",muted)
	return config.save("user://audio.cfg")

func tick():
	if muted: return
	clicks.stream=tick_stream
	clicks.volume_linear=effects_volume*.4
	clicks.play()

func update(delta,zone,inside,racing,night,moving,pos,dialog):
	if closing: return
	var next = 5 if racing else (1 if inside else [0,2,3,4][zone])
	if night and zone==0 and not inside and not racing: next=6
	if next!=current:
		current=next
		active=1-active
		players[active].stream=streams[next]
		players[active].play()
	for i in 2:
		var volume = music_volume*.48*(.7 if dialog else 1.0) if i==active and not muted else 0.0
		players[i].volume_linear=move_toward(players[i].volume_linear,volume,delta*.36)
		if i!=active and players[i].volume_linear<=0: players[i].stop()
	targets.vento=0.65 if zone==3 else (.28 if zone==1 else .22)
	targets.aves=.45 if zone in [0,2] and not inside and not night else 0.0
	targets.rio=.5 if zone==2 else clampf(1.0-absf(pos.x-569)/230,0,1)*.65 if zone==0 and not inside else 0.0
	targets.lareira=.6 if inside else 0.0
	for name in ambience:
		ambience[name].volume_linear=move_toward(ambience[name].volume_linear,0.0 if muted else targets[name]*ambience_volume,delta*.5)
	step_timer-=delta
	if moving and step_timer<=0 and not muted and not racing:
		footsteps.stream=step_stream
		footsteps.pitch_scale=randf_range(.85,1.1)
		footsteps.volume_linear=effects_volume*.45
		footsteps.play()
		step_timer=.26

func shutdown():
	closing=true
	for player in players+ambience.values()+[footsteps,clicks]:
		player.stop()
		player.stream=null
	streams.clear()
	step_stream=null
	tick_stream=null

func _exit_tree():
	shutdown()
