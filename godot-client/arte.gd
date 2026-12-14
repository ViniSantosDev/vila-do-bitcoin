extends RefCounted
var root
var g:
	get: return root.get_ref()
var flecks = []
const LAMPS = [Vector2(185,205),Vector2(423,232),Vector2(492,311),Vector2(637,246),Vector2(870,234),Vector2(458,539)]
var glow=GradientTexture2D.new()

func init(node):
	root = weakref(node)
	build_roads()
	glow.gradient=Gradient.new()
	glow.gradient.offsets=PackedFloat32Array([0,.35,1])
	glow.gradient.colors=PackedColorArray([Color.WHITE,Color(1,1,1,.48),Color(1,1,1,0)])
	glow.fill=GradientTexture2D.FILL_RADIAL
	glow.fill_from=Vector2(.5,.5)
	glow.fill_to=Vector2(1,.5)
	glow.width=128
	glow.height=128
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

const INTERIOR = preload("res://art/interior.webp")
const FOREST = preload("res://art/bosque.webp")
const PEOPLE = preload("res://art/moradores.webp")
const ACTIONS = preload("res://art/acoes.webp")
const STEPS = preload("res://art/passos.webp")
const PROPS = preload("res://art/objetos.webp")

func sprite(sheet, index, columns, p, size, flip=false, tint=Color.WHITE):
	var w=sheet.get_width()/columns
	var src=Rect2((index%columns)*w,floori(float(index)/columns)*w,w,w)
	var dst=Rect2((p-Vector2(size.x/2,size.y)).round(),size)
	if flip: dst.size.x*=-1
	g.draw_texture_rect_region(sheet,dst,src,tint)

func prop(i,x,y,size,flip=false):
	sprite(PROPS,i,4,Vector2(x,y),Vector2.ONE*size,flip)

func tree(x,y):
	var pine=g.d.zone==3 or int(x+y)%3==0
	var width=78 if pine else 94
	var tint=Color.WHITE
	var p=g.hero.position
	if p.y<y+3 and p.y>y-98 and abs(p.x-x)<47: tint.a=.62
	if g.d.zone==3 or g.front.season()==3: tint=Color(0.86,1,1.25,tint.a)
	elif g.front.season()==2: tint=Color(1.35,0.86,0.65,tint.a)
	sprite(FOREST,5 if pine else 4,3,Vector2(x,y+10),Vector2(width,96),false,tint)

func house(x,y,index,name,n):
	var width=150+n*5
	sprite(FOREST,index,3,Vector2(x,y+15),Vector2(width,133+n*5))
	if index==0:
		for k in 4:
			var age=fmod(g.t*0.43+k*0.25,1.0)
			g.draw_circle(Vector2(x-40+sin(age*6+g.t)*5,y-95-age*28),2+age*5,Color(1,0.94,0.82,0.44*(1-age)))
		for j in n:
			prop(0,x-53+18*j,y+11,21)
	if not name.is_empty() and g.hero.position.distance_to(Vector2(x,y))<100:
		label(x,y-84,name)

