extends Node3D
const Art=preload("res://art.gd")
const Hud=preload("res://hud.gd")
const Kid=preload("res://chintu.glb")
const Mom=preload("res://mummy.glb")
const STEP=2.35
const AREAS=["Shanti Colony","Mango Bazaar","Chhat Express"]
const POWERS=["Magnet","Tiffin shield","PT shoes","Spicy boost","Double marks","Nani's help"]
const STORIES=["Result day","Tuition bunk","Lost tiffin","Window trouble","Market dash","Mango mayhem","Terrace escape","Kite chase","Last shortcut","Nani's house"]
const TAUNTS=["Ruk ja, beta!","Ghar toh aayega na?","Papa ko bulaun?","Arre, sambhal!","Kitna bhaagega?","Chintu! Idhar aa!"]
var profile="user://colony.cfg"
var data=ConfigFile.new()
var mode="menu"
var page="menu"
var art=Art.new()
var tiles=[]
var props=[]
var blocks=[]
var objects=[]
var pool=[]
var kids=[]
var mom
var kid
var camera=Camera3D.new()
var ui
var events=[]

const Route=preload("res://route.gd")
const Playfield=preload("res://playfield.gd")
const INTRO_LINES=[
	["Report card","CHINTU    /    MATHS","3 / 100","CHINTUUU!"],
	["Missing tiffins","FOUND UNDER BED","12 BOXES","PHIR SE?!"],
	["Screen time","JUST ONE MORE MATCH","14 HRS","BAS KAR!"],
	["Gully cricket","WINDOWS BROKEN","4 IN 1","WAH BETA!"]]
const FAILS=["Road band, beta!","Kapde bhi le aana!","Meter se chalein?","Paani chahiye?","Aam khaoge?"]
const HOUSES=["Roof garden","Chai stall","Party lights"]
const COSTS=[60,120,180]
var route
var track=[]
var field=Playfield.new()
var intro_id=0
var powers={}
var ride=0
var ride_left=0.
var floor_y=0.
var ramp_lane=0
var ramp_at=-100.
var chain=0
var peak=0
var intercepted=0
var impacts=0
var spices=0
var discoveries=0
var bailout=0
var smashes=0
var air_buffer=0.
var first_touch=0.
var pending_move=-1
var last_clear=-100.
var failed_id=0
var last_miss=-100.
var goal_bits=0
var failed_line=""
var coin_pop=0.
var impact_fx=0.
var chase_hint=""
var cue_color=Color("ffcf35")
var reward_text=""
var reward_time=0.
var event_name=""
var total_trails=0
var marker_spawned=false
var voice_gap=0.
var got_record=false
var unlocked=false
var route_seed=0
var lead_time=0.

var coins=0;var score=0;var distance=0.;var speed=10.;var lane=0
var jump=0.;var slide=0.;var danger=0.;var immunity=0.
var target=0;var stage=-1;var area=0;var serial=0
var timer=0.;var phase=0.;var intro=0.;
var toast="";var notice=0.;var zone_timer=0.;var record=false
var festival=0.;var nextfest=105.;var party=0
var touch=false;var origin=Vector2.ZERO
var voices=[];var sounds={};var voice=0
var rng=RandomNumberGenerator.new()
var finished=false
var caught_time=0.
const STORY_LINES=["Mummy saw your maths marks.","Sir saw you at the momo stall.","Your seventh dabba is missing.","That six went through a window.","You forgot to buy dhaniya!","Mangoes rolling down the gully!","Take the shortcut upstairs.","Catch the last kite before dark.","Mummy knows this route too.","Nani is waiting at the gate!"]
var costumes=["School day","Cricket club","Mango team","Sharma Jr."]
var autoplay=false
func val(key):
	return int(data.get_value("p",key,0))
func put(key,v):
	data.set_value("p",key,v)
func save():
	var err=data.save(profile)
	if err!=OK:push_warning(error_string(err))
func refresh_day():
	var day=Time.get_date_string_from_system()
	if day!=data.get_value("p","day",""):
		data.set_value("p","day",day)
		for k in ["metres","cash","jumps","claimed"]:put(k,0)
