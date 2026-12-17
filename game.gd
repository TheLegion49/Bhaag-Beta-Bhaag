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

var effect="";var power=0.
var coins=0;var score=0;var distance=0.;var speed=10.;var lane=0
var jump=0.;var slide=0.;var danger=0.;var immunity=0.
var target=0;var stage=-1;var area=0;var serial=0
var timer=0.;var phase=0.;var intro=0.;
var toast="";var notice=0.;var zone_timer=0.;var record=false
var nextrow=21.;var rows=0;var prev=0
var festival=0.;var nextfest=105.;var party=0
var touch=false;var origin=Vector2.ZERO
var voices=[];var sounds={};var voice=0
var rng=RandomNumberGenerator.new()
var finished=false
var caught_time=0.
const STORY_LINES=["Mummy saw your maths marks.","Sir saw you at the momo stall.","Your seventh dabba is missing.","That six went through a window.","You forgot to buy dhaniya!","Mangoes rolling down the gully!","Take the shortcut upstairs.","Catch the last kite before dark.","Mummy knows this route too.","Nani is waiting at the gate!"]
var costumes=["School day","Cricket club","Mango team"]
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
	for outfit in 3:
		var child=Kid.instantiate()
		add_child(child)
		kids.append(child)
		if outfit:
			for part in child.get_children():
				if not part is MeshInstance3D:continue
				for i in part.mesh.get_surface_count():
					var material=part.mesh.surface_get_material(i)
					if material.resource_name in ["fff3d6","24304c","00aacc","ff5224"]:
						var custom=material.duplicate()
						var colors=[["299cf2","18306b","f5a927","fe4643"],["ffc220","193d38","e53962","7f1848"]]
						custom.albedo_color=Color(colors[outfit-1][["fff3d6","24304c","00aacc","ff5224"].find(material.resource_name)])
						part.set_surface_override_material(i,custom)
	mom=Mom.instantiate()
	add_child(mom)
	for actor in [kids[0],kids[1],kids[2],mom]:
		actor.set_meta("parts",{})
		for part in actor.get_children():actor.get_meta("parts")[part.name]=part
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
	for n in 3:kids[n].visible=n==val("suit")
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
	stage=id;target=0 if stage<0 else 180+stage*44
	serial=0;distance=0.;score=0;coins=0;speed=10.;lane=0
	jump=0.;slide=0.;danger=0.;immunity=0.;power=0.;effect=""
	notice=0.;nextrow=23.;rows=0;prev=0;nextfest=103.;festival=0.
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
	while nextrow<distance+72:
		# Keep a walkable opening at most one lane from the last one.
		var safe=clampi(prev+rng.randi_range(-1,1),-1,1)
		if rows==0:safe=-1
		var blocked=[-1,0,1]
		blocked.erase(safe)
		if blocked.has(prev):
			blocked.erase(prev)
			blocked.push_front(prev)
		var count=2 if (rows>2 and rng.randf()<minf(.78,.27+distance/1200)) else 1
		for j in count:
			var kind=rng.randi_range(0,4)
			if rows==0:kind=0
			elif rows==1:kind=1
			elif rows==2:kind=2
			spawn(kind,blocked[j],nextrow,0)
		for j in 5:
			var bonus=rows%4==2 and j==3
			spawn(6+rng.randi_range(0,5) if bonus else 5,safe,nextrow-4+j*2,1.06 if bonus else .83)
		prev=safe
		nextrow+=maxf(13.5,17.-distance/240)
		rows+=1
func spawn(id,l,z,h):
	var obj
	if pool.is_empty():
		obj=MeshInstance3D.new()
		add_child(obj)
		var sign=Label3D.new()
		sign.font=preload("res://bungee.ttf")
		sign.pixel_size=.009
		sign.position.z=.37
		sign.font_size=50
		sign.outline_size=0
		sign.modulate=Color("fff6bc")
		obj.add_child(sign)
	else:obj=pool.pop_back()
	obj.mesh=props[id]
	obj.position=Vector3(l*STEP,h,distance-z)
	obj.rotation=Vector3.ZERO
	obj.visible=true
	obj.get_child(0).visible=id>=6
	if id>=6:obj.get_child(0).text=["M","S","J",">>","2X","N"][id-6]
	objects.append({"obj":obj,"id":id,"hit":false})
func recycle(item):
	item.obj.visible=false
	pool.append(item.obj)
func move(dir):
	if mode!="run":return
	if dir==0 or dir==1:
		lane=clampi(lane+(-1 if dir==0 else 1),-1,1)
	elif dir==2 and jump<=0:
		jump=.78;slide=0.
		put("jumps",val("jumps")+1)
		play("jump")
	elif dir==3:
		jump=0.;slide=.73;play("swish")
func pickup(id):
	if id==5:
		coins+=1;score+=20
		play("pocket")
		return
	effect=POWERS[id-6];power=[12.,14.,12.,6.,14.,9.][id-6]
	if id==11:danger=0.
	say(effect.to_upper()+"!",1.25)
	play("click")
func crash():
	if immunity>0 or effect in ["Spicy boost","Nani's help"]:return
	play("bump")
	if effect=="Tiffin shield":
		effect="";power=0.;immunity=1.
		say("Tiffin saved you!")
	elif danger>0:finish(false)
	else:
		danger=8.;immunity=1.08
		say(TAUNTS[rng.randi()%TAUNTS.size()])
