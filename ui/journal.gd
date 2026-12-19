extends "res://ui/chase.gd"

const GOALS=[500,80,6]
const STATS=["metres","cash","jumps"]
# Art, title, hint, counter, threshold. These honour old profile keys too.
const BADGES=[
	[12,"First run","Finish your first chase.","runs",1],
	[5,"2K score","Score 2,000 in Endless.","best",2000],
	[6,"Story star","Beat all 10 story levels.","story",10],
	[9,"Chai boss","Build the chai stall.","house1",1],
	[4,"Coin champ","Pick up 500 coins on runs.","lifetime_coins",500],
	[11,"Secret agent","Find three shop secrets.","secrets",3],
	[1,"Shop hopper","3 shortcuts earn Blue Lightning paint.","shops_taken",3],
	[15,"Mirchi master","Pull off a 6x combo.","max_combo",6],
	[3,"Trail blitzer","6 full trails earn Diwali Night paint.","perfect_trails",6],
	[13,"Smash hit","Smash 25 obstacles.","total_smashes",25],
	[0,"Gully pro","Run a total of 5,000 m.","lifetime_m",5000],
	[10,"Local legend","Build all three upgrades.","houses",3]]
const J_AQUA=Color("29dce8")
const J_BLUE=Color("2275d7")
const J_ORANGE=Color("ff8647")
const J_GREEN=Color("0abb90")
const J_PURPLE=Color("8056d5")
const J_SHADE=Color("111d4e")
var help_page=0
var journal_stats=false
var journal_index=0
var _medal_time=-5.
var recent_badges=0

func badge_bits():
	var bits=0
	for i in BADGES.size():
		var badge=BADGES[i]
		if _j_badge_value(badge)>=badge[4]:bits|=1<<i
	return bits

func show_newest():
	for i in range(BADGES.size()-1,-1,-1):
		if recent_badges&(1<<i):
			journal_index=i
			_medal_time=clock
			break

func journal_action(key):
	if key=="guide":
		help_page=1-help_page
	elif key in ["j_stats","j_awards"]:
		journal_stats=key=="j_stats"
	elif key.begins_with("medal_"):
		journal_index=clampi(int(key.trim_prefix("medal_")),0,BADGES.size()-1)
		_medal_time=clock
	else:return false
	game.play("click")
	return true

func _j_houses():
	return game.val("house0")+game.val("house1")+game.val("house2")

func _j_badge_value(b):
	return _j_houses() if b[3]=="houses" else game.val(b[3])

func _j_page(title):
	dim()
	top(title)

# Recessed enamel wells and a raised, striped prize face.
func _j_well(x,y,r,c):
	var center=Vector2(x,y)
	draw_circle(center+Vector2(0,3),r+2,c.darkened(.42),true,-1,true)
	draw_circle(center,r,c,true,-1,true)
	draw_circle(center+Vector2(0,-r*.15),r*.82,c.lightened(.08),true,-1,true)
	draw_arc(center,r-3,3.48,5.28,12,Color("ffffff85"),3,true)

func _j_stamp(x,y,r):
	_j_well(x,y,r,J_GREEN)
	draw_polyline(PackedVector2Array([Vector2(x-r*.5,y),Vector2(x-r*.1,y+r*.38),Vector2(x+r*.56,y-r*.36)]),WHITE,maxf(3.,r*.26),true)

func _j_prize(x,y,w,h,c):
	card(x,y,w,h,c,26)
	box(x+5,y+4,w-10,h-13,c.lightened(.14),22)
	# Slanted gloss bands stay inside the rim.
	for n in [0,1]:
		var start=x+33+n*32
		var width=21 if n==0 else 9
		polygon([Vector2(start,y+h-10),Vector2(start+h*.54,y+5),Vector2(start+h*.54+width,y+5),Vector2(start+width,y+h-10)],Color("ffffff28"))
	draw_line(Vector2(x+30,y+5),Vector2(x+w-30,y+5),Color("ffffff68"),3,true)

