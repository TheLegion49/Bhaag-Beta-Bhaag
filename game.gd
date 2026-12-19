extends Node3D
const Art=preload("res://art.gd")
const Hud=preload("res://hud.gd")
const Kid=preload("res://chintu.glb")
const Mom=preload("res://mummy.glb")
const STEP=2.35
const Streets=preload("res://streets.gd")
var street=Streets.new()
var stumble=0.
var rain=0.
var tutorial=true
const AREAS=["Shanti Colony","Ring Road","Mango Bazaar","School Chowk","Khet Road","Expressway"]
const POWERS=["Magnet","Tiffin shield","PT shoes","Spicy boost","Double marks","Nani's help"]
const STORIES=["Result day","Tuition bunk","Lost tiffin","Window trouble","Market dash","Mango mayhem","Khet escape","Kite chase","Last shortcut","Nani's house"]
const TAUNTS=["Ruk ja, beta!","Ghar toh aayega na?","Papa ko bulaun?","Arre, sambhal!","Kitna bhaagega?","Chintu! Idhar aa!"]
var profile="user://colony.cfg"
var data=ConfigFile.new()
var mode="menu"
var page="menu"
var art=Art.new()
const KIT=preload("res://kit.res")
var tiles=[]
var props=[]
var blocks=[]
var objects=[]
var pool=[]
var kids=[]
var mom
var kid
var camera=Camera3D.new()
var sun=DirectionalLight3D.new()
var ui
var bazaar=preload("res://ui/bazaar.gd").new()
var garage=preload("res://ui/garage.gd").new()
var twirl=0.
var turned=false
var roll_time=0.
var events=[]
var spare_coins=[]

const Route=preload("res://route.gd")
const Playfield=preload("res://playfield.gd")
const INTRO_LINES=[
	["Report card","CHINTU    /    MATHS","3 / 100","CHINTUUU!"],
	["Missing tiffins","FOUND UNDER BED","12 BOXES","PHIR SE?!"],
	["Screen time","JUST ONE MORE MATCH","14 HRS","BAS KAR!"],
	["Gully cricket","WINDOWS BROKEN","4 IN 1","WAH BETA!"]]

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

var chain=0
var peak=0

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
var festival=0.;var nextfest=172.;var party=0
var touch=false;var origin=Vector2.ZERO
var voices=[];var sounds={};var voice=0
var rng=RandomNumberGenerator.new()
var finished=false
var caught_time=0.
const STORY_LINES=["Mummy saw your maths marks.","Sir saw you at the momo stall.","Your seventh dabba is missing.","That six went through a window.","You forgot to buy dhaniya!","Mangoes rolling down the gully!","Cut through the market.","Catch the last kite before dark.","Mind the traffic at the chowk.","Nani is waiting at the gate!"]
var costumes=["School day","Cricket club","Mango team","Sharma Jr."]
var autoplay=false
var daily_check=0.
var cleared_jumps=0
var profile_valid=false

func val(key):
	var value=data.get_value("p",key,0)
	if typeof(value) not in [TYPE_INT,TYPE_FLOAT] or not is_finite(float(value)):return 0
	return maxi(0,int(value))

func put(key,v):
	data.set_value("p",key,v)

const SAVE_HEADER="; BBB SHA256 "
func load_profile():
	data=ConfigFile.new()
	profile_valid=false
	for path in [profile,profile+".tmp",profile+".bak"]:
		if not FileAccess.file_exists(path):continue
		var cfg=ConfigFile.new()
		var contents=FileAccess.get_file_as_string(path)
		# Older ConfigFile saves have no header and still load normally.
		if contents.begins_with(SAVE_HEADER):
			var split=contents.find("\n")
			if split<0 or contents.left(split)!=SAVE_HEADER+contents.substr(split+1).sha256_text():continue
		if cfg.parse(contents)!=OK or not cfg.has_section("p"):continue
		data=cfg
		profile_valid=path==profile
		break
	if val("suit")>=costumes.size() or (val("suit")>0 and not val("c"+str(val("suit")))):
		put("suit",0)
	put("story",mini(10,val("story")))
	for key in ["muted","hints"]:put(key,mini(1,val(key)))

