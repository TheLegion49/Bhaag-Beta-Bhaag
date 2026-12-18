extends RefCounted
# Distances are centre-line metres. A vehicle's z is its scheduled encounter,
# independent of its visual velocity, the framerate and the player's power-ups.
const STEP=2.35
const COIN=5
const AUTO=12
const KITE=13
const PIT=14
const SECRET=15
const WATER=16
const MARK=17
const BIG=18
const HATCH=19
const JEEP=20
const SUV=21
const BIKE=22
const BUS=23
const SCOOTER=24
const TRUCK=25
const TRACTOR=26
const CYCLE=27
const ERICK=28
const VAN=29
const SEDAN=30
const BASKET=31
const FLOWERS=32
const SHUTTER=33
const KIOSK=34
const SPLASH=35
const SIGN=36
const COW=37
const MELON=38
const CRATES=39
const PIPE=40
const STUMPS=41
const EVENTS=["Cow jam","Red light","Watermelon spill","School's out","Tractor convoy","Road repairs","Monsoon","Auto stand","Gully cricket"]
const JUMP="Jump"
const DUCK="Slide"
const OPEN="Dodge"
const SHOP="Shop"
const BONUS="Bonus"
const RIDE="Ride"
const CHOICE="Choice"
const CROSS="Crossing"
const DISTRICT=336.
const DISTRICTS=["Shanti Colony","Ring Road","Mango Bazaar","School Chowk","Khet Road","Expressway"]
const SHOPS=["Gupta Sweets","Raju's Saloon","Chintu Chaat","Kite House","Momo Corner","Shaadi Hall"]
const ROSTER=[
	[24,2,19,27,29,22,20],
	[19,20,21,22,2,23,30,25],
	[2,27,28,24,29,22],
	[23,29,27,24,19,30],
	[26,20,27,25,22,2],
	[21,25,23,30,19,20,22]]
# approach, receding, parked, crossing. Merges are a moving subtype.
const MIX=[[20,15,55,10],[60,20,10,10],[10,20,50,20],[20,20,45,15],[25,30,35,10],[70,25,5,0]]
var rng=RandomNumberGenerator.new()
var cursor=24.
var index=0
var stage=-1
var target=0
var previous=0
var shop_side=1
var brand=0
var districts=[]
var base_seed=0
var equipment=0
var special=0

func _init(id,seed_value,finish_line):
	stage=id
	target=finish_line
	rng.seed=seed_value
	base_seed=seed_value%10000
	equipment=maxi(0,id)%6
	var first=0 if id<0 else [0,2,3,0,2,1,4,5,1,3][id]
	districts=[first]
	for n in 5:
		var choices=[[1,2,3],[3,4,5],[0,1,3],[0,1,2],[0,1,5],[1,4,0]][districts[-1]].duplicate()
		for old in districts:choices.erase(old)
		if choices.is_empty():
			for j in 6:
				if not districts.has(j):choices.append(j)
		districts.append(choices[rng.randi()%choices.size()])
func zone_at(s):
	return districts[maxi(0,floori(s/DISTRICT))%6]
static func vehicle(id):
	return id==2 or (id>=HATCH and id<=SEDAN)
static func low(id):
	return id in [0,PIT,WATER,BIG,BASKET,MELON,CRATES,PIPE,STUMPS]
static func overhead(id):
	return id in [1,FLOWERS,SHUTTER]
static func major(id):
	return vehicle(id) or id in [BIG,3,4,KIOSK]
static func depth(id):
	if id in [BUS,TRUCK]:return 2.85
	if id in [HATCH,SEDAN,JEEP,SUV,VAN,TRACTOR]:return 1.95
	if vehicle(id) or id in [4,KIOSK]:return 1.12
	return .4

func traffic(r,x,flow=""):
	var zone=r.zone
	var list=ROSTER[zone]
	var id=list[rng.randi()%list.size()]
	if index==2 and stage==0:id=SUV
	if flow=="":
		var roll=rng.randi()%100
		var mix=MIX[zone]
		if roll<mix[0]:flow="towards"
		elif roll<mix[0]+mix[1]:flow="away"
		elif roll<mix[0]+mix[1]+mix[2]:flow="parked"
		else:flow="cross"
	if flow=="cross":
		id=[2,BIKE,SCOOTER,CYCLE][rng.randi()%4]
		r.junction=true
	if flow=="towards" and x!=0 and rng.randf()<.25:flow="merge"
	r.objects.append([id,x,r.z,0.,flow])

