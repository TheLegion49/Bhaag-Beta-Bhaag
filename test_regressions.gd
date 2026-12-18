# Boundary cases. Run with --headless --script res://test_regressions.gd -- --demo
extends SceneTree
var g
var count=0
var failures=0
func _initialize():
	call_deferred("test")

func check(ok,label):
	count+=1
	if not ok:
		failures+=1
		print("FAIL ",label)

func finger(p,down,cancel=false,index=0):
	var e=InputEventScreenTouch.new()
	e.index=index
	e.position=p
	e.pressed=down
	e.canceled=cancel
	g._input(e)

func test():
	if not "--demo" in OS.get_cmdline_user_args():
		quit(1);return
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_physics_process(false)
	g.profile="user://boundary-%s.cfg"%OS.get_process_id()
	g.button("d0")
	check(g.val("bank")==0 and g.val("claimed")==0,"unearned daily reward")
	g.put("day","1999-01-01");g.put("cash",90)
	g.button("d1")
	check(g.val("cash")==0 and g.val("claimed")==0,"expired daily reward")
	g.refresh_day()
	g.put("cash",80)
	var cash=g.val("bank")
	g.button("d1");g.button("d1")
	check(g.val("bank")==cash+50,"single claim")
	g.button("l9")
	check(g.mode=="menu","locked story")
	g.start(0,true)
	g.distance=g.target-.01
	g._physics_process(1./15)
	check(g.mode=="won" and g.score==g.target*2,"story finish overshoot")
	cash=g.val("bank")
	g.finish(true)
	check(g.val("bank")==cash,"single finish")
	g.start(-1,true)
	g.put("farthest",10)
	g.distance=10.
	g._physics_process(1./60)
	check(not g.got_record,"fractional record")
	g.say("Hold",1.)
	g.back()
	g._physics_process(2.)
	check(g.notice==1.,"pause preserves notice")
	g.back()
	g.start(-1,true)
	var p=Vector2(220,300)
	finger(p,true);finger(p+Vector2(110,0),false)
	check(g.lane==1,"release-only flick")
	g.lane=0
	finger(p,true);finger(p+Vector2(110,0),false,true)
	check(g.lane==0,"cancelled flick")
	g.menu();g.page="closet";g.ui.tick(0.)
	g.ui.press(p);g.ui.release(p-Vector2(180,0))
	var preview=g.ui.preview
	g.ui.release(p-Vector2(180,0))
	check(g.ui.preview==preview,"orphan closet release")
	for id in [14,1,g.Route.MELON,5]:
		g.start(-1,true);g.clear()
		g.spawn(id,0,20.,.85 if id==5 else 0.,"roll" if id==g.Route.MELON else "")
		var ds=1.8 if id==5 else .88
		g.distance=20.-ds*.5
		g.update_objects(0.,0.)
		g.distance+=ds
		g.update_objects(ds,ds/26.45)
		check(g.coins==1 if id==5 else g.impacts==1,"swept contact "+str(id))
	g.start(0,true)
	for row in g.track:
		if row.kind==g.Route.SHOP:
			var n=0
			for item in g.objects:
				if item.id==5 and item.flow=="" and item.z>=row.z-9 and item.z<=row.z:n+=1
			check(n==5,"shop approach trail")
	g.distance=150.;g.fill()
	for row in g.track:
		if row.kind==g.Route.CHOICE:
			for item in g.objects:
				if item.id==5 and absf(item.z-row.z)<4 and item.l==row.lane:
					check(item.has("trail") and item.trail.left==5,"independent split trails")
					break
	# A shop exit must not require collecting street coins while still inside.
	g.start(0,true);g.distance=100.;g.fill()
	var exit_coins=0
	for item in g.objects:
		if item.id==5 and item.flow=="" and item.z>168 and item.z<176:exit_coins+=1
	check(exit_coins==4,"all four street coins accessible after shop exit")
	g.start(0,true);g.clear()
	g.spawn(5,0,g.target,.85)
	g.distance=g.target-.9;g.powers[10]=3.
	g._physics_process(.1)
	check(g.coins==1 and g.score==g.target*2+2+20,"last coin and double score at finish")
	g.start(0,true)
	finger(p,true)
	g.autoplay=false
	g._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	g.autoplay=true
	check(g.mode=="pause","focus pauses gameplay")
	g.back()
	finger(p+Vector2(110,0),false)
	check(g.lane==0,"flick cancelled by focus loss")
	finger(p,true)
	var drag=InputEventScreenDrag.new()
	drag.position=p+Vector2(100,0);g._input(drag)
	finger(p-Vector2(110,0),false)
	check(g.lane==1,"drag and release fire once")
	g.start(0,true);g.clear()
	g.spawn(14,0,0.,0.);g.kid.position.y=1.3
	g.update_objects(0.,0.)
	var jumps=g.val("jumps")
	g.menu()
	check(g.val("jumps")==jumps and g.cleared_jumps==1,"abandoned jumps not banked")
	g.start(0,true);g.finish(false)
	check(g.val("jumps")==jumps,"new attempt resets jump count")
	g.menu()
	g.put("bank",456);g.put("c1",1);g.put("suit",1);g.save()
	g.put("bank",789);g.save()
	g.load_profile()
	check(g.val("bank")==789 and g.val("suit")==1,"save round trip")
	# Simulate power loss after rotating the primary, before installing temp.
	g.put("bank",800)
	g.data.save(g.profile+".tmp")
	DirAccess.rename_absolute(g.profile,g.profile+".bak")
	g.load_profile()
	check(g.val("bank")==800,"recover staged file after interrupted replacement")
	g.save()
	var invalid=FileAccess.open(g.profile,FileAccess.WRITE)
	invalid.store_string("[unrelated]\nvalue=7\n")
	invalid.close()
	g.load_profile()
	check(g.val("bank")==789 and g.val("suit")==1,"recover backup after lost section")
	g.save();g.load_profile()
	check(g.val("bank")==789,"save after recovery")
	g.put("bank",888);g.save()
	var partial=FileAccess.get_file_as_string(g.profile)
	var f=FileAccess.open(g.profile,FileAccess.WRITE)
	f.store_string(partial.replace("bank=888","bank=8"))
	f.close()
	g.load_profile()
	check(g.val("bank")==789,"detect damaged but parseable config")
	g.put("suit",700);g.put("bank","broken");g.put("story",-74)
	g.put("best",555);g.put("muted",55)
	g.save();g.load_profile()
	g.menu()
	check(g.kid==g.kids[0] and g.val("bank")==0 and g.val("story")==0 and g.val("muted")==1 and g.val("best")==555,"damaged fields")
	for bad in ["c7","h8","l99","d9","d-1","c",""]:
		g.button(bad)
	check(g.val("suit")==0 and g.mode=="menu","out-of-range actions")
	g.put("day","2000-01-01");g.put("cash",100)
	g.daily_check=0.;g._physics_process(.01)
	check(g.val("cash")==0,"midnight menu update")
	for suffix in ["",".bak",".tmp"]:
		if FileAccess.file_exists(g.profile+suffix):DirAccess.remove_absolute(g.profile+suffix)
	print("Boundary checks ",count," failures ",failures)
	quit(1 if failures else 0)