func _ready():
	if OS.has_feature("windows") and not DisplayServer.get_name()=="headless":
		var limit=DisplayServer.screen_get_usable_rect().size.y-64
		if limit>0 and limit<get_window().size.y:
			get_window().size=Vector2i(int(limit*.5625),limit)
			get_window().move_to_center()
	get_tree().auto_accept_quit=false
	get_tree().quit_on_go_back=false
	autoplay="--demo" in OS.get_cmdline_user_args()
	if autoplay:profile="user://test.cfg"
	else:data.load(profile)
	refresh_day()
	rng.randomize()
	world()
	for a in 3:
		for n in 4:tiles.append(art.street(a,n))
	for n in 12:props.append(art.prop(n))
	for n in 9:
		var block=MeshInstance3D.new()
		add_child(block)
		shop_sign(block,n)
		blocks.append(block)
	for outfit in costumes.size():
		var override="res://overrides/runner"+str(outfit)+".tscn"
		var custom_actor=ResourceLoader.exists(override)
		var child=load(override).instantiate() if custom_actor else Kid.instantiate()
		add_child(child)
		kids.append(child)
		if outfit and not custom_actor:
			for part in child.get_children():
				if not part is MeshInstance3D:continue
				for i in part.mesh.get_surface_count():
					var material=part.mesh.surface_get_material(i)
					if material and material.resource_name in ["fff3d6","24304c","00aacc","ff5224"]:
						var custom=material.duplicate()
						var colors=[["299cf2","18306b","f5a927","fe4643"],["ffc220","193d38","e53962","7f1848"],["95f5c7","463194","b84385","ffe979"]]
						custom.albedo_color=Color(colors[outfit-1][["fff3d6","24304c","00aacc","ff5224"].find(material.resource_name)])
						part.set_surface_override_material(i,custom)
	mom=load("res://overrides/mummy.tscn").instantiate() if ResourceLoader.exists("res://overrides/mummy.tscn") else Mom.instantiate()
	add_child(mom)
	for actor in kids+[mom]:
		actor.set_meta("parts",{})
		for part in actor.get_children():actor.get_meta("parts")[part.name]=part
	add_child(field)
	field.setup(self)
	ui=Hud.new()
	ui.game=self
	var layer=CanvasLayer.new()
	add_child(layer)
	layer.add_child(ui)
	ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	audio_setup()
	menu()
func world():
	add_child(camera)
	camera.current=true
	camera.near=.14
	camera.far=135
	var env=Environment.new()
	env.background_mode=Environment.BG_SKY
	var sky=Sky.new()
	var sky_mat=ProceduralSkyMaterial.new()
	sky_mat.sky_top_color=Color("168def")
	sky_mat.sky_horizon_color=Color("ffe9bd")
	sky_mat.sky_curve=.32
	sky_mat.sun_angle_max=0
	sky.sky_material=sky_mat
	env.sky=sky
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("fff1ff")
	env.ambient_light_energy=.59
	env.fog_enabled=true
	env.fog_light_color=Color("cbbfb4")
	env.fog_sun_scatter=0.
	env.fog_density=.0028
	env.fog_sky_affect=.06
	camera.environment=env
	var sun=DirectionalLight3D.new()
	sun.rotation_degrees=Vector3(-52,-21,0)
	sun.light_energy=.63
	sun.light_color=Color("fff0d8")
	sun.shadow_enabled=true
	sun.directional_shadow_max_distance=37
	sun.shadow_bias=.046
	add_child(sun)
	art.begin()
	for n in 18:
		var x=rng.randf_range(-49,49)
		var y=rng.randf_range(17,41)
		for j in [-1,0,1]:art.b("fff6e6",x+j*4,y-abs(j)*1.7,-85,11,5,6,2)
	for i in range(-10,11):
		var h=rng.randf_range(8.,20.)
		art.b("78a7bd",i*7,h/2-4,-93,7,h+10,12)
	art.b("c2a4a0",0,-.56,-92,51,1.,17.)
	var cl=MeshInstance3D.new()
	cl.mesh=art.end()
	add_child(cl)
func audio_setup():
	for j in 5:
		var player=AudioStreamPlayer.new()
		add_child(player)
		voices.append(player)
	for name in ["pocket","jump","bump","swish","click"]:
		var wav=AudioStreamWAV.new()
		wav.format=AudioStreamWAV.FORMAT_16_BITS
		wav.mix_rate=22050
		var bytes=PackedByteArray()
		var length={"pocket":.105,"jump":.23,"bump":.31,"swish":.18,"click":.06}[name]
		bytes.resize(int(length*22050)*2)
		var noise=0.
		for j in int(length*22050):
			var t=j/22050.
			noise=lerpf(noise,randf_range(-1,1),.34)
			var v=noise
			match name:
				"pocket":v=(sin(10140*t)+.43*sin(16788*t)+noise)*.21*exp(-34*t)
				"bump":v=(sin(630*t-473*t*t)+noise)*exp(-16*t)*.8
				"jump":v=noise*sin(t/length*PI)*.72
				"click":v=(sin(t*2120)+noise)*exp(-77*t)*.42
			bytes.encode_s16(j*2,int(clampf(v,-1,1)*(1-t/length)*16400))
		wav.data=bytes
		sounds[name]=wav
