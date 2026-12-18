extends RefCounted
# Small street kits baked once into one coloured surface per section.
var mat := StandardMaterial3D.new()
var shapes = {}
var st:SurfaceTool
var rng := RandomNumberGenerator.new()
const BLUE="203052"
const GOLD="ffbb24"
const RED="eb4431"
const MILK="fff0c6"
const DARK="322742"
const SOIL="b66949"
const WALL=["ffb343","ee6b54","33c1c0","f78088","80c9ed","ff9350","89ccb2","e4abec"]
func _init():
	mat.vertex_color_use_as_albedo=true
	mat.vertex_color_is_srgb=true
	mat.roughness=1
	var cy=CylinderMesh.new()
	cy.radial_segments=12
	cy.rings=1
	var ball=SphereMesh.new()
	ball.radial_segments=9
	ball.rings=4
	for item in [BoxMesh.new(),cy,ball]:
		shapes[shapes.size()]=item.get_mesh_arrays()
func begin():
	st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_material(mat)
func end():
	st.index()
	return st.commit()
func b(c,x,y,z,w,h,d,kind=0,rz=0.,rx=0.,ry=0.):
	var a=shapes[kind]
	var basis=Basis.from_euler(Vector3(rx,ry,rz))
	var size=Vector3(w,h,d) if kind==0 else Vector3(w,h*.5,d)
	var p=Vector3(x,y,z)
	st.set_color(Color(c))
	for i in a[Mesh.ARRAY_INDEX]:
		st.set_normal(basis*a[Mesh.ARRAY_NORMAL][i])
		st.add_vertex(p+basis*(a[Mesh.ARRAY_VERTEX][i]*size))
func tank(x,y,z):
	b(BLUE,x,y+.8,z,1.53,1.6,1.53,1)
	for j in [0.18,.48,1.2,1.49]:
		b("394566",x,y+j,z,1.61,.1,1.61,1)
	b(DARK,x,y+1.64,z,1.13,.12,1.13,1)
func plant(x,y,z):
	b("c34d32",x,y+.26,z,.57,.53,.57,1)
	b("ff8754",x,y+.5,z,.63,.12,.63,1)
	for i in [-1,0,1]:
		b(["21894f","65bc37","229365"][i+1],x+i*.19,y+.84,z+i*.18,.31,.94,.34,2,-i*.47)
func cart(x,z,s):
	for a in [-1,1]:
		for j in [-1,1]:
			b(BLUE,x+.48*a,.32,z+.71*j,.62,.14,.62,1,PI/2)
			b("0f746f",x+.52*a,1.66,z+.76*j,.072,2.5,.072)
	b("00ab91",x,.84,z,1.35,.44,2.14)
	for i in range(-3,4):
		b(MILK if i%2 else RED,x,2.92,z+i*.34,1.71,.25,.34)
		b(GOLD if i%2 else "8ac72f",x,1.1,z+i*.269,.95,.29,.32,2)