func person(p,index,moving,look=Vector2.DOWN):
	var hero=index==5
	var step=g.t*(15 if hero and g.hero.velocity.length()>110 else 10)
	var hop=abs(sin(step*PI/2))*3 if moving else int(sin(g.t*2.5+index)>0.65)
	box(p.x-11,p.y-3,22,6,"21212c55")
	box(p.x-8,p.y-2,16,4,"19152844")
	if hero:
		var row=1 if abs(look.x)>0.45 else (2 if look.y<0 else 0)
		var frame=int(step)%4 if moving else 0
		if g.front.fishing:
			var cast=mini(3,int(g.front.clock*8))
			sprite(ACTIONS,8+cast,4,p+Vector2(8,6-hop),Vector2(64,64))
			if cast==3:
				var hook=p+Vector2(29,1-hop)
				g.draw_arc(hook,6+fmod(g.t*8,8),0,TAU,20,Color("dbffff9e"),1)
			return
		if g.swing>0 and g.tool in ["regar","minerar"]:
			var phase=clampf(1-g.swing/0.64,0,1)
			var water=g.tool=="regar"
			var side=-1 if look.x<0 else 1
			var action_frame=mini(3,int(phase*4))
			sprite(ACTIONS,action_frame+(4 if water else 0),4,p+Vector2(4*side,6),Vector2(62,62),side<0)
			var elapsed=phase-(.51 if water else .75)
			if elapsed>0:
				for j in 9:
					var spark=p+Vector2(side*24+cos(j*4)*elapsed*57,-sin(elapsed*10)*(4+j))
					box(spark.x,spark.y,2,3,"acfaff" if water else "ffd869")
			return
		if g.swing>0:
			frame=1 if g.swing>0.21 else 3
			hop+=sin(g.swing*7)*3
		sprite(STEPS,row*4+frame,4,p+Vector2(0,4-hop),Vector2(54,54),look.x<0)
		if moving and not g.race.active:
			for i in 3:
				var age=fmod(g.t*3+i/3.0,1.0)
				var dust=p-look*(6+age*16)+Vector2((i-1)*5,-age*7)
				g.draw_circle(dust,2.8-age*2,Color(1,0.87,0.59,0.55*(1-age)))
	else:
		var close=p.distance_to(g.hero.position)<62
		if close and not moving:
			var mood=["♫","!","!","★","?"][index]
			if index==1 and g.d.event!=1: mood="♪"
			if index==4 and g.d.peak: mood="★"
			var bubble=p+Vector2(28,-31+sin(g.t*3)*2)
			g.draw_circle(bubble,9,Color("30243c"))
			g.draw_circle(bubble,8,Color("fff1be"))
			g.draw_string(ThemeDB.fallback_font,bubble+Vector2(-4,4),mood,HORIZONTAL_ALIGNMENT_CENTER,8,12,Color("893d38"))
			hop+=maxf(0,sin(g.t*4+index))*2
		sprite(PEOPLE,index,3,p+Vector2(0,2-hop),Vector2(47,47),p.x>g.hero.position.x+12)

func cabin():
	box(1280,0,640,360,"101b29")
	box(1398,62,404,245,"563746")
	for j in 15:
		box(1414,86+j*14,372,13,["b8754c","c08351"][j%2])
		for i in 5:
			box(1425+i*74+24*(j%2),86+j*14,2,13,"915539")
	box(1414,75,372,38,"8e4b39")
	sprite(INTERIOR,2,3,Vector2(1600,287),Vector2(177,88))
	sprite(INTERIOR,0,3,Vector2(1461,191),Vector2(72,86))
	sprite(INTERIOR,1,3,Vector2(1703,173),Vector2(100,70))
	sprite(INTERIOR,3,3,Vector2(1590,225),Vector2(105,64))
	sprite(INTERIOR,5,3,Vector2(1743,287),Vector2(60,68))
	for i in 3:
		var age=fmod(g.t*1.1+i*.33,1.0)
		box(1741+sin(i*3+g.t)*3,262-age*15,2,4,"ffbf42")
	g.draw_circle(Vector2(1744,256),37+sin(g.t*6)*2,Color("ff9b3023"))
	for i in range(1+g.d.house):
		box(1510+i*50,80,34,26,"543636")
		box(1514+i*50,83,26,19,"94d7e1")
		box(1525+i*50,83,4,19,"794039")
	# Janela projeta luz sobre as tábuas.
	for i in 3:
		var x=1510+i*50
		g.draw_colored_polygon(PackedVector2Array([Vector2(x,105),Vector2(x+28,105),Vector2(x+70,260),Vector2(x+8,260)]),Color("fff4bb0b"))
	for x in range(1420,1780,29):
		box(x,284,21,3,"956044")
	for i in range(9):
		var age=fmod(g.t*.19+i*.11,1.0)
		g.draw_circle(Vector2(1518+i*21,155-age*45),1,Color("ffe7ac99"))
	label(1460,118,"Cama")
	label(1704,120,"Reformas")
	label(1590,180,"Diário")
	label(1600,300,"Saída")

