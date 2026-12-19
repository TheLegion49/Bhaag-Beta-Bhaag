extends "res://ui/journal.gd"
const TITLE=preload("res://ui/title.png")
const STOPS=[Vector2(294,709),Vector2(174,638),Vector2(169,568),Vector2(293,548),Vector2(391,471),Vector2(303,407),Vector2(156,358),Vector2(201,277),Vector2(337,224),Vector2(288,154)]
const NAV=["story","closet","homebase","daily"]
const NAV_COLORS=[Color("11c993"),Color("009cf8"),Color("ff6643"),Color("9162ff")]
const KITS=[Color("fff3d6"),Color("299cf2"),Color("ffc220"),Color("95f5c7")]
var story_id=0
var preview=0
var burst=0.
var pending=""
var input_state=""
var press_point=Vector2.ZERO
var swatch_time=0.
var winking=0.
var turn_direction=1
var inspect_angle=0.
var rotating=false
var held_since=0.
var start_angle=0.
var tip=0
var alert_from=Vector2.ZERO

func context():
	return game.page if game.mode=="menu" else game.mode+("wait" if game.mode=="caught" and game.caught_time>0 else "")

func tick(dt):
	clock+=dt
	winking=maxf(0.,winking-dt)
	if not rotating:inspect_angle=move_toward(inspect_angle,0.,dt*5.4)
	elapsed+=dt
	burst=maxf(0.,burst-dt)
	swatch_time=maxf(0.,swatch_time-dt)
	if state!=context():
		if state=="trophies":recent_badges=0
		state=context()
		inspect_angle=0.
		swatch_time=0.
		winking=0.
		burst=0.
		game.sync_world()
		taps.clear()
		cancel_input()
		elapsed=0.
		hover=""
	queue_redraw()

func inspect_drag(p):
	if input_state not in ["garage","closet"] or pending!="" or context()!=input_state:return
	var delta=(p-press_point)/k
	if not rotating:
		if clock-held_since<.24 or absf(delta.x)<9:return
		if (press_point.y-origin.y)/k>510+pad*.48:return
		rotating=true
		start_angle=inspect_angle
	inspect_angle=wrapf(start_angle+delta.x*.019,-PI,PI)

func cancel_input():
	rotating=false
	input_state=""
	pressed=""
	pending=""

func press(p):
	press_point=p
	held_since=clock
	pressed=hit(p) if context()==state else ""
	pending=pressed
	input_state=context()
	return pressed!=""

func release(p):
	if rotating:
		cancel_input()
		return true
	var key=pending
	var from=input_state
	cancel_input()
	if key!="" and from==context() and hit(p)==key:
		dispatch(key)
		return true
	if from in ["closet","garage"] and context()==from and key=="":
		var change=(p-press_point)/k
		if absf(change.x)>56. and absf(change.x)>absf(change.y):
			dispatch("nextskin" if change.x<0 else "prevskin")
			return true
		var q=(p-origin)/k
		if change.length()<14 and q.x>110 and q.x<430 and q.y>130 and q.y<470:
			dispatch("spin")
			return true
	return false

