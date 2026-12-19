extends Control
# All screen geometry uses 540 x 960 design units. The atlas stays intact.
const DISPLAY=preload("res://bungee.ttf")
const FACE=preload("res://nunito.ttf")
const ICONS=preload("res://ui/icons.png")
const MAP=preload("res://ui/map.png")
const INK=Color("131e42")
const OCEAN=Color("07567b")
const PAPER=Color("fff4d5")
const GOLD=Color("ffcd25")
const RED=Color("ff6142")
const TEAL=Color("08bfa4")
const MINT=Color("76f4c1")
const BLUE=Color("138fee")
const ROSE=Color("f84d79")
const DULL=Color("52778a")
const FADE=Color("07192880")
const WHITE=Color.WHITE
const CROPS=[
	Rect2(8,22,304,289),Rect2(321,13,297,300),Rect2(618,24,326,287),Rect2(951,11,275,304),
	Rect2(10,328,293,300),Rect2(313,326,311,302),Rect2(632,336,300,286),Rect2(960,322,259,302),
	Rect2(8,634,292,300),Rect2(313,634,310,298),Rect2(625,645,314,280),Rect2(945,635,302,297),
	Rect2(7,952,303,283),Rect2(313,946,313,301),Rect2(646,933,268,314),Rect2(918,934,327,310)]
var face=FontVariation.new()
var taps={}
var pressed=""
var hover=""
var styles={}
const Enamel=preload("res://ui/enamel.gd")
var enamel_cache={}

func relief(key,x,y):
	draw_mesh(enamel_cache[key],null,Transform2D(0.,Vector2(x,y)))

var k=1.
var origin=Vector2.ZERO
var pad=0.
var game
var clock=0.
var widths={}
var safe_rect=Rect2i()
var measured_size=Vector2i.ZERO
var settled=false
var elapsed=0.
var state=""
var map_zoom=1.
var gradient=GradientTexture2D.new()

func _ready():
	face.base_font=FACE
	face.variation_opentype={TextServerManager.get_primary_interface().name_to_tag("wght"):850}
	gradient.gradient=Gradient.new()
	gradient.gradient.colors=PackedColorArray([Color("07283c00"),Color("092139ea")])
	gradient.fill_to=Vector2(0,1)
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS

func hit(p):
	var q=(p-origin)/k
	for a in taps:
		if taps[a].has_point(q):return a
	return ""

func frame():
	var inset=Vector2.ZERO
	var available=size
	if OS.has_feature("mobile"):
		var phys=get_window().size
		if phys!=measured_size:
			safe_rect=DisplayServer.get_display_safe_area()
			measured_size=phys
		var safe=safe_rect
		if safe.has_area() and phys.x>0 and phys.y>0:
			var ratio=size/Vector2(phys)
			inset=Vector2(safe.position)*ratio
			available=Vector2(safe.size)*ratio
	k=minf(available.x/540.,available.y/960.)
	origin=inset+(available-Vector2(540,960)*k)*.5
	pad=(available.y/k-960.)*.5
	taps.clear()
	draw_set_transform(origin,0,Vector2.ONE*k)

func full(c):
	draw_rect(Rect2(-origin/k-Vector2.ONE,size/k+Vector2.ONE*2),c)

func scene(tex,tint=WHITE):
	full(INK)
	map_zoom=clampf(1.+pad/480.,1.,1.32)
	var extent=Vector2(540,960)*map_zoom
	draw_texture_rect(tex,Rect2(Vector2(270,480)-extent*.5,extent),false,tint)

func box(x,y,w,h,c,r=14):
	if w<=0 or h<=0:return
	var key=[c,r]
	if not styles.has(key):
		var b=StyleBoxFlat.new()
		b.bg_color=c
		b.set_corner_radius_all(r)
		styles[key]=b
	draw_style_box(styles[key],Rect2(x,y,w,h))

func width_for(font,s,fs,body):
	var index=-fs if body else fs
	if not widths.has(index):widths[index]={}
	var cache=widths[index]
	if cache.has(s):return cache[s]
	var px=font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,fs).x
	if cache.size()>=128:cache.clear()
	cache[s]=px
	return px

