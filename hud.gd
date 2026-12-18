extends "res://ui/paint.gd"
const STOPS=[Vector2(294,709),Vector2(174,638),Vector2(169,568),Vector2(293,548),Vector2(391,471),Vector2(303,407),Vector2(156,358),Vector2(201,277),Vector2(337,224),Vector2(288,154)]
const GOALS=[500,80,6]
const STATS=["metres","cash","jumps"]
const BADGES=["First run","2K score","Story star"]
var story_id=0
var preview=0
var help_page=0
var burst=0.
var pending=""
var input_state=""
var press_point=Vector2.ZERO
var swatch_time=0.

func context():
	return game.page if game.mode=="menu" else game.mode+("wait" if game.mode=="caught" and game.caught_time>0 else "")

func tick(dt):
	clock+=dt
	elapsed+=dt
	burst=maxf(0.,burst-dt)
	swatch_time=maxf(0.,swatch_time-dt)
	if state!=context():
		state=context()
		game.sync_world()
		taps.clear()
		cancel_input()
		elapsed=0.
		hover=""
	queue_redraw()

func cancel_input():
	input_state=""
	pressed=""
	pending=""

func press(p):
	press_point=p
	pressed=hit(p) if context()==state else ""
	pending=pressed
	input_state=context()
	return pressed!=""

func release(p):
	var key=pending
	var from=input_state
	cancel_input()
	if key!="" and from==context() and hit(p)==key:
		dispatch(key)
		return true
	if from=="closet" and context()=="closet" and key=="":
		var change=(p-press_point)/k
		if absf(change.x)>56. and absf(change.x)>absf(change.y):
			dispatch("nextskin" if change.x<0 else "prevskin")
			return true
	return false

func dispatch(key):
	taps.clear()
	if key=="story":story_id=mini(9,game.val("story"))
	if key=="closet":preview=game.val("suit")
	if key=="help":help_page=0
	if key=="storylist":story_id=mini(9,maxi(0,game.stage+1))
	if key.begins_with("node"):
		game.play("click")
		var stop=int(key.substr(4))
		if stop>=0 and stop<STOPS.size() and stop<=game.val("story"):story_id=stop
		return
	if key in ["prevskin","nextskin"]:
		game.play("click")
		swatch_time=.24
		preview=posmod(preview+(1 if key=="nextskin" else -1),game.costumes.size())
		game.choose(preview)
		return
	if key=="guide":
		game.play("click")
		help_page=1-help_page
		return
	if key=="daily":game.refresh_day()
	var money=game.val("bank")
	game.button(key)
	if game.val("bank")!=money:
		burst=.64
		if game.val("bank")>money:game.say("+50 pocket money!",1.1)
	if key=="closet":game.choose(preview)

func home():
	scene(COVER)
	for i in 3:
		var p=[Vector2(116,133),Vector2(430,272),Vector2(283,347)][i]
		var flare=sin(clock*1.9+i*2.09)
		if flare>.82:starburst(p.x,p.y,(flare-.82)*68)
	var y=42.-pad*.64
	counter(4,number(game.val("bank")),21,y,133)
	counter(5,number(game.val("best")),173,y,169)
	sound(419,y)
	var cy=circle("help",492,y,25,PAPER)
	text_at("?",492,cy-1,28,INK)
	var base=pad*.62
	draw_texture_rect(gradient,Rect2(0,660,540,330+origin.y/k),false)
	var run_y=719+base*.66+sin(clock*2.8)*2.
	var a=button_base("run",96,run_y,348,86,GOLD,36)
	box(108,a+7,324,68,Color("ffdc47"),30)
	box(114,a+9,312,30,Color("ffe870"),16)
	polygon([Vector2(372,a+20),Vector2(405,a+42),Vector2(372,a+65)],INK)
	polygon([Vector2(376,a+27),Vector2(398,a+42),Vector2(376,a+58)],TEAL)
	text_at("BHAAG!",246,a+44,49,INK,0,false,236)
	for p in [Vector2(104,a+12),Vector2(431,a+72)]:starburst(p.x,p.y,9.+sin(clock*4.)*3.)
	var bottom=905+base
	box(-36,bottom-52,612,212+origin.y/k,INK,48)
	box(-24,bottom-48,588,204+origin.y/k,Color("0a5368"),44)
	box(-20,bottom-44,580,210+origin.y/k,Color("103951"),41)
	for n in 4:
		var x=78+128*n
		var key=["story","closet","homebase","daily"][n]
		var dy=5 if pressed==key else (-4 if hover==key else 0)
		var center=bottom-24+dy
		taps[key]=Rect2(x-58,bottom-83,116,127)
		var color=[Color("0ca89d"),Color("007fcd"),Color("dd5d37"),Color("7d59ce")][n]
		box(x-46,center-46,92,90,INK,29)
		box(x-43,center-43,86,83,color,25)
		box(x-40,center-39,80,51,color.lightened(.19),22)
		icon(n,x,center-7,88)
		text_at(["Story","Runners","Mohalla","Daily"][n],x,bottom+34,19,PAPER,3,false,120)
		if n==3 and any_ready():
			draw_circle(Vector2(x+38,center-38),15,INK)
			draw_circle(Vector2(x+38,center-38),12,RED)
			text_at("!",x+38,center-38,16)
		if n<3:diamond(x+64,bottom-5,4,Color("5492a0"))
	if not OS.has_feature("mobile"):
		text_at("SPACE TO PLAY",270,run_y-18,14,PAPER,5)