func play(id):
	if val("muted") or autoplay:return
	voice=(voice+1)%voices.size()
	voices[voice].stream=sounds[id]
	voices[voice].play()
func say(msg,seconds=1.5):
	toast=msg
	notice=seconds
func choose():
	for n in kids.size():kids[n].visible=n==val("suit")
	kid=kids[val("suit")]
func shop_sign(block,n):
	var node=Node3D.new()
	block.add_child(node)
	var side=-1 if n%2 else 1
	node.position=Vector3(4.55*side,3.68,3.32)
	node.rotation.y=-side*.25
	art.begin()
	art.b("192442",0,0,0,1.92,.96,.14)
	art.b(["ba1933","007479","0f4981"][n%3],0,0,.07,1.84,.88,.07)
	art.b("ffb324",0,-.49,0,1.9,.09,.15)
	var plate=MeshInstance3D.new()
	plate.mesh=art.end()
	node.add_child(plate)
	var sign=Label3D.new()
	sign.font=preload("res://bungee.ttf")
	sign.text=["CHAI","MITHAI","LASSI","MOMOS","KULFI","PANI","KIRANA","DHABA","CHAAT"][n]
	sign.font_size=48
	sign.pixel_size=.0081
	sign.modulate=Color("fff3bc")
	sign.outline_size=0
	sign.position.z=.119
	node.add_child(sign)
func reset_blocks():
	for n in blocks.size():
		blocks[n].mesh=tiles[area*4+n%4]
		blocks[n].position.z=12.-n*12
		blocks[n].get_child(0).visible=area==1 or (area==0 and n%3==0)
func clear():
	field.reset()
	field.update_home(self)
	track.clear()
	mom.visible=true
	touch=false
	for item in objects:recycle(item)
	objects.clear()
	for e in events:e.queue_free()
	events.clear()
func menu():
	clear()
	mode="menu";page="menu";area=0;notice=0.;festival=0.
	choose()
	reset_blocks()
	pose_menu()
func pose_menu():
	camera.position=Vector3(0,1.68,4.46)
	camera.rotation.x=-.059
	camera.fov=maxf(64,rad_to_deg(2*atan(.349/get_viewport().get_visible_rect().size.aspect())))
	kid.position=Vector3(-.41,0,0)
	kid.rotation=Vector3(0,.16,0)
	mom.position=Vector3(1.03,0,-1.58)
	if page=="closet":
		camera.position=Vector3(0,.90,6.26)
		camera.rotation.x=-.25
		kid.position.x=0.
		mom.position.x=6.
	mom.rotation=Vector3(0,-.29,0)
	animate(kid,false,0.,false)
	animate(mom,false,0.,false)
func start(id=-1,skip=false):
	refresh_day()
	clear()
	stage=id;target=0 if stage<0 else 240+stage*44
	serial=0;distance=0.;score=0;coins=0;speed=10.;lane=0
	jump=0.;slide=0.;danger=0.;immunity=0.
	powers.clear()
	ride=0;ride_left=0.;floor_y=0.;ramp_lane=0;ramp_at=-100.
	last_clear=-100.;last_miss=-100.;pending_move=-1;first_touch=0.;failed_id=0
	chain=0;peak=0;intercepted=0;impacts=0;spices=0;discoveries=0
	bailout=0;smashes=0;air_buffer=0.;goal_bits=0;failed_line=""
	coin_pop=0.;impact_fx=0.;chase_hint="";reward_time=0.;total_trails=0
	marker_spawned=false;voice_gap=0.;got_record=false;unlocked=false
	intro_id=rng.randi_range(0,3) if stage<0 and val("runs") else 0
	route_seed=83921+id if id>=0 else randi()
	route=Route.new(id,route_seed,target)
	notice=0.;nextfest=103.;festival=0.
	area=0 if id<0 else mini(2,id/3)
	rng.seed=83921+id if id>=0 else randi()
	phase=0.;record=false;finished=false
	choose()
	reset_blocks()
	mode="run" if skip else "intro"
	intro=2.25 if stage>0 else 1.85
	zone_timer=2.
	for j in 5:spawn(5,0,5+j*2,.83)
	fill()
	pose_run(0.)
