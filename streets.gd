extends Node3D
const R=preload("res://route.gd")
var interior=[]
var segments=[]
var signs=[]
var residents=[]
var facades=[]
var critters=[]
var trim=[]
var overrides=[]
var d=0.
var x0=0.
var y0=0.
var slope=0.
var branch=0
var entrance=-999.
var brand=0
var taken=0
var focus=0.
var road_phase=0.
var ghost=[]
var gap=3.75
var junctions={}
var shops={}
var transport=[]
var pursuit=0
const PICKUPS=[301.,660.,1067.]
var island
var sections=[]

func setup(g):
	interior=g.KIT.get_meta("interiors")
	var a=g.art
	a.begin()
	a.b("1d6e69",0,1.04,0,.44,.82,.34)
	a.b("de9651",0,1.76,0,.416,.47,.41,2)
	a.b("422633",0,1.94,0,.44,.19,.44,2)
	for s in [-1,1]:
		a.b("344361",s*.125,.34,0,.197,.68,.24)
		a.b("d7894e",s*.28,1.09,0,.123,.56,.15)
	var bystander=a.end()
	var cow=a.cow()
	a.begin()
	# A strip of occupied market frontage opposite the playable interiors.
	a.b("e6a044",0,2.86,0,3.2,5.72,12.)
	for j in [-3,3]:
		a.b(a.BLUE,0,1.55,j,3.32,3.1,5.6)
		a.b("f53852",0,3.26,j,4.55,.32,5.71)
		a.b("ffe38c",0,1.15,j,3.9,.56,5.29)
		for i in range(8):a.b(a.WALL[i],0,1.53,j-2.1+.6*i,4.02,.4,.5)
		a.b(a.MILK,0,4.2,j,3.32,1.3,2.55)
		a.b("418890",0,4.2,j,3.4,1.,2.25)
	a.b(a.MILK,0,5.8,0,3.65,.21,12.)
	var front=a.end()
	a.begin()
	for j in [-4,0,4]:
		a.b("76a543",0,.27,j,1.15,.54,3.76,2)
		a.b("985633",0,1.63,j,.25,3.25,.27,1)
		a.b("589f47",0,3.78,j,2.97,3.33,2.82,2)
	var garden=a.end()
	for i in g.blocks.size():
		var npc=g.field.instance("cow",cow)
		critters.append(npc)
		facades.append(g.field.model(self,front))
		trim.append(g.field.model(self,garden))
		var node=MeshInstance3D.new()
		node.visible=false
		add_child(node)
		segments.append(node)
		sections.append(null)
		overrides.append({})
		var sign=g.field.label(node,"",Vector3(0,5.65,5.84),.015)
		sign.modulate=Color("ffdb51")
		signs.append(sign)
		var resident=g.field.instance("pedestrian",bystander)
		residents.append(resident)
		resident.visible=false
	for key in ["bicycle","scooter"]:
		a.begin()
		a.traffic(R.CYCLE if key=="bicycle" else R.SCOOTER,false)
		var bike=g.field.instance("chase_"+key,a.end())
		bike.visible=false
		transport.append(bike)
	var marker=g.field.instance("chase_auto",g.props[2])
	marker.visible=false
	transport.append(marker)
	a.begin()
	a.b("47445c",0,.23,0,14,.49,14,1)
	a.b("fce4ac",0,.49,0,13.85,.14,13.85,1)
	a.b("6eaa4c",0,.59,0,13.38,.14,13.38,1)
	for j in 16:
		var angle=TAU*j/16.
		a.b("2f8252",5.64*cos(angle),1.,5.64*sin(angle),1.81,1.16,1.8,2)
	a.b("fcc453",0,2.83,0,1.14,4.68,1.14,1)
	a.b("127276",0,5.36,0,3.16,1.84,3.16,1)
	island=g.field.instance("roundabout",a.end())
	g.field.label(island,"CHOWK",Vector3(0,5.4,1.65),.012)

func reset(seed_value=0):
	d=0.
	branch=0
	entrance=-999.
	taken=0
	gap=3.75
	focus=0.
	pursuit=0
	island.visible=false
	road_phase=seed_value%23
	junctions.clear()
	shops.clear()
	sections.fill(null)
	ghost.clear()
	for n in segments+residents+transport+critters+facades+trim:n.visible=false
	for j in range(-12,1):ghost.append(Vector4(j,0,0,0))
	frame(0.)