func street(area,variant):
	begin()
	rng.seed=variant*68+area
	var wide=area in [1,5]
	var rural=area==4
	var bridge=area==6
	var junction=area==7
	var bypass=area==8
	var tunnel=area==9
	var colors=["807471","56576a","ad775b","8a7374","b7895e","54576a","70717a","686574","927464","616474"]
	b(colors[area],0,-.19,0,8.15,.38,12.04)
	if junction:
		b("686574",0,-.2,0,43,.38,11.96)
		for x in range(-4,5):b(MILK,x*.88,.01,4,.47,.018,1.44)
		for s in [-1,1]:
			b(BLUE,s*4.6,2.2,-5,.18,4.4,.18)
			b(DARK,s*4.6,4,-5,.6,1.62,.55)
			for i in 3:b([RED,GOLD,"62ed80"][i],s*4.6,4.53-i*.51,-4.68,.35,.16,.35,1,0,PI/2)
		return end()
	if bypass:
		b("c9a780",0,-.16,0,32,.295,12.04)
		for s in [-1,1]:
			var color=WALL[(variant*3+s+1)%WALL.size()]
			b(color,s*14,4.8,0,3,9.6,12.03)
			for j in [-4,0,4]:
				b("185775",s*12.34,1.48,j,.32,2.96,3.55)
				for floor_i in [4.63,7.69]:
					b(MILK,s*12.31,floor_i,j,.43,2.16,1.86)
					b(BLUE,s*12.04,floor_i,j,.17,1.94,1.59)
					b("69b2c9",s*11.94,floor_i+.39,j,.081,.81,1.49)
			for j in range(24):
				b(MILK if j%2 else color,s*11.91,3.15,j*.5-5.75,1.53,.23,.505,0,s*.15)
			for y in [3.45,6.13,9.68]:b(MILK,s*12.66,y,0,2.12,.18,12.)
		return end()
	for side in [-1,1]:
		if wide or bridge:b("ffcf7b",side*3.8,.01,0,.095,.015,12.)
		b("edb07c",side*4.78,.063,0,1.67,.14,12.06)
		for j in range(12):
			b(MILK if j%2 else BLUE,side*4.03,.17,j-5.5,.27,.34,1)
		if bridge or tunnel:
			b("888592",side*4.55,.51,0,.62,1.02,12.03)
			b(MILK,side*4.55,1.13,0,.66,.16,12.)
			for i in range(-2,3):b(GOLD,side*4.207,.77,i*2.37,.08,.29,.66)
			if tunnel:
				b("47445c",side*4.93,4,0,.68,8.,12.05)
				b("393952",side*2.35,8,0,5.,.41,12.08)
				b("ffce60",side*4.58,2.,0,.08,.22,12.04)
				b(MILK,side*3.25,7.72,0,.42,.11,6)
			continue
		if rural:
			b("79a047",side*13,-.16,0,17,.31,12.08)
			for i in [-3,3]:
				b(SOIL,side*6,1.81,i,.36,3.62,.36,1)
				b("4f9139",side*6,4.45,i,3.58,3.45,3.58,2)
				b("b7cd42",side*6,5.18,i,2.97,2.64,2.99,2)
			b("e59e46",side*10,1.83,0,4,3.66,9)
			b("cd503b",side*10,4,0,5,.66,10)
			for j in range(5):b("ecc966",side*7,.55,j*1.4-3,1.42,1.1,1.4,1)
			continue
		for k in [-1,1]:
			var z=3*k
			var face=7.15 if wide else 5.44
			var high=rng.randi_range(1,3) if area!=5 else rng.randi_range(0,1)
			var col=WALL[rng.randi()%WALL.size()] if area!=3 else "f1b748"
			var top=3.45+3*high
			b(col,side*(face+2.5),top/2-2,z,5,top+4,5.95)
			b(MILK,side*(face+2.12),top,z,6,.3,6)
			if k==1:tank(side*(face+1.21),top+.14,z)
			for f in range(high):
				var y=4.85+3*f
				for a in [-1,1]:
					b(MILK,side*face,y,z+1.29*a,.19,2.21,1.62)
					b("295073",side*(face-.123),y,z+1.29*a,.09,1.99,1.4)
					b("54a9bb",side*(face-.18),y+.39,z+1.29*a,.065,.97,1.32)
					b(MILK,side*(face-.22),y,z+1.29*a,.09,2,.081)
				b(MILK,side*(face-.48),y-1.1,z,1.48,.21,5.4)
				b(BLUE,side*(face-1.09),y-.31,z,.08,.08,5.36)
				for a in range(-5,6):
					b(BLUE,side*(face-1.09),y-.69,z+a*.51,.064,.77,.058)
				if f==0:plant(side*(face-.72),y-.99,z+1.88)
			b(BLUE,side*face,1.46,z,.16,2.8,4.79)
			if area==2 or k==1:
				for a in range(10):
					b(MILK if a%2 else [RED,"007779","ec435d"][variant%3],side*(face-.77),2.88,z-2.43+a*.54,2.02,.182,.541,0,side*.25)
				b("ffbf38",side*(face-.64),.59,z,1.17,1.04,4.1)
				for a in range(7):
					b(WALL[a],side*(face-.68),1.29,z-1.71+a*.57,.86,.49,.62,2)
			else:
				for j in range(-6,7):
					b("468899",side*(face-.11),1.4,z+j*.335,.123,2.62,.296)
		if not wide:
			if side<0 and variant%2==0:cart(-4.91,-2,side)
			else:plant(side*4.56,.13,-2.)
			b(BLUE,side*4.44,3.35,5.56,.128,6.7,.128)
			b(BLUE,side*4.44,6.41,0,.057,.057,12)
	if variant%2==0 and area in [0,2,3]:
		for i in range(-8,9):
			var y=8.4+.014*i*i
			b(BLUE,i*.53,y,5.54,.58,.037,.036,0,.054*i)
			b([GOLD,RED,"00b995",MILK][(i+8)%4],i*.53,y-.29,5.54,.382,.382,.04,0,PI/4)
	return end()