func any_ready():
	for i in 3:
		if game.val(STATS[i])>=GOALS[i] and not game.val("claimed")&(1<<i):return true
	return false

func story():
	scene(MAP)
	var y=52-pad*.68
	arrow("home",48,y)
	text_at("Story",182,y,36,PAPER,7)
	var total=0
	for j in 10:
		for b in 3:total+=(game.val("stars"+str(j))>>b)&1
	counter(6,str(total)+" / 30",374,y,140)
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
	var top_y=769.+pad*.45
	card(20,top_y,500,158)
	text_at("LEVEL "+str(story_id+1)+"    /    "+str(312+story_id*44)+" M",43,top_y+26,16,OCEAN,0,false,257,-1)
	text_at(game.STORIES[story_id],43,top_y+63,26,INK,0,false,260,-1)
	btn("l"+str(story_id),"Play",329,top_y+19,168,63,GOLD,27)
	for j in 3:
		var on=game.val("stars"+str(story_id))&(1<<j)
		var x=58+j*157
		icon(6,x,top_y+119,30,WHITE if on else Color("79868892"))
		text_at(["Finish","Secret","No hits"][j],x+21,top_y+119,19,INK,0,true,100,-1)

func closet():
	var i=preview
	draw_texture_rect(gradient,Rect2(0,316,540,720+origin.y/k),false)
	top("Runners")
	arrow("prevskin",56,290)
	arrow("nextskin",484,290,false)
	var y=506.+pad*.45
	card(32,y,476,386)
	banner(game.costumes[i],y+2,406)
	var active=i==game.val("suit")
	var owns=i==0 or game.val("c"+str(i))>0 or (i==3 and game.val("secrets")>=3)
	icon([1,12,14,5][i],270,y+101,98+sin(swatch_time*PI/.24)*16.)
	for n in 4:
		draw_circle(Vector2(228+n*28,y+167),8 if n==i else 5,OCEAN if n==i else Color("ccbb96"))
	var caption=["Chintu's classic school uniform","A blue kit for gully cricket","Sunshine yellow and a berry backpack","Find three secrets inside shops"][i]
	text_at(caption,270,y+205,21,INK,0,true,412)
	if active:
		btn("run","Play",79,y+250,382,78,TEAL,26)
	elif owns:btn("c"+str(i),"Wear",79,y+250,382,78,TEAL,28)
	elif i==3:
		var count=game.val("secrets")
		text_at(str(count)+" / 3 secrets",270,y+260,24,OCEAN)
		bar(102,y+303,336,17,count/3.,TEAL)
	else:
		btn("c"+str(i),"Buy   "+str(i*100),79,y+250,382,78,GOLD,27,4)
	if active:text_at("EQUIPPED",270,y+356,16,OCEAN)
	elif not owns and i<3:text_at("Unlock and wear",270,y+357,18,OCEAN,0,true)
func mohalla():
	dim()
	top("Mohalla")
	var count=game.val("house0")+game.val("house1")+game.val("house2")
	card(26,130,488,226)
	icon(2,151,230,195)
	text_at("My street",363,187,29,INK,0,false,209)
	text_at(str(count)+" of 3 built",363,234,23,OCEAN,0,true)
	bar(268,270,190,18,count/3.,TEAL)
	for i in 3:
		var y=396+i*141
		var done=game.val("house"+str(i))==1
		card(26,y,488,114)
		icon(8+i,87,y+54,101)
		text_at(game.HOUSES[i],145,y+41,20,INK,0,false,183,-1)
		text_at(["Grow marigolds","Open for chai","Light up the gully"][i],145,y+75,17,OCEAN,0,true,185,-1)
		if done:
			icon(6,383,y+56,33)
			text_at("Built",446,y+56,18,OCEAN)
		else:btn("h"+str(i),str(game.COSTS[i]),346,y+24,147,58,GOLD,21,4)
	icon(11,88,871,74)
	text_at(str(game.val("secrets"))+" shop secrets",142,854,22,GOLD,4,false,354,-1)
	text_at("Look for a purple prize near the exit.",142,890,19,PAPER,0,true,362,-1)

