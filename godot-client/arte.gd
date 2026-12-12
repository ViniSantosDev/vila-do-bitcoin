extends RefCounted
var root
var g:
	get: return root.get_ref()
var flecks = []

func init(node):
	root = weakref(node)
	var rng = RandomNumberGenerator.new()
	rng.seed = 247
	for i in 2600:
		flecks.append(Vector2(rng.randi_range(0,1120),rng.randi_range(0,660)))

func box(x,y,w,h,c):
	g.draw_rect(Rect2(round(x),round(y),w,h),Color(c))

func label(x,y,s):
	var w = ceil(ThemeDB.fallback_font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,12).x/2)
	box(x-w-5,y-13,w*2+10,17,"203143eb")
	g.draw_string(ThemeDB.fallback_font,Vector2(x-w,y),s,HORIZONTAL_ALIGNMENT_LEFT,-1,12,Color("ffedba"))

func tree(x,y):
	box(x-21,y-6,44,12,"52763e")
	box(x-6,y-30,12,32,"694733")
	for i in 3:
		var w=27-6*i
		var a=y-35-14*i
		box(x-w,a,2*w,21,"205748")
		box(x-w+3,a-5,2*w-6,21,"327555")
		box(x-w+5,a-7,w,17,"479657")
		box(x-w+7,a-8,w-3,5,"7cbb5d")
		box(x+w-12,a+3,6,9,"2a694e")

func house(x,y,roof,name,n):
	box(x-69,y-8,144,20,"587c42")
	box(x-60,y-66,120,66,"70463a")
	box(x-55,y-57,110,50,"ffe0a3")
	for i in 4:
		box(x-55,y-50+i*12,110,2,"e9b57b")
	box(x-14,y-39,28,41,"55323a")
	box(x-10,y-36,20,36,"975637")
	box(x+4,y-20,4,4,"f9c947")
	for dx in [-46,24]:
		box(x+dx,y-42,22,24,"663d32")
		box(x+dx+3,y-39,16,18,"ffd768")
		box(x+dx+9,y-39,3,18,"a65d3b")
		box(x+dx,y-31,22,3,"a65d3b")
		box(x+dx-2,y-18,26,4,"935039")
	box(x+34,y-99,14,34,"734137")
	for i in 4:
		box(x+38+sin(g.t+i)*6,y-103-fmod(g.t*10+9*i,37),7,7,"fffbe6a0")
	for i in 6:
		var w=69-i*5
		var a=y-60-i*7
		box(x-w,a,2*w,11,"67333a")
		box(x-w+2,a-2,2*w-4,9,roof)
		box(x-w+2,a-2,2*w-4,2,"ffda9c66")
		for j in range(6,2*w-5,14):
			box(x-w+j,a,2,6,"451e302e")
	for i in n:
		box(x-29+i*23,y-81,13,14,"5d3334")
		box(x-26+i*23,y-78,7,8,"ffd36a")
	label(x,y-67,name)

func person(p,color,moving,look=Vector2.DOWN):
	var x=p.x
	var y=p.y
	var step=round(sin(g.t*18)*3) if moving else 0
	box(x-11,y-3,22,7,"16252d55")
	for k in [-1,1]:
		box(x+k*4-3,y-9+k*step,6,10,"352636")
	y-=abs(step)
	box(x-10,y-21,20,15,"382436")
	box(x-8,y-20,16,12,color)
	box(x-8,y-12,16,3,"633b32")
	box(x-2,y-12,4,3,"ffdc70")
	for k in [-1,1]:
		box(x+k*10-2,y-17-k*step,4,7,"ffc893")
	box(x-10,y-35,20,15,"402436")
	if look.y> -0.9:
		box(x-8+look.x*2,y-31,16,10,"ffbf89")
		for dx in [-4,3]:
			box(x+dx+look.x*4,y-29,2,4,"352033")
	box(x-9,y-40,18,8,color)
	box(x-13,y-34,26,4,color)
	box(x-8,y-39,13,2,"ffffff66")
	box(x-9,y-36,18,2,"ffd17e")

