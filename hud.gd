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
	rect(167,646,206,42,INK,21)
	txt("BEST   "+str(game.val("best")),270,673,20,PAPER)
	btn("run","BHAAG!",79,702,382,83,YELLOW,43)
	draw_colored_polygon(PackedVector2Array([Vector2(389,727),Vector2(389,760),Vector2(414,743)]),INK)
	btn("story","STORY",34,811,147,65,PAPER,21)
	btn("closet","OUTFITS",196,811,148,65,LIME,20)
	btn("daily","DAILY",359,811,147,65,PAPER,21)
	txt("SPACE to run    /    Swipe or use arrow keys" if not OS.has_feature("mobile") else "Swipe to dodge, jump and slide",270,925,17,PAPER,5,BIG)
func panel(top,h,title):
	rect(27,top+7,486,h,INK,30)
	rect(27,top,486,h,INK,30)
	txt(title,270,top+66,34,YELLOW)
func subpage():
	if game.page!="closet":rect(-250,-550,1100,2100,Color("15214199"),0)
	match game.page:
		"story":
			panel(71,728,"Story mode")
			for j in 10:
				var t=155+j*61
				var unlocked=j<=game.val("story")
				var label="%02d    "%(j+1)+game.STORIES[j]
				if unlocked:btn("l"+str(j),label,51,t,438,49,LIME if game.val("story")==j else NAVY,18)
				else:txt(label+"   /   LOCKED",270,t+32,16,Color("a4b4ce"))
		"closet":
			balance()
			panel(490,319,"Outfits")
			for j in 3:
				var tag="Wear" if j==0 or game.val("c"+str(j)) else str(j*100)+" coins"
				var current=j==game.val("suit")
				btn("c"+str(j),game.costumes[j]+"    /    "+("On" if current else tag),54,577+j*73,432,55,LIME if current else PAPER,19)
		"daily":
			panel(116,670,"Daily kaands")
			txt("Finish a run to bank coins and distance.",270,226,21,PAPER,0,SMALL)
			for j in 3:
				var v=game.val(["metres","cash","jumps"][j])
				var goal=[500,80,20][j]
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
			panel(87,724,"How to play")
			var lines=["Swipe to play" if OS.has_feature("mobile") else "Swipe or use arrow keys / WASD","Left and right change lanes.","Jump red barriers. Slide under purple.","Dodge autos, carts and water tanks.","Follow the coins for a clear path.","Two hits in 8 seconds? Pakde gaye!","M    Coin magnet        S    Shield","J    Jump higher        2X    Score","N    Nani's help        >>    Boost","Pause at the top right." if OS.has_feature("mobile") else "P pauses. Space jumps or retries."]
			for j in lines.size():txt(lines[j],270,213+j*55,22,LIME if j==0 or j in [6,7,8] else PAPER,0,SMALL)
	btn("home","Back",115,847,310,64)
func runner():
	var g=game
	rect(18,22,188,79,INK,19)
	txt("%06d"%g.score,112,62,29)
	txt(str(int(g.distance))+" M"+(" / "+str(g.target) if g.target else ""),112,87,15,LIME)
	rect(319,22,121,55,INK,24)
	draw_circle(Vector2(344,49),14,YELLOW)
	txt(g.coins,392,57,21)
	btn("pause","II",457,22,61,54,PAPER,24)
	if g.zone_timer>0:
		txt(g.AREAS[g.area],270,175,26,YELLOW,8)
	if g.danger>0:
		rect(138,813,264,52,INK)
		txt("Mummy is close!",270,839,18,Color("ff8064"))
		rect(155,849,230*g.danger/8,7,RED,3)
	if g.power>0:
		rect(96,876,348,55,INK)
		txt(g.effect+"    "+str(ceili(g.power))+"s",270,912,21,LIME)
	elif g.distance<37 and g.danger<=0:
		txt("Swipe or use arrows" if not OS.has_feature("mobile") else "Swipe to move",270,908,20,PAPER,6)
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
			txt("Report card",270,333,33,INK)
			txt("CHINTU    /    MATHS",270,381,18,INK)
			txt("3 / 100",270,480,75,RED)
			draw_line(Vector2(126,508),Vector2(410,500),RED,6)
			txt("CHINTUUU!",270,573,32,INK)
			txt("Tap to skip",270,703,20,PAPER,5)
		"pause":
			panel(266,416,"Paused")
			btn("resume","Resume",85,368,370,67)
			btn("again","Restart",85,460,370,67,PAPER)
			btn("home","Home",85,552,370,67,NAVY)
		_:
			var win=g.mode=="won"
			panel(203,553,"Level clear!" if win else "Pakde gaye!")
			txt("NEW BEST!" if g.record else ("+25 bonus coins" if win else "Ho gayi exercise?"),270,320,24,LIME)
			txt(g.score,270,422,74)
			txt(str(int(g.distance))+" m    /    "+str(g.coins)+" coins",270,478,24,YELLOW)
			if win and g.stage==9:btn("home","Story complete",72,524,396,73)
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
	elif game.mode=="caught" and game.caught_time>0:txt("Ruk ja, beta!",270,238,35,YELLOW,8)
	elif game.mode=="run":runner()
	else:overlay()
	if game.notice>0:
		rect(47,209,446,57,INK,26)
		txt(game.toast,270,247,22,YELLOW)