func dispatch(key):
	taps.clear()
	if journal_action(key):return
	if key in ["stats","trophies"]:
		if game.mode!="menu":game.menu()
		journal_stats=key=="stats"
		if not journal_stats:show_newest()
		key="trophies"
	if key=="story":story_id=mini(9,game.val("story"))
	if key=="closet":preview=game.val("suit")
	if key=="help":help_page=0
	if key=="storylist":story_id=mini(9,maxi(0,game.stage+1))
	if key.begins_with("node"):
		game.play("click")
		var stop=int(key.substr(4))
		if stop>=0 and stop<STOPS.size() and stop<=game.val("story"):story_id=stop
		return
	if key in ["prevskin","nextskin"] or key.begins_with("look"):
		game.play("click")
		inspect_angle=0.
		swatch_time=.28
		turn_direction=1 if key=="nextskin" else -1
		game.turned=false
		game.twirl=0.
		if game.page=="garage":
			game.garage.select(game,1-game.garage.ride)
		else:
			preview=int(key.substr(4)) if key.begins_with("look") else posmod(preview+turn_direction,game.costumes.size())
			game.choose(preview)
		game.pose_menu()
		return
	if key.begins_with("colour"):
		game.play("click")
		game.garage.preview(game,int(key.substr(6)))
		return
	if key=="wearpaint":
		game.garage.equip(game)
		game.twirl=1.
		return
	if key=="spin":
		if game.page=="menu":
			game.play("jump")
			game.twirl=1.
			game.roll_time=1.
			tip=(tip+1)%3
			winking=1.34
		else:
			game.play("lane")
			game.turned=not game.turned
			game.twirl=.5
		return
	if key=="daily":game.refresh_day()
	if key=="home" and game.page=="trophies":recent_badges=0
	var money=game.val("bank")
	game.button(key)
	if game.val("bank")!=money:
		burst=.64
		alert_from=press_point
		if game.val("bank")>money:game.say("+50 pocket money!",1.1)
		game.play("pocket")
	if key=="closet":
		game.choose(preview)
		game.pose_menu()
	if key.begins_with("c") and key.length()==2 and game.val("suit")==preview:
		game.twirl=1.

func home():
	var top_y=43.-pad*.69
	counter(4,number(game.val("bank")),22,top_y,149)
	counter(5,number(game.val("best")),195,top_y,168)
	taps["stats"]=Rect2(182,top_y-29,188,62)
	sound(419,top_y)
	var cy=circle("help",492,top_y,25,PAPER)
	text_at("?",492,cy-1,29,INK)
	var rise=0. if settled else pow(1.-clampf(elapsed/.42,0.,1.),3)
	var logo_y=193.-pad*.59+sin(clock*1.82)*3.-rise*55
	var w=450.-rise*57
	var h=w*TITLE.get_height()/float(TITLE.get_width())
	var bounds=Rect2(270-w/2,logo_y-h/2,w,h)
	draw_texture_rect(TITLE,Rect2(bounds.position+Vector2(0,6),bounds.size),false,Color("130e3855"))
	draw_texture_rect(TITLE,bounds,false)
	for i in 4:
		var flash=sin(clock*2.76+i*1.57)
		if flash>.85:
			var point=[Vector2(-114,-58),Vector2(148,44),Vector2(82,-79),Vector2(-174,55)][i]
			starburst(270+point.x,logo_y+point.y,7.+(flash-.85)*59.)
	if winking>0:dialogue(["Mummy, sorry!","Pakad ke dikhao!","Arre, mera tiffin!"][tip],336-pad*.4)
	taps["spin"]=Rect2(133,339-pad*.25,273,342+pad*.5)
	# Two hanging medals leave the surrounding street visible.
	side_medal("garage",13,"Rides",65,432-pad*.07,Color("116ae4"))
	side_medal("trophies",5,"Badges",475,565+pad*.24,Color("d83265"))
	var extra=pad*.77
	var run_y=720.+extra*.77+sin(clock*2.32)*2
	draw_texture_rect(gradient,Rect2(-origin.x/k,run_y-43,size.x/k,337+origin.y/k),false)
	play_plate(run_y)
	dock(899.+extra)

func side_medal(key,id,label,x,y,c):
	var down=pressed==key
	taps[key]=Rect2(x-53,y-54,106,111)
	var yy=y+(5 if down else (-3 if hover==key else 0))
	var p=Vector2(x,yy)
	for layer in [[7,45,FADE],[3,45,INK],[3,41,Color("af590b")],[-1,41,GOLD],[-1,37,INK],[-1,34,c]]:
		draw_circle(p+Vector2(0,layer[0]),layer[1],layer[2],true,-1,true)
	icon(id,x,yy-8+sin(clock*2.8+x)*1.75,74)
	box(x-48,yy+19,96,31,INK,13)
	box(x-45,yy+21,90,24,c.darkened(.18),11)
	text_at(label,x,yy+33,16,WHITE,3,false,82)
	if key=="trophies" and recent_badges:starburst(x+34,yy-35,12.+sin(clock*5.)*3.)