func daily():
	dim()
	top("Daily kaands")
	for i in 3:
		var y=134+i*166
		var v=mini(GOALS[i],game.val(STATS[i]))
		var done=(game.val("claimed")&(1<<i))!=0
		card(25,y,490,140)
		icon([0,4,12][i],87,y+69,98)
		text_at(["Run 500 m","Get 80 coins","Clear 6 jumps"][i],145,y+36,20,INK,0,false,197,-1)
		bar(147,y+67,179,17,float(v)/GOALS[i],TEAL)
		text_at(str(v)+" / "+str(GOALS[i]),145,y+109,18,OCEAN,0,true,179,-1)
		if done:
			icon(3,424,y+55,70)
			text_at("Claimed",424,y+106,16,OCEAN)
		elif v>=GOALS[i]:btn("d"+str(i),"Get 50",345,y+33,151,68,GOLD,18,4)
		else:
			icon(4,424,y+55,62)
			text_at("+50",424,y+107,22,INK)
	card(25,690,490,217)
	banner("Badges",686,308,ROSE,28)
	var badges=[game.val("runs")>0,game.val("best")>=2000,game.val("story")==10]
	for i in 3:
		var x=113+i*157
		icon([12,5,6][i],x,792,88,WHITE if badges[i] else Color("56788c74"))
		if not badges[i]:icon(7,x+28,810,43)
		text_at(BADGES[i],x,863,17,INK)

func help():
	dim()
	arrow("home",51,53-pad*.58)
	sound(489,53-pad*.58)
	text_at("How to play" if not help_page else "Power-ups",270,54-pad*.58,32,PAPER,6,false,320)
	card(27,128,486,789)
	var info=[
		[12,"Dodge","Swipe sideways to change lanes."],
		[14,"Jump","Swipe up over crates and potholes."],
		[1,"Slide","Swipe down under an awning."],
		[2,"Cut through shops","Take the marked lane for a secret."],
		[5,"Stay ahead","Two clean moves shake Mummy off."],
		[13,"Watch traffic","A major crash ends your run."]]
	if help_page:
		info=[[15,"Golgappa Fury","Six clean moves charge a speed burst."],[14,"Fly a kite","Steer to collect the airborne coins."],[13,"Auto ride","Smash carts and crates."],[4,"M   /   Magnet","Pull in nearby coins."],[6,"2X   /   Double marks","Double points while the timer runs."],[1,"S   /   Tiffin shield","Absorb one collision."]]
	for i in info.size():
		var y=185+i*88
		icon(info[i][0],87,y,66)
		text_at(info[i][1],139,y-14,21,INK,0,false,349,-1)
		text_at(info[i][2],139,y+16,19,OCEAN,0,true,350,-1)
	var line="Arrows or WASD to move. P pauses."
	if OS.has_feature("mobile"):line="Tap pause to take a break."
	if help_page:line="J boosts jumps. N gives Nani's protection."
	text_at(line,270,690,20,INK,0,true,436)
	btn("hints","Jump hints   /   "+("Always" if game.val("hints") else "Intro runs"),53,732,434,57,MINT,18)
	btn("guide","Controls" if help_page else "See power-ups",53,819,434,63,TEAL,21)