func write_profile():
	# Keep a known-good generation even if the previous launch needed recovery.
	var temp=profile+".tmp"
	var body=data.encode_to_text()
	var contents=SAVE_HEADER+body.sha256_text()+"\n"+body
	var file=FileAccess.open(temp,FileAccess.WRITE)
	if not file:return FileAccess.get_open_error()
	file.store_string(contents)
	file.close()
	if FileAccess.get_file_as_string(temp)!=contents:return ERR_FILE_CANT_WRITE
	var err=OK
	if profile_valid and FileAccess.file_exists(profile):
		err=DirAccess.rename_absolute(profile,profile+".bak")
		if err!=OK:return err
		profile_valid=false
	err=DirAccess.rename_absolute(temp,profile)
	if err==OK:profile_valid=true
	return err

func save():
	var err=write_profile()
	if err!=OK:
		push_warning(error_string(err))
		say("Could not save progress")

func refresh_day():
	daily_check=30.
	var day=Time.get_date_string_from_system(false)
	if day!=data.get_value("p","day",""):
		put("day",day)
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
	if autoplay:profile="user://test-%s.cfg"%OS.get_process_id()
	else:load_profile()
	refresh_day()
	rng.randomize()
	world()
	tiles=KIT.get_meta("roads")
	props=KIT.get_meta("props")
	for n in 11:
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
		if not custom_actor:apply_kit(child,outfit)
	if ResourceLoader.exists("res://overrides/mummy.tscn"):
		mom=load("res://overrides/mummy.tscn").instantiate()
	else:
		mom=Mom.instantiate()
		apply_kit(mom,4)
	add_child(mom)
	for actor in kids+[mom]:
		actor.set_meta("parts",{})
		for part in actor.get_children():actor.get_meta("parts")[part.name]=part
	add_child(field)
	field.setup(self)
	if not field.replacements.has("coin"):
		for i in 72:
			var coin=field.model(self,props[5])
			coin.visible=false
			spare_coins.append(coin)
	add_child(street)
	street.setup(self)
	garage.setup(self)
	add_child(bazaar)
	bazaar.setup(self)
	ui=Hud.new()
	ui.game=self
	var layer=CanvasLayer.new()
	add_child(layer)
	layer.add_child(ui)
	ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	confetti(0.)
	audio_setup()
	menu()
func apply_kit(actor,index):
	var parts=KIT.get_meta("actors")[index]
	for part in actor.get_children():
		if parts.has(part.name):part.mesh=parts[part.name]

# Opaque journal and map screens bypass the 3D stage. The two sets never overlap.
func sync_world():
	var lobby=mode=="menu" and page in ["menu","closet","garage"]
	var covered=mode=="menu" and not lobby
	bazaar.visible=lobby
	for block in blocks:block.visible=mode!="menu"
	camera.cull_mask=0 if covered else 0xfffff
	sun.visible=not covered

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
	for id in ["pocket","jump","bump","swish","click","horn","lane","land","shield","power","fury","auto","kite","smash","splash","secret","caught","win"]:
		sounds[id]=load("res://sfx/"+id+".wav")

var last_coin_ms=-100
func play(id):
	if val("muted") or autoplay:return
	if id=="pocket":
		var now=Time.get_ticks_msec()
		if now-last_coin_ms<42:return
		last_coin_ms=now
	# Reserve one channel for traffic warnings.
	var player=voices[0]
	if id!="horn":
		voice=voice%(voices.size()-1)+1
		player=voices[voice]
	player.stream=sounds[id]
	player.play()

func say(msg,seconds=1.5):
	toast=msg
	notice=seconds
func choose(preview=-1):
	var index=val("suit") if preview<0 else preview
	for n in kids.size():kids[n].visible=n==index
	kid=kids[index]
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
	sign.text=["CHAI","MITHAI","LASSI","MOMOS","KULFI","PANI","KIRANA","DHABA","CHAAT"][n%9]
	sign.font_size=48
	sign.pixel_size=.0081
	sign.modulate=Color("fff3bc")
	sign.outline_size=0
	sign.position.z=.119
	node.add_child(sign)
func reset_blocks():
	for n in blocks.size():
		blocks[n].transform=Transform3D.IDENTITY
		blocks[n].mesh=tiles[area*3+n%3]
		blocks[n].position.z=12.-n*12
		blocks[n].get_child(0).visible=area==1 or (area==0 and n%3==0)