func text_at(words,x,y,fs,color=WHITE,stroke=0,body=false,limit=490,align=0):
	var font=face if body else DISPLAY
	var s=str(words)
	var width=width_for(font,s,fs,body)
	if width>limit:
		fs=maxi(11,floori(fs*limit/width))
		width=width_for(font,s,fs,body)
	var base=Vector2(round(x-width*(align+1)*.5),round(y+fs*(.32 if body else .36)))
	if stroke>0:draw_string_outline(font,base,s,HORIZONTAL_ALIGNMENT_LEFT,-1,fs,stroke,INK)
	draw_string(font,base,s,HORIZONTAL_ALIGNMENT_LEFT,-1,fs,color)

func icon(id,x,y,d,tint=WHITE):
	var part=CROPS[id]
	var dims=part.size*d/maxf(part.size.x,part.size.y)
	draw_texture_rect_region(ICONS,Rect2(Vector2(x,y)-dims*.5,dims),part,tint)

func polygon(points,c):
	draw_colored_polygon(PackedVector2Array(points),c)

func diamond(x,y,r,c):
	polygon([Vector2(x-r,y),Vector2(x,y-r),Vector2(x+r,y),Vector2(x,y+r)],c)

func starburst(x,y,r):
	for i in 4:
		var a=i*PI*.5
		polygon([Vector2(x,y)+Vector2(0,-r).rotated(a),Vector2(x,y)+Vector2(-r*.22,0).rotated(a),Vector2(x,y)+Vector2(r*.22,0).rotated(a)],PAPER)

func button_base(action,x,y,w,h,c,rad=18):
	var down=pressed==action and action!=""
	var offset=5 if down else (-2 if hover==action and action!="" else 0)
	if action!="":taps[action]=Rect2(x-3,y-4,w+6,h+12)
	var key=["btn",w,h,c,rad,offset]
	if not enamel_cache.has(key):
		var slab=Enamel.new()
		var depth=7-offset
		var lip=Color("ce5509") if c==GOLD else c.lerp(Color("1a124a"),.48)
		slab.layer(-4,8-offset,w+8,h+6,rad+4,FADE)
		slab.layer(-4,-4,w+8,h+8+depth,rad+4,INK)
		slab.layer(0,0,w,h+depth,rad,c,lip)
		slab.layer(0,0,w,h,rad,c.lightened(.34),c.lerp(lip,.43))
		slab.layer(2,1,w-4,h-5,rad-2,c.lightened(.16),c)
		slab.layer(3,1,w-6,h*.53,mini(rad-2,int(h*.265)),c.lightened(.48),c.lightened(.12))
		slab.layer(rad*.7,2,w-rad*1.4,3,2,Color("ffffffac"))
		slab.layer(rad*.96,5,w*.14,2,1,Color("ffffff80"))
		enamel_cache[key]=slab.finish()
	relief(key,x,y+offset)
	return y+offset

func btn(action,label,x,y,w,h,c=TEAL,fs=22,symbol=-1):
	var pos=button_base(action,x,y,w,h,c,mini(20,int(h*.4)))
	var fg=INK if c in [PAPER,GOLD,MINT] else WHITE
	if symbol>=0:icon(symbol,x+h*.51,pos+h*.48,h*.77)
	var margin=h*.73 if symbol>=0 else 0.
	var cx=x+w*.5+margin*.5
	var cy=pos+h*.5-1
	text_at(label,cx,cy+2,fs,Color("fff5b2") if fg==INK else INK,0 if fg==INK else 4,false,w-margin-18)
	text_at(label,cx,cy,fs,fg,0 if fg==INK else 3,false,w-margin-18)

func circle(action,x,y,r,c):
	taps[action]=Rect2(x-r-4,y-r-4,2*r+8,2*r+10)
	var dy=4 if pressed==action else (-2 if action==hover else 0)
	var center=Vector2(x,y+dy)
	var key=["round",r,c,dy]
	if not enamel_cache.has(key):
		var slab=Enamel.new()
		for part in [[7,r+4,FADE,FADE],[5,r+3,INK,INK],[5,r,c,c.lerp(INK,.48)],[dy,r+3,INK,INK],[dy,r,c.lightened(.35),c]]:
			var d=part[1]
			slab.layer(-d,part[0]-d,d*2,d*2,d,part[2],part[3])
		enamel_cache[key]=slab.finish()
	relief(key,x,y)
	draw_arc(center,r-2,.24,2.87,24,c.lerp(INK,.19),4,true)
	draw_arc(center,r-4,3.65,5.58,24,c.lightened(.72),3,true)
	draw_circle(center+Vector2(-r*.78,-r*.27),2,WHITE,true,-1,true)
	return y+dy

