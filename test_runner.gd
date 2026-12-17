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
func simulate(id):
	g.start(id,true)
	var peak=0
	for tick in range(14000):
		if g.mode!="run":break
		# The five coins in each regular group mark the safe lane.
		var nearest=6.
		var aim=g.lane
		for obj in g.objects:
			if obj.id>=5 and obj.obj.position.y<1.25:
				var z=-obj.obj.position.z
				if z<nearest and z>1. and g.effect!="Magnet":
					nearest=z
					aim=roundi(obj.obj.position.x/g.STEP)
		# During magnets, read the open lane instead of following moving coins.
		if g.effect=="Magnet":
			var open=[-1,0,1]
			for obj in g.objects:
				if obj.id<5 and obj.obj.position.z> -9 and obj.obj.position.z< -1:
					open.erase(roundi(obj.obj.position.x/g.STEP))
			check(not open.is_empty(),"blocked row")
			if not g.lane in open:aim=open[0]
		if aim!=g.lane:g.move(1 if aim>g.lane else 0)
		g._physics_process(1./30)
		peak=maxi(peak,g.objects.size()+g.pool.size())
		if g.distance>4800:break
	print("Level ",id," distance ",int(g.distance)," peak objects ",peak," state ",g.mode)
	check(peak<120,"pool grows")
	if id==-1:check(g.distance>4799,"endless stopped")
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
		check(g.effect==g.POWERS[i] and g.power>0,"power-up")
	g.pickup(7);g.crash()
	check(g.danger==0 and g.effect=="","shield")
	g.menu()
	g.put("bank",210)
	g.button("c1");g.button("c1")
	check(g.val("bank")==110 and g.val("suit")==1,"outfit")
	for i in 10:simulate(i)
	check(g.val("story")==10,"unlocks")
	simulate(-1)
	print("Checks ",count," failures ",failures)
	quit(1 if failures else 0)