func clear():
	if garage.showing:garage.apply_saved(self)
	twirl=0.
	roll_time=0.
	turned=false
	street.reset()
	field.reset()
	field.update_home(self)
	track.clear()
	mom.visible=true
	cancel_input()
	for item in objects:recycle(item)
	objects.clear()
	for e in events:e.visible=false
func menu():
	clear()
	mode="menu";page="menu";area=0;notice=0.;festival=0.
	choose()
	reset_blocks()
	pose_menu()
	sync_world()
func pose_menu():
	if page not in ["menu","closet","garage"]:return
	var lobby=page=="menu"
	var gallery=page=="garage"
	var aspect=get_viewport().get_visible_rect().size.aspect()
	var ratio=maxf(1.,.5625/maxf(.1,aspect))
	var drift=.105*sin(timer*.63)
	var distance_z=(4.65 if lobby else 5.35)*lerpf(1.,ratio,.67)
	var height=1.55 if lobby else 1.65
	var look_y=1.22 if lobby else -.06
	camera.position=Vector3(drift,height,distance_z)
	camera.fov=60.
	camera.look_at(Vector3(0,look_y,0),Vector3.UP)
	bazaar.tick(timer,page)
	mom.visible=lobby
	kid.visible=not gallery
	var angle=PI*(1. if turned else 0.)+TAU*smoothstep(0.,1.,twirl)
	if not lobby:angle+=ui.turn_direction*.74*pow(ui.swatch_time/.28,2)+ui.inspect_angle
	if gallery:
		garage.pose(self,angle)
		return
	var bounce=sin(PI*twirl)
	animate(kid,false,0.,false)
	kid.position.x=-.19 if lobby else 0.
	kid.position.z=0.
	kid.position.y+=bounce*(.12 if lobby else .055)
	kid.rotation=Vector3(0.,angle+(.18 if lobby else .06)+.18*sin(timer*1.31),-.03*sin(timer*1.83))
	if lobby:
		mom.position=Vector3(1.01,0,-.99)
		mom.rotation=Vector3(.04,-.52+.08*sin(timer*1.36),.045*sin(timer*1.71))
		animate(mom,false,0.,false)
		mom.position.y-=.24
		var hand=mom.get_meta("parts").get("ArmL")
		if hand:hand.rotation.x+=.4+.31*sin(timer*2.2)+.76*sin(roll_time*PI)

func start(id=-1,skip=false):
	refresh_day()
	clear()
	stage=id;target=0 if stage<0 else 312+stage*44
	serial=0;distance=0.;score=0;coins=0;speed=10.;lane=0
	jump=0.;slide=0.;danger=0.;immunity=0.
	powers.clear()
	ride=0;ride_left=0.;floor_y=0.;stumble=0.;rain=0.;tutorial=val("runs")<3 or stage==0 or val("hints")>0
	last_clear=-100.;last_miss=-100.;pending_move=-1;first_touch=0.;failed_id=0
	cleared_jumps=0
	chain=0;peak=0;impacts=0;spices=0;discoveries=0
	bailout=0;smashes=0;air_buffer=0.;goal_bits=0;failed_line=""
	coin_pop=0.;impact_fx=0.;chase_hint="";reward_time=0.;total_trails=0
	marker_spawned=false;voice_gap=0.;got_record=false;unlocked=false
	intro_id=rng.randi_range(0,3) if stage<0 and val("runs") else 0
	route_seed=83921+id if id>=0 else randi()
	route=Route.new(id,route_seed,target)
	notice=0.;nextfest=172.;festival=0.
	area=route.zone_at(0)
	street.reset(route_seed)
	rng.seed=83921+id if id>=0 else randi()
	phase=0.;record=false;finished=false
	choose()
	reset_blocks()
	mode="run" if skip else "intro"
	intro=2.25 if stage>0 else 1.85
	zone_timer=2.
	for j in 5:spawn(5,0,5+j*2,.83)
	fill()
	street.place(self)
	update_objects(0.,0.)
	sync_world()
	pose_run(0.)
