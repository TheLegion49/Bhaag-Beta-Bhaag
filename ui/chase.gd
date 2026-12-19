extends "res://ui/paint.gd"
# Chase and run summaries share the street sign, enamel and ticket motifs.
const CH_NAVY=Color("132043")
const CH_PANEL=Color("203760")
const CH_SKY=Color("55eafb")
const CH_AMBER=Color("ffae20")
const CH_CREAM=Color("fff6d9")
const CH_POP=Color("ff5268")
const CH_HONEY=Color("fff16c")
const CH_TRACK=Color("354e76")
const CH_SEA=Color("007e95")

func _enamel(x,y,w,h,r=22):
	var key=["hud",w,h,r]
	if not enamel_cache.has(key):
		var faceplate=Enamel.new()
		faceplate.layer(-2,2,w+4,h+4,r+2,Color("06143882"))
		faceplate.layer(-2,-2,w+4,h+4,r+2,INK)
		faceplate.layer(0,0,w,h,r,CH_PANEL,CH_NAVY)
		faceplate.layer(1,1,w-2,h*.54,r-1,Color("334b79"),CH_PANEL)
		faceplate.layer(r*.7,1,w-r*1.4,2,1,Color("94e3ff65"))
		faceplate.layer(r,h-2,w-2*r,2,1,Color("3875b28a"))
		enamel_cache[key]=faceplate.finish()
	relief(key,x,y)

func _relief(words,x,y,fs,c,depth,limit,stroke=5):
	text_at(words,x,y+depth,fs,Color("080d29"),stroke+1,false,limit)
	text_at(words,x,y,fs,c,stroke,false,limit)

func _chevron(x,y,direction,r,c):
	var p=Vector2(x,y)
	var a=Vector2(direction)*r
	var b=a.orthogonal()*.77
	draw_line(p-a*.94,p+a*.8,c,6,true)
	draw_polyline(PackedVector2Array([p+b,p+a*.94,p-b]),c,6,true)

func _flag(x,y):
	draw_line(Vector2(x,y-10),Vector2(x,y+12),PAPER,3,true)
	for i in 6:
		var off=i%3
		var row=i/3
		draw_rect(Rect2(x+1+5*off,y-10+5*row,5,5),WHITE if i%2==0 else CH_NAVY)

func _race_score(y):
	var g=game
	_enamel(33,y-23,198,48)
	_enamel(293,y-23,133,48)
	icon(5,49,y,65)
	text_at(number(g.score),146,y-1,27,WHITE,0,false,148)
	icon(4,298,y,58+g.coin_pop*33)
	text_at(number(g.coins),373,y-1,26,GOLD,0,false,92)
	if g.coin_pop>0:starburst(315,y-18,8+g.coin_pop*20)
	var cy=circle("pause",485,y,30,GOLD)
	for s in [-1,1]:box(480+s*7,cy-12,10,24,INK,3)
	# In Endless the finish flag is the next 250 m marker or the nearer PB.
	var dist=int(g.distance)
	var goal=g.target if g.target else (int(dist/250)+1)*250
	var best=g.val("farthest")
	var record_marker=not g.target and best>dist and best<goal
	if record_marker:goal=best
	var base=0 if g.target else int(dist/250)*250
	var progress=clampf((g.distance-base)/maxf(1.,goal-base),0.,1.)
	_enamel(26,y+44,486,33,16)
	text_at(str(dist)+" m",85,y+60,16,WHITE,0,false,94)
	draw_rect(Rect2(139,y+54,232,12),CH_TRACK)
	if progress>0:
		draw_rect(Rect2(139,y+54,232*progress,12),MINT)
		draw_rect(Rect2(139,y+54,232*progress,4),Color("a3ffe1"))
	for j in 3:draw_rect(Rect2(196+j*58,y+54,2,12),CH_NAVY)
	var dot=Vector2(139+232*progress,y+60)
	draw_circle(dot,8.,CH_NAVY,true,-1,true)
	draw_circle(dot,6.,CH_HONEY,true,-1,true)
	if record_marker:icon(5,396,y+60,28)
	else:_flag(390,y+60)
	text_at(str(goal)+" m",459,y+60,16,CH_HONEY,0,false,89)

