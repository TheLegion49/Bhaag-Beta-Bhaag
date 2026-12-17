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
	var roof=area==2
	b(["625872","805962","cf8055"][area],0,-.19,0,8.46,.38,12.02)
	for side in [-1,1]:
		for j in range(4):
			b("ffdda1",side*1.21,.009,j*3-4.5,.072,.016,1.32)
		b("fdd67e",side*3.76,.012,0,.081,.02,12)
		b("edb07c",side*4.78,.063,0,1.67,.14,12)
		for j in range(12):
			b(MILK if j%2 else ("bc5139" if roof else BLUE),side*4.03,.17,j-5.5,.27,.34,1)
		if roof:
			b("ea804d",side*4.54,.43,0,.44,.78,12)
			b("ffd58a",side*4.54,.88,0,.58,.14,12)
			if side==1:tank(5.24,.14,3.)
			else:plant(-4.52,.94,2.)
		for k in [-1,1]:
			var z=3*k
			var face=5.44 if not roof else 8.24
			var high=rng.randi_range(1,3) if not roof else rng.randi_range(0,1)
			var col=WALL[rng.randi()%WALL.size()]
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
			if area==1 or k==1:
				for a in range(10):
					b(MILK if a%2 else [RED,"007779","ec435d"][variant%3],side*(face-.77),2.88,z-2.43+a*.54,2.02,.182,.541,0,side*.25)
				b("ffbf38",side*(face-.64),.59,z,1.17,1.04,4.1)
				for a in range(7):
					b(WALL[a],side*(face-.68),1.29,z-1.71+a*.57,.86,.49,.62,2)
			else:
				for j in range(-6,7):
					b("468899",side*(face-.11),1.4,z+j*.335,.123,2.62,.296)
		if not roof:
			if side<0 and variant%2==0:cart(-4.91,-2,side)
			else:plant(side*4.56,.13,-2.)
			b(BLUE,side*4.44,3.35,5.56,.128,6.7,.128)
			b(BLUE,side*4.44,6.41,0,.057,.057,12)
	if variant%2==0:
		for i in range(-8,9):
			var y=(5.55 if not roof else 6.1)+.014*i*i
			b(BLUE,i*.53,y,5.54,.58,.037,.036,0,.054*i)
			b([GOLD,RED,"00b995",MILK][(i+8)%4],i*.53,y-.29,5.54,.382,.382,.04,0,PI/4)
	return end()
func prop(id):
	begin()
	match id:
		0: # Jump the striped works barrier
			for s in [-1,1]:
				b(BLUE,s*.69,.45,0,.12,.91,.14)
				b(DARK,s*.69,.075,0,.34,.15,.65)
			b("e52d28",0,.68,0,2,.5,.22)
			for i in [-2,-1,0,1,2]:b(MILK,i*.38,.68,.12,.179,.481,.045,0,-.37)
		1: # Roll under a laundry rail
			for s in [-1,1]:b(SOIL,s*1.03,1.43,0,.094,2.86,.104)
			b(BLUE,0,2.81,0,2.19,.102,.1)
			b("a01b68",0,1.985,0,2,.0+1.61,.12)
			for i in [-1,1]:b(GOLD,0,1.99+i*.675,.077,2,.12,.06)
			b(MILK,0,2,.081,.55,.153,.035)
			for i in [-1,1]:b(MILK,i*.149,1.79,.081,.47,.142,.035,0,i*.76)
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