func village():
	box(0,0,1120,660,"82ad58")
	for i in flecks.size():
		var p=flecks[i]
		box(p.x,p.y,4,2,["80ae50","a8cf63","7fae56"][i%3])
		if i%27==0:
			box(p.x,p.y-4,4,5,"518949")
			box(p.x-1,p.y-5,5,3,"fff0ad" if i%2 else "f9a586")
	for i in range(1,330):
		var pt=flecks[i]
		prop(0,pt.x,pt.y,10+i%14)
	for layer in 3:
		for road in roads:
			var width=road[1]-layer*5
			g.draw_polyline(road[0],Color(["b29354","d3a665","e3ba76"][layer]),width)
	for stone in stones:
		box(stone.x,stone.y,5,3,"bf9559")
		box(stone.x,stone.y,4,1,"f5d593")
	for y in range(0,660,5):
		var x=569+bend(y)
		box(x-51,y,102,5,"edcf83")
		box(x-43,y,86,5,"56c1b8")
		box(x-37,y,74,5,"409fb1")
	for i in 72:
		var y=fmod(i*17+g.t*14,660)
		box(536+bend(y)+(i*37)%58,y,12,2,"a3e5d8")
	for i in 38:
		for x in [518,618]:
			var y=i*18
			if y<239 or y>325:
				prop(2,x+bend(y)+sin(y)*4,y+14,19+i%9)
				if i%4==0: prop(1,x+bend(y),y+11,30)
	for i in 28:
		var y=12+i*23
		if y>228 and y<333: continue
		var x=bend(y)+(532 if i%2 else 605)
		for k in 4:
			var base=Vector2(x+k*2-3,y)
			var tip=base+Vector2(k*2-3+sin(g.t+i),-8-(i+k)%7)
			g.draw_line(base,tip,Color("346349"),2)
			if k==1: box(tip.x,tip.y-4,3,6,"a75b2c")
		var pad=x+(10+i%7)*(1 if i%2 else -1)
		var bob=y+sin(g.t+i)*2
		box(pad-6,bob,13,6,"226567")
		box(pad-6,bob-2,13,5,"68b859")
		box(pad-4,bob-3,7,2,"a9dc66")
		if i%3==0:
			box(pad-3,bob-6,6,5,"f78fa4")
			box(pad-1,bob-7,3,4,"fff3d9")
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
		prop(1,p.x-17,p.y+15,32)
		prop(0,p.x+19,p.y+12,28)
	house(300,211,0,g.game.HOMES[g.d.house],g.d.house)
	house(395,528,1,"Oficina",0)
	house(800,208,2,"Feira",0)
	house(901,455,3,"Coroa",0)
	if g.d.trophy:
		box(255,92,4,50,"673333")
		box(259,92,31,20,"ffd363")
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
		var door=g.town.DOORS[i]
		var close=door.distance_to(g.hero.position)<82
		if close: label(door.x,door.y+23,"E • "+g.town.ROOMS[i])
		if g.town.indoors(i): continue
		person(p,i,g.town.moving[i])
		label(p.x,p.y-47,g.PEOPLE[i])
	if g.d.event==0:
		for i in 160:
			box(fmod(i*73+g.t*41,1120),fmod(i*53+g.t*233,660),2,9,"cefcffad")

func paint():
	if g.d.zone:
		region()
	elif g.town.room>=0:
		shop(g.town.room)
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
	person(p,5,g.hero.velocity.length()>0,g.facing)
	if g.race.active:
		cart(p,g.hero.velocity.length()>0)
	if g.swing>0 and g.tool not in ["regar","minerar"] and not g.front.fishing:
		var end = p+Vector2(31,-17).rotated(1.7-g.swing*5)
		g.draw_line(p+Vector2(7,-14),end,Color("784632"),4)
		box(end.x-6,end.y-5,12,10,"57cbea" if g.tool=="regar" else "dfd9bc")
		var age=1-g.swing/0.42
		for j in 8:
			box(p.x+cos(j*4)*age*29,p.y-sin(age*PI)*(10+j*3),3,3,"9ffaff" if g.tool=="regar" else "ffda76")
	depth()
	if not g.inside and not g.race.active:
		for i in 24:
			var pt=g.cam.get_screen_center_position()+Vector2(fmod(i*137+g.t*11,660)-330,110*sin(i*36+g.t*0.41))
			g.draw_circle(pt,1.2+sin(g.t*2+i)*0.6,Color("fffab9aa"))