func _j_ticket(y,h,symbol,c):
	card(24,y,492,h,PAPER,23)
	box(30,y+6,105,h-12,c,18)
	box(33,y+8,99,(h-12)*.52,c.lightened(.2),16)
	diamond(43,y+19,5,Color("ffffff9a"))
	diamond(121,y+h-20,5,Color("ffffff9a"))
	icon(symbol,82,y+h*.5,96)
	# Printed perforation before the reward.
	for n in 7:box(339,y+14+n*(h-30)/6.,3,6,Color("d9bb82"),1)

func daily():
	_j_page("Daily kaands")
	var collected=0
	for i in 3:collected+=(game.val("claimed")>>i)&1
	_j_prize(24,122,492,158,J_BLUE)
	var lift=0 if settled else sin(clock*2.8)*3.
	icon(3,101,196+lift,145)
	starburst(159,160,10)
	text_at("Pocket money" if collected<3 else "All done!",333,159,26,PAPER,5,false,305)
	text_at(str(collected*50)+" / 150",333,203,29,GOLD,5,false,266)
	for n in 3:
		box(195+n*93,235,88,19,INK,9)
		if n<collected:
			box(198+n*93,238,82,13,GOLD,6)
			box(203+n*93,239,72,4,PAPER,2)
	for i in 3:
		var y=310+i*166
		var v=mini(GOALS[i],game.val(STATS[i]))
		var done=game.val("claimed")&(1<<i)
		var ready=v>=GOALS[i]
		_j_ticket(y,144,[0,4,12][i],[J_AQUA,GOLD,ROSE][i])
		text_at(["Run 500 m","Get 80 coins","Clear 6 jumps"][i],149,y+38,21,INK,0,false,178,-1)
		bar(150,y+63,173,19,float(v)/GOALS[i],J_GREEN if ready else J_AQUA)
		text_at(str(v)+" / "+str(GOALS[i]),236,y+109,20,OCEAN,0,true,174)
		if done:
			_j_stamp(428,y+52,28)
			text_at("Claimed",428,y+105,17,OCEAN)
		elif ready:
			btn("d"+str(i),"Get 50",356,y+36,143,66,GOLD,19,4)
			starburst(486,y+40,9 if settled else 8+sin(clock*4.)*3)
		else:
			icon(4,428,y+49,69)
			text_at("+50",428,y+107,22,INK)
	text_at("New goals each day" if collected<3 else "Come back tomorrow for new goals",270,822,20,PAPER,4,true,444)
	btn("trophies","Badges",25,860,219,65,J_PURPLE,20,5)
	btn("run","Bhaag!",268,860,247,65,GOLD,25)

# An illustrated miniature of the street reflects the player's purchases.
func _j_house(x,floor_y,w,h,c):
	var y=floor_y-h
	polygon([Vector2(x-28,floor_y+6),Vector2(x,floor_y-8),Vector2(x+w+17,floor_y-10),Vector2(x+w-4,floor_y+6)],Color("35235847"))
	box(x,y,w,h,c,0)
	box(x,y+5,w,48,c.lightened(.12),0)
	polygon([Vector2(x+w,y),Vector2(x+w+18,y-10),Vector2(x+w+18,floor_y-10),Vector2(x+w,floor_y)],c.darkened(.26))
	polygon([Vector2(x-4,y),Vector2(x+14,y-10),Vector2(x+w+22,y-10),Vector2(x+w+4,y)],Color("fff5c7"))
	polygon([Vector2(x+w+4,y),Vector2(x+w+22,y-10),Vector2(x+w+22,y-3),Vector2(x+w+4,y+7)],Color("d19a63"))
	box(x-4,y,w+8,7,Color("fff0b6"),2)
	box(x,y+7,w,5,c.darkened(.23),0)
	for n in 2:
		var xx=x+13+n*(w-52)
		box(xx-3,y+22,30,39,c.darkened(.18),4)
		box(xx,y+20,27,37,PAPER,4)
		box(xx+3,y+23,21,30,Color("143a67"),2)
		box(xx+4,y+24,19,10,Color("2a9eaf"),2)
		polygon([Vector2(xx+4,y+31),Vector2(xx+12,y+24),Vector2(xx+17,y+24),Vector2(xx+4,y+37)],Color("a5fcffe6"))
		box(xx+12,y+23,3,30,PAPER,0)
		box(xx-3,y+54,33,5,WHITE,1)
	box(x+(w-35)*.5,floor_y-48,35,48,Color("193253"),3)
	box(x+(w-29)*.5,floor_y-45,29,45,Color("176f8e"),2)
	box(x+w*.5-1,floor_y-45,2,45,Color("0d416d"),1)
	draw_circle(Vector2(x+w*.5+4,floor_y-22),2,GOLD)
	box(x+w*.5-21,floor_y-3,42,5,Color("ffeabc"),2)
	box(x-2,floor_y-51,w+4,5,c.darkened(.18),1)
	box(x-2,floor_y-54,w+4,5,Color("fff2bc"),1)

