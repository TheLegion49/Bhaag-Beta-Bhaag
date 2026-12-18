# Run headless with --script res://test_runner.gd -- --demo
extends SceneTree
var g
var failures=0
var count=0
func check(ok,why):
	count+=1
	if not ok:
		failures+=1
		if failures<8:push_error(why)
func _initialize():
	call_deferred("test")
func key(code):
	var e=InputEventKey.new()
	e.keycode=code;e.pressed=true
	g._input(e)
var shops_enabled=true
func steer():
	for row in g.track:
		var d=row.z-g.distance
		if d<-.8:continue
		if d>g.speed*.66:return
		var l=0
		var k=g.instruction(row)
		if k in ["Dodge","Crossing","Ride","Bonus"]:l=row.lane
		if k=="Shop" and shops_enabled:l=row.lane
		if g.lane!=l:g.move(1 if l>g.lane else 0)
		if d>=0 and d<=g.speed*.37:
			if k=="Jump" and g.jump<=0:g.move(2)
			if k=="Slide" and g.slide<=0:g.move(3)
		return
var flows={}
var models={}
func simulate(id,hz=60,interior=true):
	shops_enabled=interior
	g.start(id,true)
	var peak=0
	var rides={}
	var parked={}
	var mounted={}
	var followed=false
	var worst=0.
	var last_mum=g.distance-g.mom.position.z
	check(is_equal_approx(g.mom.position.z,g.street.gap),"spawn at follow distance")
	var collided=false
	for tick in range(hz*350):
		if g.mode!="run":break
		steer()
		g._physics_process(1./hz)
		if g.mode!="run":break
		if g.impacts and not collided:
			print("unexpected hit ",id," ",g.distance," ",g.lane)
			collided=true
		if tick%30==0:
			for obj in g.objects:
				if g.Route.vehicle(obj.id):
					flows[obj.flow]=true
					models[obj.id]=true
		peak=maxi(peak,g.objects.size()+g.pool.size()+g.spare_coins.size())
		if g.ride:rides[g.ride]=true
		if g.street.branch and g.distance-g.street.entrance>30 and g.distance-g.street.entrance<46:
			followed=absf(g.mom.position.x)<3.8 and absf(g.street.focus)>7.9
		var mum_d=g.distance-g.mom.position.z
		if id==-1:
			for j in g.street.transport.size():
				var mount=g.street.transport[j]
				if not mount.visible:continue
				var remaining=g.street.PICKUPS[j]-mum_d
				if remaining>12 and remaining<35:parked[j]=true
				if remaining< -4 and g.street.pursuit==j+1 and absf(mount.position.z-g.mom.position.z)<.05:
					mounted[j]=true
		if g.mom.position.z<=0 or mum_d<last_mum-.02 or mum_d-last_mum>32./hz:worst=1.
		last_mum=mum_d
		if g.distance>4800:break
	print("Level ",id," shops ",interior," distance ",int(g.distance)," pool ",peak," state ",g.mode," hits ",g.impacts," tokens ",g.discoveries)
	check(peak<155,"pool grows")
	check(worst==0,"Mummy must follow, no teleport")
	if interior:
		check(g.street.taken>0 and g.discoveries>0,"missing secret "+str(id))
		check(followed,"Mummy did not follow through shop")
	else:check(g.street.taken==0 and g.discoveries==0,"accidental branch")
	check(g.impacts==0,"hit "+str(id))
	if id==-1:
		check(parked.size()==3,"three roadside pickups")
		check(mounted.size()==3,"three chase vehicle handoffs")
		check(g.distance>4799,"endless stopped")
		check(rides.has(12) and rides.has(13),"missing rides")
		check(g.smashes>0,"auto never smashes")
	else:check(g.mode=="won","stage failed")