func _race_prompt(y):
	var g=game
	var clue=g.chase_hint
	var timed=clue in ["JUMP","SLIDE"]
	var ready=timed and g.lead_time<=.61
	var caption=clue+(" NOW" if ready else " SOON") if timed else clue
	var accent=MINT if ready else g.cue_color
	var dir=Vector2.ZERO
	if clue=="JUMP":dir=Vector2.UP
	elif clue=="SLIDE":dir=Vector2.DOWN
	elif clue.to_lower().contains("left"):dir=Vector2.LEFT
	elif clue.to_lower().contains("right"):dir=Vector2.RIGHT
	var x=111.
	var w=318.
	_enamel(x+8,y-30,w-8,60,23)
	var marker=Vector2(x+22,y)
	draw_circle(marker+Vector2.DOWN*2,35,INK,true,-1,true)
	draw_circle(marker,32,accent,true,-1,true)
	draw_circle(marker+Vector2.UP*2,28,accent.lightened(.18),true,-1,true)
	draw_arc(marker,27,3.77,5.16,13,WHITE,3,true)
	if dir!=Vector2.ZERO:
		var pulse=dir*(sin(clock*19)*2 if ready else 0.)
		_chevron(marker.x+pulse.x,marker.y+pulse.y,dir,15.,INK)
	elif clue.begins_with("Ride"):icon(13,marker.x,marker.y,49)
	else:
		draw_circle(marker,16,INK,false,4,true)
		draw_circle(marker,7,INK)
	text_at(caption,291,y-6,23,accent,0,false,237)
	bar(181,y+12,222,7,g.lead_time/1.95,accent)

func _race_powers(y):
	var g=game
	var ids=g.powers.keys()
	if g.ride:ids.push_front(g.ride)
	var width=minf(120.,512./ids.size())
	for n in ids.size():
		var id=ids[n]
		var x=270.+(n-ids.size()*.5+.5)*width
		var remaining=g.ride_left if id>=12 else g.powers[id]
		var maximum=[12.,16.,12.,5.,14.,8.,48.,48.][id-6]
		var accent=CH_POP if remaining<maximum*.2 else CH_SKY
		var px=x-width*.25
		box(x-width*.5+3,y-22,width-6,45,CH_NAVY,12)
		if id in [8,9,12,13]:
			icon({8:12,9:15,12:13,13:14}[id],px,y-5,minf(41.,width*.4))
		else:text_at(["M","S","","","2X","N"][id-6],px,y-5,18,accent,0,false,width*.35)
		text_at(str(ceili(remaining))+("m" if id>=12 else "s"),x+width*.17,y-5,18,WHITE,0,false,width*.44)
		bar(x-width*.39,y+11,width*.78,5,remaining/maximum,accent)

func _fury_meter(y):
	var g=game
	var live=g.has_power(9)
	var accent=CH_POP if live else GOLD
	_enamel(96,y-20,365,41,19)
	icon(15,105,y-1,68+5.*sin(clock*12) if live else 68.)
	text_at("Fury",177,y,17,CH_HONEY)
	for j in 6:
		var hot=live or j<g.spices
		var c=accent if hot else CH_TRACK
		var x=222+j*38
		var dy=-2.*sin(clock*10-j) if live else 0.
		if not enamel_cache.has(c):
			var chip=Enamel.new()
			chip.layer(0,0,31,22,6,c.darkened(.35))
			chip.layer(0,0,31,18,6,c.lightened(.13),c)
			chip.layer(4,2,23,5,3,c.lightened(.42))
			enamel_cache[c]=chip.finish()
		relief(c,x,y-10+dy)
		if live:diamond(x+15,y-1+dy,5,CH_HONEY)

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
				var yy=fmod(300*i+g.timer*900,1170.)-90.
				draw_line(Vector2(270+side*232,yy),Vector2(270+side*270,yy+66),Color("ffda66a1"),4)
	var y=49.-pad*.76
	_race_score(y)
	if g.notice>0:
		dialogue(g.toast,y+126)
	elif g.zone_timer>0:
		_relief(g.AREAS[g.area],270,y+125,24,PAPER,3,437)
	if g.reward_time>0:
		var top=y+220.-(1.-g.reward_time)*26.
		_relief(g.reward_text,270,top,24,GOLD,3,444)
	if g.chase_hint!="":_race_prompt(729.+pad*.32)
	if g.danger>0:
		var py=804+pad*.45
		_enamel(117,py-26,306,50,17)
		text_at("Mummy close!   "+str(g.bailout)+"/2",270,py-6,18,Color("ff9384"))
		bar(143,py+10,254,7,g.danger/8,CH_POP)
	elif g.chain>=2:
		_relief("x"+str(g.chain)+" combo",270,802+pad*.45,23,CH_HONEY,3,360)
	if g.ride or not g.powers.is_empty():
		_race_powers(861+pad*.56)
	elif g.distance<18:
		text_at("Swipe to move" if OS.has_feature("mobile") else "Swipe or use arrows",270,862+pad*.56,16,WHITE,5)
	_fury_meter(918.+pad*.75)