func _j_miniature(y):
	var built=_j_houses()
	var lit=game.val("house2")>0
	var base=y+227
	card(24,y,492,284,Color("45d9f5") if not lit else Color("65388f"),24)
	for i in 3:
		var x=66+i*163+sin(clock*.52+i)*7
		var cy=y+[84,41,55][i]
		if lit:
			starburst(x,cy,6)
		else:
			draw_circle(Vector2(x+37,cy),16,Color("c2f7ff"))
			box(x,cy,78,17,Color("c2f7ff"),8)
			box(x+5,cy,62,8,Color("e4fdff"),4)
	for n in 11:
		var height=17+(n*11)%60
		box(25+n*44,base-59-height,48,height,Color("8057ad") if lit else Color("3cbada"),3)
	box(24,base-62,492,84,Color("d6ba91"),0)
	box(24,base-24,492,54,Color("857277"),0)
	box(24,base+15,492,42,Color("857277"),19)
	for j in 7:box(48+j*66,base+19,26,5,PAPER,1)
	_j_house(304,base-23,97,125,Color("ef7769"))
	_j_house(59,base-8,109,111,Color("ffad3b"))
	_j_house(174,base-8,111,134,Color("36bba7"))
	_j_house(378,base-8,93,100,Color("ffbe51"))
	# A ribbed rooftop water tank and the parapet in front of it.
	box(263,base-179,38,33,Color("193253"),8)
	box(266,base-176,11,29,Color("35506a"),5)
	for n in 3:box(262,base-173+n*8,40,3,Color("477087"),1)
	box(273,base-182,17,4,Color("183359"),2)
	box(255,base-150,49,6,Color("fdf4c6"),2)
	if game.val("house0"):
		for j in 3:icon(8,81+j*36,base-140,50)
	if game.val("house1"):icon(9,254,base-51,121)
	if lit:
		for j in 4:
			icon(10,89+j*121,y+35+[0,10,10,0][j],111)
			if sin(clock*3+j)>0:starburst(64+j*121,y+52,8)
	else:
		for j in 16:
			var x=39+29*j
			var yy=y+11+14*sin(PI*j/15.)
			draw_line(Vector2(x-2,yy),Vector2(x+28,yy+2*cos(PI*j/15.)),INK,2,true)
			polygon([Vector2(x,yy),Vector2(x+24,yy),Vector2(x+12,yy+22)],[ROSE,GOLD,MINT,WHITE][j%4])
	var x=365 if settled else 374+sin(clock*.55)*45
	box(x-54,base+16,108,9,Color("30204c6d"),5)
	icon(13,x,base-31,109)
	box(45,base+4,181,38,INK,18)
	text_at(str(built)+" / 3 built",135,base+23,19,GOLD)

