extends RefCounted

# A render cache shared between the showroom and the two in-run rides.
const PAINTS=[
	["008569","ffc329","f34037","Marine Drive"],
	["db2954","ffb040","48eed4","Rose lassi"],
	["2766df","63e5ff","ffdb40","Blue lightning"],
	["512776","fc715c","ffd132","Diwali night"]]
const IDS=["auto_ride","kite_ride"]
const GOALS=[0,0,3,6]
const KEYS=["","","shops_taken","perfect_trails"]
const REQUIREMENTS=["","","Shop shortcuts","Full coin trails"]
var built=[{},{}]
var originals=[]
var showing=false
var ride=0
var paint=0

func setup(g):
	for item in [g.field.auto,g.field.kite]:
		originals.append(item.transform)
	apply_saved(g)

func unlocked(g,index):
	return index>=0 and index<PAINTS.size() and (GOALS[index]==0 or g.val(KEYS[index])>=GOALS[index])

func equipped(g,index):
	var used=g.val("paint"+str(index))
	return used if unlocked(g,used) else 0

func apply_saved(g):
	for i in 2:
		var actor=g.field.auto if i==0 else g.field.kite
		actor.transform=originals[i]
		actor.visible=false
		set_mesh(g,i,equipped(g,i))
	showing=false

func custom(g):
	return g.field.replacements.has(IDS[ride])

func set_mesh(g,index,colour):
	if g.field.replacements.has(IDS[index]):return
	if not built[index].has(colour):
		built[index][colour]=rickshaw(g.art,PAINTS[colour]) if index==0 else patang(g.art,PAINTS[colour])
	var actor=g.field.auto if index==0 else g.field.kite
	actor.mesh=built[index][colour]

func select(g,index):
	showing=true
	ride=index
	paint=equipped(g,ride)
	set_mesh(g,ride,paint)

func preview(g,index):
	if custom(g) or index<0 or index>=PAINTS.size():return
	paint=index
	set_mesh(g,ride,paint)

func equip(g):
	if not showing or custom(g) or not unlocked(g,paint):return
	g.put("paint"+str(ride),paint)
	g.save()
	g.play("pocket")

func pose(g,spin):
	var is_auto=ride==0
	g.field.auto.visible=is_auto
	g.field.kite.visible=not is_auto
	var actor=g.field.auto if is_auto else g.field.kite
	var cycle=sin(g.timer*.95)
	actor.position=Vector3(0,0 if is_auto else 1.36+.05*cycle,0)
	actor.rotation=Vector3(.0,(-.55 if is_auto else -.18)+.22*cycle+spin,0 if is_auto else .12*cycle)
	actor.scale=originals[ride].basis.get_scale()*(.76 if is_auto else .69)

func patang(a,p):
	a.begin()
	# Four stitched panels, spine, centre medallion and ribbon bows.
	# Fold each panel toward the spine, with no coplanar faces.
	var tips=[Vector3(0,1.095,0),Vector3(1.095,0,0),Vector3(0,-1.095,0),Vector3(-1.095,0,0)]
	for i in 4:
		var left=tips[i]
		var right=tips[(i+1)%4]
		for sign_z in [1.,-1.]:
			var apex=Vector3(0,0,.04*sign_z)
			a.st.set_color(Color(p[i%2]))
			a.st.set_normal((right-apex).cross(left-apex).normalized()*sign_z)
			a.st.add_vertex(apex)
			a.st.add_vertex(left if sign_z>0 else right)
			a.st.add_vertex(right if sign_z>0 else left)
	for z in [-.052,.052]:
		a.b("452242",0,0,z,.035,2.22,.025)
		a.b("452242",0,0,z*.96,2.22,.035,.025)
		a.b("fff2be",0,0,z,.41,.41,.044,0,PI/4)
		a.b(p[2],0,0,z*1.9,.26,.26,.021,0,PI/4)
		for i in 4:
			var angle=PI*.5*i+PI*.25
			a.b("ffeba4",cos(angle)*.754,sin(angle)*.754,z,1.53,.056,.027,0,angle+PI*.5)
	a.b("fff8db",0,-1.42,0,.029,.78,.021)
	for i in 3:
		for side in [-1,1]:
			a.b(p[2 if i%2==0 else 1],.113*side,-1.15-.28*i,0,.25,.175,.04,0,side*.32)
	return a.end()