func dialogue(words,y):
	var w=clampf(face.get_string_size(words,HORIZONTAL_ALIGNMENT_LEFT,-1,24).x+50,172,480)
	var x=270-w*.5
	box(x-4,y-29,w+8,64,INK,27)
	polygon([Vector2(226,y+23),Vector2(262,y+23),Vector2(223,y+47)],INK)
	box(x,y-25,w,55,Color("f9c36b"),23)
	box(x,y-25,w,50,CH_CREAM,23)
	polygon([Vector2(231,y+23),Vector2(255,y+23),Vector2(228,y+39)],Color("f9c36b"))
	text_at(words,270,y,24,INK,0,true,w-30)

# A glazed ticket with a hand-painted double rim. All taps stay in design
# space. Only the illustration and the headline move, never the CTA.
func _ticket(y,bottom,accent=CH_SKY):
	var h=bottom-y
	box(37,y+11,466,h+8,Color("020f2f70"),38)
	box(36,y-5,468,h+17,INK,37)
	box(40,y-1,460,h+7,accent.darkened(.31),34)
	box(40,y-1,460,h+1,accent,34)
	box(46,y+5,448,h-11,CH_NAVY,30)
	box(50,y+9,440,h-18,CH_PANEL,26)
	box(51,y+11,438,70,Color("405b8f"),25)
	box(50,y+50,440,34,CH_PANEL,0)
	box(81,y,296,2,Color("ffffffbc"),1)
	box(390,y,54,2,Color("ffffffbc"),1)
	for side in [-1,1]:
		var start=Vector2(270+side*73,y+8)
		for j in 5:
			var end=Vector2(270+side*(98+j*24),y+10+sin((j+1)*PI/5.)*12)
			draw_line(start,end,CH_AMBER,3,true)
			var tip=(start+end)*.5+Vector2(0,20)
			var fill=[CH_POP,GOLD,MINT,CH_SKY,GOLD][j]
			polygon([start+Vector2.DOWN*3,end+Vector2.DOWN*3,tip+Vector2.DOWN*3],INK)
			polygon([start,end,tip],fill)
			polygon([start,tip,(start+end)*.5],Color("ffffff41"))
			start=end
		var tx=270+side*215
		for j in 4:diamond(tx,y+125+j*82,3,Color("5286b0"))
	for x in [65,475]:
		for yy in [y+25,bottom-25]:
			draw_circle(Vector2(x,yy),6,INK,true,-1,true)
			draw_circle(Vector2(x,yy-1),5,CH_AMBER,true,-1,true)
			draw_circle(Vector2(x-1,yy-3),2,CH_CREAM,true,-1,true)

func _prize_ribbon(y,words,accent):
	for side in [-1,1]:
		var p=Vector2(270+side*212,y+14)
		var ribbon=[p+Vector2(0,-23),p+Vector2(side*50,-23),p+Vector2(side*38,2),p+Vector2(side*51,26),p+Vector2(0,26)]
		polygon(ribbon,accent.darkened(.34))
		polygon([p+Vector2(side*29,18),p+Vector2(0,26),p+Vector2(0,15)],CH_NAVY)
	box(25,y-36,490,79,CH_NAVY,17)
	box(28,y-33,484,73,accent.darkened(.44),14)
	box(28,y-33,484,66,accent,14)
	box(31,y-31,478,31,accent.lightened(.21),12)
	box(43,y-30,454,3,Color("ffffff69"),2)
	box(43,y+27,454,2,Color("ffeab783"),1)
	for x in [55,485]:
		for dy in [-13,0,13]:diamond(x,y+dy,8 if dy==0 else 4,CH_HONEY if dy==0 else CH_CREAM)
	_relief(words,270,y-2,39,CH_CREAM,4,386)

func _fan(y):
	var center=Vector2(270,y)
	for i in 14:
		var a=TAU*i/14.+clock*.12
		var dir=Vector2.RIGHT.rotated(a)
		var span=dir.orthogonal()
		var end=center+dir*209.
		draw_colored_polygon(PackedVector2Array([center+dir*26.,end-span*26.,end+span*26.]),Color("fff2b619"))