func play_plate(y):
	var x=100.
	var w=340.
	var a=button_base("run",x,y,w,79,GOLD,36)
	box(x+4,a+3,w-8,70,Color("ff9a0d"),33)
	box(x+6,a+3,w-12,62,Color("ffca08"),30)
	box(x+12,a+2,w-24,33,Color("ffe749"),17)
	box(x+43,a+4,w-86,4,Color("fff6a9"),2)
	for side in [-1,1]:
		var cx=270+side*132
		for dx in [-6,6]:
			var p=Vector2(cx+dx+sin(clock*4.)*2,a+37)
			var pts=PackedVector2Array([p+Vector2(-5,-11),p+Vector2(3,0),p+Vector2(-5,11)])
			draw_polyline(pts,Color("b74c0c"),7,true)
			draw_polyline(pts,PAPER,3,true)
	text_at("Bhaag!",270,a+41,48,Color("a53a0e"),8,false,211)
	text_at("Bhaag!",270,a+36,48,WHITE,6,false,211)
	starburst(x+36,a+12,9.+sin(clock*3.)*3.)
	starburst(x+w-28,a+62,7.+sin(clock*3.+PI)*3.)

func dock(y):
	var left=-origin.x/k-50.
	var width=size.x/k+100
	var bottom=960+origin.y/k-y+80
	box(left,y-38,width,bottom,INK,36)
	box(left,y-35,width,bottom,Color("39dbf2"),33)
	box(left,y-30,width,bottom,Color("0b6199"),30)
	box(left,y-25,width,bottom,Color("102857"),31)
	for i in 4:
		var x=76+129*i
		var key=NAV[i]
		var c=NAV_COLORS[i]
		var yy=y-22
		var offset=0 if settled else 49*pow(1.-clampf((elapsed-i*.047)/.32,0.,1.),3)
		var tile=button_base(key,x-49,yy-45+offset,98,80,c,24)
		taps[key]=Rect2(x-58,yy-56,116,128)
		icon(i,x,tile+23,78)
		text_at(["Story","Runners","Mohalla","Daily"][i],x,tile+65,18,WHITE,5,false,115)
		if i==3 and any_ready():
			draw_circle(Vector2(x+40,tile+2),16,INK,true,-1,true)
			draw_circle(Vector2(x+40,tile),14,RED,true,-1,true)
			text_at("!",x+40,tile,19)
		if i<3:diamond(x+64,y-2,5,Color("56bddc"))
	if not OS.has_feature("mobile"):text_at("Space to play",270,y+42,13,Color("9eeafa"))

func any_ready():
	for i in 3:
		if game.val(STATS[i])>=GOALS[i] and not game.val("claimed")&(1<<i):return true
	return false

func story():
	scene(MAP)
	var y=52-pad*.68
	arrow("home",48,y)
	text_at("Story",175,y,34,PAPER,7)
	var total=0
	for j in 10:
		for b in 3:total+=(game.val("stars"+str(j))>>b)&1
	counter(6,str(total)+" / 30",374,y,140)
	# A string of brass studs marks the path to Nani's door.
	for i in 9:
		var a=Vector2(270,480)+(STOPS[i]-Vector2(270,480))*map_zoom
		var b=Vector2(270,480)+(STOPS[i+1]-Vector2(270,480))*map_zoom
		var count=maxi(2,roundi(a.distance_to(b)/14))
		for j in range(2,count-1):
			var pt=a.lerp(b,float(j)/count)
			draw_circle(pt+Vector2(0,2),4,Color("ad5b33"))
			draw_circle(pt,4,MINT if game.val("story")>i else PAPER)
	for i in 10:
		var p=Vector2(270,480)+(STOPS[i]-Vector2(270,480))*map_zoom
		var unlocked=i<=game.val("story")
		var active=story_id==i
		var key="node"+str(i)
		if active:
			draw_circle(p,41+2*sin(clock*4),Color("fffab081"))
			draw_circle(p,38,PAPER)
		var r=31 if active else 24
		var c=GOLD if active else (TEAL if unlocked else DULL)
		var pos=circle(key,p.x,p.y,r,c)
		if not unlocked:
			taps.erase(key)
			icon(7,p.x,pos-2,33)
		else:
			text_at(i+1,p.x,pos-1,26 if active else 20,INK if active else WHITE,0 if active else 3)
			var marks=game.val("stars"+str(i))
			for b in 3:
				if marks&(1<<b):icon(6,p.x+(b-1)*21,pos+25-abs(b-1)*4,24)
		if active:
			var yy=pos-r-12+sin(clock*4.)*3.
			polygon([Vector2(p.x-13,yy-14),Vector2(p.x,yy),Vector2(p.x+13,yy-14)],INK)
			polygon([Vector2(p.x-8,yy-12),Vector2(p.x,yy-4),Vector2(p.x+8,yy-12)],RED)
	var top_y=769.+pad*.78
	card(20,top_y,500,158)
	box(40,top_y+11,231,32,INK,15)
	text_at("Stop "+str(story_id+1)+"    /    "+str(312+story_id*44)+" m",155,top_y+27,16,MINT,0,false,217)
	text_at(game.STORIES[story_id],43,top_y+70,26,INK,0,false,260,-1)
	btn("l"+str(story_id),"Replay" if game.val("stars"+str(story_id)) else "Play",329,top_y+19,168,63,GOLD,27)
	for j in 3:
		var on=game.val("stars"+str(story_id))&(1<<j)
		var x=58+j*157
		icon(6,x,top_y+119,30,WHITE if on else Color("79868892"))
		text_at(["Finish","Secret","No hits"][j],x+21,top_y+119,19,INK,0,true,100,-1)