func prop(id):
	begin()
	match id:
		0:produce(false)
		1:awning(0)
		2: # Auto
			for i in [-1,1]:
				b(DARK,i*.702,.36,-.52,.68,.28,.68,1,PI/2)
				b(BLUE,i*.774,1.61,.66,.092,.98,.12)
				b(GOLD,i*.728,1.78,.74,.26,.12,.14)
			b(DARK,0,.356,.83,.72,.32,.72,1,PI/2)
			b("008965",0,.845,0,1.82,.85,2.06)
			b(GOLD,0,1.466,.12,1.788,.86,1.81)
			b("23445f",0,1.69,.971,1.54,.62,.16)
			b("5eacbb",0,1.824,1.056,1.41,.24,.011)
			b(DARK,0,2.13,0,1.938,.28,2.24)
			b(GOLD,0,.967,1.081,.616,.155,.091)
			for i in [-1,1]:b(MILK,i*.619,.861,1.038,.334,.171,.334,1,0,PI/2)
		3:
			tank(0,0,0)
		4:cart(0,0,1)
		5:
			b("ff8c11",0,0,0,.74,.185,.74,1,0,PI/2)
			b("ffe23b",0,0,0,.656,.203,.656,1,0,PI/2)
			for s in [-1,1]:b("ffad13",0,0,s*.112,.28,.28,.041,0,.785)
		_:
			var c=["29dfca","fc517a","45adff","ff8836","ae6fff","91dd31"][id-6]
			b(c,0,0,0,1.14,1.14,.61,0,.785)
			b(BLUE,0,0,.327,.905,.905,.06,0,.785)
	return end()
func produce(fruit):
	b("944b29",0,.29,0,1.99,.58,1.04)
	for j in [0.,.29,.54]:b("edb654",0,j+.06,.54,2.,.11,.08)
	for k in [-1,1]:b("be6536",k*.86,.33,.6,.17,.66,.08)
	for j in 6:
		for k in 2:
			b(["ef3921","ffb61a","9dc633"][(j/2 if fruit else 1)],j*.321-.8,.68,.4-k*.44,.352,.365,.36,2)

func awning(kind):
	for s in [-1,1]:
		b(SOIL,s*1.077,1.5,0,.085,3,.12)
	b(BLUE,0,2.84,0,2.22,.17,.14)
	for i in range(-4,5):
		var c=["cd2662","006f77","345d97"][kind] if i%2 else MILK
		b(c,i*.24,2.79,-.3,.245,.18,1.49,0,0,.27)
		b(c,i*.24,1.99,.36,.243,1.42,.09)
	b(BLUE,0,1.89,.445,1.1,.93,.07)
	for s in [-1,1]:b(MILK,s*.17,1.84,.5,.54,.127,.035,0,s*.74)
	if kind==2:
		for i in 7:b("6589b5",0,2.72-i*.22,.34,2.08,.09,.19)

