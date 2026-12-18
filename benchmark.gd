# Run in a rendered window with --disable-vsync --script res://benchmark.gd -- --demo
extends SceneTree
var g
func _initialize():
	call_deferred("test")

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

func stats(values):
	values.sort()
	var mean=0.
	for x in values:mean+=x
	return [snappedf(mean/values.size(),.01),values[int(values.size()*.95)],values[-1]]

func measure(label,frames,steps):
	var ticks=[]
	var draws=[]
	var tris=[]
	var times=[]
	var last=Time.get_ticks_usec()
	for i in frames+20:
		var start=Time.get_ticks_usec()
		for j in steps:
			if g.mode=="run":steer()
			g._physics_process(1./60)
		var us=Time.get_ticks_usec()-start
		await process_frame
		await RenderingServer.frame_post_draw
		var now=Time.get_ticks_usec()
		if i>=20:
			ticks.append(us/float(steps))
			draws.append(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
			tris.append(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
			times.append((now-last)*.001)
		last=now
	print(label," mean/p95/max: tick_us ",stats(ticks)," draws ",stats(draws)," primitives ",stats(tris)," frame_ms ",stats(times)," video_MiB ",snappedf(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED)/1048576.,.1))

func test():
	if not "--demo" in OS.get_cmdline_user_args():quit(1);return
	var start=Time.get_ticks_usec()
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_physics_process(false)
	print("Startup ms ",(Time.get_ticks_usec()-start)/1000.," size ",root.size," adapter ",RenderingServer.get_video_adapter_name())
	await measure("Home",100,1)
	seed(12345)
	start=Time.get_ticks_usec()
	g.start(-1,true)
	print("Start ms ",(Time.get_ticks_usec()-start)*.001," seed ",g.route_seed)
	if "--stress" in OS.get_cmdline_user_args():await measure("Chase",880,3)
	else:await measure("Chase",2680,1)
	print("Final ",g.mode," distance ",g.distance," impacts ",g.impacts," coins ",g.coins," score ",g.score," secrets ",g.discoveries)
	quit(0 if g.mode=="run" and g.impacts==0 else 1)
