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
	if g.d.zone:
		region()
	elif g.inside:
		cabin()
		furniture(g.d.decor)
	else:
		village()
		if not g.race.active:
			countryside()
			village_detail()
	if g.race.active:
		course()
	elif not g.inside and not g.d.zone:
		cart(Vector2(325,309),false)
		label(363,302,"C • Correio")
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

func critter(x,y,cow):
	var hop=round(2*sin(g.t*4+x))
	box(x-10,y,20,4,"405734")
	for dx in [-6,4]:
		box(x+dx,y-6,3,7,"543c32" if cow else "ec993a")
	if cow:
		box(x-16,y-19,29,16,"fff3d4")
		box(x-12,y-18,9,10,"704532")
		box(x+10,y-24+hop,14,15,"f5e1b5")
		box(x+15,y-20+hop,3,3,"362333")
		box(x+13,y-13+hop,13,6,"e99b83")
		box(x+10,y-28+hop,4,5,"f9e09d")
	else:
		box(x-8,y-14,17,10,"fff7cc")
		box(x+4,y-21+hop,9,12,"fff4d3")
		box(x+6,y-24+hop,5,4,"ec5331")
		box(x+8,y-18+hop,2,2,"4c3228")
		box(x+12,y-16+hop,5,3,"e99337")

func furniture(items):
	for item in items:
		var x=item.at.x
		var y=item.at.y
		match item.kind:
			"lamp":
				box(x-2,y-35,4,35,"532c37")
				g.draw_circle(Vector2(x,y-39),22,Color("ffdf6e55"))
				box(x-6,y-45,12,13,"ffde72")
				box(x-9,y-48,18,4,"864032")
			"plant","flowers":
				box(x-8,y-9,16,10,"b75839")
				for j in [-6,0,6]:
					box(x+j,y-20,3,12,"438348")
					box(x+j-2,y-24,7,7,"ffb653" if j else "f97589")
			"fence":
				for j in [-12,10]: box(x+j,y-21,5,22,"824732")
				for j in [-16,-7]: box(x-13,y+j,28,4,"d29554")
			"shelf":
				box(x-15,y-33,30,34,"623533")
				for j in 4: box(x-11+j*6,y-26,5,18,["ef8556","ffce6a","59ae91","97a9e1"][j])
			"chair":
				box(x-13,y-24,26,25,"653040")
				box(x-10,y-21,20,15,"b54057")
				box(x-10,y-11,20,7,"f47864")

func countryside():
	var day=g.d.day
	var season=g.front.season()
	if season==3:
		box(0,0,1120,660,"b9daf444")
	elif season==2:
		box(0,0,1120,660,"da88381f")
	if season in [1,2,3]:
		for i in 90:
			box(fmod(47*i+g.t*12,1120),fmod(i*73+g.t*29,660),3,3,["ffffff","ffedab96","f59435","fffafa"][season])
	for j in range(65,174,15):
		box(j,318,4,18,"894430")
	box(63,323,110,6,"da9947")
	box(63,380,110,5,"dc9a52")
	if g.d.hen: critter(85+sin(g.t)*8,359,false)
	if g.d.cow: critter(131+cos(g.t)*9,363,true)
	label(114,310,"Curral")
	for i in 6:
		box(486+i*9,192,8,34,"925031")
		box(486+i*9,194,7,29,"d6a660")
	label(496,184,"Pesca")
	for p in [Vector2(691,190),Vector2(720,530)]:
		box(p.x-26,p.y-23,52,25,"89553a")
		box(p.x-29,p.y-33,58,14,"2e6b74")
		for j in range(4): box(p.x-23+j*14,p.y-33,7,14,"ffdc93")
	label(691,148,"Banco")
	label(720,488,"Conselho")
	if g.d.well:
		box(190,332,24,16,"796459")
		box(194,328,16,9,"4ab5cb")
	if g.d.charter:
		box(754,470,3,59,"583242")
		box(757,470,30,21,"37917a" if g.d.charter=="Vila livre" else "a33845")
	furniture(g.d.sheds)