func display_case(title,subtitle):
	var y=574.+pad*.69
	draw_texture_rect(gradient,Rect2(-origin.x/k,y-85,size.x/k,600+pad),false)
	top(title)
	arrow("prevskin",54,296)
	arrow("nextskin",486,296,false)
	var cy=441+pad*.48
	var turn=button_base("spin",407,cy-22,106,46,Color("1059ac"),18)
	draw_arc(Vector2(433,turn+22),10.,-.52,4.44,20,WHITE,3,true)
	polygon([Vector2(424,turn+10),Vector2(436,turn+7),Vector2(431,turn+18)],WHITE)
	text_at("Flip",475,turn+22,18,WHITE,3,false,52)
	card(25,y-33,490,381)
	banner(subtitle,y-26,394,Color("126bb6"),26)
	return y

func shirt(x,y,i):
	var v=[Vector2(-15,-24),Vector2(-30,-15),Vector2(-24,-2),Vector2(-16,-5),Vector2(-16,23),Vector2(16,23),Vector2(16,-5),Vector2(24,-2),Vector2(30,-15),Vector2(15,-24),Vector2(6,-24),Vector2(0,-16),Vector2(-6,-24)]
	var pts=PackedVector2Array()
	for p in v:pts.append(Vector2(x,y)+p)
	polygon(pts,KITS[i])
	pts.append(pts[0])
	draw_polyline(pts,INK,3,true)
	var accent=[RED,WHITE,Color("e53962"),Color("463194")][i]
	box(x-14,y+14,28,5,accent,1)
	if i==0:polygon([Vector2(x-4,y-14),Vector2(x+4,y-14),Vector2(x+3,y+4),Vector2(x,y+8),Vector2(x-3,y+4)],accent)
	else:diamond(x+7,y-6,5,accent)