func fill():
	while route.cursor<distance+78. and (not target or route.cursor<target-6.):
		var row=route.next()
		track.append(row)
		var group=[]
		for entry in row.objects:
			var item=spawn(entry[0],entry[1],entry[2],entry[3])
			if entry[0]==5:group.append(item)
			if row.zone==1 and row.kind==Route.OPEN and entry[0]==4 and entry[1]==0:item.rolling=row.lane
		if group.size()>=4:
			var trail={"left":group.size()}
			for item in group:item.trail=trail
	if not marker_spawned and stage<0 and val("farthest")>0 and val("farthest")<distance+70:
		marker_spawned=true
		spawn(Route.MARK,1,val("farthest"),2.55)
	while track.size() and track[0].z<distance-39:track.pop_front()

func spawn(id,l,z,h):
	var obj
	if pool.is_empty():
		obj=MeshInstance3D.new()
		add_child(obj)
		field.label(obj,"",Vector3.ZERO)
	else:obj=pool.pop_back()
	obj.mesh=props[id]
	obj.position=Vector3(l*STEP,h,distance-z)
	obj.rotation=Vector3.ZERO
	obj.scale=Vector3.ONE
	obj.visible=true
	field.decorate(obj,id)
	var sign=obj.get_child(0)
	sign.visible=id>=6 and not field.replacements.has(field.NAMES[id])
	sign.position=Vector3(0,0,.37)
	sign.pixel_size=.009
	if id>=6:
		sign.text=["M","S","J",">>","2X","N","AUTO","KITE","UP","?","!","BEST"][id-6]
		if id in [12,13]:
			sign.pixel_size=.006
			obj.scale=Vector3.ONE*1.18
		if id==Route.ROOF:sign.position=Vector3(0,1.45,-1.3)
		if id==Route.GATE:sign.position=Vector3(0,3.,0)
		if id==Route.MARK:obj.position.x=3.66
	var item={"obj":obj,"id":id,"hit":false,"z":z,"l":l,"h":h}
	objects.append(item)
	return item
func recycle(item):
	item.obj.visible=false
	pool.append(item.obj)
func move(dir,buffered=false):
	if mode!="run":return
	if dir<2:
		lane=clampi(lane+(-1 if dir==0 else 1),-1,1)
	elif ride==0:
		pending_move=-1
		# Allow a slightly early reaction to a signposted obstacle.
		if not buffered and jump<=0:
			for row in track:
				if row.z<distance:continue
				var t=(row.z-distance)/speed
				if t>.61 and t<=.83 and row.kind==(Route.JUMP if dir==2 else Route.DUCK):
					first_touch=t-.54
					pending_move=dir
					return
				break
		if dir==2:
			if jump<=0:
				jump=.78
				slide=0.
				play("jump")
			elif jump<.17:air_buffer=.18
		elif dir==3:
			air_buffer=0.
			jump=0.
			slide=.73
			play("swish")
func has_power(id):
	return powers.has(id)
func award(points):
	var n=points*(2 if has_power(10) else 1)
	serial+=n
	score=int(distance*2)+serial
	return n
func quip(key,words,force=false):
	if voice_gap>0. and not force:return
	voice_gap=2.1
	say(words,1.35)
	if not val("muted") and not autoplay:field.line(key)
func reward(words):
	reward_text=words
	reward_time=.86
func trick(title,points=40):
	chain+=1
	peak=maxi(peak,chain)
	var pts=award(points*mini(chain,4))
	reward(title+"  +"+str(pts))
	if danger>0:
		bailout+=1
		if bailout>=2:
			danger=0.
			quip("escape","Bach gaya!",true)
	if not has_power(9):
		spices+=1
		if spices>=6:
			spices=0
			pickup(9)
func pickup(id):
	if id==5:
		coins+=1
		award(10)
		coin_pop=.16
		play("pocket")
		return
	if id in [Route.AUTO,Route.KITE]:
		ride=id
		ride_left=48.
		jump=0.;slide=0.;air_buffer=0.;pending_move=-1
		if id==Route.AUTO:
			quip("auto","Bhaiya, kahin bhi!",true)
			for j in [8,15,24,33,42]:spawn(4 if j%2 else 0,0,distance+j,0.)
		else:
			quip("kite","Ab udna bhi seekh gaya?",true)
			for j in range(4,47,2):
				var col=[0,-1,0,1,0][mini(4,j/10)]
				spawn(5,col,distance+j,flight_height(48.-j)+.86)
	elif id==Route.SECRET:
		discoveries+=1
		trick("Secret found!",100)
		quip("secret","Arre, shortcut!",true)
	else:
		powers[id]=[12.,16.,12.,5.,14.,8.][id-6]
		if id==11:
			danger=0.
			if not val("muted") and not autoplay:field.line("nani")
		if id==9:
			spices=0
			quip("spice","Golgappa fury!",true)
		else:say(POWERS[id-6]+"!",1.05)
	play("click")