func region():
	var z=g.d.zone
	var x=2000+700*z
	var snow=z==3
	box(x,0,640,360,["","201d35","347a98","809ec1"][z])
	if z==1:
		box(x+30,65,580,255,"464057")
		for i in 95:
			box(x+30+(i*107)%565,75+(i*71)%225,10,4,"595068")
		for i in 29:
			for y in [69,318]:
				var a=x+16+i*22
				box(a,y-27-i%4*6,24,38,"302741")
				box(a+3,y-29-i%4*6,14,9,"61506d")
		for p in [Vector2(181,79),Vector2(398,175)]:
			for j in 6:
				box(x+p.x,p.y+j*19,38,22,"251f37")
				box(x+p.x+4,p.y+j*19,29,15,"6b596f")
		for j in 3:
			var p=g.front.SPOTS[1]["Veio "+str(j+1)]
			box(x+p.x-22,p.y-15,44,20,"2b2638")
			if not j in g.d.mined:
				g.draw_circle(Vector2(x+p.x,p.y-12),29,Color("ffa63227"))
				for i in range(3):
					box(x+p.x-15+i*12,p.y-24+i%2*6,10,23,"d46727")
					box(x+p.x-14+i*12,p.y-28+i%2*6,5,20,"ffcf4f")
	else:
		for i in 100:
			box(x+fmod(41*i+g.t*16,640),i*23%360,14,2,"d2ecfd94")
		box(x+27,73,586,238,"e7cb87" if not snow else "b3cfe3")
		box(x+34,78,572,226,"8ebf66" if not snow else "e1eef0")
		for i in 14:
			tree(x+48+i*41,89)
			if snow: box(x+34+i*41,20,28,11,"f5faff")
		if snow:
			for i in 100: box(x+i*37%640,fmod(i*17+g.t*38,360),3,3,"ffffff")
		else:
			for i in 18:
				box(x+468+i*9,213,8,54,"ad6a37")
				box(x+468+i*9,218,7,44,"dfaa5a")
			box(x+68,268,302,16,"e7c388")
	if z==1: cave_detail(x)
	if z==2: port_scene(x)
	if z==3: snow_scene(x)
	for key in g.front.SPOTS[z]:
		var p=g.front.SPOTS[z][key]+Vector2(x,0)
		if key=="Capitã" or key=="Prefeita": person(p,"37569d" if z==2 else "c75a48",false)
		if key=="Mercado":
			box(p.x-35,p.y-27,70,30,"78413a")
			for j in 8: box(p.x-36+j*9,p.y-41,9,20,"cb4543" if j%2 else "ffde99")
		if key=="Forja":
			box(p.x-22,p.y-32,44,32,"291f31")
			box(p.x-13,p.y-21,26,18,"e15331")
			box(p.x-9,p.y-14+sin(g.t*12)*2,18,9,"ffda57")
		label(p.x,p.y-46 if not key.begins_with("Veio") else p.y-34,key)

func village_detail():
	# A trilha de pedras liga a horta à estrada principal.
	for k in range(6):
		box(258+k%2*9,299+k*7,11,5,"c79962")
		box(260+k%2*9,299+k*7,8,2,"f7dc95")
	for p in [Vector2(185,205),Vector2(423,232),Vector2(492,311),Vector2(637,246),Vector2(870,234),Vector2(458,539)]:
		box(p.x-3,p.y-32,6,33,"664033")
		box(p.x-6,p.y-39,12,13,"ebac52")
		box(p.x-4,p.y-37,8,8,"fff3a0")
		box(p.x-8,p.y-42,16,4,"5d3440")
		if g.d.hour>=16:
			for j in range(4):
				g.draw_circle(p+Vector2(0,-33),13+j*9,Color("ffcb5025"))
	for i in 27:
		var x=50+(i*127)%990
		var y=105+(i*83)%456
		if abs(x-566)<62 or abs(y-278)<38 or abs(x-300)<100: continue
		box(x,y,3,5,"428d51")
		box(x-3,y-4,9,5,"fff6cd")
		box(x-1,y-5,5,6,"ffb23a")
	for i in 5:
		var x=536+fmod(g.t*12+i*16,61)
		var y=169+sin(g.t*2+i)*16
		box(x,y,7,4,"246e8c")
		box(x-3,y-1,3,6,"246e8c")