func pit(kind):
	var small=kind==35
	var water=kind in [16,35]
	var wide=.8 if small else 1.
	for i in 3:
		var shade=["d9ac74","654037","2b2530"][i] if not water else ["815338","385372","43bbd8"][i]
		var w=(2.18-i*.27)*wide
		b(shade,0,.023+i*.017,0,w,.022,w*.86,1,0,0,.26)
		b(shade,.43,.026+i*.017,.28,w*.55,.022,w*.5,1)
	for i in range(7):
		var angle=i*TAU/7
		b("ffd891" if not water else MILK,cos(angle)*wide*.88,.091,sin(angle)*wide*.78,.27,.086,.12,0,0,0,-angle)
	if kind==18:
		for s in [-1,1]:b("fb5034",s*.39,.097,0,.91,.025,.19,0,0,0,-s*.56)
	elif water:b(MILK,-.18,.084,-.21,.66,.025,.105)

func traffic(id,rider=true):
	var bike=id in [22,24,27]
	var big=id in [23,25]
	var tint=["ef5438","547452","353049","be2824","ffba1d","37b8ce","da6744","54a846","f4942a","348ede","e4dbc5","794fbe"][id-19]
	var w=.88 if bike else (2.02 if big else 1.85)
	var d=2. if bike else (5.7 if big else 3.85)
	var tall=id in [20,21,23,25,26,29]
	var top=1.96 if tall else 1.56
	if big:top=2.66
	if bike:
		b(tint,0,.64,0,.44,.44,1.18)
		b(BLUE,0,.9,-.28,.46,.13,.75)
		b(tint,0,.84,.57,.19,.89,.13,0,0,-.15)
		b(BLUE,0,1.24,.48,.89,.09,.14)
		b(MILK,0,1.1,.67,.34,.13,.34,1,0,PI/2)
		if rider:b("345687",0,1.31,-.15,.5,.76,.4,0,0,.16)
		if rider:b(GOLD,0,1.88,0,.53,.52,.57,2)
		if rider:b(BLUE,0,1.87,.23,.46,.21,.2,2)
		for s in [-1,1]:
			if rider:b("c98046",.28*s,1.32,.19,.14,.14,.64)
			if rider:b(BLUE,.24*s,.71,0,.19,.6,.22)
			b(DARK,0,.345,s*.68,.676,.19,.676,1,PI/2)
			b("8394a1",0,.345,s*.68,.39,.2,.39,1,PI/2)
		return
	for s in [-1,1]:
		for end in [-1,1]:
			var radius=.45 if big else .354
			if id==26 and end<0:radius=.69
			b(DARK,s*w*.437,radius,end*d*.313,radius*2,.31,radius*2,1,PI/2)
			b("7988a5",s*w*.48,radius,end*d*.313,radius,.21,radius,1,PI/2)
	b(tint,0,.813,0,w,.84,d)
	var cab=.61*d if not big and id!=29 else .92*d
	var center=-.18 if not big else 0.
	b(tint,0,(top+1.)*.5,center,w*.926,top-1.,cab)
	b("274360",0,(top+1.14)*.5,center,w*.942,top-1.25,cab+.033)
	b("75bacb",0,top-.225,center+cab*.5+.025,w*.85,.142,.027)
	b(DARK if id in [20,21] else tint,0,top,center,w*.96,.145,cab+.1)
	for s in [-1,1]:
		for end in [-1,1]:
			b(tint,s*w*.46,top*.5+.5,center+end*cab*.474,.1,top-1.,.12)
		b(tint,s*w*.47,top*.5+.5,center,.083,top-1.,.13)
		b("fff6bb",s*w*.36,.936,d*.5,.36,.18,.14)
		b("e22629",s*w*.38,.903,-d*.5,.33,.22,.14)
	b(DARK,0,.69,d*.5,w,.15,.14)
	b(GOLD,0,.665,d*.5+.076,.51,.165,.047)
	b(GOLD,0,.692,-d*.5,.56,.18,.12)
	if id in [20,21]:
		b(DARK,0,1.08,-d*.5,.951,.3,.951,1,0,PI/2)
		for j in range(-3,4):b(BLUE,j*.135,.983,d*.5,.082,.33,.1)
	if id==23:
		for k in range(7):b(tint,0,1.9,-2.32+k*.76,w*.967,1.39,.106)
	if id==25:b("ce5a37",0,1.86,-.91,w*1.01,2.3,3.6)
	if id==26:b("424a51",.39,1.63,1.31,.11,1.55,.11)