func flight_height(left):
	return clampf(minf(48.-left,left)/7.,0.,1.)*3.65
func crash(id=0):
	if immunity>0. or protected():return
	play("bump")
	if has_power(7):
		powers.erase(7)
		immunity=1.
		reward("Tiffin saved you!")
		return
	impacts+=1
	chain=0
	bailout=0
	impact_fx=.27
	last_miss=distance
	if danger>0:
		failed_id=id
		failed_line=FAILS[id] if id<5 else "Shortcut mera tha!"
		finish(false)
	else:
		danger=8.
		immunity=1.08
		var which=rng.randi_range(0,TAUNTS.size()-1)
		quip("warning"+str(which),TAUNTS[which],true)
func protected():
	return ride!=0 or has_power(9) or has_power(11)
func protection_time():
	return maxf(ride_left/speed,maxf(powers.get(9,0.),powers.get(11,0.)))
func update_objects(ds,dt):
	for i in range(objects.size()-1,-1,-1):
		var item=objects[i]
		var o=item.obj
		var id=item.id
		o.position.z+=ds
		var z=o.position.z
		if z>(41 if id==Route.ROOF else 8):
			recycle(item);objects.remove_at(i);continue
		if id in [Route.ROOF,Route.GATE,Route.MARK]:continue
		if item.has("rolling"):
			# The marked outer lane stays clear even if the cart crosses early.
			o.position.x=lerpf(-item.rolling*3.8,0.,smoothstep(-23.,-8.,z))
		var dx=absf(o.position.x-kid.position.x)
		if id>=5:
			var pull=id==5 and has_power(6)
			if id==5:
				o.rotation.y=sin(timer*4+z*.22)*1.18
				if pull and z> -7.:
					o.position.x=move_toward(o.position.x,kid.position.x,dt*26.)
					o.position.y=move_toward(o.position.y,kid.position.y+.86,dt*20.)
			var near=absf(kid.position.y+.87-o.position.y)<1.4
			if absf(z)<.82 and dx<1.02 and (near or pull or (ride==Route.AUTO and id==5)):
				pickup(id)
				if id!=5 or int(coins)%2==0:field.burst(o.position,true)
				if item.has("trail"):
					item.trail.left-=1
					if item.trail.left==0:
						total_trails+=1
						var bonus=award(35)
						if reward_time<=0:reward("Full trail  +"+str(bonus))
				recycle(item);objects.remove_at(i)
		elif not item.hit and z>=-.43 and z<.61 and dx<1.19 and absf(item.z-last_clear)>.05:
			item.hit=true
			last_clear=item.z
			if floor_y>2.5 or ride==Route.KITE:continue
			if ride==Route.AUTO or has_power(9):
				smashes+=1
				field.burst(o.position+Vector3.UP)
				reward("Smash!  +"+str(award(45)))
				play("bump")
				recycle(item);objects.remove_at(i)
			elif id==0 and kid.position.y>.72:
				put("jumps",val("jumps")+1)
				trick("Jump")
			elif id==1 and slide>0.:trick("Slide")
			else:
				crash(id)
				if mode!="run":return