func runner():
	var g=game
	if g.rain>0:
		for i in 40:
			var pt=Vector2(fposmod(i*79.-g.timer*88,540.),fposmod(i*107.+g.timer*685,960.))
			draw_line(pt,pt+Vector2(-3,20),Color("b4f0ffba"),2)
	if g.impact_fx>0:
		for x in [0,531]:box(x,-250,9,1500,RED,0)
	if g.has_power(9):
		for side in [-1,1]:
			for i in 7:
				var y=fmod(300*i+g.timer*900,1170.)-90.
				draw_line(Vector2(270+side*232,y),Vector2(270+side*270,y+66),Color("ffda66a1"),4)
	var y=48.-pad*.70
	counter(5,number(g.score),21,y,202)
	counter(4,number(g.coins),275,y,150)
	if g.coin_pop>0:starburst(313,y-13,8+g.coin_pop*23)
	var pause_y=circle("pause",482,y,26,PAPER)
	for s in [-1,1]:box(478+s*6,pause_y-11,8,22,INK,2)
	box(34,y+29,178,32,INK,15)
	text_at(str(int(g.distance))+" m"+(" / "+str(g.target) if g.target else ""),123,y+44,16,MINT)
	if g.target:bar(238,y+38,258,12,g.distance/g.target,GOLD)
	if g.notice>0:
		dialogue(g.toast,y+110)
	elif g.zone_timer>0:
		text_at(g.AREAS[g.area],270,y+117,25,PAPER,6)
	if g.reward_time>0:
		text_at(g.reward_text,270,258.-(1.-g.reward_time)*25,22,GOLD,6,false,424)
	if g.chase_hint!="":
		var timed=g.chase_hint in ["JUMP","SLIDE"]
		var prompt=g.chase_hint
		var ready=timed and g.lead_time<=.61
		if timed:prompt+=(" NOW" if ready else " SOON")
		var c=MINT if ready else g.cue_color
		var bottom=729.+pad*.25
		box(123,bottom-32,294,65,INK,24)
		text_at(prompt,270,bottom-5,23,c,0,false,259)
		bar(152,bottom+14,236,6,g.lead_time/1.95,c)
	if g.danger>0:
		box(122,786+pad*.36,296,54,INK,19)
		text_at("Mummy close!   "+str(g.bailout)+"/2",270,805+pad*.36,18,Color("ff9873"))
		bar(146,822+pad*.36,248,8,g.danger/8,RED)
	elif g.chain>=2:
		text_at("x"+str(g.chain)+" COMBO",270,809+pad*.36,22,GOLD,6)
	if g.ride or g.powers.size():
		var ids=g.powers.keys()
		if g.ride:ids.push_front(g.ride)
		var width=minf(110.,508./ids.size())
		var ty=862+pad*.52
		for n in ids.size():
			var id=ids[n]
			var x=270.+(n-ids.size()*.5+.5)*width
			var num=g.ride_left if id>=12 else g.powers[id]
			var maximum=[12.,16.,12.,5.,14.,8.,48.,48.][id-6]
			box(x-width*.5+2,ty-20,width-4,41,INK,14)
			var key=["M","S","J",">>","2X","N","A","K"][id-6]
			var px=x-width*.26
			if id>=12 or id==9:icon({9:15,12:13,13:14}[id],px,ty-3,width*.39)
			else:text_at(key,px,ty-3,19,MINT,0,false,width*.36)
			text_at(str(ceili(num))+("m" if id>=12 else "s"),x+width*.16,ty-3,17,PAPER,0,false,width*.47)
			bar(x-width*.37,ty+11,width*.74,4,num/maximum,GOLD)
	elif g.distance<18:
		text_at("Swipe to move" if OS.has_feature("mobile") else "Swipe or use arrows",270,861+pad*.52,16,WHITE,5)
	var bottom=917.+pad*.69
	box(64,bottom-21,405,44,INK,22)
	icon(15,86,bottom-3,66)
	text_at("Fury",161,bottom,18,GOLD)
	for j in 6:
		var c=RED if j<g.spices or g.has_power(9) else DULL
		box(208+j*40,bottom-10,32,21,c,8)
		box(211+j*40,bottom-8,26,6,c.lightened(.33),3)

func dialogue(words,y):
	var width=clampf(face.get_string_size(words,HORIZONTAL_ALIGNMENT_LEFT,-1,24).x+46,172,478)
	box(268-width*.5,y-27,width+4,62,INK,25)
	box(271-width*.5,y-24,width-2,52,PAPER,22)
	polygon([Vector2(235,y+23),Vector2(260,y+23),Vector2(229,y+44)],INK)
	polygon([Vector2(238,y+19),Vector2(259,y+19),Vector2(233,y+36)],PAPER)
	text_at(words,270,y+1,24,INK,0,true,width-29)