func mohalla():
	_j_page("Mohalla")
	_j_miniature(115)
	for i in 3:
		var y=428+i*128
		var done=game.val("house"+str(i))==1
		_j_ticket(y,107,8+i,[J_GREEN,J_ORANGE,J_PURPLE][i])
		text_at(game.HOUSES[i],149,y+36,21,INK,0,false,176,-1)
		text_at(["Grow marigolds","Serve hot chai","Light the gully"][i],149,y+71,18,OCEAN,0,true,177,-1)
		if done:
			_j_stamp(426,y+38,21)
			text_at("Built",426,y+80,18,OCEAN)
		else:btn("h"+str(i),str(game.COSTS[i]),358,y+22,139,56,GOLD,22,4)
	box(23,818,494,113,J_SHADE,23)
	icon(11,82,870,92)
	text_at(str(game.val("secrets"))+" shop secrets",147,850,23,GOLD,0,false,346,-1)
	text_at("Look for a gift near the shop exit.",147,893,19,PAPER,0,true,350,-1)

func _j_arrow(x,y,direction):
	var tip=Vector2(x,y)
	var back=Vector2(direction.y,-direction.x)*13
	var v=tip-direction*13
	draw_polyline(PackedVector2Array([v-back,tip,v+back]),PAPER,8,true)

func _j_controls():
	var move_titles=["Dodge","Jump","Slide"]
	var keys=["A / D","W","S"]
	for i in 3:
		var x=103+i*167
		var tint=[J_BLUE,J_GREEN,Color("dd4a58")][i]
		card(x-73,133,146,192,tint,25)
		_j_well(x,194,46,tint.darkened(.28))
		var slide=0 if settled else 4*sin(clock*4.)
		if i==0:
			draw_line(Vector2(x-31,194),Vector2(x+31,194),PAPER,8,true)
			for s in [-1,1]:_j_arrow(x+s*(31+slide*.4),194,Vector2(s,0))
		else:
			var s=-1 if i==1 else 1
			draw_line(Vector2(x,194-s*22+slide),Vector2(x,194+s*27+slide),PAPER,8,true)
			_j_arrow(x,194+s*27+slide,Vector2(0,s))
		text_at(move_titles[i],x,264,22,WHITE,4)
		text_at(["Swipe sideways","Swipe up","Swipe down"][i],x,297,17,PAPER,0,true,130)
	var line="Use the arrows or WASD. P pauses."
	if OS.has_feature("mobile"):line="Tap pause to take a break."
	text_at(line,270,368,20,PAPER,4,true,454)
	card(25,407,490,311)
	var info=[
		[13,"Watch traffic","Dodge vehicles. A crash ends your run."],
		[0,"Cut through shops","Follow the shop sign to find a secret."],
		[12,"Shake off Mummy","Do two tricks after a stumble."]]
	for i in 3:
		var y=463+i*100
		if i>0:box(49,y-52,439,2,Color("e6c894"),1)
		icon(info[i][0],84,y-2,83)
		text_at(info[i][1],138,y-19,21,INK,0,false,347,-1)
		text_at(info[i][2],138,y+15,19,OCEAN,0,true,351,-1)

func _j_powers():
	var info=[
		[15,"Fury","Six tricks charge a smash boost."],
		[13,"Auto","Drive through obstacles."],
		[14,"Kite","Steer to grab airborne coins."],
		["M","Magnet","Pull in nearby coins."],
		["S","Tiffin shield","Block a hit."],
		["J","PT shoes","Jump higher."],
		["2X","Double marks","Earn twice the points."],
		["N","Nani","Get eight seconds of cover."]]
	for i in info.size():
		var x=24+(i%2)*252
		var y=126+floori(i*.5)*151
		card(x,y,239,128,PAPER,19)
		var symbol=info[i][0]
		if symbol is int:icon(symbol,x+46,y+48,79)
		else:
			_j_well(x+46,y+48,29,[J_GREEN,J_PURPLE,J_BLUE,J_ORANGE][i%4])
			text_at(symbol,x+46,y+46,22,WHITE,4)
		text_at(info[i][1],x+156,y+45,20,INK,0,false,134)
		text_at(info[i][2],x+119,y+101,17,OCEAN,0,true,217)

