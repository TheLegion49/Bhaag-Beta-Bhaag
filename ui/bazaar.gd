extends Node3D
# The menu is a small, non-scrolling market square. Static decorations share
# a single surface per shop. Only the flags, kite and rotating rosette move.
const INK="18254b"
const CREAM="ffedb5"
const GOLD="ffae19"
const ROSE="f13250"
const JADE="00898b"
const SKY="54cdda"
const THREAD=["fc3949","ffb519","04bc98","f25b84","ffec8b"]
const FLOOR=-.24
var art
var owner_game
var upgrades=[]
var rosette
var pennants
var kite
var auto
var shine
var steam
var tea

func mesh(parent,shape,pos=Vector3.ZERO,turn=0.):
	var o=MeshInstance3D.new()
	o.mesh=shape
	o.position=pos
	o.rotation.y=turn
	parent.add_child(o)
	return o

func finish(pos=Vector3.ZERO,turn=0.):
	return mesh(self,art.end(),pos,turn)

func lettering(parent,words,pos,scale_px,color):
	var label=Label3D.new()
	label.text=words
	label.font=preload("res://bungee.ttf")
	label.font_size=72
	label.outline_size=7
	label.outline_modulate=Color(INK)
	label.pixel_size=scale_px
	label.modulate=Color(color)
	label.position=pos
	parent.add_child(label)
	return label

func setup(g):
	owner_game=g
	art=g.Art.new()
	# Add a smooth circular profile just to the platform.
	var profile=CylinderMesh.new()
	profile.radial_segments=56
	profile.rings=0
	art.shapes[3]=profile.get_mesh_arrays()
	backdrop()
	pavers()
	for side in [-1,1]:
		shop(side)
	podium()
	rickshaw()
	flags()
	build_upgrades()
	art=null
	tick(0.,"menu")

func tick(t, page):
	rosette.rotation.y=t*.085
	pennants.rotation.x=.013*sin(1.8*t)
	kite.position.x=1.1+sin(t*.66)*.61
	kite.position.y=8.1+cos(t*.88)*.24
	kite.rotation.z=.28+.16*sin(t*1.7)
	for i in upgrades.size():
		upgrades[i].visible=owner_game.val("house"+str(i))>0
	if upgrades[1].visible:
		var f=fposmod(t,1.3)/1.3
		steam.position=Vector3(.19+.06*sin(f*5.),1.18+.37*f,.12)
		steam.scale=Vector3.ONE*(.01+sin(PI*f)*.9)
	if upgrades[2].visible:
		shine.rotation.x=.024*cos(1.8*t)
	auto.rotation.z=.009*sin(t*6.) if page=="homebase" else 0.

