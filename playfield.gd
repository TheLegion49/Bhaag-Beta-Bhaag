extends Node3D
const Route=preload("res://route.gd")
const NAMES=["barrier","laundry","parked_auto","tank","cart","coin","magnet","shield","shoes","spice","double","nani","auto_pass","kite_pass","ramp","secret","gate","record"]
var replacements={}
var auto
var kite
var gate
var voice=AudioStreamPlayer.new()
var sparks=[]
var home=[]
func label(parent,words,pos,px=.009):
	var sign=Label3D.new()
	sign.position=pos
	sign.font=preload("res://bungee.ttf")
	sign.font_size=48
	sign.outline_size=12
	sign.outline_modulate=Color("151d3a")
	sign.modulate=Color("fff4bc")
	sign.text=words
	sign.pixel_size=px
	parent.add_child(sign)
	return sign

func model(parent,mesh):
	var m=MeshInstance3D.new()
	m.mesh=mesh
	parent.add_child(m)
	return m

func setup(g):
	for key in NAMES+["auto_ride","kite_ride","gate_runner","garden","shop","lights"]:
		var path="res://overrides/"+key+".tscn"
		if ResourceLoader.exists(path):replacements[key]=load(path)
	add_child(voice)
	# Temporary blockout follows the same profile as the traversal code.
	var a=g.art
	a.begin()
	for i in 32:
		var slope=Route.elevation(i+1)-Route.elevation(i)
		var y=Route.elevation(i+.5)
		a.b("007f88",0,y-.11,-i-.5,2.29,.22,sqrt(1+slope*slope)+.018,0,0,atan(slope))
		for s in [-1,1]:
			a.b("ffd444",s*1.07,y+.017,-i-.5,.12,.055,1.1,0,0,atan(slope))
		if i in [1,3,5]:
			for s in [-1,1]:
				a.b("fff4cd",s*.35,y+.04,-i-.5,.84,.06,.17,0,0,atan(slope),-s*.48)
	for z in [-9,-23]:
		for s in [-1,1]:a.b("194262",s*.94,1.35,z,.1,2.7,.14)
	for mesh in [g.props[9],g.props[6],a.end(),g.props[10],null,null]:g.props.append(mesh)
	auto=instance("auto_ride",g.props[2])
	if auto is MeshInstance3D:auto.rotation.y=PI
	kite=instance("kite_ride",g.props[6])
	gate=replacements.gate_runner.instantiate() if replacements.has("gate_runner") else g.mom.duplicate()
	add_child(gate)
	gate.set_meta("parts",{})
	for part in gate.get_children():gate.get_meta("parts")[part.name]=part
	var cube=BoxMesh.new()
	cube.size=Vector3(.17,.14,.16)
	for i in 46:
		var shard=model(self,g.props[5] if i<18 else cube)
		if i<18:shard.scale=Vector3.ONE*.18
		else:
			var m=StandardMaterial3D.new()
			m.albedo_color=Color(["ff9945","21bd98","ea4767","ffdb47"][i%4])
			shard.material_override=m
		shard.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		sparks.append({"obj":shard,"life":0.,"vel":Vector3.ZERO})
	for n in g.blocks.size():
		var details=Node3D.new()
		g.blocks[n].add_child(details)
		var key=["garden","shop","lights"][n%3]
		if replacements.has(key):
			details.add_child(replacements[key].instantiate())
		elif key=="garden":
			a.begin()
			for z in [-4.,.4,3.]:a.plant(4.22,.18,z)
			model(details,a.end())
		elif key=="shop":
			label(details,"CHINTU'S\nCHAI",Vector3(-4.14,2.29,-1.82),.008)
		else:
			a.begin()
			for i in range(-8,9):a.b(["ff4265","ffe32f","35ffac"][(i+9)%3],.54*i,8.12+.012*i*i,0,.18,.23,.18,2)
			model(details,a.end())
		home.append(details)
	reset()

func instance(key,mesh):
	if not replacements.has(key):return model(self,mesh)
	var o=replacements[key].instantiate()
	add_child(o)
	return o

func decorate(obj,id):
	var slot=obj.get_node_or_null("Override")
	if slot:
		if slot.get_meta("id")==id:
			obj.mesh=null
			return
		obj.remove_child(slot)
		slot.queue_free()
	if replacements.has(NAMES[id]):
		slot=replacements[NAMES[id]].instantiate()
		slot.name="Override"
		slot.set_meta("id",id)
		obj.add_child(slot)
		obj.mesh=null

func update_home(g):
	for i in home.size():home[i].visible=g.val("house"+str(i%3))>0

func line(id):
	var path="res://overrides/voice/"+id+".ogg"
	if not ResourceLoader.exists(path):return
	voice.stream=load(path)
	voice.play()

func reset():
	voice.stop()
	for o in [auto,kite,gate]:o.visible=false
	for s in sparks:
		s.obj.visible=false
		s.life=0.

func burst(p,coin=false):
	var amount=4 if coin else 14
	for i in range(0 if coin else 18,18 if coin else sparks.size()):
		var s=sparks[i]
		if s.life>0:continue
		s.obj.position=p
		s.obj.visible=true
		s.life=.27 if coin else .6
		s.vel=Vector3(randf_range(-1.,1.),randf_range(.35,1.5),randf_range(-.6,.6))*(2.6 if coin else 4.)
		amount-=1
		if amount<=0:break

func tick(dt,ds):
	for s in sparks:
		if s.life<=0:continue
		s.life-=dt
		s.vel.y-=16.*dt
		s.obj.position+=s.vel*dt
		s.obj.position.z+=ds*.44
		s.obj.rotate_x(dt*6.)
		s.obj.rotate_y(dt*5.)
		s.obj.visible=s.life>0

func transport(g):
	auto.visible=g.ride==Route.AUTO
	kite.visible=g.ride==Route.KITE
	if auto.visible:
		auto.position=g.kid.position
		auto.rotation.z=g.kid.rotation.z*.75
	if kite.visible:
		kite.position=g.kid.position+Vector3(.38,2.86,-.3)
		kite.rotation.z=sin(g.timer*4)*.13