func intro():
	var g=game
	full(Color("07253683"))
	var story=g.stage>0
	var content=g.INTRO_LINES[g.intro_id]
	var rotate=0. if settled else -.034*clampf(g.intro,0,1)
	draw_set_transform(origin+Vector2(270,455)*k,rotate,Vector2.ONE*k)
	card(-216,-180,432,365,Color("fff7db"),17)
	for j in 8:draw_line(Vector2(-204,-110+j*37),Vector2(204,-110+j*37),Color("c9caba"),1.4)
	draw_line(Vector2(-176,-161),Vector2(-176,175),Color("f1a385"),2)
	text_at("Level "+str(g.stage+1) if story else content[0],0,-137,28,INK)
	text_at(g.STORIES[g.stage] if story else content[1],0,-72,21,OCEAN,0,false,377)
	text_at(str(g.target)+" M" if story else content[2],0,5,62,RED,0,false,373)
	draw_line(Vector2(-140,55),Vector2(140,44),RED,5,true)
	text_at(g.STORY_LINES[g.stage] if story else content[3],0,114,22 if story else 32,INK,0,story,377)
	draw_set_transform(origin,0,Vector2.ONE*k)
	icon(0 if story else 3,270,237,131)
	text_at("Tap to skip" if OS.has_feature("mobile") else "Space to skip",270,706,20,PAPER,5)

func pause_screen():
	full(Color("061c39bf"))
	card(44,250,452,494)
	banner("Paused",246,332)
	icon(12,270,351,123)
	text_at(game.AREAS[game.area]+"    /    "+str(int(game.distance))+" m",270,436,20,OCEAN,0,false,395)
	btn("resume","Resume",83,483,374,82,TEAL,30)
	btn("again","Retry",83,609,175,67,GOLD)
	btn("home","Home",281,609,176,67,BLUE)
	sound(473,99)

func results(win):
	var g=game
	full(Color("051832bf"))
	if win or g.record:
		for j in 48:
			var px=fposmod(j*79.+sin(clock+j)*16.,550.)
			var py=fposmod(j*133.+clock*(54+j%7*14),1160.)-100
			diamond(px,py,4+j%4,[RED,MINT,GOLD,WHITE][j%4])
	card(34,189,472,682)
	banner("Level clear!" if win else "Pakde gaye!",200,442,OCEAN if win else Color("b03840"),33)
	icon(5 if win or g.record else 1,270,107+sin(clock*3)*3,144)
	text_at(("Nani opened the gate!" if g.stage==9 else "25 bonus coins!") if win else g.failed_line,270,273,25,OCEAN,0,true,410)
	var value=g.score if settled else roundi(g.score*(1.-pow(1.-clampf(elapsed/.42,0,1),3)))
	text_at(number(value),270,346,61,INK,0,false,400)
	text_at("Sharma Jr. unlocked!" if g.unlocked else ("New best!" if g.record else "Score"),270,404,19,Color("b83c29"))
	for i in 3:
		var x=126+i*144
		box(x-63,442,126,99,Color("ffe2a0"),17)
		icon([12,4,11][i],x,452,58)
		text_at([str(int(g.distance))+" m",str(g.coins),str(g.discoveries)][i],x,509,21,INK,0,false,110)
	if win:
		for i in 3:
			var x=126+i*144
			icon(6,x,596,59,WHITE if g.goal_bits&(1<<i) else Color("607d8c66"))
			text_at(["Finish","Secret","No hits"][i],x,644,16,INK)
	else:
		text_at("Top combo   x"+str(g.peak),270,590,25,OCEAN)
		text_at("Best distance   "+str(g.val("farthest"))+" m" if g.stage<0 else g.STORIES[g.stage],270,635,18,INK)
	if win and g.stage==9:btn("storylist","Story complete",73,685,394,76,GOLD,25)
	else:btn("next" if win else "again","Next level" if win else "Bhaag again",73,685,394,76,GOLD,29)
	btn("home","Home",152,793,236,51,TEAL,20)

func _draw():
	if not game or size.x<1:return
	frame()
	match game.mode:
		"menu":
			match game.page:
				"menu":home()
				"story":story()
				"closet":closet()
				"homebase":mohalla()
				"daily":daily()
				"help":help()
			if game.notice>0:dialogue(game.toast,95)
			if burst>0:
				for i in 7:
					var t=1.-burst/.64
					var pos=Vector2(450,57)+Vector2(63,0).rotated(i*TAU/7)*t
					starburst(pos.x,pos.y,10.*(1.-t))
		"run":runner()
		"intro":intro()
		"pause":pause_screen()
		"caught":
			if game.caught_time>0:dialogue(game.failed_line,235.)
			else:results(false)
		"won":results(true)
	if not settled and elapsed<.16 and game.mode not in ["run","intro","caught"]:
		full(Color(0.03,0.09,0.17,.34*pow(1.-elapsed/.16,2)))