func fill():
	while route.cursor<distance+105. and (not target or route.cursor<target-6.):
		var row=route.next()
		track.append(row)
		street.register(row)
		var trails={}
		for entry in row.objects:
			var flow=entry[4] if entry.size()>4 else ""
			var item=spawn(entry[0],entry[1],entry[2],entry[3],flow)
			if flow=="inside":
				item.branch=row.branch if row.branch else row.lane
				item.entry=row.z if row.kind==Route.SHOP else row.z-24*(row.beat-3)
				var a=item.z-item.entry
				item.offset=item.branch*8.35*smoothstep(0.,17.,a)*(1.-smoothstep(55.,72.,a))
			if entry[0]==5:
				var path=Vector2i(entry[1],1 if flow=="inside" else 0)
				if not trails.has(path):trails[path]=[]
				trails[path].append(item)
		for bunch in trails.values():
			if bunch.size()>=4:
				var trail={"left":bunch.size()}
				for item in bunch:item.trail=trail
	if not marker_spawned and stage<0 and val("farthest")>0 and val("farthest")<distance+70:
		marker_spawned=true
		spawn(Route.MARK,1,val("farthest"),2.55)
	while track.size() and track[0].z<distance-100:track.pop_front()

func spawn(id,l,z,h,flow=""):
	var obj
	if id==5 and not field.replacements.has("coin"):
		obj=spare_coins.pop_back() if not spare_coins.is_empty() else field.model(self,props[5])
		obj.position=street.at(z,l*STEP,h)
		obj.rotation=Vector3.ZERO
		obj.visible=true
	else:obj=borrow(id,l,z,h,flow)
	var item={"obj":obj,"id":id,"hit":false,"z":z,"l":l,"h":h,"flow":flow,"branch":0,"entry":0.,"offset":0.,"x":l*STEP,"y":h,"curve":street.bend(z),"elevation":street.height(z)}
	if flow=="cross":item.dir=1 if int(z/24)%2 else -1
	objects.append(item)
	return item

func borrow(id,l,z,h,flow):
	var obj
	if pool.is_empty():
		obj=MeshInstance3D.new()
		add_child(obj)
		field.label(obj,"",Vector3.ZERO)
	else:obj=pool.pop_back()
	obj.mesh=props[id]
	obj.position=street.at(z,l*STEP,h)
	obj.rotation=Vector3.ZERO
	obj.scale=Vector3.ONE
	obj.visible=true
	field.decorate(obj,id)
	var sign=obj.get_child(0)
	sign.visible=(id in [6,7,8,9,10,11,12,13,15,17,36]) and not field.replacements.has(field.NAMES[id])
	sign.position=Vector3(0,0,.37)
	sign.pixel_size=.009
	if sign.visible:
		if id in [12,13]:
			sign.pixel_size=.006
			obj.scale=Vector3.ONE*1.18
		if id==Route.SIGN:
			sign.position=Vector3(0,2.36,0)
			sign.text="< SHOP" if l<0 else "SHOP >"
			sign.modulate=Color("71ffb9")
		else:
			sign.modulate=Color("fff6bc")
			sign.text="BEST" if id==17 else ("?" if id==15 else ["M","S","J",">>","2X","N","AUTO","KITE"][id-6])
	if flow=="merge":
		sign.visible=true
		sign.text="<" if l>0 else ">"
		sign.position=Vector3(0,2.92,0)
		sign.modulate=Color("ffcf35")
		sign.pixel_size=.017
	return obj

func recycle(item):
	item.obj.visible=false
	if item.id==5 and not field.replacements.has("coin"):spare_coins.append(item.obj)
	else:pool.append(item.obj)
func move(dir,buffered=false):
	if mode!="run":return
	if dir<2:
		var previous=lane
		lane=clampi(lane+(-1 if dir==0 else 1),-1,1)
		if lane!=previous:play("lane")
	elif ride==0:
		pending_move=-1
		# Allow a slightly early reaction to a signposted obstacle.
		if not buffered and jump<=0:
			for row in track:
				if row.z<distance:continue
				var t=(row.z-distance)/speed
				if t>.61 and t<=.83 and instruction(row)==(Route.JUMP if dir==2 else Route.DUCK):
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
			for j in [8,15,24,33,42]:spawn(31 if j%2 else 0,0,distance+j,0.)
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
	play({Route.AUTO:"auto",Route.KITE:"kite",Route.SECRET:"secret",9:"fury"}.get(id,"power"))
func flight_height(left):
	return clampf(minf(48.-left,left)/7.,0.,1.)*3.65