func _hero(id,y,size_px):
	var arrival=1. if settled else clampf(elapsed/.32,0.,1.)
	var zoom=1.+sin(PI*arrival)*.12-(1.-arrival)*.22
	var y_pos=y+sin(clock*3.)*4.
	icon(id,270,y_pos,size_px*zoom)
	for i in [-1,1]:
		var loc=Vector2(270+i*size_px*.72,y_pos+i*17)
		starburst(loc.x,loc.y,11+sin(clock*4.+i)*4.)
		diamond(loc.x+i*20.,loc.y-19.,5.,GOLD)
		starburst(loc.x-i*21.,loc.y-40.,5.)

func _perforation(y):
	for i in 22:draw_rect(Rect2(86+i*17,y,10,3),Color("718ba5"))
	for x in [72,468]:diamond(x,y+1,5,CH_SKY)

func _totals(y,counts):
	var labels=["Distance","Coins","Secrets"]
	for i in 3:
		var x=133+i*137
		if i:box(x-70,y+2,3,67,Color("547097"),1)
		icon([12,4,11][i],x,y,59)
		text_at(counts[i],x,y+44,22,WHITE,0,false,117)
		text_at(labels[i],x,y+71,17,Color("bce2ff"),0,true,118)

func _stars(y,bits):
	for i in 3:
		var x=133+i*137
		var won=(bits&(1<<i))!=0
		var pop=0.
		if won and not settled:pop=sin(PI*clampf((elapsed-.27-.13*i)/.32,0.,1.))
		icon(6,x,y-5*pop,62.+pop*13 if won else 52.,WHITE if won else Color("80b7d687"))
		if pop>.3:starburst(x+25,y-22,pop*14.)
		text_at(["Finish","Secret","No hits"][i],x,y+40,15,CH_HONEY if won else Color("b7ceef"),0,false,117)

func _confetti():
	for j in 36:
		var x=fposmod(j*79.+sin(clock+j)*16.,552.)-6
		var y=fposmod(j*133.+clock*(54+j%7*14),1160.)-100
		var v=Vector2(0,7).rotated(j*4.+clock*2.)
		var p=Vector2(x,y)
		draw_line(p-v,p+v,[CH_POP,MINT,GOLD,WHITE][j%4],4,true)

func intro():
	var g=game
	var story=g.stage>=0
	var headline=g.STORIES[g.stage] if story else g.INTRO_LINES[g.intro_id][0]
	var sub=g.STORY_LINES[g.stage] if story else g.INTRO_LINES[g.intro_id][1]
	var big=str(g.target)+" m" if story else g.INTRO_LINES[g.intro_id][2]
	var remark="Level "+str(g.stage+1) if story else g.INTRO_LINES[g.intro_id][3]
	full(Color("091735a1"))
	_fan(297)
	var angle=0. if settled else -.032*clampf(g.intro,0.,1.)
	draw_set_transform(origin+Vector2(270,439)*k,angle,Vector2.ONE*k)
	card(-220,-155,440,350,CH_CREAM,21)
	for j in 8:draw_line(Vector2(-214,-97+j*37),Vector2(214,-97+j*37),Color("a6cedd"),1.6)
	draw_line(Vector2(-174,-150),Vector2(-174,191),Color("ef9f8c"),2)
	for j in 3:
		draw_circle(Vector2(-202,1+j*66),7,Color("c7b98f"),true,-1,true)
		draw_circle(Vector2(-202,3+j*66),6,CH_NAVY,true,-1,true)
	box(-184,-132,368,51,CH_NAVY,13)
	box(-184,-136,368,51,CH_SEA,13)
	box(-180,-133,360,22,Color("ffffff30"),10)
	text_at(headline,0,-112,26,WHITE,0,false,342)
	text_at(sub,0,-50,21,INK,0,true,377)
	text_at(big,0,16,61,Color("c9323f"),0,false,373)
	draw_line(Vector2(-136,65),Vector2(144,53),Color("df3b46"),5,true)
	draw_line(Vector2(-76,72),Vector2(103,62),Color("df3b46"),2,true)
	text_at(remark,0,119,29,INK,0,false,377)
	if story:
		for j in 3:
			icon(6,-36+j*36,161,31,WHITE if game.val("stars"+str(g.stage))&(1<<j) else Color("4c61867a"))
	draw_set_transform(origin,0,Vector2.ONE*k)
	_hero(0 if story else [3,1,2,12][g.intro_id],232,130)
	var duration=2.25 if g.stage>0 else 1.85
	_enamel(137,685,266,54,22)
	text_at("Tap to skip" if OS.has_feature("mobile") else "Space to skip",270,704,19,WHITE)
	bar(166,720,208,7,g.intro/duration,GOLD)

