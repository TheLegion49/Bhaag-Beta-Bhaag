extends Control
const BIG=preload("res://bungee.ttf")
const SMALL=preload("res://nunito.ttf")
const INK=Color("192142")
const PAPER=Color("fff4d3")
const YELLOW=Color("ffcd32")
const LIME=Color("70f2bd")
const RED=Color("ff5845")
const NAVY=Color("2d3861")
var game
var taps={}
var shift=Vector2.ZERO
var k=1.

var styles={}
func hit(p):
	for a in taps:
		if taps[a].has_point((p-shift)/k):return a
	return ""
func rect(x,y,w,h,c,r=16):
	var key=[c,r]
	if not styles.has(key):
		var style=StyleBoxFlat.new()
		style.bg_color=c
		style.set_corner_radius_all(r)
		style.anti_aliasing=true
		styles[key]=style
	draw_style_box(styles[key],Rect2(x,y,w,h))
func txt(s,x,y,sz,c=PAPER,edge=0,font=BIG):
	var v=str(s)
	var pos=Vector2(round(x-font.get_string_size(v,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x/2),round(y))
	if edge:draw_string_outline(font,pos,v,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,edge,INK)
	draw_string(font,pos,v,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,c)
func btn(action,s,x,y,w,h,c=YELLOW,fs=23):
	var dark=c==INK or c==NAVY
	rect(x-3,y-3,w+6,h+11,INK,18)
	rect(x,y,w,h,c,16)
	rect(x+11,y+3,w-22,4,Color(1,1,1,.16),2)
	txt(s,x+w*.5,y+h*.5+fs*.37,fs,PAPER if dark else INK)
	taps[action]=Rect2(x-3,y-3,w+6,h+8)
func balance():
	rect(20,22,143,51,INK,25)
	draw_circle(Vector2(46,47),17,Color("ff8b15"))
	draw_circle(Vector2(46,46),14,YELLOW)
	draw_colored_polygon(PackedVector2Array([Vector2(46,37),Vector2(53,46),Vector2(46,55),Vector2(39,46)]),Color("ed8b0e"))
	txt(game.val("bank"),105,55,21)
	btn("sound","SFX OFF" if game.val("muted") else "SFX ON",348,22,101,46,NAVY,15)
	btn("help","?",465,22,52,46,PAPER,23)
func home():
	balance()
	draw_set_transform(shift+Vector2(270,184)*k,-.05,Vector2.ONE*k*.91)
	for line in [["BHAAG",0,0,94,YELLOW],["BHAAG!",0,119,89,PAPER]]:
		txt(line[0],line[1]+3,line[2]+9,line[3],RED,21)
		txt(line[0],line[1],line[2],line[3],line[4],13)
	rect(-91,3,182,54,INK,13)
	rect(-83,7,166,45,RED,10)
	txt("BETA",0,44,38,PAPER)
	for s in [-1,1]:
		for a in 3:
			draw_line(Vector2(s*101,16+13*a),Vector2(s*(165-16*a),16+13*a),INK,11)
			draw_line(Vector2(s*101,15+13*a),Vector2(s*(165-16*a),15+13*a),YELLOW,6)
	draw_set_transform(shift,0,Vector2.ONE*k)
	btn("homebase","Mohalla",177,22,155,46,LIME,18)
	rect(167,646,206,42,INK,21)
	txt("BEST   "+str(game.val("best")),270,673,20,PAPER)
	btn("run","BHAAG!",79,702,382,83,YELLOW,43)
	draw_colored_polygon(PackedVector2Array([Vector2(389,727),Vector2(389,760),Vector2(414,743)]),INK)
	btn("story","STORY",34,811,147,65,PAPER,21)
	btn("closet","RUNNERS",196,811,148,65,LIME,20)
	btn("daily","DAILY",359,811,147,65,PAPER,21)
	txt("SPACE to run    /    Swipe or use arrow keys" if not OS.has_feature("mobile") else "Swipe to dodge, jump and slide",270,925,17,PAPER,5,BIG)
func panel(top,h,title):
	rect(27,top+7,486,h,INK,30)
	rect(27,top,486,h,INK,30)
	txt(title,270,top+66,34,YELLOW)
func subpage():
	if game.page!="closet":rect(-250,-550,1100,2100,Color("15214199"),0)
	match game.page:
		"homebase":
			balance()
			panel(126,663,"My mohalla")
			txt("Decorate the streets on every run.",270,237,21,PAPER,0,SMALL)
			for j in 3:
				var owned=game.val("house"+str(j))
				var t=game.HOUSES[j]+"    /    "+("Built" if owned else str(game.COSTS[j])+" coins")
				btn("h"+str(j),t,51,280+j*92,438,68,LIME if owned else PAPER,19)
			txt("Found on the shops",270,609,19,LIME)
			txt(str(game.val("secrets"))+(" secret" if game.val("secrets")==1 else " secrets"),270,668,32)
			txt("Take a shop lane. Stay centre for the secret.",270,732,20,PAPER,0,SMALL)
		"story":
			panel(71,750,"Story mode")
			txt("Finish    /    Find a secret    /    No hits",270,800,20,PAPER,0,SMALL)
			for j in 10:
				var t=155+j*61
				var unlocked=j<=game.val("story")
				var label="%02d    "%(j+1)+game.STORIES[j]
				if unlocked:
					var bits=game.val("stars"+str(j))
					var marks=(bits&1)+((bits>>1)&1)+((bits>>2)&1)
					btn("l"+str(j),label+"    "+str(marks)+"/3",51,t,438,49,LIME if game.val("story")==j else NAVY,17)
				else:txt(label+"   /   LOCKED",270,t+32,16,Color("a4b4ce"))
		"closet":
			balance()
			panel(429,389,"Runners")
			for j in game.costumes.size():
				var tag="Wear" if j==0 or game.val("c"+str(j)) else str(j*100)+" coins"
				if j==3:tag="Select" if game.val("secrets")>=3 else "3 secrets"
				var current=j==game.val("suit")
				btn("c"+str(j),game.costumes[j]+"    /    "+("On" if current else tag),54,512+j*73,432,55,LIME if current else PAPER,19)
		"daily":
			panel(116,670,"Daily kaands")
			txt("Finish a run to bank coins and distance.",270,226,21,PAPER,0,SMALL)
			for j in 3:
				var v=game.val(["metres","cash","jumps"][j])
				var goal=[500,80,6][j]
				var y=283+j*120
				txt(["Run","Coins","Jumps"][j]+"   "+str(mini(v,goal))+" / "+str(goal),166,y+32,18)
				rect(65,y+53,206,11,NAVY,5)
				rect(65,y+53,206*minf(1,float(v)/goal),11,LIME,5)
				if game.val("claimed") & (1<<j):txt("Claimed",395,y+40,18,LIME)
				elif v>=goal:btn("d"+str(j),"+50 coins",302,y,170,62)
				else:txt("+50 coins",391,y+40,17,YELLOW)
			txt("Badges",270,656,26,YELLOW)
			for j in 3:
				var earned=[game.val("runs")>=1,game.val("best")>=2000,game.val("story")==10][j]
				txt(["First run","2K score","Story star"][j],111+j*159,716,16,LIME if earned else Color("8999c1"))
		"help":
			panel(66,750,"How to play")
			btn("hints","Jump hints   /   "+("Always" if game.val("hints") else "Intro runs"),61,736,418,52,LIME,17)
			var lines=["Swipe to play" if OS.has_feature("mobile") else "Swipe or use arrow keys / WASD","Left and right change lanes.","Jump pits and crates. Duck under awnings.","Avoid vehicles and full-sized stalls.","Gold arcs show jumps. Low coins mean duck.","Big crashes end a run. Two stumbles too!","Shop lane = fast route and secret.","Clear 6 moves for Golgappa Fury.","Two clean moves shake Mummy off.","Pause at the top right." if OS.has_feature("mobile") else "P pauses. Space jumps or retries."]
			for j in lines.size():txt(lines[j],270,192+j*55,20,LIME if j==0 or j in [6,7,8] else PAPER,0,SMALL)
	btn("home","Back",115,847,310,64)
func runner():
	var g=game
	if g.rain>0:
		for i in 40:
			var pt=Vector2(fposmod(i*79.-g.timer*88,540.),fposmod(i*107.+g.timer*685,960.))
			draw_line(pt,pt+Vector2(-3,20),Color("b4f0ffba"),2)
	if g.impact_fx>0:
		for x in [0,531]:rect(x,-250,9,1500,RED,0)
	if g.has_power(9):
		for side in [-1,1]:
			for i in 7:
				var y=fmod(300*i+g.timer*900,1170.)-90.
				draw_line(Vector2(270+side*232,y),Vector2(270+side*270,y+66),Color("ffda66a1"),4)
	rect(18,22,183,77,INK,19)
	txt("%06d"%g.score,110,61,27)
	txt(str(int(g.distance))+" M"+(" / "+str(g.target) if g.target else ""),110,86,15,LIME)
	rect(319,22,121,55,INK,24)
	draw_circle(Vector2(344,49),14+g.coin_pop*25,YELLOW)
	txt(g.coins,392,57,20)
	btn("pause","II",457,22,61,54,PAPER,24)
	if g.target:
		rect(22,107,494,8,INK,4)
		rect(22,107,494*minf(1,g.distance/g.target),8,LIME,4)
	if g.zone_timer>0:txt(g.AREAS[g.area],270,155,23,YELLOW,7)
	if g.reward_time>0:txt(g.reward_text,270,322-g.reward_time*20,23,LIME,6)
	if g.chase_hint!="":
		var timed=g.chase_hint in ["JUMP","SLIDE"]
		var prompt=g.chase_hint
		if timed:prompt+=(" NOW" if g.lead_time<=.61 else " SOON")
		rect(125,711,290,57,INK,20)
		txt(prompt,270,747,23,LIME if timed and g.lead_time<=.61 else g.cue_color)
		rect(145,754,250*clampf(g.lead_time/1.95,0,1),5,g.cue_color,2)
	if g.danger>0:
		rect(130,785,280,52,INK)
		txt("Mummy close!   "+str(g.bailout)+"/2",270,811,18,Color("ff8977"))
		rect(150,820,240*g.danger/8,7,RED,3)
	elif g.chain>=2:txt("Combo  x"+str(g.chain),270,816,23,LIME,6)
	if g.ride or g.powers.size():
		var tags=[]
		if g.ride:tags.append(("AUTO" if g.ride==12 else "KITE")+" "+str(ceili(g.ride_left))+"m")
		for i in g.powers:
			tags.append(["Mag","Shield","PT","Fury","2x","Nani"][i-6]+" "+str(ceili(g.powers[i]))+"s")
		var words="   ".join(tags)
		rect(19,847,502,43,INK)
		txt(words,270,875,mini(17,int(650./maxi(1,words.length()))),PAPER)
	elif g.distance<19:txt("Swipe or use arrows" if not OS.has_feature("mobile") else "Swipe to move",270,875,18,PAPER,6)
	rect(49,902,442,42,INK,20)
	txt("Golgappa",142,930,17,YELLOW)
	for j in 6:
		draw_circle(Vector2(249+j*40,923),11,Color("ff7438") if j<g.spices else NAVY)
func overlay():
	var g=game
	rect(-300,-500,1200,2000,Color("10193288"),0)
	match g.mode:
		"intro":
			if g.stage>0:
				panel(267,347,"Level "+str(g.stage+1))
				txt(g.STORIES[g.stage],270,402,30)
				txt(g.STORY_LINES[g.stage],270,464,22,PAPER,0,SMALL)
				txt("Run "+str(g.target)+" m",270,553,32,LIME)
				txt("Tap to skip",270,704,21,PAPER,5)
				return
			rect(73,278,394,341,INK,25)
			rect(73,270,394,341,PAPER,22)
			var incident=g.INTRO_LINES[g.intro_id]
			txt(incident[0],270,333,29,INK)
			txt(incident[1],270,381,18,INK)
			txt(incident[2],270,480,62,RED)
			draw_line(Vector2(126,508),Vector2(410,500),RED,6)
			txt(incident[3],270,573,32,INK)
			txt("Tap to skip",270,703,20,PAPER,5)
		"pause":
			panel(266,416,"Paused")
			btn("resume","Resume",85,368,370,67)
			btn("again","Restart",85,460,370,67,PAPER)
			btn("home","Home",85,552,370,67,NAVY)
		_:
			var win=g.mode=="won"
			panel(203,553,"Level clear!" if win else "Pakde gaye!")
			if win:
				var marks=(g.goal_bits&1)+((g.goal_bits>>1)&1)+((g.goal_bits>>2)&1)
				txt(str(marks)+"/3   Finish   /   Secret   /   No hit",270,727,15,LIME)
			else:txt("Best distance   "+str(g.val("farthest"))+" m" if g.stage<0 else g.STORIES[g.stage],270,728,17,LIME)
			txt(("Nani opened the gate!" if g.stage==9 else "+25 bonus coins") if win else g.failed_line,270,320,20,LIME)
			txt(g.score,270,399,61)
			txt("Sharma Jr. unlocked!" if g.unlocked else ("New best!" if g.record else "Top combo  x"+str(g.peak)+"    /    Secrets  "+str(g.discoveries)),270,438,16,LIME)
			txt(str(int(g.distance))+" m    /    "+str(g.coins)+" coins",270,478,24,YELLOW)
			if win and g.stage==9:btn("storylist","Story complete",72,524,396,73)
			else:btn("next" if win else "again","Next level" if win else "Bhaag again",72,524,396,73,YELLOW,29)
			btn("home","Home",72,620,396,69,NAVY)
func _draw():
	if not game:return
	k=minf(size.x/540.,size.y/960.)
	shift=(size-Vector2(540,960)*k)*.5
	draw_set_transform(shift,0,Vector2.ONE*k)
	taps.clear()
	if game.mode=="menu":
		if game.page=="menu":home()
		else:subpage()
	elif game.mode=="caught" and game.caught_time>0:txt(game.failed_line,270,238,24,YELLOW,8)
	elif game.mode=="run":runner()
	else:overlay()
	if game.notice>0:
		rect(47,183,446,57,INK,26)
		txt(game.toast,270,221,20,YELLOW)