func crash(id=0):
	if immunity>0. or protected():return
	if has_power(7):
		play("shield")
		powers.erase(7)
		immunity=1.
		reward("Tiffin saved you!")
		return
	play("bump")
	impacts+=1
	chain=0
	bailout=0
	impact_fx=.27
	last_miss=distance
	if danger>0 or Route.major(id):
		failed_id=id
		if Route.vehicle(id):failed_line="Arre, traffic!"
		elif id==Route.BIG:failed_line="Sadak kahaan gayi?"
		elif Route.overhead(id):failed_line="Neeche, beta!"
		elif id in [14,16]:failed_line="Kapde kaun dhoyega?"
		else:failed_line="Aam khaoge?"
		finish(false)
	else:
		danger=8.;immunity=1.08;stumble=.62
		var which=rng.randi_range(0,TAUNTS.size()-1)
		quip("warning"+str(which),"Road kisne banaya?!" if id in [14,16] else TAUNTS[which],true)
func protected():
	return ride!=0 or has_power(9) or has_power(11)
func protection_time():
	return maxf(ride_left/speed,maxf(powers.get(9,0.),powers.get(11,0.)))
func update_objects(ds,dt):
	var magnet=has_power(6)
	for i in range(objects.size()-1,-1,-1):
		var item=objects[i]
		var o=item.obj
		var id=item.id
		var delta=item.z-distance
		if delta>=95.:
			o.visible=false
			continue
		var flow=item.flow
		var along=item.z
		var x=item.x
		var y=item.y
		var facing=0.
		var is_vehicle=Route.vehicle(id)
		if flow=="roll":
			along+=clampf(delta*.26,-5.,5.)
			y=.45
			o.rotation.x=timer*6.
		if flow=="inside":
			x+=item.offset
		elif is_vehicle:
			# Anchor motion to the scheduled encounter. This keeps warning
			# windows stable when the player boosts or stumbles.
			var factor=.78 if id in [Route.BIKE,Route.SUV] else (.36 if id in [Route.BUS,Route.TRUCK,Route.TRACTOR,Route.CYCLE] else .55)
			match flow:
				"towards","merge":
					along+=18.*tanh(delta*factor/18.)
					if flow=="merge":x+=signf(x)*1.12*smoothstep(8.,23.,delta)
				"away":
					along-=12.*tanh(delta*.36/12.)
					facing=PI
				"cross":
					x=item.dir*clampf(-delta*.48,-16.,16.)
					facing=item.dir*PI*.5
				"parked":facing=PI if item.l<0 else 0.
			if flow!="cross":facing-=atan((street.bend(along+1)-street.bend(along-1))*.5-street.slope)
			o.rotation.y=facing
		if distance-along>10 or (flow=="cross" and delta< -19):
			recycle(item);objects.remove_at(i);continue
		var z=distance-along
		# Test the full forward step, including rolling or moving obstacles.
		var previous_z=item.get("last_z",z-ds) if ds>0 else z
		item.last_z=z
		var pull=id==5 and magnet
		var in_shop=street.branch!=0 and item.z>street.entrance and item.z<street.entrance+72
		var same_path=in_shop==(flow=="inside")
		if pull and same_path and z> -7.:
			item.x=move_toward(item.x,kid.position.x,dt*26.)
			item.y=move_toward(item.y,kid.position.y+.86,dt*20.)
			x=item.x+street.focus
			y=item.y
		if id==Route.MARK:x=3.66
		var pos=street.at(along,x,y) if is_vehicle or flow=="roll" else Vector3(item.curve-street.x0-delta*street.slope+x-street.focus,item.elevation-street.y0+y,z)
		o.position=pos
		o.visible=(flow!="cross" or absf(x)<14.) and (id!=Route.SIGN or delta>2.)
		if flow=="merge":o.get_child(0).visible=delta>6. and delta<34.
		if id in [Route.SIGN,Route.MARK]:continue
		if id>=5 and (id<=13 or id==15):
			if same_path and z>=-.82 and previous_z<=.82 and absf(x-street.focus-kid.position.x)<1.02 and (absf(kid.position.y+.87-y)<1.4 or pull or (ride==Route.AUTO and id==5)):
				pickup(id)
				if id!=5 or int(coins)%2==0:field.burst(pos,true)
				if item.has("trail"):
					item.trail.left-=1
					if item.trail.left==0:
						total_trails+=1
						var bonus=award(35)
						if reward_time<=0:reward("Full trail  +"+str(bonus))
				recycle(item);objects.remove_at(i)
			elif id==5 and same_path:o.rotation.y=sin(timer*4+z*.22)*1.18
			continue
		if not same_path or z< -3.:continue
		var dx=absf(x-street.focus-kid.position.x)
		var radius=1.19
		if id in [Route.BIKE,Route.CYCLE,Route.SCOOTER]:radius=.87
		if flow=="cross":radius=1.42
		var depth=.72 if flow=="cross" else Route.depth(id)
		if item.hit or z< -depth or previous_z>depth or dx>=radius or absf(item.z-last_clear)<.05:continue
		item.hit=true
		last_clear=item.z
		if ride==Route.KITE:continue
		if id==Route.COW and protected():
			recycle(item);objects.remove_at(i)
			continue
		if id==Route.SPLASH:
			if kid.position.y<.3:
				field.burst(kid.position+Vector3.UP*.23,true)
				play("splash")
			continue
		if ride==Route.AUTO or has_power(9):
			if not is_vehicle and id not in [14,16,18,34,37]:
				smashes+=1
				field.burst(o.position+Vector3.UP)
				reward("Smash!  +"+str(award(45)))
				play("smash")
				recycle(item);objects.remove_at(i)
			elif is_vehicle:
				o.visible=false
				recycle(item);objects.remove_at(i)
		elif Route.low(id) and kid.position.y>.72:
			cleared_jumps+=1
			trick("Jump")
		elif Route.overhead(id) and slide>0.:trick("Slide")
		else:
			crash(id)
			if mode!="run":break

