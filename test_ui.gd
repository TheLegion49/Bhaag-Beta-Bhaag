# Runs the rendered controls with an isolated save. Requires a rendering device.
extends SceneTree
var g
var ui
var failures=0
var assertions=0
func _initialize():
	call_deferred("test")
func check(ok,description):
	assertions+=1
	if not ok:
		failures+=1
		push_error(str(description))
func redraw():
	if g.mode=="menu":g.pose_menu()
	ui.tick(.05)
	await process_frame
	await RenderingServer.frame_post_draw
	for a in ui.taps:
		var target=ui.origin+ui.taps[a].get_center()*ui.k
		check(Rect2(Vector2.ZERO,ui.size).has_point(target),"outside "+a)
		check(ui.hit(target)==a,"overlap "+a)
func tap(key,cancel=false):
	check(ui.taps.has(key),"missing "+key+" on "+ui.context())
	if not ui.taps.has(key):return
	var pt=ui.origin+ui.taps[key].get_center()*ui.k
	var press=InputEventScreenTouch.new()
	press.pressed=true
	press.position=pt
	g._input(press)
	var up=InputEventScreenTouch.new()
	up.position=Vector2.ZERO if cancel else pt
	g._input(up)
	await redraw()
func test():
	if not "--demo" in OS.get_cmdline_user_args():
		quit(1);return
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_physics_process(false)
	ui=g.ui
	ui.settled=true
	g.put("bank",400)
	await redraw()
	check(g.camera.cull_mask==0 and not g.sun.visible,"opaque home hides 3D")
	await tap("help")
	await tap("hints")
	check(g.val("hints")==1,"hint preference")
	await tap("guide")
	check(ui.help_page==1,"power guide")
	await tap("home")
	await tap("sound")
	check(g.val("muted")==1,"sound toggle")
	await tap("story")
	check(not ui.taps.has("node1"),"locked stage")
	g.put("story",10)
	await redraw()
	for n in 10:
		await tap("node"+str(n))
		check(ui.story_id==n,"story select")
	await tap("l9")
	check(g.mode=="intro" and g.stage==9,"story entry")
	g.back()
	await redraw()
	await tap("pause")
	check(g.mode=="pause","pause")
	await tap("resume")
	check(g.mode=="run","resume")
	g.finish(true)
	await redraw()
	await tap("storylist")
	check(g.page=="story","return from level 10")
	await tap("home")
	await tap("closet")
	check(g.camera.cull_mask!=0 and g.sun.visible and g.sun.shadow_enabled,"lit wardrobe preview")
	for dir in [-1,1]:
		var begin=ui.origin+Vector2(270,256)*ui.k
		ui.press(begin)
		ui.release(begin+Vector2(dir*163,0)*ui.k)
		await redraw()
		check(ui.preview==(1 if dir==-1 else 0),"swipe preview")
	await tap("nextskin")
	check(g.kid==g.kids[1] and g.val("suit")==0,"preview")
	var before=g.val("bank")
	await tap("c1",true)
	check(g.val("bank")==before,"drag to cancel")
	var buy=ui.origin+ui.taps["c1"].get_center()*ui.k
	for reason in ["cancel","focus","second finger","background"]:
		var e=InputEventScreenTouch.new()
		e.pressed=true;e.position=buy
		g._input(e)
		match reason:
			"cancel":e.canceled=true
			"focus":g._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
			"second finger":e.index=1
			"background":g._notification(Node.NOTIFICATION_APPLICATION_PAUSED)
		e.pressed=false
		g._input(e)
		check(g.val("bank")==before and g.val("suit")==0,"purchase interrupted by "+reason)
		g.cancel_input()
		await redraw()
	await tap("c1")
	check(g.val("bank")==before-100 and g.val("suit")==1,"purchase")
	await tap("nextskin")
	await tap("home")
	check(g.kid==g.kids[1],"restore equipped")
	await tap("homebase")
	await tap("h0")
	check(g.val("house0") and g.val("bank")==before-160,"mohalla")
	await tap("home")
	g.put("metres",501)
	await tap("daily")
	await tap("d0")
	check(g.val("bank")==before-110 and not ui.taps.has("d0"),"daily reward once")
	await tap("home")
	await tap("run")
	check(g.stage==-1 and g.mode=="intro","endless start")
	check(g.camera.cull_mask!=0 and g.sun.visible and g.sun.shadow_enabled,"full world restored")
	check(root.msaa_3d==Viewport.MSAA_2X and is_equal_approx(root.scaling_3d_scale,1.0),"native 3D and original MSAA")
	g.back()
	g.finish(false)
	g.caught_time=0.
	await redraw()
	await tap("again")
	check(g.mode=="run" and g.score==0,"retry")
	print("UI ",ui.size,"   ",assertions," checks   ",failures," failures")
	quit(1 if failures else 0)