func cabin():
	box(1280,0,640,360,"101b29")
	box(1398,62,404,245,"563746")
	for j in 15:
		box(1414,86+j*14,372,13,["b8754c","c08351"][j%2])
		for i in 5:
			box(1425+i*74+24*(j%2),86+j*14,2,13,"915539")
	box(1414,75,372,38,"8e4b39")
	box(1515,234,171,54,"8e3841")
	box(1520,239,161,44,"dc7653")
	box(1524,243,153,36,"933c44")
	box(1430,122,62,67,"533340")
	box(1435,126,52,55,"e7ae65")
	box(1441,130,40,14,"fff2cd")
	box(1435,147,52,30,"477197")
	box(1435,151,52,5,"88c4c4")
	for p in [Vector2(1660,125),Vector2(1540,186)]:
		box(p.x,p.y,89,40,"673535")
		box(p.x,p.y,89,30,"df9850")
		box(p.x+25,p.y+6,23,17,"ffe9b7")
	for i in range(1+g.d.house):
		box(1510+i*50,80,34,26,"543636")
		box(1514+i*50,83,26,19,"94d7e1")
		box(1525+i*50,83,4,19,"794039")
	label(1460,118,"Cama")
	label(1704,120,"Reformas")
	label(1590,180,"Diário")
	label(1600,300,"Saída")

func village():
	box(0,0,1120,660,"94bd58")
	for i in flecks.size():
		var p=flecks[i]
		box(p.x,p.y,4,2,["80ae50","a8cf63","7fae56"][i%3])
		if i%27==0:
			box(p.x,p.y-4,4,5,"518949")
			box(p.x-1,p.y-5,5,3,"fff0ad" if i%2 else "f9a586")
	for r in [Rect2(65,253,970,51),Rect2(276,190,48,84),Rect2(373,275,47,210),Rect2(777,185,44,112),Rect2(966,280,40,241),Rect2(866,477,123,44)]:
		box(r.position.x,r.position.y,r.size.x,r.size.y,"dfb66e")
	for i in 80:
		box(80+(i*41)%930,256+(i*13)%43,6,3,"cc985e")
	box(519,0,100,660,"edcf83")
	box(526,0,86,660,"56c1b8")
	box(532,0,74,660,"409fb1")
	for i in 72:
		box(536+(i*37)%58,fmod(i*17+g.t*14,660),12,2,"a3e5d8")
	for i in 14:
		box(513+i*8,244,8,70,"713c32")
		box(514+i*8,246,7,65,"d99351")
		box(515+i*8,249,2,56,"f1b665")
	for y in [242,312]:
		box(513,y,112,5,"713c32")
		for x in [514,564,615]:
			box(x,y-6,9,12,"693735")
			box(x,y-7,9,4,"e5ad61")
	for i in range(18,1120,40):
		if abs(i-570)>52:
			tree(i,56)
			tree(i,651)
	for i in range(80,650,42):
		tree(23,i)
		tree(1092,i)
	for p in g.TREES:
		tree(p.x,p.y)
	house(300,211,"bc4b39",g.game.HOMES[g.d.house],g.d.house)
	house(395,528,"428083","Oficina",0)
	house(800,208,"b67432","Feira",0)
	house(901,455,"725487","Coroa",0)
	if g.d.trophy:
		box(255,92,4,50,"673333")
		box(259,92,31,20,"ffd363")
	for k in 10:
		box(740+12*k,153,12,21,"ffefb3" if k%2 else "ce5345")
	for i in 6:
		var p=g.plot(i)
		var bed=g.d.beds[i]
		box(p.x-25,p.y-20,50,40,"805336")
		for j in 3:
			box(p.x-22,p.y-16+j*12,44,9,"603d32" if bed!=null and bed.wet else "bc7843")
		if bed!=null:
			for k in [-1,0,1]:
				box(p.x+k*13-2,p.y-8,4,18,"43803c")
				box(p.x+k*13-6,p.y-10,12,7,"9cca41")
				if bed.left==0:
					box(p.x+k*13-5,p.y-17,10,14,"ffdf53" if bed.wheat else "fa8324")
			if bed.left and not bed.wet:
				box(p.x+14,p.y-18,6,9,"71d6ff")
		if g.near=="Canteiro" and g.slot==i:
			g.draw_rect(Rect2(p-Vector2(25,20),Vector2(50,40)),Color("ffeb8e"),false,2)
	for i in 3:
		if g.race.active: continue
		var p=g.npc(i)
		person(p,g.COLORS[i],abs(g.shift-clampf((g.d.hour-10)/8.0,0,1))>0.01)
		label(p.x,p.y-47,g.PEOPLE[i])
	if g.d.event==0:
		for i in 160:
			box(fmod(i*73+g.t*41,1120),fmod(i*53+g.t*233,660),2,9,"cefcffad")