func cart(p, moving):
	var bounce=round(sin(g.t*26)*2) if moving else 0
	var left=g.facing.x<0 and moving
	prop(10,p.x+(-17 if left else 17),p.y+13+bounce,76,left)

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
	prop(9 if cow else 8,x,y+5+int(sin(g.t*4)>0),45 if cow else 26,sin(g.t*0.5)>0)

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
	if g.d.well: prop(5,175,330,50)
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
			if j not in g.d.mined or (g.tool=="minerar" and g.swing>.16 and g.d.mined.back()==j):
				g.draw_circle(Vector2(x+p.x,p.y-12),29,Color("ffa63227"))
				prop(6,x+p.x,p.y+8,53)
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
		if key=="Capitã" or key=="Prefeita": person(p,3 if z==2 else 4,false)
		if key=="Mercado": prop(4,p.x,p.y+10,82)
		if key=="Forja":
			prop(7,p.x,p.y+7,65)
			for i in 5:
				var age=fmod(g.t*0.7+i*0.2,1.0)
				box(p.x+sin(g.t*3+i)*10,p.y-14-age*32,2,2,"ffbf64")
		label(p.x,p.y-(67 if key=="Mercado" else 49),key)

func village_detail():
	# A trilha de pedras liga a horta à estrada principal.
	for k in range(6):
		box(258+k%2*9,299+k*7,11,5,"c79962")
		box(260+k%2*9,299+k*7,8,2,"f7dc95")
	for p in LAMPS:
		prop(3,p.x,p.y+3,57)
	for i in 27:
		var x=50+(i*127)%990
		var y=105+(i*83)%456
		if abs(x-566)<62 or abs(y-278)<38 or abs(x-300)<100: continue
		box(x,y,3,5,"428d51")
		box(x-3,y-4,9,5,"fff6cd")
		box(x-1,y-5,5,6,"ffb23a")
	for i in 5:
		var x=536+bend(169)+fmod(g.t*12+i*16,61)
		var y=169+sin(g.t*2+i)*16
		box(x,y,7,4,"246e8c")
		box(x-3,y-1,3,6,"246e8c")

func lodge(x,y,snow):
	sprite(FOREST,1 if snow else 0,3,Vector2(x,y+8),Vector2(109,99))

func port_scene(x):
	for j in 32:
		box(x+77+j*13,212+sin(j*0.2)*23,10,5,"d7b678")
	for j in range(5):
		box(x+34+j*124,276,39,8,"d0b679")
	for p in [Vector2(110,154),Vector2(435,163)]: lodge(x+p.x,p.y,false)
	# Veleiro atracado no cais.
	var bob=round(sin(g.t*2)*2)
	prop(11,x+585,256+bob,89)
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

func depth():
	var p=g.hero.position
	if g.d.zone or g.inside: return
	for anchor in g.TREES:
		if p.y<anchor.y+3 and p.y>anchor.y-98 and abs(p.x-anchor.x)<47:
			tree(anchor.x,anchor.y)
			g.draw_arc(p+Vector2(0,-23),26,0,TAU,32,Color("c5f3bc88"),1)
	for anchor in [Vector2(300,211),Vector2(395,528),Vector2(800,208),Vector2(901,455)]:
		if p.y<anchor.y-52 and p.y>anchor.y-120 and abs(p.x-anchor.x)<69:
			var i=[Vector2(300,211),Vector2(395,528),Vector2(800,208),Vector2(901,455)].find(anchor)
			house(anchor.x,anchor.y,i,"",g.d.house if i==0 else 0)

func light(pos,radius,color):
	var center=g.get_canvas_transform()*pos
	g.hud.draw_texture_rect(glow,Rect2(center-radius,radius*2),false,color)