func update_objects(ds,dt):
	for i in range(objects.size()-1,-1,-1):
		var item=objects[i]
		var o=item.obj
		var id=item.id
		o.position.z+=ds
		if o.position.z>8.:
			recycle(item);objects.remove_at(i);continue
		var dx=absf(o.position.x-kid.position.x)
		if id>=5:
			if id==5:
				o.rotation.y=sin(timer*4+o.position.z*.22)*1.18
				if effect=="Magnet" and o.position.z> -7.:
					o.position.x=move_toward(o.position.x,kid.position.x,dt*23.)
			if absf(o.position.z)<.72 and dx<.99 and (kid.position.y<1.45 or effect=="Magnet"):
				pickup(id)
				recycle(item);objects.remove_at(i)
		elif not item.hit and o.position.z>=-.43 and o.position.z<.61 and dx<1.045:
			item.hit=true
			if (id==0 and kid.position.y>.82) or (id==1 and slide>0.):continue
			crash()
			if mode!="run":return
func finish(win):
	if finished:return
	finished=true
	mode="won" if win else "caught"
	caught_time=.52
	kid.visible=true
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
	camera.position=Vector3(kid.position.x*.24,4.37,8.72)
	camera.rotation.x=-.205
	camera.fov=69 if effect!="Spicy boost" else 75
	camera.fov=maxf(camera.fov,rad_to_deg(2*atan(.376*get_viewport().get_visible_rect().size.aspect() ** -1)))
	kid.rotation=Vector3(-.88 if slide>0 else .105,PI+(lane*STEP-kid.position.x)*.125,(lane*STEP-kid.position.x)*.086)
	if danger>7.4:kid.rotation.z+=sin(timer*38)*.21
	kid.visible=immunity<=0 or fmod(timer,.14)<.097
	animate(kid,true,1. if jump==0 else .45,slide>0.)
	mom.rotation=Vector3(.08,PI,0)
	var near=2.68 if danger>0 else 6.95
	if distance<27:near=minf(near,2.52+distance*.14)
	if dt==0:
		kid.position=Vector3.ZERO
		camera.position.x=0
		mom.position=Vector3(-1.37,0,2.52)
	mom.position.z=move_toward(mom.position.z,near,dt*5)
	mom.position.x=move_toward(mom.position.x,kid.position.x+(-1.28 if lane>=0 else 1.28),dt*8)
	animate(mom,true,.9,false)
func run_tick(dt):
	phase+=dt*speed*1.04
	speed=minf(19.,10.+distance*.011)
	if effect=="Spicy boost":speed+=5.
	var ds=speed*dt
	distance+=ds
	score=int(distance*2)+coins*20+serial
	if effect=="Double marks":serial+=int(distance*2)-int((distance-ds)*2)
	if stage>=0 and distance>=target:
		finish(true);return
	danger=maxf(0,danger-dt)
	immunity=maxf(0,immunity-dt)
	power=maxf(0,power-dt)
	if power<=0:effect=""
	zone_timer=maxf(0,zone_timer-dt)
	jump=maxf(0,jump-dt);slide=maxf(0,slide-dt)
	kid.position.x=move_toward(kid.position.x,lane*STEP,17*dt)
	kid.position.y=sin(PI*jump/.78)*(2.9 if effect=="PT shoes" else 1.91)
	if distance>=nextfest:
		festival=7.
		nextfest+=216.
		party=(rng.randi_range(0,2) if stage<0 else stage%3) if nextfest>321 else 0
		if party==0:
			say("Baraat!  +  Bonus coins",2)
			for j in 11:
				for l in [-1,0,1]:spawn(5,l,distance+12.+j*3,1.34)
		elif party==1:
			pickup(11)
			say("Nani to the rescue!",2)
		else:
			pickup(10)
			say("Topper!  Double marks",2)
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
	fill()
	pose_run(dt)
	update_objects(ds,dt)
func confetti(dt):
	if events.is_empty():
		art.begin()
		for i in 165:
			art.b(art.WALL[i%8],randf_range(-4,4),randf_range(0,7),randf_range(-16,3),.133,.195,.049,0,randf_range(0,PI))
		for j in 3:
			var node=MeshInstance3D.new()
			node.mesh=art.end() if j==0 else events[0].mesh
			node.position=Vector3(0,0,-19*j)
			add_child(node);events.append(node)
	for obj in events:
		obj.position.z+=dt*speed
		if obj.position.z>19:obj.position.z-=57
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
			kid.rotation=Vector3(0,PI,0)
			kid.position.y=0
			animate(kid,false,0.,false)
			mom.position=mom.position.move_toward(Vector3(kid.position.x-.66,0,.76),dt*9)
			animate(mom,false,0.,false)
	ui.queue_redraw()
func back():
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
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and mode=="run" and not autoplay:mode="pause"
func _input(e):
	if e is InputEventKey and e.pressed and not e.echo:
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
	if e.device==-1 and e is InputEventMouse:return
	if e is InputEventScreenTouch or e is InputEventMouseButton:
		if e is InputEventMouseButton and e.button_index!=MOUSE_BUTTON_LEFT:return
		if e is InputEventScreenTouch and e.index!=0:return
		if e.pressed:
			origin=e.position
			touch=false
			if mode=="intro":
				mode="run";return
			var action=ui.hit(origin)
			if action!="":
				button(action);return
			touch=mode=="run"
		else:touch=false
	elif touch and (e is InputEventScreenDrag or e is InputEventMouseMotion):
		var diff=e.position-origin
		if diff.length()>26:
			touch=false
			if absf(diff.x)>absf(diff.y):move(0 if diff.x<0 else 1)
			else:move(2 if diff.y<0 else 3)
func button(action):
	play("click")
	match action:
		"run":start()
		"home":menu()
		"pause","resume":back()
		"again":start(stage,true)
		"next":start((stage+1)%10)
		"sound":put("muted",1-val("muted"));save()
		"story","closet","daily","help":page=action
		_:
			var id=int(action.substr(1))
			match action[0]:
				"l":start(id)
				"c":
					var cost=id*100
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