func update_chase():
	field.gate.visible=false
	chase_hint=""
	lead_time=0.
	cue_color=Color("ffcf35")
	for row in track:
		var d=row.z-distance
		if row.kind==Route.SIDE and d>-3. and d<speed*2.05 and not field.gate.visible:
			field.gate.visible=true
			field.gate.position=Vector3(row.lane*(STEP+smoothstep(.7,1.85,d/speed)*1.9),0,-d)
			field.gate.rotation.y=-row.lane*.12
			if d>0 and not row.has("spoken"):
				row.spoken=true
				quip("shortcut","Idhar aa, beta!")
			animate(field.gate,true,.55,false)
		if d>0. and d<speed*1.74 and chase_hint.is_empty() and (not protected() or row.kind in [Route.RIDE,Route.RAMP] or d/speed>protection_time()):
			match row.kind:
				Route.JUMP:chase_hint="JUMP"
				Route.DUCK:chase_hint="SLIDE"
				Route.OPEN:chase_hint=["Go left","Centre","Go right"][row.lane+1]
				Route.SIDE:
					chase_hint="Mummy on "+("left!" if row.lane<0 else "right!")
					cue_color=Color("ff7e69")
				Route.RAMP:
					chase_hint="Ramp "+("left" if row.lane<0 else "right")
					cue_color=Color("70f2bd")
				Route.RIDE:chase_hint="Ride in centre"
			if not chase_hint.is_empty():lead_time=d/speed
		if row.checked or d>0.:continue
		row.checked=true
		if row.kind==Route.SIDE:
			if absf(kid.position.x-row.lane*STEP)<1.16:
				if not protected():crash(Route.GATE)
			elif not protected() and distance-last_miss>2.:
				intercepted+=1
				trick("Chakma!",65)
				quip("chakma","Bahut smart ho gaya!",true)
		elif row.kind==Route.OPEN and absf(kid.position.x-row.lane*STEP)<1.1 and not protected():
			trick("Dodge",25)
		elif row.kind==Route.RAMP and absf(kid.position.x-row.lane*STEP)<1.08:
			ramp_at=row.z
			ramp_lane=row.lane
		if mode!="run":return
	mom.visible=not field.gate.visible
func finish(win):
	if finished:return
	finished=true
	mode="won" if win else "caught"
	caught_time=.76
	kid.visible=true
	field.reset()
	mom.visible=true
	if not win:
		field.burst(Vector3(kid.position.x,.9,0.))
		mom.position.z=2.6
	if not win and not val("muted") and not autoplay:field.line("caught")
	if stage<0:put("farthest",maxi(val("farthest"),int(distance)))
	unlocked=val("secrets")<3 and val("secrets")+discoveries>=3
	put("secrets",val("secrets")+discoveries)
	if win:
		goal_bits=1 | (2 if discoveries>0 else 0) | (4 if impacts==0 else 0)
		var key="stars"+str(stage)
		put(key,val(key)|goal_bits)
	notice=0.
	put("metres",val("metres")+int(distance))
	put("cash",val("cash")+coins)
	put("runs",val("runs")+1)
	record=score>val("best") and stage==-1
	if record:put("best",score)
	if win and val("story")<=stage:put("story",stage+1)
	put("bank",val("bank")+coins+(25 if win else 0))
	save()
func animate(actor,running,amount,duck):
	var parts=actor.get_meta("parts")
	var swing=sin(phase)*amount
	var bounce=abs(sin(phase))*.105 if running else .021*sin(timer*3)
	for key in ["LegL","LegR","ArmL","ArmR","Body","Head"]:
		var o=parts.get(key)
		if o==null:continue
		var side=1 if key.ends_with("L") else -1
		if key.begins_with("Arm"):
			o.rotation.x=-side*swing*.96 if running else -.15+.09*sin(timer*4)
			if duck:o.rotation.x=.51
			if actor==mom and key=="ArmL":o.rotation.x=.24+.16*sin(timer*5)
		elif key.begins_with("Leg"):o.rotation.x=-1.03 if duck else side*swing*.92
		elif key=="Head":
			o.rotation.z=sin(timer*2)*.071
			o.rotation.y=sin(timer*1.4)*.21 if not running else swing*.13
		else:o.rotation.y=-swing*.185
	actor.scale=Vector3(1,.67 if duck else 1.+bounce*.37,1)
	if not running:actor.position.y=bounce
	elif actor==mom:actor.position.y=bounce*.6
func pose_run(dt):
	camera.position=Vector3(kid.position.x*.24,4.37+floor_y*.82,8.72)
	camera.rotation.x=-.205
	camera.fov=lerpf(camera.fov,75. if has_power(9) else 69.,minf(1,dt*7)) if dt>0 else 69.
	camera.fov=maxf(camera.fov,rad_to_deg(2*atan(.376*get_viewport().get_visible_rect().size.aspect() ** -1)))
	kid.rotation=Vector3(-.88 if slide>0 else .105,PI+(lane*STEP-kid.position.x)*.125,(lane*STEP-kid.position.x)*.086)
	if danger>7.4:kid.rotation.z+=sin(timer*38)*.21
	kid.visible=ride!=Route.AUTO
	animate(kid,true,1. if jump==0 else .45,slide>0.)
	mom.rotation=Vector3(.08,PI,0)
	var near=2.68 if danger>0 else 7.62
	if distance<27:near=minf(near,2.52+distance*.14)
	if dt==0:
		kid.position=Vector3.ZERO
		camera.position.x=0
		mom.position=Vector3(-1.37,0,2.52)
	mom.position.z=move_toward(mom.position.z,near,dt*5)
	mom.position.x=move_toward(mom.position.x,kid.position.x+(-1.28 if lane>=0 else 1.28),dt*8)
	animate(mom,true,.9,false)
	if danger>0:mom.position.y+=floor_y