func lighting():
	var dusk=clampf((g.d.hour-15)/4.0,0,1)
	var pulse=sin(g.t*5)*3+sin(g.t*8)
	if g.inside:
		light(Vector2(1744,256),Vector2(126,102)+Vector2.ONE*pulse,Color("ffac4766"))
		return
	if g.d.zone==1:
		g.hud.draw_rect(Rect2(0,0,640,360),Color("180e344a"))
		for i in 3:
			if i not in g.d.mined:
				var p=Vector2(2700,-16)+g.front.SPOTS[1]["Veio "+str(i+1)]
				light(p,Vector2.ONE*(76+pulse),Color("ffa43880"))
		for j in 6:
			light(Vector2(2755+87*j,215+sin(j*4)*33),Vector2(37,26),Color("f286ff66"))
	elif dusk>0:
		g.hud.draw_rect(Rect2(0,0,640,360),Color(.065,.06,.29,dusk*.52))
		if g.d.zone==0:
			for p in LAMPS:
				light(p-Vector2(0,33),Vector2.ONE*(82+pulse),Color(1,.71,.25,.62*dusk))
				light(p,Vector2(48,14),Color(1,.81,.35,.3*dusk))
			for p in [Vector2(300,185),Vector2(395,503),Vector2(800,179),Vector2(901,427)]:
				light(p,Vector2(89,67),Color(1,.65,.24,.42*dusk))
			for i in 20:
				var fly=Vector2(405+i*137%342+sin(i+g.t)*11,120+i*71%332+cos(i+g.t*.8)*9)
				var tint=Color(1,.98,.42,dusk*(.5+.45*sin(g.t*2+i)))
				light(fly,Vector2.ONE*9,tint*.5)
				g.hud.draw_circle(g.get_canvas_transform()*fly,1.3,tint)
			for i in 36:
				var pos=Vector2(539+i*13%57+4*sin(i+g.t),i*47%660)
				if pos.y<245 or pos.y>314:
					light(pos+Vector2(bend(pos.y),0),Vector2(16,2),Color(.75,.95,1,dusk*(.4+.35*sin(i+g.t*3))))
	else:
		return
	light(g.hero.position-Vector2(0,21),Vector2(84,77),Color("ffdd8b47"))

var roads=[]
var stones=[]

# O mesmo deslocamento guia a margem visível e os colisores da água.
func bend(y):
	if y<190: return roundi(29*sin((190-y)*.022))
	if y>325: return roundi(9*sin((y-325)*.024))
	return 0

func build_roads():
	road(46,[[48,312],[159,290],[248,262],[330,276],[448,294],[520,277],[620,277],[735,263],[839,283],[961,269],[1070,299]])
	road(31,[[300,191],[303,233],[326,278],[366,351],[365,405],[397,435],[469,449],[478,519],[452,550],[394,544],[390,512]])
	road(24,[[369,352],[314,330],[233,321],[151,349],[95,356]])
	road(28,[[694,190],[721,234],[779,243],[802,203]])
	road(32,[[805,241],[776,294],[766,367],[792,436],[808,505],[899,488],[987,507],[991,410],[971,337],[969,271]])
	road(21,[[718,539],[760,539],[812,501]])
	road(23,[[895,449],[896,495]])
	road(19,[[473,207],[443,232],[449,286]])

func road(width,points):
	var curve=Curve2D.new()
	var nodes=[]
	for pair in points: nodes.append(Vector2(pair[0],pair[1]))
	for i in nodes.size():
		var tangent=(nodes[mini(i+1,nodes.size()-1)]-nodes[maxi(i-1,0)])*.14
		curve.add_point(nodes[i],-tangent,tangent)
	var line=curve.get_baked_points()
	roads.append([line,width])
	for i in range(1,line.size(),2):
		var normal=(line[i]-line[i-1]).normalized().orthogonal()
		stones.append(line[i]+normal*sin(i*7.1)*width*.42)