func test():

	if not "--demo" in OS.get_cmdline_user_args():
		quit(1);return
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_physics_process(false)
	key(KEY_SPACE)
	check(g.mode=="intro","intro")
	key(KEY_SPACE)
	key(KEY_LEFT)
	check(g.lane==-1,"left")
	key(KEY_D)
	check(g.lane==0,"right")
	var e=InputEventMouseButton.new()
	e.button_index=MOUSE_BUTTON_LEFT;e.pressed=true;e.position=Vector2(155,250)
	g._input(e)
	var m=InputEventMouseMotion.new()
	m.position=Vector2(211,250);g._input(m)
	check(g.lane==1,"mouse swipe")
	var t=InputEventScreenTouch.new()
	t.position=Vector2(77,330);t.pressed=true;g._input(t)
	var drag=InputEventScreenDrag.new()
	drag.position=Vector2(77,173);g._input(drag)
	check(g.jump>0,"touch jump")
	key(KEY_S);check(g.slide>0 and g.jump==0,"slide")
	key(KEY_P);g._physics_process(.1)
	check(g.distance==0 and g.mode=="pause","pause")
	key(KEY_P)
	for id in [0,1,2,3,4,14,16,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35]:
		g.start(-1,true)
		g.clear()
		g.spawn(id,0,0,0)
		g.update_objects(.1,.016)
		if g.Route.major(id):check(g.mode=="caught","major "+str(id))
		elif id==35:check(g.mode=="run" and g.danger==0,"puddle")
		else:check(g.danger>0 and g.mode=="run","minor "+str(id))
		if g.Route.low(id) or g.Route.overhead(id):
			g.start(-1,true)
			g.clear()
			g.spawn(id,0,0,0)
			if g.Route.low(id):g.kid.position.y=1.2
			else:g.slide=.33
			g.update_objects(.1,.016)
			check(g.mode=="run" and g.impacts==0 and g.chain==1,"action "+str(id))
	g.start(-1,true)
	g.crash()
	g.crash()
	check(g.mode=="run","grace")
	g.immunity=0;g.score=123
	g.crash()
	check(g.mode=="caught" and g.val("best")==123,"caught")
	var cfg=ConfigFile.new()
	check(cfg.load(g.profile)==OK and cfg.get_value("p","best")==123,"save test")
	key(KEY_SPACE);check(g.score==0 and g.mode=="run","retry")
	for i in 6:
		g.pickup(i+6)
		check(g.has_power(i+6),"power-up")
	check(g.powers.size()==6,"stacked powers")
	g.powers.clear();g.pickup(7);g.crash()
	check(g.danger==0 and not g.has_power(7),"shield")
	g.menu()
	g.put("bank",210)
	g.button("c1");g.button("c1")
	check(g.val("bank")==110 and g.val("suit")==1,"outfit")
	g.button("h0");g.button("h0")
	check(g.val("bank")==50 and g.val("house0")==1,"home purchase")
	g.start(0,true)
	for tick in 360:g._physics_process(1./60)
	check(g.mode=="caught","idle through full-width obstacles")
	g.start(1,true)
	var first=JSON.stringify(g.track)
	g.start(1,true)
	check(first==JSON.stringify(g.track),"replay")
	g.pickup(6)
	g.pickup(10)
	g.pickup(5)
	check(g.score==20 and g.has_power(6),"double coin + magnet")
	g.start(1,true)
	for i in 6:g.trick("test")
	check(g.has_power(9),"spice meter")
	g.start(1,true)
	g.crash()
	g.trick("test");g.trick("test")
	check(g.danger==0,"clean escape")
	g.start(0,true)
	while g.distance<16.5:g._physics_process(1./60)
	g.move(2)
	check(g.pending_move==2,"early jump should buffer")
	for i in 55:g._physics_process(1./60)
	check(g.impacts==0 and g.peak==1,"buffered jump clears")
	g.start(0,true)
	g.button("c3")
	check(g.val("suit")!=3,"locked runner")
	g.put("secrets",3)
	g.button("c3")
	check(g.val("suit")==3 and g.kid==g.kids[3],"secret runner")
	g.start(0,true)
	g.move(2);g.move(0)
	g._physics_process(1./60)
	check(g.kid.position.y>0 and g.kid.position.x<0,"in-air lane switch")
	g.move(3)
	check(g.jump==0 and g.slide>0,"cancel jump")
	g.pickup(12);g.start(0,true)
	check(not g.field.auto.visible and not g.ride and g.powers.is_empty(),"restart cleanup")
	var snapshot=[]
	for trial in 2:
		g.start(5,true)
		if trial:g.crash()
		for i in 24:
			var row=g.route.next()
			if trial:check(snapshot[i]==JSON.stringify(row),"route drift")
			else:snapshot.append(JSON.stringify(row))
	for flow in ["towards","away","parked","cross","merge"]:
		g.start(0,true)
		g.clear()
		var car=g.spawn(19,1,18.,0.,flow)
		g.update_objects(0.,0.)
		var before=car.obj.position
		g.distance=4.
		g.street.frame(g.distance)
		g.update_objects(4.,.33)
		var relative=car.obj.position.z-before.z
		match flow:
			"towards","merge":check(relative>4.,flow)
			"away":check(relative>0. and relative<4.,flow)
			"parked":check(is_equal_approx(relative,4.),flow)
			"cross":check(absf(car.obj.position.x-before.x)>1.,flow)
	var slow="--slow" in OS.get_cmdline_user_args()
	for i in 10:simulate(i,15 if slow else 60)
	check(g.val("story")==10,"unlocks")
	simulate(-1,15 if slow else 30)
	simulate(-1,20 if slow else 60,false)
	for i in (range(10) if slow else [0,1,5,9]):simulate(i,15 if slow else 30,false)
	print("Cars ",models.keys()," flows ",flows.keys())
	for name in ["merge","towards","away","cross","parked"]:check(flows.has(name),name)
	check(models.size()>=11,"variety")
	print("Checks ",count," failures ",failures)
	quit(1 if failures else 0)