func help():
	dim()
	var y=53-pad*.58
	arrow("home",51,y)
	sound(489,y)
	text_at("How to play" if not help_page else "Power-ups",270,y,32,PAPER,6,false,320)
	if help_page:_j_powers()
	else:_j_controls()
	btn("hints","Jump hints   /   "+("Always" if game.val("hints") else "Intro runs"),44,758,452,60,MINT,19)
	btn("guide","See controls" if help_page else "See power-ups",44,845,452,70,GOLD,23,1 if help_page else 15)

func _j_medals():
	var selected=BADGES[journal_index]
	var count=0
	var v=_j_badge_value(selected)
	var complete=v>=selected[4]
	_j_prize(24,217,492,174,J_PURPLE)
	var pop=0. if settled else sin(clampf((clock-_medal_time)/.24,0.,1.)*PI)
	_j_well(111,302,70,Color("58329a"))
	icon(selected[0],111,300,132+pop*14)
	if complete:
		_j_stamp(159,342,21)
		starburst(62,253,11)
	else:icon(7,159,342,45)
	text_at(selected[1],343,255,25,GOLD,5,false,290)
	text_at(selected[2],343,292,20,PAPER,0,true,290)
	bar(209,319,268,14,float(v)/selected[4],MINT)
	var label="Earned" if complete else number(v)+" / "+number(selected[4])
	text_at(label,343,356,18,PAPER,3,false,265)
	for i in BADGES.size():
		var b=BADGES[i]
		var earned=_j_badge_value(b)>=b[4]
		if earned:count+=1
		var key="medal_"+str(i)
		var active=journal_index==i
		var x=87+(i%4)*122
		var y=478+floori(i*.25)*125
		taps[key]=Rect2(x-58,y-54,116,111)
		y+=4 if pressed==key else (-3 if hover==key else 0)
		var tint=GOLD if active else (J_AQUA if earned else Color("536a91"))
		box(x-57,y-55,114,115,INK,28)
		box(x-54,y-52,108,109,tint.darkened(.34),25)
		box(x-54,y-52,108,104,tint,25)
		box(x-48,y-46,96,92,Color("24325a") if not earned else Color("fff0c2"),21)
		icon(b[0],x,y,92,WHITE if earned or active else Color("a5c3e0cc"))
		if recent_badges&(1<<i):starburst(x+31,y-33,11)
		if not earned:icon(7,x+30,y+28,40)
		elif active:starburst(x-34,y-33,8+sin(clock*4)*2)
	box(23,812,494,115,J_SHADE,24)
	icon(5,83,868,92)
	text_at(str(count)+" / "+str(BADGES.size())+" earned",146,847,24,GOLD,0,false,343,-1)
	text_at("Tap a badge to see its challenge.",146,891,20,PAPER,0,true,343,-1)

func _j_records():
	var metrics=[
		[5,"Best score",number(game.val("best"))],
		[12,"Best distance",number(game.val("farthest"))+" m"],
		[6,"Story",str(game.val("story"))+" / 10"],
		[15,"Best combo",str(game.val("max_combo"))+"x"],
		[0,"Total run",number(game.val("lifetime_m"))+" m"],
		[4,"Coins found",number(game.val("lifetime_coins"))],
		[9,"Shortcuts",number(game.val("shops_taken"))],
		[11,"Secrets",number(game.val("secrets"))],
		[3,"Full trails",number(game.val("perfect_trails"))],
		[13,"Smashes",number(game.val("total_smashes"))]]
	for i in metrics.size():
		var m=metrics[i]
		var x=24+(i%2)*254
		var y=220+floori(i*.5)*144
		card(x,y,237,117,PAPER,20)
		icon(m[0],x+46,y+55,75)
		text_at(m[1],x+154,y+36,16,OCEAN,0,false,145)
		text_at(m[2],x+154,y+79,23,INK,0,false,145)

func trophies():
	_j_page("Trophy room")
	for i in 2:
		var active=(i==1)==journal_stats
		btn("j_awards" if i==0 else "j_stats",["Badges","Stats"][i],25+i*252,118,238,61,GOLD if active else J_BLUE,21,5 if i==0 else 3)
	if journal_stats:_j_records()
	else:_j_medals()