func paint():
	if g.inside:
		cabin()
	else:
		village()
	if g.race.active:
		course()
	elif not g.inside:
		cart(Vector2(325,309),false)
		label(325,263,"C • Correio")
	var p=g.hero.position
	person(p,"16716c",g.hero.velocity.length()>0,g.facing)
	if g.race.active:
		cart(p,g.hero.velocity.length()>0)
	if g.swing>0:
		var end = p+Vector2(31,-17).rotated(1.7-g.swing*5)
		g.draw_line(p+Vector2(7,-14),end,Color("784632"),4)
		box(end.x-6,end.y-5,12,10,"57cbea" if g.tool=="regar" else "dfd9bc")

func cart(p, moving):
	var x=p.x
	var y=p.y
	var bounce=round(sin(g.t*22)) if moving else 0
	var side=-1 if g.facing.x<0 else 1
	# Pônei com passada alternada e arreios.
	var a=x+side*28
	for k in [-1,1]:
		box(a+k*7-2,y-11,4,12+k*2*bounce,"522e2a")
	box(a-11,y-21,22,13,"a45939")
	box(a+side*8-5,y-33,10,17,"854634")
	box(a+side*11-7,y-29,14,10,"b86642")
	box(a+side*14-5,y-24,11,6,"f7c499")
	box(a+side*11-1,y-28,3,3,"232335")
	box(a-4,y-23,6,16,"ffca53")
	box(min(x,a),y-11,28,4,"663526")
	box(x-17,y-20+bounce,34,20,"613138")
	box(x-15,y-18+bounce,30,13,"dc8d40")
	box(x-15,y-13+bounce,30,2,"904626")
	for k in [-1,1]:
		var center=Vector2(x+k*12,y)
		g.draw_circle(center,7,Color("3b2730"))
		g.draw_circle(center,5,Color("bd7042"))
		var spoke=Vector2(4,0).rotated(g.t*14 if moving else 0.0)
		g.draw_line(center-spoke,center+spoke,Color("643333"),2)

func course():
	var r=g.race
	var ghost=g.d.ghosts[r.track]
	var index=floori(r.elapsed*10)
	if index+1<ghost.size() and r.countdown<=0:
		var pos=ghost[index].lerp(ghost[index+1],fmod(r.elapsed*10,1.0))
		if pos.distance_to(g.hero.position)>16:
			g.draw_circle(pos,14,Color("a2edffc9"))
			box(pos.x-8,pos.y-18,16,15,"4c8eaac9")
			box(pos.x-12,pos.y-8,24,9,"d9f7ffac")
			label(pos.x,pos.y-26,"Recorde")
	for p in r.MUD:
		g.draw_circle(p,19,Color("795038"))
		box(p.x-11,p.y-8,13,4,"aa7043")
		box(p.x+1,p.y+4,11,4,"543633")
	for p in r.BOOST:
		if not p in r.used:
			g.draw_circle(p,18,Color("19846c"))
			for k in [-5,3]:
				g.draw_polyline(PackedVector2Array([p+Vector2(k-3,-8),p+Vector2(k+3,0),p+Vector2(k-3,8)]),Color("aaff99"),3)
	var p=r.target()
	if g.hero.position.distance_to(p)>85:
		g.draw_arc(p,24,0,TAU,30,Color("fff4ac"),3)
	g.draw_circle(p,25,Color("ffce5966"))
	for k in [-1,1]:
		box(p.x+k*24-2,p.y-31,5,45,"964432")
		box(p.x+k*24-1,p.y-31,2,43,"ffc84d")
	box(p.x-27,p.y-35,54,10,"ffcd43")
	for i in 6:
		box(p.x-25+i*9,p.y-34,4,8,"bc552c")
	label(p.x,p.y-40,str(r.index+1))
	var dir=g.hero.position.direction_to(p)
	var center=g.hero.position+dir*47
	var normal=dir.orthogonal()*8
	g.draw_colored_polygon(PackedVector2Array([center+dir*12,center-dir*7+normal,center-dir*7-normal]),Color("ffef78"))