func closet():
	var i=preview
	var y=display_case("Runners",game.costumes[i])
	var active=i==game.val("suit")
	var owns=i==0 or game.val("c"+str(i))>0 or (i==3 and game.val("secrets")>=3)
	for n in 4:
		var x=102+n*112
		var cy=button_base("look"+str(n),x-44,y+33,88,70,GOLD if n==i else Color("76d6f5"),19)
		shirt(x,cy+34,n)
		if n==game.val("suit"):
			draw_circle(Vector2(x+32,cy+59),14,INK,true,-1,true)
			draw_circle(Vector2(x+32,cy+59),11,TEAL,true,-1,true)
			draw_polyline(PackedVector2Array([Vector2(x+26,cy+59),Vector2(x+31,cy+64),Vector2(x+39,cy+54)]),WHITE,3,true)
		elif n>0 and not game.val("c"+str(n)) and (n!=3 or game.val("secrets")<3):
			icon(7,x+32,cy+59,33)
	var caption=["Chintu's classic school uniform","A blue kit for gully cricket","Sunshine yellow and a berry backpack","Find three secrets inside shops"][i]
	text_at(caption,270,y+153,22,INK,0,true,422)
	if active:btn("run","Bhaag!",66,y+194,408,77,TEAL,30)
	elif owns:btn("c"+str(i),"Wear",66,y+194,408,77,TEAL,28)
	elif i==3:
		var count=game.val("secrets")
		text_at(str(count)+" / 3 secrets",270,y+221,24,OCEAN)
		bar(102,y+257,336,17,count/3.,TEAL)
	else:btn("c"+str(i),"Buy   "+str(i*100),66,y+194,408,77,GOLD,28,4)
	text_at("Equipped   /   Hold & drag to spin" if active else ("Swipe to browse" if owns or i==3 else "Unlock and wear"),270,y+313,16,OCEAN,0,false,412)

func garage():
	var rack=game.garage
	var y=display_case("Rides","Auto rush" if rack.ride==0 else "Kite flight")
	var pick=rack.paint
	var col=rack.PAINTS[pick]
	if rack.custom(game):
		icon(13+rack.ride,270,y+86,120)
		text_at("Custom model",270,y+173,23,OCEAN)
		btn("run","Bhaag!",76,y+212,388,70,GOLD,28)
		return
	for n in 4:
		var x=105+110*n
		var c=rack.PAINTS[n]
		var cy=button_base("colour"+str(n),x-42,y+31,84,62,GOLD if n==pick else Color("add9e3"),18)
		box(x-31,cy+6,62,49,INK,12)
		box(x-28,cy+9,56,43,Color(c[0]),9)
		box(x-28,cy+9,56,19,Color(c[1]),8)
		box(x-28,cy+23,56,7,Color(c[2]),1)
		if not rack.unlocked(game,n):icon(7,x+27,cy+50,34)
	var current=rack.equipped(game,rack.ride)==pick
	text_at(col[3],270,y+134,24,INK)
	text_at("Smash through stalls on three wheels." if rack.ride==0 else "Glide above traffic and chase the coins.",270,y+172,20,OCEAN,0,true,430)
	if rack.unlocked(game,pick):
		btn("run" if current else "wearpaint","Bhaag!" if current else "Apply paint",70,y+203,400,69,TEAL if current else GOLD,26)
		text_at("Equipped   /   Hold & drag to spin" if current else "Free colour",270,y+312,16,OCEAN,0,false,412)
	else:
		var value=game.val(rack.KEYS[pick])
		var goal=rack.GOALS[pick]
		text_at(rack.REQUIREMENTS[pick]+"   "+str(value)+" / "+str(goal),270,y+232,21,INK)
		bar(92,y+266,356,19,float(value)/goal,TEAL)
		text_at("Paint locked",270,y+313,16,OCEAN)

func _draw():
	if not game or size.x<1 or size.y<1:return
	frame()
	match game.mode:
		"menu":
			match game.page:
				"menu":home()
				"story":story()
				"closet":closet()
				"trophies":trophies()
				"garage":garage()
				"homebase":mohalla()
				"daily":daily()
				"help":help()
			if game.notice>0:dialogue(game.toast,95)
			if burst>0 and game.page in ["daily","homebase","closet"]:
				for i in 7:
					var t=1.-burst/.64
					var to=Vector2(439,56-pad*.63)
					var pos=((alert_from-origin)/k).lerp(to,t*t)+Vector2(46,0).rotated(i*TAU/7)*sin(PI*t)
					if game.page=="daily":icon(4,pos.x,pos.y,32.-14*t)
					else:starburst(pos.x,pos.y,11.*(1.-t))
		"run":runner()
		"intro":intro()
		"pause":pause_screen()
		"caught":
			if game.caught_time>0:dialogue(game.failed_line,235.)
			else:results(false)
		"won":results(true)
	if not settled and elapsed<.16 and game.mode not in ["run","intro","caught"]:
		full(Color(0.03,0.09,0.17,.34*pow(1.-elapsed/.16,2)))