func instruction(row):
	if row.inside!="" and street.branch:return row.inside
	return row.kind

func update_chase():
	chase_hint=""
	lead_time=0.
	cue_color=Color("ffcf35")
	for row in track:
		var d=row.z-distance
		var kind=instruction(row)
		if row.beat==11 and d>0 and d<speed*1.9 and not row.has("announced"):
			row.announced=true
			say(Route.EVENTS[row.event],1.45)
			if row.event==6:rain=7.
		if d>0 and d<speed*2.3 and not row.has("spoken") and (row.junction or kind==Route.OPEN):
			row.spoken=true
			if ResourceLoader.exists("res://overrides/voice/horn.ogg"):
				if not val("muted") and not autoplay:field.line("horn")
			else:play("horn")
		if d>0. and d<speed*1.95 and chase_hint.is_empty() and (not protected() or kind in [Route.RIDE,Route.SHOP] or d/speed>protection_time()):
			match kind:
				Route.JUMP:chase_hint="JUMP"
				Route.DUCK:chase_hint="SLIDE"
				Route.OPEN,Route.CROSS:
					chase_hint=["Go left","Centre","Go right"][row.lane+1]
					if row.junction:chase_hint="Cross / "+chase_hint
					cue_color=Color("ffaf64")
				Route.SHOP:
					chase_hint="Shop "+("left" if row.lane<0 else "right")
					cue_color=Color("70f2bd")
				Route.RIDE:chase_hint="Ride in centre"
			if not tutorial and kind in [Route.JUMP,Route.DUCK] and row.inside=="" and row.event<0:chase_hint=""
			if not chase_hint.is_empty():lead_time=d/speed
		if row.checked or d>0.:continue
		row.checked=true
		if kind in [Route.OPEN,Route.CROSS] and absf(row.z-last_clear)>.05 and absf(kid.position.x-row.lane*STEP)<1.1 and not protected():
			trick("Dodge",25)