func pause_screen():
	var g=game
	full(Color("091334ca"))
	_fan(183)
	_ticket(177,791)
	_hero(12,157,144)
	_prize_ribbon(257,"Paused",Color("067eb8"))
	var title="Endless" if g.stage<0 else "Level "+str(g.stage+1)
	text_at(title+"   /   "+g.AREAS[g.area],270,321,18,CH_SKY,0,false,386)
	_totals(381,[str(int(g.distance))+" m",number(g.coins),g.discoveries])
	_perforation(478)
	if g.stage>=0:
		text_at(g.STORIES[g.stage],270,498,21,CH_CREAM,0,false,375)
		bar(91,528,237,15,g.distance/g.target,MINT)
		text_at(str(maxi(0,ceili(g.target-g.distance)))+" m left",391,535,18,WHITE,0,true,114)
	else:
		icon(5,111,517,58)
		text_at("Best distance",154,504,18,CH_SKY,0,true,190,-1)
		text_at(str(g.val("farthest"))+" m",154,532,23,WHITE,0,false,142,-1)
		text_at("Top combo",380,504,18,CH_SKY,0,true,125)
		text_at("x"+str(g.peak),380,532,23,WHITE,0,false,120)
	btn("resume","Resume",83,586,374,74,GOLD,30)
	btn("again","Retry",83,690,175,61,TEAL,22)
	btn("home","Home",282,690,175,61,BLUE,22)
	sound(460,102)
	btn("hints","Hints  /  "+("Always" if g.val("hints") else "Intro runs"),112,834,316,57,MINT,18)

func results(win):
	var g=game
	var event=win or g.record
	var story=g.stage>=0
	full(Color("080f2ac8"))
	if event:_confetti()
	_fan(132)
	_ticket(141,861,GOLD if event else CH_POP)
	_hero(5 if event else 1,120,157)
	_prize_ribbon(234,"Level clear!" if win else "Pakde gaye!",CH_SEA if win else Color("d43751"))
	var subtitle=("Nani opened the gate!" if g.stage==9 else g.STORIES[g.stage]) if win else g.failed_line
	if subtitle=="":subtitle="Mummy caught up!"
	if g.unlocked:subtitle="Sharma Jr. unlocked!"
	text_at(subtitle,270,295,20,WHITE,0,true,387)
	# Live score is banked before this screen opens. Animate its display only.
	var t=1. if settled else clampf(elapsed/.48,0.,1.)
	var score=roundi(g.score*(1.-pow(1.-t,3)))
	box(80,321,380,106,Color("4a6798"),21)
	box(80,319,380,105,CH_NAVY,21)
	for side in [-1,1]:
		for j in 3:diamond(270+side*(76+j*15),344,5.-j,CH_AMBER if j==0 else CH_SKY)
	var tag="New best!" if g.record else "Score"
	text_at(tag,270,344,17,CH_SKY)
	_relief(number(score),270,386,52,CH_HONEY,4,339,4)
	_totals(463,[str(int(g.distance))+" m",number(g.coins),g.discoveries])
	_perforation(562)
	if win:
		_stars(608,g.goal_bits)
		text_at("+25 bonus coins",270,686,19,MINT,0,false,360)
	elif story:
		text_at(g.STORIES[g.stage],270,603,22,WHITE,0,false,376)
		bar(86,634,368,15,g.distance/g.target,CH_SKY)
		text_at(str(maxi(0,ceili(g.target-g.distance)))+" m left    /    Top combo x"+str(g.peak),270,679,17,CH_SKY,0,false,372)
	else:
		var labels=["Best distance","Top combo","Full trails"]
		var values=[str(g.val("farthest"))+" m","x"+str(g.peak),str(g.total_trails)]
		for i in 3:
			var x=133+i*137
			text_at(labels[i],x,606,17,CH_SKY,0,true,128)
			text_at(values[i],x,642,23,WHITE,0,false,120)
		text_at("Pocket money   "+number(g.val("bank")),270,686,18,MINT,0,false,372)
	var next="storylist" if win and g.stage==9 else ("next" if win else "again")
	var label="Story complete" if next=="storylist" else ("Next level" if win else "Bhaag again!")
	btn(next,label,76,725,388,78,GOLD,29)
	if g.ui.recent_badges:
		btn("home","Home",50,882,158,53,TEAL,20)
		btn("trophies","New badges",224,882,266,53,BLUE,19,5)
	else:btn("home","Home",165,882,210,53,TEAL,20)