func backdrop():
	# A painted horizon keeps the menu sky independent of the race skyline.
	art.begin()
	var sky=StandardMaterial3D.new()
	sky.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	sky.vertex_color_use_as_albedo=true
	sky.vertex_color_is_srgb=true
	sky.cull_mode=BaseMaterial3D.CULL_DISABLED
	art.st.set_material(sky)
	for j in 2:
		for p in [Vector2(-1,0),Vector2(-1,1),Vector2(1,1),Vector2(1,1),Vector2(1,0),Vector2(-1,0)]:
			var i=j+int(p.y)
			art.st.set_color(Color(["fff4cc","5ddcf4","0486e9"][i]))
			art.st.add_vertex(Vector3(p.x*45.,[-5.,9.,27.][i],-35))
	var mural=finish()
	mural.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	art.begin()
	for i in 5:
		var p=Vector3([4.3,-3.,1.4,-9.,9.][i],[9.9,8.47,5.6,12.,11.][i],-24.)
		for j in [-1,0,1]:
			art.b("fffee0",p.x+1.3*j,p.y+.35*(1-abs(j)),p.z,3.,1.1 if j else 2.,1.3,2)
	for side in [-1,1]:
		for j in 4:
			var x=side*(2.82+.84*j)
			var z=-10.3-j*2.6
			var h=4.43+posmod(j*3+side,4)*1.05
			var wall=["f39c76","ffb243","a28bc0","3ac3c4"][posmod(j+side,4)]
			art.b(wall,x,h*.5+FLOOR,z,2.56,h,3.2)
			art.b(CREAM,x,h+FLOOR,z,2.86,.23,3.4)
			for y in [1.3,3.6]:
				art.b("385376",x-side*1.283,y,z,.05,1.425,1.68)
				art.b("65ced5",x-side*1.322,y+.31,z,.044,.657,1.529)
				art.b(CREAM,x-side*1.267,y-.833,z,.625,.132,2.342)
			for y in [1.,3.,5.]:
				if y>=h-.93:break
				for off in [-.52,.52]:
					art.b("375777",x+off,y,z+1.61,.6,1.36,.05)
					art.b("56abbc",x+off,y+.27,z+1.66,.46,.51,.06)
				art.b(CREAM,x,y-.82,z+1.78,2.46,.18,.5)
			art.b(wall,x*.84,1.62,-22.+j,2.45,3.36+j,2.7)
			art.b("67abbf",x*1.3,1.74,-26.,2.3,4.5+j*.9,2.7)
		art.b("e2a266",side*1.72,1.56,-16.7,1.34,3.7,1.93)
		art.b("fea85e",side*1.72,3.3,-16.7,1.62,.25,2.3)
		art.b("ef7a61",side*1.72,4.57,-16.7,.98,1.11,1.2)
		art.b("ffcf75",side*1.72,5.09,-16.7,1.22,1.26,1.22,2)
		art.b(GOLD,side*1.72,5.69,-16.7,.08,.66,.08)
	art.b("ed9367",0,3.85,-16.7,4.66,1.,1.95)
	art.b(CREAM,0,4.43,-16.7,5.29,.22,2.3)
	for j in range(-5,6):
		art.b("b55147",j*.364,3.875,-15.722,.241,.386,.083)
		art.b(CREAM,j*.364,4.061,-15.722,.266,.252,.1,1,0,PI/2)
	art.b(CREAM,0,3.33,-16.7,4.87,.173,2.15)
	art.b("efad65",0,4.56,-16.7,2.,1.65,1.66,2)
	art.b(GOLD,0,5.46,-16.7,.11,.89,.13)
	var horizon=finish()
	horizon.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	art.begin()
	art.b(ROSE,0,0,0,.89,.89,.045,0,PI/4)
	art.b(GOLD,0,-.06,.026,.05,1.31,.046)
	art.b(CREAM,0,0,.051,1.27,.056,.048)
	for j in 3:
		art.b(THREAD[j+1],.04*j,-.72-.29*j,0,.21,.21,.044,0,PI/4)
	kite=finish(Vector3(3.,5.,-11.))
	kite.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func pavers():
	art.begin()
	art.b("b97c6b",0,FLOOR-.13,-8.,24,.26,32.)
	for side in [-1,1]:
		art.b("be8069",side*3.78,FLOOR+.02,-4.,2.64,.12,13.)
		for i in 18:art.b(CREAM if i%2 else "4b4764",side*2.44,FLOOR+.035,1.9-i*.71,.14,.14,.71)
	for i in 11:
		for j in range(-3,4):
			var x=j*1.15+(i%2)*.575
			if absf(x)>2.7:continue
			art.b(["d09f76","d9a484","d49b79","d99776"][(i*3+abs(j)*2+j%2)%4],x,FLOOR-.019,1.5-i*.74,1.13,.049,.726)
	finish()

func podium():
	art.begin()
	# Dark base, thick gold bevel and layered enamel.
	for ring in [
		["994439",-0.215,1.49,.033], [INK,-.17,1.46,.065],
		["c15a19",-.125,1.45,.042], [GOLD,-.092,1.46,.035],
		["fff194",-.068,1.435,.022], ["005760",-.048,1.406,.024],
		["1cd6bc",-.03,1.402,.014], [JADE,-.019,1.35,.013],
		[GOLD,-.014,1.054,.014], ["115072",-.009,1.03,.014],
		["117895",-.004,.968,.007]]:
		art.b(ring[0],0,ring[1],0,ring[2]*2.,ring[3],ring[2]*1.41,3)
	finish()
	art.begin()
	for i in 32:
		var f=TAU*i/32.
		art.b(CREAM if i%2 else GOLD,1.19*cos(f),-.005,1.19*sin(f),.114,.008,.114,0,0,0,PI/4-f)
	var pivot=Node3D.new()
	add_child(pivot)
	pivot.scale.z=.705
	rosette=mesh(pivot,art.end())