func run_tick(dt):
	for id in powers.keys():
		powers[id]-=dt
		if powers[id]<=0:powers.erase(id)
	phase+=dt*speed*1.04
	speed=minf(19.,10.+distance*.011)
	if has_power(9):speed+=4.
	var ds=speed*dt
	var old=int(distance*2)
	distance+=ds
	if has_power(10):serial+=int(distance*2)-old
	score=int(distance*2)+serial
	if stage<0 and val("farthest")>0 and distance>val("farthest") and not got_record:
		got_record=true
		quip("best","New distance record!",true)
	if stage>=0 and distance>=target:
		distance=target
		finish(true);return
	coin_pop=maxf(0,coin_pop-dt)
	reward_time=maxf(0,reward_time-dt)
	voice_gap=maxf(0,voice_gap-dt)
	impact_fx=maxf(0,impact_fx-dt)
	danger=maxf(0,danger-dt)
	immunity=maxf(0,immunity-dt)
	zone_timer=maxf(0,zone_timer-dt)
	jump=maxf(0,jump-dt)
	slide=maxf(0,slide-dt)
	air_buffer=maxf(0,air_buffer-dt)
	if pending_move!=-1:
		first_touch-=dt
		if first_touch<=0.:
			var queued=pending_move
			pending_move=-1
			move(queued,true)
	if jump<=0 and air_buffer>0:
		air_buffer=0
		move(2)
	if ride:
		ride_left-=ds
		if ride_left<=0:
			ride=0
			immunity=maxf(immunity,.42)
	kid.position.x=move_toward(kid.position.x,lane*STEP,17*dt)
	field.tick(dt,ds)
	fill()
	update_chase()
	if mode!="run":return
	if ramp_lane!=0 and absf(kid.position.x-ramp_lane*STEP)>1.19:ramp_lane=0
	var support=Route.elevation(distance-ramp_at) if ramp_lane!=0 else 0.
	if ride==Route.KITE:support=flight_height(ride_left)
	floor_y=move_toward(floor_y,support,dt*13.)
	kid.position.y=floor_y+sin(PI*jump/.78)*(2.62 if has_power(8) else 1.91)
	if distance>=nextfest:
		festival=4.5
		nextfest+=216.
		party=(rng.randi_range(0,2) if stage<0 else stage%3) if nextfest>321 else 0
		if party==0:
			event_name="Baraat!"
			for j in 7:
				for l in [-1,0,1]:spawn(5,l,distance+9.+j*3,1.32)
		elif party==1:
			pickup(11)
			event_name="Nani to the rescue!"
		else:
			pickup(10)
			event_name="Topper! Double marks"
		say(event_name,1.3)
	if festival>0:
		festival-=dt
		confetti(dt)
	var region=(int(distance/216.)%3) if stage<0 else mini(2,stage/3)
	if region!=area:
		area=region;zone_timer=2.2
	for block in blocks:
		block.position.z+=ds
		if block.position.z>18:
			block.position.z-=108
			var ahead=int((distance-block.position.z)/216.)%3 if stage<0 else area
			block.mesh=tiles[ahead*4+rng.randi_range(0,3)]
			block.get_child(0).visible=ahead==1 or (ahead==0 and rng.randf()<.25)
	pose_run(dt)
	update_objects(ds,dt)
	field.transport(self)
	kid.visible=ride!=Route.AUTO
func confetti(dt):
	if events.is_empty():
		art.begin()
		for i in 91:
			art.b(art.WALL[i%8],randf_range(-4,4),randf_range(0,7),randf_range(-16,1),.133,.195,.049,0,randf_range(0,PI))
		for j in 3:
			var node=MeshInstance3D.new()
			node.mesh=art.end() if j==0 else events[0].mesh
			node.position=Vector3(0,0,-19*j)
			add_child(node);events.append(node)
	for obj in events:
		obj.position.z+=dt*speed
		if obj.position.z>15:obj.position.z-=57
		obj.visible=festival>0