func register(row):
	# The leading street block can enter the pool before its encounter exists.
	if row.junction or row.kind==R.SHOP:
		var n=posmod(int(row.z/12),sections.size())
		if sections[n] and sections[n].s==row.z:sections[n]=null
	if row.junction:junctions[int(row.z)]=true
	if row.kind==R.SHOP:shops[int(row.z)]=[row.lane,row.brand]
	for cache in [junctions,shops]:
		for key in cache.keys():
			if key<d-150:cache.erase(key)

func bend(s):
	var base=8.8*sin((s+road_phase)*.035)+3.7*sin(s*.061)
	var around=fposmod(s,672.)-612.
	if absf(around)<33.:
		# Bend around the planted centre of the chowk, easing at both ends.
		base+=6.3*(1.+cos(around*PI/33.))*.5
	return base
func height(s):
	var v=fposmod(s,672.)
	return 3.6*smoothstep(194.,247.,v)*(1.-smoothstep(274.,328.,v))-.93*smoothstep(440.,472.,v)*(1.-smoothstep(512.,536.,v))
func frame(distance):
	d=distance
	x0=bend(d)
	y0=height(d)
	slope=(bend(d+4)-bend(d-4))*.125
	focus=offset(d)
func offset(s):
	return branch*8.35*smoothstep(0.,17.,s-entrance)*(1.-smoothstep(55.,72.,s-entrance))
func at(s,x=0.,y=0.):
	return Vector3(bend(s)-x0-(s-d)*slope+x-focus,height(s)-y0+y,d-s)
func advance(g):
	if branch and d>=entrance+72:
		branch=0
		g.trick("Shortcut!",75)
		g.quip("shop_exit","Arre, bill toh de!",true)
	for row in g.track:
		if row.kind!=R.SHOP or row.checked or row.z>d:continue
		row.checked=true
		if absf(g.kid.position.x-row.lane*R.STEP)<1.13 and g.ride==0:
			branch=row.lane
			entrance=row.z
			brand=row.brand
			taken+=1
			g.lane=0
			g.say(R.SHOPS[brand],1.)
			focus=offset(d)
		else:g.reward("Street route")

# Static section contents only change when a pooled block wraps around.
func prepare(g,n,s,circle):
	var zone=g.route.zone_at(s)
	var kind=zone
	var local=posmod(s,672)
	if local>=216 and local<=300:kind=6
	if local>=480 and local<=528:kind=9
	if junctions.has(s) or absf(s-circle)<=12:kind=7
	var entry=floori((s-96.)/336.)*336+96
	var segment=segments[n]
	var shop=shops.has(entry) and s-entry<=72
	var inside=shop and s-entry in [24,36,48]
	segment.visible=inside
	facades[n].visible=inside
	trim[n].visible=shop and not inside
	var side=1 if n%2==0 else -1
	if shop:
		kind=8
		side=-shops[entry][0]
	if inside:
		var record=shops[entry]
		var name_key="interior"+str(record[1])
		var custom=g.field.replacements.has(name_key)
		segment.mesh=null if custom else interior[record[1]]
		if custom and not overrides[n].has(name_key):
			var scene=g.field.replacements[name_key].instantiate()
			segment.add_child(scene)
			overrides[n][name_key]=scene
		for key in overrides[n]:overrides[n][key].visible=key==name_key
		signs[n].text=R.SHOPS[record[1]]
	var w=.94 if kind==2 else (1.13 if kind in [1,5] else 1.)
	g.field.home[n].visible=kind<5 and g.val("house"+str(n%3))>0
	var a=Vector3(bend(s-6),height(s-6),6.)
	var b=Vector3(bend(s+6),height(s+6),-6.)
	var cow=(kind in [4,0] and n%4==1) or (kind==8 and s==entry+12)
	var person=kind in [0,2,3,4,8]
	var section={"s":s,"tile":kind*3+posmod(int(s/12),3),"mesh_id":-1,
		"sign":kind==2 or (kind==0 and n%3==0),"inside":inside,"shop":shop,
		"first":s-entry==24,"side":side,"width":w,"cow":cow,"person":person,
		"center":(a+b)*.5,"along":(a-b)/12.}
	sections[n]=section
	return section