func shop(side):
	var left=side<0
	var wall="f26a4d" if left else "00a2b3"
	var hatch="ad364b" if left else "117391"
	var canopy=ROSE if left else "158986"
	var frame="106980" if left else "cc3250"
	art.begin()
	art.b(wall,0,2.58,-1.68,4.6,5.67,3.36)
	art.b(hatch,0,1.4,-.018,4.5,3.39,.094)
	art.b(INK,0,1.,.044,4.13,2.54,.05)
	art.b("754960",0,.124,.17,4.06,.71,.4)
	for j in 12:
		art.b("ee8848",-1.804+j*.33,.226,.392,.29,.76,.064)
	for i in 3:
		art.b("723951",0,.92+i*.32,.08,3.8,.066,.136)
		for j in 9:
			art.b(THREAD[(3*j+i)%5],-1.66+j*.42,1.1+i*.32,.076,.28,.22,.085)
	for x in [-2.13,2.13]:
		art.b(CREAM,x,2.72,.07,.24,6.,.23)
		art.b(wall,x,1.45,.2,.108,2.9,.047)
		for y in [.14,2.5,3.4,5.56]:
			art.b(CREAM,x,y,.09,.46,.19,.43)
	for j in 11:
		var c=canopy if j%2==0 else CREAM
		var x=(j-5)*.411
		art.b(c,x,2.18,.56,.418,.109,1.37,0,0,.27)
		art.b(c,x,1.94,1.175,.418,.17,.063)
		art.b(c,x,1.87,1.175,.419,.302,.063,1,0,PI/2)
	var sx=-side*.964
	art.b(INK,sx,2.99,.63,1.96,.757,.29)
	art.b(GOLD,sx,2.995,.784,1.91,.701,.079)
	art.b(frame,sx,2.995,.824,1.81,.602,.079)
	for s in [-1,1]:
		art.b(GOLD,sx+s*.792,2.995,.874,.104,.104,.038,0,PI/4)
		art.b(hatch,1.01*s,4.35,.027,1.32,1.8,.154)
		art.b(CREAM,1.01*s,4.36,.072,1.17,1.67,.174)
		art.b("253c63",1.01*s,4.36,.145,1.02,1.52,.173)
		art.b("68d6da",1.01*s,4.68,.245,.918,.72,.055)
		art.b(CREAM,1.01*s,4.56,.321,.069,1.42,.06)
		art.b(CREAM,1.01*s,5.21,.324,1.46,.153,.84)
	for y in [3.43,5.64]:
		art.b(CREAM,0,y,.327,4.91,.265,1.03)
		art.b(GOLD,0,y-.106,.42,4.96,.078,.9)
	for y in [3.72,4.082]:
		art.b(INK,0,y,.75,4.103,.085,.078)
	for j in 16:
		art.b(INK,-1.96+j*.26,3.84,.75,.037,.558,.044)
	var building=finish(Vector3(side*3.68,0,-6.66),-.355*side)
	lettering(building,"KULFI" if left else "LASSI",Vector3(sx,3.006,.876),.0054,CREAM)

func rickshaw():
	art.begin()
	# Open-sided green auto with a curved windscreen strip and front fender.
	var green="008556"
	for s in [-1,1]:
		art.b(INK,s*.765,.344,-.6,.72,.214,.72,1,PI/2)
		art.b("7ba7b7",s*.87,.344,-.6,.343,.034,.343,1,PI/2)
		art.b("1b4745",s*.776,1.54,-.87,.096,1.415,.126)
		art.b(GOLD,s*.746,1.6,.78,.105,1.13,.08,0,0,-.12)
		art.b(green,s*.75,.741,-.53,.154,.596,1.061)
		art.b(INK,s*.895,1.38,.628,.43,.061,.058,0,.53*s)
		art.b(INK,s*1.083,1.52,.628,.201,.233,.132,2)
	art.b(green,0,.623,-.06,1.57,.462,1.97)
	art.b("02453f",0,.6,.02,1.62,.157,1.934)
	art.b(INK,0,1.1,-.653,1.4,.526,.24)
	art.b("584c5f",0,.85,-.457,1.475,.22,.589)
	art.b(INK,0,.326,1.006,.666,.294,.666,1,PI/2)
	art.b(green,0,.731,1.116,.472,.138,.637,0,0,.08)
	art.b(green,0,.923,.825,1.65,.496,.443)
	art.b("05bf82",0,1.089,.886,1.629,.15,.365)
	art.b(GOLD,0,1.579,.806,1.617,.885,.164,0,0,-.13)
	art.b(INK,0,1.578,.907,1.445,.717,.112,0,0,-.13)
	art.b("214b6b",0,1.57,.952,1.351,.604,.077,0,0,-.13)
	art.b("609ca9",0,1.723,1.001,1.345,.303,.016,0,0,-.13)
	art.b(INK,0,1.522,1.023,.048,.719,.048,0,0,-.13)
	art.b("172949",0,2.057,-.084,1.797,.273,2.184)
	art.b("354157",0,2.186,-.084,1.625,.102,1.97)
	art.b(GOLD,0,1.974,1.024,1.796,.076,.079)
	art.b(INK,0,2.294,.718,.65,.316,.18)
	art.b(GOLD,0,2.294,.824,.606,.268,.053)
	for i in range(-4,5):art.b("ffb811" if i%2 else "e64b13",i*.159,1.877+.004*i*i,1.081,.152,.128,.118,2)
	for s in [-1,1]:
		art.b(INK,s*.587,.957,1.058,.344,.093,.344,1,0,PI/2)
		art.b(CREAM,s*.587,.957,1.118,.255,.059,.255,1,0,PI/2)
		art.b("ff7623",s*.718,1.083,1.101,.134,.083,.083)
	art.b(GOLD,0,.98,1.098,.533,.161,.11)
	auto=finish(Vector3(-1.836,FLOOR,-2.94),.663)
	auto.scale=Vector3.ONE*.765
	lettering(auto,"BBB",Vector3(0,.986,1.155),.00177,INK)
	lettering(auto,"AUTO",Vector3(0,2.303,.873),.00225,INK)