func next():
	var z=cursor
	var zone=zone_at(z)
	var chapter=int(index/14)
	var beat=index%14
	var side=1 if rng.randf()>.5 else -1
	var l=clampi(previous+rng.randi_range(-1,1),-1,1)
	var r={"z":z,"kind":OPEN,"lane":l,"zone":zone,"objects":[],"checked":false,"beat":beat,"junction":false,"inside":"","branch":0,"brand":brand}
	var variant=chapter+maxi(stage,0)
	r.event=-1
	if beat==0:
		special=variant%9 if stage>=0 else rng.randi_range(0,8)
	match beat:
		0:r.kind=JUMP if chapter==0 or rng.randf()<.55 else DUCK
		1:r.kind=DUCK if chapter==0 else CHOICE
		2:
			l=side
			r.kind=OPEN
		3:
			shop_side=side
			brand=(base_seed+chapter)%SHOPS.size()
			r.brand=brand
			r.kind=SHOP
			l=side
		4,5:
			r.kind=OPEN
			l=0
			r.inside=JUMP if (beat==4)==(variant%2==0) else DUCK
			r.branch=shop_side
		6:r.kind=BONUS
		7:
			r.kind=CROSS if zone!=5 else OPEN
			l=side
		8:
			r.kind=RIDE
			l=0
		9,10:r.kind=CHOICE
		11:
			r.kind=[OPEN,CHOICE,JUMP][rng.randi()%3]
		12:r.kind=BONUS
		13:r.kind=OPEN if zone in [1,5] else [JUMP,DUCK,OPEN][rng.randi()%3]
	if beat in [11,12,13]:
		r.event=special
		if special in [2,5,6,8]:
			r.kind=JUMP if beat!=12 else DUCK
		else:
			r.kind=OPEN
			l=side if beat!=12 else 0
	if beat in [3,4,5] and target and z+(6-beat)*24>target-3:
		r.kind=CHOICE
		r.inside=""
		r.branch=0
	if r.kind==RIDE and target and z+48>target:r.kind=BONUS
	var trail=l
	var action=""
	match r.kind:
		JUMP,DUCK:
			action=r.kind
			var id=[PIT,WATER,BIG,BASKET,0][rng.randi()%5] if action==JUMP else [1,FLOWERS,SHUTTER][rng.randi()%3]
			if action==JUMP:
				match r.event:
					2:id=MELON
					5:id=PIPE if beat==11 else BIG
					6:id=WATER
					8:id=STUMPS
			elif r.event>=0:id=SHUTTER if r.event==5 else FLOWERS
			if index==0:id=PIT
			if index==1:id=1
			if index<2:
				l=0
				trail=0
			for col in [-1,0,1]:
				var local_id=WATER if id==PIT and col==1 else id
				r.objects.append([local_id,col,z,0.,"roll" if id==MELON else ""])
		OPEN:
			if r.event>=0:
				for col in [-1,0,1]:
					if col==l:continue
					match special:
						0:r.objects.append([COW if col==0 else 2,col,z,0.,"parked"])
						1:r.objects.append([SEDAN if col!=0 else JEEP,col,z,0.,"parked" if beat==11 else "away"])
						3:r.objects.append([BUS if col==0 else VAN,col,z,0.,"parked" if beat==11 else "away"])
						4:r.objects.append([TRACTOR,col,z,0.,"away"])
						7:r.objects.append([2,col,z,0.,"merge" if col else "parked"])
			elif r.branch:
				# Open road and shop are separate collision spaces.
				for col in [-1,0,1]:
					r.objects.append([BASKET if r.inside==JUMP else FLOWERS,col,z,0.,"inside"])
				traffic(r,-shop_side,"towards" if beat==4 else "away")
				r.objects.append([KIOSK,shop_side,z,0.])
				for i in range(-3,4):
					r.objects.append([5,0,z+1.9*i,2.3-.39*abs(i) if r.inside==JUMP else .49,"inside"])
				if beat==5:
					r.objects.append([SECRET,0,z+6.7,.95,"inside"])
					for j in range(9,23,2):r.objects.append([COIN,0,z+j,.89,"inside"])
			else:
				var others=[-1,0,1]
				others.erase(l)
				if others.has(0):others.erase(0);others.push_front(0)
				traffic(r,others[0],"towards" if index==2 else "")
				if r.junction:
					l=side
					r.objects[0][1]=0
				elif zone in [0,2,3]:
					r.objects.append([4 if zone==2 else KIOSK,others[1],z,0.])
				else:traffic(r,others[1],"away" if zone==4 else "towards")
				trail=l
		CROSS:
			r.junction=true
			traffic(r,0,"cross")
		SHOP:
			r.objects.append([SIGN,l,z,0.])
			for j in range(1,6):r.objects.append([5,0,z+j*3,.86,"inside"])
		CHOICE:
			l=side
			trail=l
			action=JUMP if beat==9 or (beat!=10 and rng.randf()<.5) else DUCK
			r.objects.append([BASKET if action==JUMP else FLOWERS,l,z,0.])
			r.objects.append([4 if beat==9 else KIOSK,-l,z,0.])
			r.objects.append([SPLASH,0,z,0.])
			for i in [-1,1]:r.objects.append([COIN,0,z+2*i,.8])
		RIDE:
			r.objects.append([AUTO if variant%2==0 else KITE,l,z,1.08])
			for j in 4:r.objects.append([COIN,l,z-8+j*2,.85])
		BONUS:
			if beat==6:
				l=0
				trail=0
			r.objects.append([6+(equipment+chapter)%6,l,z,1.05])

	if r.kind!=RIDE:
		for j in range(-2,3):
			if r.kind==BONUS and j==0:continue
			var h=.86
			if action==JUMP:h=2.36-abs(j)*.51
			elif action==DUCK:h=.5
			var coin_z=z+j*1.78
			if r.kind==SHOP:coin_z=z+(j-2)*2.
			# Both paths rejoin at the power-up. Start its trail after the merge.
			if beat==6 and r.kind==BONUS:coin_z=z+(j+3 if j<0 else j+2)*1.78
			r.objects.append([COIN,trail,coin_z,h])
	r.lane=l
	previous=trail
	index+=1
	cursor+=24.
	return r