func _physics_process(dt):
	timer+=dt
	notice=maxf(0,notice-dt)
	match mode:
		"menu":pose_menu()
		"intro":
			intro-=dt
			if intro<=0:mode="run"
		"run":run_tick(dt)
		"caught":
			caught_time=maxf(0.,caught_time-dt)
			var done=1.-caught_time/.76
			field.tick(dt,0.)
			camera.position.y=lerpf(camera.position.y,3.23,minf(1.,dt*10))
			animate(kid,false,0.,false)
			kid.rotation=Vector3(0,PI+smoothstep(0.,.78,done)*PI,0)
			match failed_id:
				0,3:kid.rotation.z=.63*sin(done*PI*2)
				1:kid.scale.y=.56+.44*done
				2,4:kid.position.y=absf(sin(done*PI*2))*(1.-done)
				_:kid.rotation.y+=PI*done*2
			mom.rotation.y=lerp_angle(mom.rotation.y,0.,dt*7.)
			mom.position=mom.position.move_toward(Vector3(kid.position.x-.66,0,.76),dt*9)
			animate(mom,false,0.,false)
	ui.queue_redraw()
func back():
	touch=false
	match mode:
		"menu":
			if page!="menu":page="menu"
			else:get_tree().quit()
		"intro":mode="run"
		"run":mode="pause"
		"pause":mode="run"
		_:menu()
func _notification(what):
	if what==NOTIFICATION_WM_CLOSE_REQUEST:
		get_tree().quit()
	if what==NOTIFICATION_WM_GO_BACK_REQUEST:back()
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT,NOTIFICATION_APPLICATION_PAUSED] and mode in ["run","intro"] and not autoplay:
		mode="pause"
		touch=false
func _input(e):
	if e is InputEventKey and e.pressed and not e.echo:
		if e.keycode==KEY_P and mode not in ["pause","run"]:return
		if e.keycode in [KEY_ESCAPE,KEY_P]:
			back();return
		if e.keycode in [KEY_SPACE,KEY_ENTER]:
			match mode:
				"menu":start()
				"intro","pause":mode="run"
				"caught":start(stage,true)
				"won":start((stage+1)%10)
				"run":move(2)
			return
		if e.keycode in [KEY_LEFT,KEY_A]:move(0)
		if e.keycode in [KEY_RIGHT,KEY_D]:move(1)
		if e.keycode in [KEY_UP,KEY_W]:move(2)
		if e.keycode in [KEY_DOWN,KEY_S]:move(3)
	if e.device==-1 and (e is InputEventMouse or e is InputEventScreenTouch or e is InputEventScreenDrag):return
	if e is InputEventScreenTouch or e is InputEventMouseButton:
		if e is InputEventMouseButton and e.button_index!=MOUSE_BUTTON_LEFT:return
		if e is InputEventScreenTouch and e.index!=0:return
		if e.pressed:
			origin=e.position
			touch=false
			if mode=="intro":
				mode="run";return
			if mode=="caught" and caught_time>0:
				start(stage,true);return
			var action=ui.hit(origin)
			if action!="":
				ui.taps.clear()
				button(action);return
			touch=mode=="run"
		else:touch=false
	elif touch and (e is InputEventScreenDrag or e is InputEventMouseMotion):
		var diff=e.position-origin
		if e is InputEventScreenDrag and e.index!=0:return
		if diff.length()>maxf(16.,get_viewport().get_visible_rect().size.x*.045):
			touch=false
			if absf(diff.x)>absf(diff.y):move(0 if diff.x<0 else 1)
			else:move(2 if diff.y<0 else 3)
func button(action):
	play("click")
	match action:
		"run":start()
		"storylist":
			menu()
			page="story"
		"home":menu()
		"pause","resume":back()
		"again":start(stage,true)
		"next":start((stage+1)%10)
		"sound":put("muted",1-val("muted"));save()
		"story","closet","daily","help","homebase":page=action
		_:
			var id=int(action.substr(1))
			match action[0]:
				"l":start(id)
				"h":
					var key="house"+str(id)
					if val(key)>0:return
					if val("bank")<COSTS[id]:
						say("Collect more coins!");return
					put("bank",val("bank")-COSTS[id])
					put(key,1)
					field.update_home(self)
					save()
					say(HOUSES[id]+" ready!")
				"c":
					if id==3 and val("secrets")<3:
						say("Find 3 ramp secrets!")
						return
					var cost=0 if id==3 else id*100
					if id!=0 and val(action)==0:
						if val("bank")<cost:
							say("Collect more coins!");return
						put("bank",val("bank")-cost)
						put(action,1)
					put("suit",id);choose();save()
				"d":
					if val("claimed") & (1<<id):return
					put("claimed",val("claimed") | (1<<id))
					put("bank",val("bank")+50);save()