func flags():
	art.begin()
	for count in 2:
		var z=-.88-count*6.8
		var w=4.85+count*4.1
		var n=17
		for j in n:
			var p=float(j)/(n-1)-.5
			var x=w*p
			var y=3.64+.994*p*p+count*1.45+(-.49 if count else .49)*p
			var c=THREAD[(j+count*2)%5]
			art.b(INK,x,y,z,w/n*1.17,.014,.019,0,(1.99*p+(-.49 if count else .49))/w)
			var d=w*.044
			var tip=Vector3(x+d*.15,y-d*1.43,z)
			art.st.set_normal(Vector3.BACK)
			art.st.set_color(Color(c))
			art.st.add_vertex(Vector3(x-d*.5,y,z))
			art.st.add_vertex(Vector3(x+d*.5,y,z))
			art.st.add_vertex(tip)
	pennants=finish()
	pennants.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func build_upgrades():
	art.begin()
	for s in [-1,1]:
		for j in 3:
			var x=s*(2.21+j*.6)
			var z=-5.46+j*.18
			art.b("b84931",x,3.73,z,.515,.351,.43)
			for i in [-1,0,1]:
				art.b("51a833",x+i*.167,4.04,z+.11,.214,.53,.222,2,-i*.5)
				art.b(GOLD if j%2 else ROSE,x+i*.161,4.25-.05*abs(i),z+.13,.221,.224,.224,2)
	upgrades.append(finish())
	art.begin()
	art.b(INK,0,.5,0,1.32,.9,.7)
	art.b("be2241",0,.486,.357,1.22,.685,.042)
	art.b(GOLD,0,.945,.043,1.53,.11,.84)
	art.b("e6d8bc",.19,1.175,0,.42,.433,.398,2)
	art.b(INK,.19,1.41,0,.273,.074,.291,1)
	art.b("e6d8bc",-.044,1.266,0,.127,.284,.141,1,.71)
	for i in 3:
		art.b("b75431",-.49+i*.126,1.086,.132,.117,.159,.125,1)
	tea=finish(Vector3(1.892,FLOOR,-2.99),-.46)
	lettering(tea,"CHAI",Vector3(0,.52,.389),.00452,CREAM)
	art.begin()
	art.b(CREAM,0,.312,0,.089,.152,.093,2)
	art.b(CREAM,.058,.403,0,.134,.162,.134,2)
	steam=mesh(tea,art.end())
	upgrades.append(tea)
	art.begin()
	for i in range(-10,11):
		var x=i*.309
		var y=3.184+.061*x*x
		art.b(INK,x,y,-3.6,.325,.023,.034,0,x*.122)
		art.b("352549",x,y-.048,-3.6,.07,.097,.067)
		art.b(THREAD[posmod(i,5)],x,y-.165,-3.6,.149,.171,.149,2)
	shine=finish()
	shine.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	upgrades.append(shine)