func extra(id):
	if id==37:return cow()
	begin()
	match id:
		14,16,18,35:pit(id)
		28:
			traffic(29)
			b("19ab99",0,1.01,0,1.89,.35,3.91)
			b("03a780",0,2.09,-.18,1.96,.16,3.7)
		31:produce(true)
		32:awning(1)
		33:awning(2)
		38:
			b("207942",0,0,0,.9,.9,.9,2)
			for x in [-.25,0,.25]:
				b("9ab533",x,0,0,.106,.93-absf(x)*.51,.93-absf(x)*.51,2)
		39:produce(false)
		40:
			b("a7927d",0,.39,0,.8,2.24,.8,1,PI/2)
			for x in [-.94,.94]:b("ef8027",x,.39,0,.83,.16,.83,1,PI/2)
		41:
			for j in [-1,0,1]:b("f59827",j*.27,.46,0,.088,.91,.087)
			b(MILK,0,.95,0,.72,.07,.08)
			b("f6c14a",0,.03,0,1.85,.046,.17)
		34:
			b("a13e26",0,1.,0,2.1,2.,1.7)
			b("fa9428",0,2.81,0,2.21,.46,1.96)
			for s in [-1,1]:
				b(BLUE,.91*s,2.26,.57,.11,1.42,.13)
				b("ccccbe",s*.5,2.23,.32,.463,.458,.466,1)
			b(GOLD,0,1.,.88,1.95,.23,.13)
		_:traffic(id)
	return end()

func interior(index):
	begin()
	var c=["d64156","33599c","038770","7f3bb9","dc5536","b53162"][index]
	b("f7c57a",0,.015,0,8.14,.056,12.05)
	for i in 6:
		for s in [-1,1]:
			b("ffe1b5" if i%2 else "f5a76c",s*2,.05,2*i-5,4,.021,1.98)
	for s in [-1,1]:
		b(c,s*4,3.5,0,.19,7.,12.02)
		b(BLUE,3.66*s,1.36,0,.7,2.72,12.)
		for y in [1.,2.,3.]:
			b("ffde8f",3.56*s,y,0,.89,.15,12.)
			for j in 9:b(WALL[(index+j)%8],s*3.55,y+.39,j*1.33-5.35,.56,.65,.9)
		b(c,3.63*s,5.72,0,.8,1.9,12.)
		b(MILK,3.21*s,4.93,0,.18,.2,11.)
	b("372941",0,6.98,0,8.15,.18,12.04)
	b("ffe6b4",0,6.79,0,3.4,.16,1.5)
	return end()

func cow():
	begin()
	for s in [-1,1]:
		for j in [-1,1]:
			b("fff7dc",s*.46,.52,j*.28,.19,1.04,.18)
			b(BLUE,s*.46,.09,j*.28,.2,.18,.21)
		b("fff4d2",.65+s*.2,1.73,0,.10,.37,.11,1,-.38*s)
		b(DARK,.65+s*.14,1.42,.324,.08,.095,.062,2)
	b("fff0cf",0,1.05,0,1.65,.89,.69,2)
	b(SOIL,-.18,1.14,.275,.69,.6,.21,2)
	b(RED,.54,1.27,0,.16,.68,.69,1,PI/2)
	b("f9d69b",.65,1.38,.06,.62,.64,.61,2)
	b("af6458",.65,1.22,.33,.49,.31,.24,2)
	return end()