func lodge(x,y,snow):
	box(x-43,y-3,93,9,"6e9caa" if snow else "659544")
	box(x-40,y-47,80,49,"74443e")
	for j in 6:
		box(x-38,y-44+j*7,76,6,"b46b48" if snow else "edbc70")
	box(x-9,y-26,18,28,"583437")
	box(x+3,y-13,4,3,"ffe397")
	for dx in [-30,17]:
		box(x+dx-2,y-26,19,20,"6e3638")
		box(x+dx,y-24,15,13,"ffcf7e")
		box(x+dx+6,y-24,3,13,"b36e41")
	for j in 5:
		var w=45-j*7
		box(x-w,y-44-j*7,2*w,9,"724253")
		box(x-w+1,y-47-j*7,2*w-2,9,"6597b3" if snow else "ca4941")
		box(x-w+1,y-47-j*7,2*w-2,4,"f4fbff" if snow else "ef8350")
	if snow:
		for i in 3: box(x+sin(g.t+i)*7,y-80-fmod(g.t*11+i*7,20),6,6,"fffbfab8")

func port_scene(x):
	for j in 32:
		box(x+77+j*13,212+sin(j*0.2)*23,10,5,"d7b678")
	for j in range(5):
		box(x+34+j*124,276,39,8,"d0b679")
	for p in [Vector2(110,154),Vector2(435,163)]: lodge(x+p.x,p.y,false)
	# Veleiro atracado no cais.
	var bob=round(sin(g.t*2)*2)
	box(x+546,237+bob,68,9,"623947")
	box(x+553,246+bob,53,6,"bc6b3d")
	box(x+577,171+bob,4,72,"66333c")
	for j in range(8):
		box(x+575-j*3,181+j*6+bob,3+j*3,6,"fff3c8")
		box(x+582,193+j*5+bob,3+j*2,5,"fab258")
	box(x+578,167+bob,17,8,"da4145")
	for i in 4:
		var a=x+200+i*56
		box(a,243,4,20,"754438")
		box(a-6,239,16,9,"da673b")
		box(a-2,238,7,8,"fff5d7")
	for i in range(16):
		var a=x+155+i*13
		var b=104+sin(i*0.19)*12
		box(a,b,13,2,"683846")
		box(a,b+2,9,9,["fdba4e","f55e43","fcf5cf"][i%3])

func snow_scene(x):
	lodge(x+108,162,true)
	lodge(x+321,147,true)
	for i in range(9):
		var a=x+93+i*54
		var b=234+sin(i*0.71)*18
		box(a,b,21,5,"b7cedc")
		box(a+32,b+4,12,4,"b7cedc")
	for a in [x+64,x+204,x+414,x+572]:
		tree(a,295)
		for i in 3:
			box(a-21+4*i,258-i*14,41-8*i,6,"fffefe")
	for j in 8:
		box(x+237+j*23,186,4,21,"784c40")
		box(x+234+j*23,192,25,6,"b07961")
		box(x+234+j*23,190,25,3,"fffafa")
	for j in 3:
		g.draw_circle(Vector2(x+366,272),29-6*j,Color("ffa14435"))
	box(x+353,276,25,6,"78423b")
	box(x+359,257,15,18,"f17c28")
	box(x+363,254+4*sin(g.t*8),7,20,"ffdf5e")

func cave_detail(x):
	for i in 21:
		box(x+61+25*i,273,9,27,"8d5b46")
	for y in [277,293]:
		box(x+54,y,525,4,"211e32")
		box(x+54,y,525,2,"a79b9d")
	for j in range(11):
		var a=x+60+j*50
		for k in range(3):
			box(a+k*5,75,5,17-5*k,"302535")
	for j in range(6):
		var a=x+55+87*j
		var b=217+sin(j*4)*33
		box(a,b,5,16,"836468")
		box(a-6,b-3,18,5,"aa56ba")
		box(a-3,b-7,12,6,"f5a6dd")
