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
func steer():
	for row in g.track:
		var d=row.z-g.distance
		if d<-.8:continue
		if d>g.speed*.66:return
		var l=g.lane
		match row.kind:
			"Dodge","High road","Ride","Bonus":l=row.lane
			"Shortcut":l=0
			"Choice":
				if row.beat!=5:l=0
		if g.lane!=l:g.move(1 if l>g.lane else 0)
		if d>=0 and d<=g.speed*.37:
			if row.kind=="Jump" and g.jump<=0:g.move(2)
			if row.kind=="Slide" and g.slide<=0:g.move(3)
		return
func simulate(id,hz=60):
	g.start(id,true)
	var peak=0
	var max_height=0.
	var rides={}
	var seen=0
	for tick in range(hz*350):
		if g.mode!="run":break
		steer()
		g._physics_process(1./hz)
		peak=maxi(peak,g.objects.size()+g.pool.size())
		max_height=maxf(max_height,g.floor_y)
		if g.ride:rides[g.ride]=true
		if g.field.gate.visible:seen+=1
		if g.distance>4800:break
	print("Level ",id," distance ",int(g.distance)," pool ",peak," state ",g.mode," hits ",g.impacts," secrets ",g.discoveries," rides ",rides)
	check(peak<152,"pool grows")
	check(max_height>2.7 and g.discoveries>0,"ramp "+str(id))
	check(seen>0 and g.intercepted>0,"gate "+str(id))
	check(g.impacts==0,"unavoidable hit "+str(id))
	if id==-1:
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
	for id in 5:
		g.start(-1,true);g.clear()
		g.spawn(id,0,0,0)
		if id==0:
			g.move(2)
			g.kid.position.y=1.3
		if id==1:g.move(3)
		g.update_objects(.1,.016)
		check((g.danger>0)==(id>1),"collision "+str(id))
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
	for i in 10:simulate(i)
	check(g.val("story")==10,"unlocks")
	simulate(-1,30)
	simulate(-1,60)
	print("Checks ",count," failures ",failures)
	quit(1 if failures else 0)