func shop(i):
	var tone=Color(["c67c47","439780","954457"][i])
	box(1280,0,640,360,"101b29")
	box(1398,64,404,245,"472e39")
	for j in 14:
		for k in 8:
			var x=1415+k*46
			var y=112+j*13
			box(x,y,45,12,["ab6947","bf8051","965843"][(k*7+j*5)%3] if i<2 else ["6a6777","736f7f"][(k+j)%2])
			box(x+1,y,43,1,"ffe4ac49")
	box(1411,74,378,38,"623a38")
	for x in range(1418,1774,40):
		box(x,76,31,32,tone)
		box(x,102,31,3,"f6c569")
	shop_details(i)
	for x in [1512,1627]:
		box(x,78,36,27,"382e39")
		box(x+3,81,30,21,"f2c07a" if g.d.hour>=17 else "a4dced")
		box(x+16,79,4,25,"563841")
		box(x,90,35,3,"563841")
	box(1535,125,114,169,"ecc16b")
	box(1538,128,108,163,tone)
	for j in 12:
		for x in [1543,1636]:
			box(x,134+j*13,5,5,"ffdf8c")
	sprite(INTERIOR,4,3,Vector2(1460,192),Vector2(74,82))
	sprite(INTERIOR,3,3,Vector2(1590,225),Vector2(105,72))
	sprite(INTERIOR,5,3,Vector2(1743,287),Vector2(60,68))
	match i:
		0:
			sprite(INTERIOR,1,3,Vector2(1703,173),Vector2(106,74))
			for k in 5:
				box(1429+k*6,134-k*4,5,41,"d3995e")
		1:
			prop(4,1703,178,94)
			for k in 4:
				prop(k%2,1669+k*22,175,26)
		2:
			box(1659,129,91,44,"412339")
			box(1662,132,85,37,"b35c4d")
			sprite(INTERIOR,4,3,Vector2(1703,164),Vector2(72,74))
			for x in [1667,1739]: prop(3,x,169,48)
	if g.town.indoors(i):
		person(Vector2(1700,201),i,false)
		label(1700,143,g.PEOPLE[i])
	else:
		label(1700,184,"R • Rotina")
	label(1460,114,"Esperar")
	label(1590,169,g.town.DESKS[i])
	label(1600,302,"Saída")

func shop_details(i):
	match i:
		0:
			# Toras empilhadas e aparas no chão da marcenaria.
			for row in 4:
				for col in (5-row):
					var p=Vector2(1428+col*16+row*8,285-row*12)
					box(p.x,p.y-13,24,11,"613320")
					box(p.x,p.y-12,23,3,"b67239")
					g.draw_circle(p,8,Color("522b22"))
					g.draw_circle(p,6,Color("edbe78"))
					g.draw_arc(p,3,0,5,8,Color("ac643a"))
			for k in 45:
				box(1434+k*37%95,205+k*13%46,4,2,"ebbf7f")
			for x in [1420,1500,1610,1670,1760]:
				box(x,69,11,46,"412939")
				box(x+2,69,4,46,"ac6134")
		1:
			# Toldo listrado e caixotes de frutas.
			for k in 24:
				var color=Color("ffdf9c" if k%2 else "c04532")
				box(1408+16*k,68,16,20,color)
				g.draw_circle(Vector2(1416+16*k,88),8,color)
			for k in 3:
				var x=1422+k*33
				box(x,264,31,27,"693e32")
				for fruit in 8:
					var p=Vector2(x+5+fruit%4*7,267-fruit/4*6)
					g.draw_circle(p,5,Color(["bc413a","eda62a","82b647"][k]))
					box(p.x-2,p.y-3,2,2,"ffe9b1")
				for y in [271,279]:
					box(x+2,y,27,6,"da934a")
					box(x+2,y,27,1,"ffe499")
		2:
			for x in [1418,1574,1744]:
				box(x,69,32,58,"612237")
				box(x+3,70,26,54,"a3334a")
				for k in 8: box(x+k*2,126+k,32-4*k,2,"a3334a")
				box(x-3,68,38,4,"e6b769")
				box(x+7,102,18,6,"f1bc55")
				for k in 3:
					box(x+7+k*7,94,4,9,"ffdb73")
			for x in [1426,1504,1770]:
				prop(3,x,289,67)
				g.draw_circle(Vector2(x,249),14+sin(g.t*4),Color("ffb63836"))
