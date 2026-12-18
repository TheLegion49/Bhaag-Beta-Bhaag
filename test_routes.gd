# Validate generated routes separately from the physics pilot.
extends SceneTree
const R=preload("res://route.gd")
func _initialize():
	var failures=0
	var rows=0
	for n in 1000:
		var route=R.new(-1,n,0)
		for j in 84:
			var row=route.next()
			var ok=row.z==(j+1)*24 and abs(row.lane)<=1
			var path=[]
			var street_coins=0
			for entry in row.objects:
				var id=entry[0]
				var flow=entry[4] if entry.size()>4 else ""
				if flow=="inside":continue
				if id==R.COIN:
					if entry[1]==row.lane:street_coins+=1
					if row.kind==R.SHOP and entry[2]>row.z:ok=false
					if row.beat==6 and entry[2]<row.z:ok=false
					continue
				if flow=="cross" or entry[1]==row.lane:path.append(id)
				if flow=="cross":
					if row.lane==0 or not row.junction:ok=false
				elif row.kind in [R.OPEN,R.CROSS] and entry[1]==row.lane:ok=false
			if street_coins<4:ok=false
			if row.kind==R.JUMP and (path.size()!=1 or not R.low(path[0])):ok=false
			if row.kind==R.DUCK and (path.size()!=1 or not R.overhead(path[0])):ok=false
			if not ok:
				failures+=1
				if failures<4:print("FAIL seed ",n," row ",row)
			rows+=1
	print("Routes 1000 rows ",rows," failures ",failures)
	quit(1 if failures else 0)