func finish(win):
	if finished:return
	finished=true
	var old_awards=ui.badge_bits()
	cancel_input()
	refresh_day()
	put("jumps",val("jumps")+cleared_jumps)
	mode="won" if win else "caught"
	play("win" if win else "caught")
	caught_time=.76
	kid.visible=true
	field.reset()
	mom.visible=true
	if not win:
		field.burst(Vector3(kid.position.x,.9,0.))
		street.grounded()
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
	put("lifetime_m",val("lifetime_m")+int(distance))
	put("lifetime_coins",val("lifetime_coins")+coins)
	put("max_combo",maxi(val("max_combo"),peak))
	put("perfect_trails",val("perfect_trails")+total_trails)
	put("total_smashes",val("total_smashes")+smashes)
	put("shops_taken",val("shops_taken")+street.taken)
	record=score>val("best") and stage==-1
	if record:put("best",score)
	if win and val("story")<=stage:put("story",stage+1)
	put("bank",val("bank")+coins+(25 if win else 0))
	ui.recent_badges=ui.badge_bits() & ~old_awards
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
	if dt==0:kid.position=Vector3.ZERO
	var pan=0.
	if street.branch:
		var m=distance-street.entrance
		pan=street.branch*(smoothstep(49.,58.,m)*(1.-smoothstep(63.,72.,m))-smoothstep(0.,6.,m)*(1.-smoothstep(7.,16.,m)))
	camera.rotation.y=pan*.225
	camera.position=Vector3(kid.position.x*.24,4.37+floor_y*.82,8.72)
	camera.rotation.x=-.205
	camera.fov=lerpf(camera.fov,75. if has_power(9) else 69.,minf(1,dt*7)) if dt>0 else 69.
	camera.fov=maxf(camera.fov,rad_to_deg(2*atan(.376*get_viewport().get_visible_rect().size.aspect() ** -1)))
	kid.rotation=Vector3(-.88 if slide>0 else .105,PI+(lane*STEP-kid.position.x)*.125,(lane*STEP-kid.position.x)*.086)
	if danger>7.4:kid.rotation.z+=sin(timer*38)*.21
	kid.visible=ride!=Route.AUTO
	animate(kid,true,1. if jump==0 else .45,slide>0.)
	if dt==0:
		camera.position.x=0
		mom.position=Vector3(0,0,street.gap)
		mom.rotation=Vector3(0,PI,0)
	else:
		street.follow(self,dt)
func run_tick(dt):
	for id in powers.keys():
		powers[id]-=dt
		if powers[id]<=0:powers.erase(id)
	phase+=dt*speed*1.04
	speed=minf(19.,10.+distance*.011)
	if has_power(9):speed+=4.
	if street.branch and distance>street.entrance+15 and distance<street.entrance+55:speed*=1.15
	if stumble>0.:
		stumble=maxf(0.,stumble-dt)
		speed*=1.-.38*stumble/.62
	var ds=speed*dt
	var old=int(distance*2)
	if stage>=0:ds=minf(ds,target-distance)
	distance+=ds
	street.frame(distance)
	if has_power(10):serial+=int(distance*2)-old
	score=int(distance*2)+serial
	if stage<0 and val("farthest")>0 and int(distance)>val("farthest") and not got_record:
		got_record=true
		quip("best","New distance record!",true)
	rain=maxf(0.,rain-dt)
	coin_pop=maxf(0,coin_pop-dt)
	reward_time=maxf(0,reward_time-dt)
	voice_gap=maxf(0,voice_gap-dt)
	impact_fx=maxf(0,impact_fx-dt)
	danger=maxf(0,danger-dt)
	immunity=maxf(0,immunity-dt)
	zone_timer=maxf(0,zone_timer-dt)
	if jump>0 and jump<=dt:play("land")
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
	street.advance(self)
	update_chase()
	var support=0.
	if ride==Route.KITE:support=flight_height(ride_left)
	floor_y=move_toward(floor_y,support,dt*13.)
	kid.position.y=floor_y+sin(PI*jump/.78)*(2.62 if has_power(8) else 1.91)
	if distance>=nextfest:
		festival=4.5
		if nextfest==172.:
			for i in events.size():events[i].position.z=-19.*i
		nextfest+=336.
		party=(rng.randi_range(0,2) if stage<0 else stage%3) if nextfest>508 else 0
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
	var region=route.zone_at(distance)
	if region!=area:
		area=region;zone_timer=2.2
	street.place(self)
	pose_run(dt)
	update_objects(ds,dt)
	if mode=="run" and stage>=0 and distance>=target:
		finish(true);return
	if mode=="run":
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
	if mode!="pause":
		timer+=dt
		notice=maxf(0,notice-dt)
	daily_check-=dt
	if daily_check<=0 and mode=="menu":refresh_day()
	match mode:
		"menu":
			twirl=maxf(0.,twirl-dt*1.46)
			roll_time=maxf(0.,roll_time-dt)
			pose_menu()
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
			mom.position=mom.position.move_toward(Vector3(kid.position.x-.66,0,.76),dt*12)
			animate(mom,false,0.,false)
	ui.tick(dt)
func cancel_input():
	touch=false
	if ui:ui.cancel_input()

func back():
	cancel_input()
	match mode:
		"menu":
			if page!="menu":menu()
			else:get_tree().quit()
		"intro":mode="run"
		"run":mode="pause"
		"pause":mode="run"
		_:menu()