func arrow(action,x,y,left=true,c=PAPER):
	var cy=circle(action,x,y,28,c)
	var side=-1 if left else 1
	var pts=[Vector2(x-4*side,cy-11),Vector2(x+7*side,cy),Vector2(x-4*side,cy+11)]
	draw_polyline(PackedVector2Array(pts),INK,7,true)

func sound(x,y):
	var p=circle("sound",x,y,25,PAPER)
	box(x-14,p-5,8,10,INK,2)
	polygon([Vector2(x-9,p-4),Vector2(x+1,p-12),Vector2(x+1,p+12),Vector2(x-9,p+4)],INK)
	if game.val("muted"):
		for s in [-1,1]:draw_line(Vector2(x+6,p-5*s),Vector2(x+15,p+5*s),RED,4,true)
	else:
		for r in [8,14]:draw_arc(Vector2(x,p),r,-.81,.81,16,INK,3,true)

func counter(id,value,x,y,w=138):
	var key=["counter",w]
	if not enamel_cache.has(key):
		var slab=Enamel.new()
		slab.layer(-3,-23,w+6,54,27,INK)
		slab.layer(-1,-22,w+2,48,24,Color("fff0b7"),Color("f4a324"))
		slab.layer(1,-20,w-2,44,22,INK)
		slab.layer(10,-17,w-17,18,10,Color("354776"),Color("243961"))
		enamel_cache[key]=slab.finish()
	relief(key,x,y)
	icon(id,x+18,y,56)
	text_at(value,x+w*.5+15,y+1,22,GOLD if id==4 else WHITE,0,false,w-48)

func card(x,y,w,h,c=PAPER,r=24):
	box(x-5,y+7,w+10,h+7,FADE,r+5)
	box(x-4,y-4,w+8,h+14,INK,r+4)
	box(x,y+4,w,h+2,c.lerp(INK,.35),r)
	box(x,y,w,h,c,r)
	box(x+4,y+1,w-8,mini(r,14),c.lightened(.32),mini(7,r))
	box(x+r,y+2,w-r*2,3,Color("ffffff99"),2)

func bar(x,y,w,h,t,c):
	box(x-2,y-2,w+4,h+4,INK,int(h/2)+2)
	box(x,y,w,h,Color("306076"),int(h/2))
	var length=w*clampf(t,0,1)
	if length<2:return
	box(x,y,length,h,c,int(h/2))
	box(x+3,y+1,length-6,h*.34,c.lightened(.46),3)

func rosette(x,y,r):
	for j in 8:
		draw_circle(Vector2(x,y)+Vector2(r*.58,0).rotated(j*PI*.25),r*.34,RED,true,-1,true)
	draw_circle(Vector2(x,y),r*.44,GOLD)
	diamond(x,y,r*.28,OCEAN)

func banner(title,y,w=360,accent=OCEAN,fs=32):
	var x=270-w*.5
	for side in [-1,1]:
		var p=Vector2(270+side*(w*.5-8),y+10)
		polygon([p+Vector2(0,-26),p+Vector2(side*43,-27),p+Vector2(side*32,0),p+Vector2(side*43,26),p+Vector2(0,26)],Color("cb4136"))
	box(x-4,y-36,w+8,78,INK,19)
	box(x,y-32,w,66,Color("ef9c29"),16)
	box(x,y-32,w,62,GOLD,16)
	box(x+4,y-28,w-8,54,accent,13)
	for a in [x+24,x+w-24]:rosette(a,y,13)
	text_at(title,270,y-2,fs,PAPER,4,false,w-76)

func dim():
	scene(MAP)
	full(Color("071f37c9"))

func top(title):
	var y=56.-pad*.63
	arrow("home",50,y)
	text_at(title,237,y,32,PAPER,7,false,293)
	counter(4,game.val("bank"),391,y,130)

func number(n):
	var s=str(int(n))
	var offset=s.length()-3
	while offset>0:
		s=s.insert(offset,",")
		offset-=3
	return s
