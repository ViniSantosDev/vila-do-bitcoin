extends RefCounted
const EMOTIONS=preload("res://art/emocoes.webp")
const PORTRAITS=preload("res://art/retratos.webp")
var root
var g:
	get: return root.get_ref()
var lines=[]
var page=0
var revealed=0.0
var page_size=4
var person=5
var reaction=false
var accent=Color("f4cb7a")
var age=0.0
var quiet=false
var last_tick=0

func _init(node):
	root=weakref(node)

func wrap_lines(text,width=398):
	var out=[]
	for para in text.split("\n"):
		var line=""
		for word in para.split(" "):
			var trial=word if line.is_empty() else line+" "+word
			if ThemeDB.fallback_font.get_string_size(trial,HORIZONTAL_ALIGNMENT_LEFT,-1,13).x>width:
				out.append(line)
				line=word
			else: line=trial
		out.append(line)
	return out

func opened():
	person=5
	for i in 5:
		if ["Bento","Nina","Duque","Capitã","Prefeita"][i] in g.title:
			person=i
	if g.title.begins_with("Forja"): person=0
	if g.title.begins_with("Banco"): person=2
	reaction=(person==0 and g.d.energy<=1) or (person==1 and g.d.event==1) or (person==2 and g.d.pending) or (person==3 and g.d.port) or (person==4 and not g.d.peak) or (person==5 and g.d.trophy)
	accent=Color(["dba15e","ef8770","c8a6e6","87bfd6","e7b4ca","8bd5bd"][person])
	lines=wrap_lines(g.body)
	page=0
	revealed=0
	age=0
	last_tick=0
	page_size=maxi(1,floori((button(0).position.y-121)/15))
	if quiet: revealed=100000

func button(i):
	return Rect2(188,306-(g.choices.size()-i)*23,414,21)

func page_text():
	return "\n".join(lines.slice(page*page_size,mini(lines.size(),(page+1)*page_size)))

func reveal():
	revealed=page_text().length()

func next():
	if revealed<page_text().length():
		reveal()
	elif (page+1)*page_size<lines.size():
		page+=1
		last_tick=0
		revealed=0 if not quiet else 100000
	return true

func back():
	page=maxi(0,page-1)
	reveal()

func advance(delta):
	age+=delta
	if not g.title.is_empty():
		revealed+=delta*48
		if int(revealed)/3>last_tick and revealed<page_text().length() and not quiet:
			g.score.tick()
			last_tick=int(revealed)/3

func box(r,color):
	g.hud.draw_rect(r,Color(color))

func words(x,y,text,size=13,color="fff0ce"):
	g.text_at(x,y,text,size,color)

func frame():
	box(Rect2(0,0,640,360),"061d27aa")
	box(Rect2(19,68,604,248),"090f1dbb")
	box(Rect2(16,64,606,250),"d2a661")
	box(Rect2(18,66,602,246),"483849")
	box(Rect2(21,69,596,242),"142e3a")
	box(Rect2(23,71,592,238),"203e49")
	box(Rect2(25,73,151,234),"102b36")
	# Arabescos nos cantos e linha de separação.
	for p in [Vector2(20,68),Vector2(614,68),Vector2(20,304),Vector2(614,304)]:
		g.hud.draw_circle(p,3,Color("fff1ba"))
	box(Rect2(181,77,1,224),"57706a")
	var bob=0 if quiet else sin(age*2.4)*1.4
	var size=192
	var src=Rect2((person%3)*size,floori(person/3.0)*size,size,size)
	# O retrato reage depois das primeiras palavras.
	var expressive=reaction and (quiet or age>.32 or page>0)
	var center=Vector2(100,167)
	for i in 6:
		g.hud.draw_circle(center,68-i*9,Color(accent,.055))
	for i in 12:
		var phase=i*TAU/12
		var point=center+Vector2(cos(phase)*66,sin(phase)*70)
		g.hud.draw_circle(point,1.4 if quiet else 1.4+.7*sin(age*3+i),accent)
	if expressive and not quiet:
		bob-=4*sin(PI*clampf((age-.32)/.24,0,1))
	g.hud.draw_texture_rect_region(EMOTIONS if expressive else PORTRAITS,Rect2(31,97+bob,139,139),src)
	box(Rect2(31,240,139,2),"b29867")
	words(40,263,["BENTO","NINA","O DUQUE","CAPITÃ","PREFEITA","VIAJANTE"][person],15,accent.to_html(false))
	words(40,282,["Mãos que constroem","A feira é de todos","Em nome da Coroa","Além do horizonte","Voz da montanha","Sua história começa"][person],10,"c3d1c8")
	var head=g.title
	while ThemeDB.fallback_font.get_string_size(head,HORIZONTAL_ALIGNMENT_LEFT,-1,17).x>403:
		head=head.left(-2)
	if head!=g.title: head+="…"
	words(191,94,head,17,accent.to_html(false))
	var msg=page_text().left(int(revealed))
	g.hud.draw_multiline_string(ThemeDB.fallback_font,Vector2(191,114),msg,HORIZONTAL_ALIGNMENT_LEFT,404,13,-1,Color("f5edcf"))
	if lines.size()>page_size:
		words(191,button(0).position.y-6,"Espaço • texto seguinte   PgUp • voltar    %d/%d" % [page+1,ceili(float(lines.size())/page_size)],10,"b7cdc7")
	for i in g.choices.size():
		var r=button(i)
		box(r,"e9c37d" if i==g.cursor else "2c5059")
		box(Rect2(r.position,r.size-Vector2(0,18)),"fff2b0" if i==g.cursor else "47716e")
		var txt=g.choices[i][0]
		var fs=12 if ThemeDB.fallback_font.get_string_size(txt,HORIZONTAL_ALIGNMENT_LEFT,-1,13).x>385 else 13
		words(r.position.x+10,r.position.y+15,("› " if i==g.cursor else "  ")+txt,fs,"243b41" if i==g.cursor else "f1e8c8")