func _notification(what):
	if what==NOTIFICATION_WM_CLOSE_REQUEST:
		get_tree().quit()
	if what==NOTIFICATION_WM_GO_BACK_REQUEST:back()
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT,NOTIFICATION_APPLICATION_PAUSED]:
		cancel_input()
		if mode in ["run","intro"] and not autoplay:
			mode="pause"
			for player in voices:player.stop()
			if field:field.voice.stop()
	if what in [NOTIFICATION_APPLICATION_FOCUS_IN,NOTIFICATION_APPLICATION_RESUMED]:
		daily_check=0.
		if ui:ui.measured_size=Vector2i.ZERO
func _input(e):
	if e is InputEventKey and e.pressed and not e.echo:
		cancel_input()
		if mode=="menu" and page in ["closet","garage"] and e.keycode in [KEY_LEFT,KEY_RIGHT,KEY_A,KEY_D]:
			ui.dispatch("prevskin" if e.keycode in [KEY_LEFT,KEY_A] else "nextskin")
			return
		if e.keycode==KEY_P and mode not in ["pause","run"]:return
		if e.keycode in [KEY_ESCAPE,KEY_P]:
			back();return
		if e.keycode in [KEY_SPACE,KEY_ENTER]:
			match mode:
				"menu":
					if page=="story":button("l"+str(ui.story_id))
					elif page=="menu":start()
					elif page=="closet" and ui.preview==val("suit"):start()
					elif page=="garage" and (garage.custom(self) or garage.equipped(self,garage.ride)==garage.paint):start()
				"intro","pause":mode="run"
				"caught":start(stage,true)
				"won":
					if stage==9:ui.dispatch("storylist")
					else:start(stage+1)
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
		if e.canceled:
			cancel_input();return
		if e.pressed:
			cancel_input()
			origin=e.position
			touch=false
			if mode=="intro":
				mode="run";return
			if mode=="caught" and caught_time>0:
				start(stage,true);return
			if ui.press(origin):return
			touch=mode=="run"
		else:
			if touch:swipe(e.position)
			touch=false
			ui.release(e.position)
	elif e is InputEventScreenDrag or e is InputEventMouseMotion:
		if e is InputEventScreenDrag and e.index!=0:return
		ui.hover=ui.hit(e.position) if e is InputEventMouseMotion else ""
		if ui.pending!="":ui.pressed=ui.pending if ui.hit(e.position)==ui.pending else ""
		if touch:swipe(e.position)
		elif mode=="menu":ui.inspect_drag(e.position)

func swipe(point):
	var diff=point-origin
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
		"hints":
			put("hints",1-val("hints"));tutorial=val("hints")>0 or val("runs")<3 or stage==0;save()
		"sound":
			put("muted",1-val("muted"))
			if val("muted"):
				for player in voices:player.stop()
				field.voice.stop()
			save()
		"story","closet","daily","help","homebase","garage","trophies":
			page=action
			notice=0.
			turned=false
			twirl=0.
			if page=="garage":garage.select(self,0)
			sync_world()
			pose_menu()
		_:
			if action.length()!=2 or not action.substr(1).is_valid_int():return
			var id=int(action.substr(1))
			match action[0]:
				"l":
					if id<STORIES.size() and id<=val("story"):start(id)
				"h":
					if id>=COSTS.size():return
					var key="house"+str(id)
					if val(key)>0:return
					if val("bank")<COSTS[id]:
						say("Collect more coins!");return
					var old_awards=ui.badge_bits()
					put("bank",val("bank")-COSTS[id])
					put(key,1)
					ui.recent_badges|=ui.badge_bits() & ~old_awards
					field.update_home(self)
					save()
					say(HOUSES[id]+" ready!")
				"c":
					if id>=costumes.size():return
					if id==3 and val("secrets")<3:
						say("Find 3 shop secrets!")
						return
					var cost=0 if id==3 else id*100
					if id!=0 and val(action)==0:
						if val("bank")<cost:
							say("Collect more coins!");return
						put("bank",val("bank")-cost)
						put(action,1)
					put("suit",id);choose();save()
				"d":
					refresh_day()
					if id>=Hud.GOALS.size() or val(Hud.STATS[id])<Hud.GOALS[id]:return
					if val("claimed") & (1<<id):return
					put("claimed",val("claimed") | (1<<id))
					put("bank",val("bank")+50);save()