func place(g):
	var origin=floori(d/12.)*12-12
	var circle=roundf((d-612.)/672.)*672.+612.
	island.visible=absf(circle-d)<79
	if island.visible:island.position=at(circle,-11.68)
	for i in g.blocks.size():
		var s=origin+i*12
		var n=posmod(int(s/12),g.blocks.size())
		var block=g.blocks[n]
		var row=sections[n]
		if not row or row.s!=s:row=prepare(g,n,s,circle)
		var delta=s-d
		var mesh_id=row.tile
		if mesh_id!=row.mesh_id:
			row.mesh_id=mesh_id
			block.mesh=g.tiles[mesh_id]
			block.get_child(0).visible=row.sign
		var center=row.center-Vector3(x0+delta*slope+focus,y0,delta)
		var along=row.along+Vector3.RIGHT*slope
		var w=row.width
		var side=row.side
		block.transform=Transform3D(Basis(Vector3.RIGHT*w,Vector3.UP,along),center)
		if row.shop:
			var extra=facades[n] if row.inside else trim[n]
			var basis=Basis(Vector3.RIGHT,Vector3.UP,along)
			extra.transform=Transform3D(basis,center+Vector3.RIGHT*side*7.4)
			if row.inside:
				var segment=segments[n]
				segment.visible=branch!=0 or delta>=-6.
				signs[n].visible=row.first and delta>7.
				segment.transform=Transform3D(basis,center-Vector3.RIGHT*side*8.35)
		var cow=critters[n]
		cow.visible=row.cow
		if cow.visible:
			var edge=side if row.shop else 1
			cow.position=at(s,4.52*edge,.15)
			cow.rotation=Vector3(0,-edge*.62,.036*sin(g.timer*2))
		var person=residents[n]
		person.visible=row.person and delta> -4
		if person.visible:
			person.position=at(s+1.8*sin(g.timer*.86+n),4.42*w*side,.14)
			person.rotation.y=-side*(1.18+.26*sin(g.timer+n))

func follow(g,dt):
	# Keep the actual input trajectory, including lateral turns through shops.
	ghost.append(Vector4(d,g.kid.position.x+focus,g.jump,1 if g.slide>0 else 0))
	var desired=3.75 if g.danger>0 else minf(6.6,3.75+d*.085)
	gap=move_toward(gap,desired,dt*4.4)
	var seek=d-gap
	while ghost.size()>2 and ghost[1].x<=seek:ghost.pop_front()
	var a=ghost[0]
	var b=ghost[1]
	var f=clampf((seek-a.x)/maxf(.0001,b.x-a.x),0,1)
	var pos=a.lerp(b,f)
	if pursuit<3 and seek>=PICKUPS[pursuit]:
		pursuit+=1
		g.quip("pursuit"+str(pursuit),["","Cycle mil gayi!","Scooter pe aa rahi hoon!","Auto! Uske peeche!"][pursuit])
	var jumping=pos.z>0 and absf(a.z-b.z)<.3
	var y=sin(PI*pos.z/.78)*1.9 if jumping else 0.
	var duck=pos.w>.25
	g.mom.position=at(seek,pos.y,y)
	g.mom.rotation=Vector3(-.74 if duck else .08,PI,-.05*clampf((b.y-a.y)*4.,-1.,1.))
	g.animate(g.mom,true,.13 if pursuit else .92,duck)
	g.mom.position.y+=height(seek)-y0+y
	g.mom.visible=true
	for j in transport.size():
		var bike=transport[j]
		var marker=PICKUPS[j]
		var to_pickup=marker-seek
		var mounting=to_pickup>0. and to_pickup<64.
		var riding=pursuit==j+1 and not duck and y<.2 and not branch
		bike.visible=mounting or riding
		if mounting:
			var side=1 if j!=1 else -1
			var slide=smoothstep(0.,7.,to_pickup)
			bike.position=at(marker,lerpf(pos.y,side*3.46,slide))
			bike.rotation.y=PI-side*.28*(1.-slide)
		elif riding:
			bike.position=at(seek,pos.y)
			bike.rotation.y=PI
			var lift=smoothstep(0.,3.,-to_pickup)
			g.mom.position.y+=lift*(.68 if pursuit==3 else .44)

func grounded():
	for o in transport:o.visible=false