func rickshaw(a,p):
	a.begin()
	var blue="172243"
	var milk="fff2bb"
	var rubber="29233b"
	var chrome="badaec"
	# Tyres, wheel hubs and painted mudguards.
	for axle in [-1,0,1]:
		var x=axle*.766
		var z=-.673 if axle else .855
		a.b(rubber,x,.327,z,.66,.279,.66,1,PI/2)
		a.b(chrome,x,.327,z,.403,.3,.403,1,PI/2)
		a.b(blue,x,.327,z,.282,.31,.282,1,PI/2)
		a.b(p[1],x,.327,z,.126,.33,.126,1,PI/2)
		a.b(p[0],x,.68,z,.41,.151,.88,2)
	a.b(blue,0,.522,0,1.81,.21,2.24)
	a.b(p[0],0,.845,-.72,1.84,.68,.823)
	a.b(p[0],0,.68,.31,1.64,.19,1.29)
	a.b(rubber,0,1.03,-.54,1.51,.175,.693)
	a.b(blue,0,1.36,-.84,1.54,.59,.21)
	a.b(chrome,0,.565,-1.17,1.92,.117,.11)
	for side in [-1,1]:
		var x=side*.82
		a.b(p[1],x,1.52,-.952,.13,1.07,.302)
		a.b(blue,x,1.49,.576,.09,1.18,.09)
		a.b(p[0],x,.93,-.032,.105,.312,.68)
		a.b(p[1],x,1.12,-.032,.124,.079,.69)
		a.b(p[2],side*.665,.925,-1.15,.318,.179,.088)
		a.b(milk,side*.665,.982,-1.201,.235,.046,.02)
		a.b(chrome,side*.85,1.735,.778,.309,.047,.066)
		a.b(blue,side*.993,1.795,.779,.169,.26,.118,2)
	a.b(p[0],0,.976,.838,1.638,.53,.478)
	a.b(p[1],0,1.27,.896,1.672,.113,.43)
	a.b(blue,0,1.653,.832,1.60,.794,.171,0,0,-.23)
	a.b("529ebc",0,1.665,.91,1.416,.584,.056,0,0,-.23)
	a.b("92dbeb",0,1.811,.916,1.331,.172,.049,0,0,-.23)
	a.b(blue,0,1.476,.986,.72,.045,.029,0,.185)
	for side in [-1,1]:
		a.b(blue,side*.59,.998,1.11,.374,.143,.374,1,0,PI/2)
		a.b(milk,side*.59,.998,1.173,.281,.061,.281,1,0,PI/2)
		a.b(p[2],side*.58,.795,1.101,.291,.056,.044)
		a.b(p[1],side*.471,1.15,1.107,.655,.065,.04)
	a.b(p[1],0,1.,1.12,.605,.193,.095)
	a.b(blue,0,1.,1.181,.311,.051,.02)
	a.b(blue,0,1.82,-1.,1.662,.451,.16)
	a.b(p[1],0,2.,-.063,1.929,.19,2.243)
	a.b(rubber,0,2.152,-.057,1.984,.182,2.321)
	a.b(p[1],0,2.288,.481,.716,.203,.16)
	for i in range(-3,4):
		a.b(p[1 if i%2 else 2],i*.228,1.932,1.071,.134,.134,.049,0,PI/4)
		a.b(milk,i*.224,1.84,-1.094,.125,.125,.034,0,PI/4)
	a.b(p[1],0,.886,-1.167,.62,.224,.081)
	for i in [-1,0,1]:a.b(blue,i*.148,.886,-1.219,.083,.088,.039)
	return a.end()
