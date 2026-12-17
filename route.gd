extends RefCounted

# A deterministic score of encounters in metres. Only this generator owns its RNG.
const STEP=2.35
const COIN=5
const AUTO=12
const KITE=13
const ROOF=14
const SECRET=15
const GATE=16
const MARK=17
const HIGH=2.85
const SPAN=32.
const JUMP="Jump"
const DUCK="Slide"
const OPEN="Dodge"
const SIDE="Shortcut"
const RAMP="High road"
const BONUS="Bonus"
const RIDE="Ride"
const CHOICE="Choice"
var rng=RandomNumberGenerator.new()
var cursor=24.
var index=0
var stage=-1
var target=0
var previous=0
var equipment=0
var order=[]

func _init(id,seed_value,finish_line):
	stage=id
	target=finish_line
	rng.seed=seed_value
	equipment=0 if stage<=0 else stage%6

static func elevation(m):
	return HIGH*clampf(minf(m/7.,(SPAN-m)/7.),0.,1.)

func next():
	var at=cursor
	var zone=int(at/216.)%3 if stage<0 else mini(2,stage/3)
	var sequence=int(index/16)
	if index%16==0:
		# Preserve local approach/landing patterns while varying their order.
		var groups=[[0,1],[2,3],[4,5,6],[7,8,9,10],[11,12,13],[14,15]]
		if sequence>0 or stage>1:
			var stop=0 if sequence>0 else 1
			for i in range(groups.size()-1,stop,-1):
				var other=rng.randi_range(stop,i)
				var temp=groups[other]
				groups[other]=groups[i]
				groups[i]=temp
		order.clear()
		for group in groups:order.append_array(group)
	var beat=order[index%16]
	var pace=clampf(at/850.,0.,1.)
	var gap=lerpf(20.,18.,pace)
	var side=1 if rng.randi_range(0,1) else -1
	var l=clampi(previous+rng.randi_range(-1,1),-1,1)
	var r={"z":at,"kind":OPEN,"lane":l,"zone":zone,"objects":[],"checked":false,"beat":beat}
	var variant=stage+sequence if stage>=0 else sequence
	# Zone emphasis: gates in the colony, laundry in the bazaar, ramps on terraces.
	match beat:
		0,1,14:
			var low=beat==0 or (beat==14 and zone!=1)
			if (sequence>0 or stage>0) and beat!=14 and variant%2:low=not low
			if zone==2 and beat==14:
				r.kind=RAMP
			else:
				r.kind=JUMP if low else DUCK
				gap=maxf(gap,20.)
		2,10:
			r.kind=OPEN
			if beat==2 and sequence==0:l=-1 if variant%2==0 else 1
			if zone==1 and l==0:l=side
		3,11:
			r.kind=SIDE
			l=previous
			if l==0:l=side
			gap=22.
		4:
			r.kind=RAMP
		5:
			r.kind=CHOICE
			l=previous
		6,15:
			r.kind=BONUS
		7:
			r.kind=RIDE
			l=0
		8,9,12,13:
			r.kind=CHOICE
			if beat==12 and zone==0:r.kind=JUMP
			if beat==13 and zone==1:r.kind=DUCK
			if beat==12 and zone==2:r.kind=RAMP
	if r.kind==RAMP and target>0 and at+SPAN>target-2:r.kind=BONUS
	if r.kind==RIDE and target>0 and at+48>target:r.kind=BONUS
	if r.kind==RAMP:
		l=side
		gap=20.
	if r.kind==SIDE and l==0:l=side
	r.lane=l
	var trail=l
	var height=.86
	var action=-1
	match r.kind:
		JUMP,DUCK:
			action=0 if r.kind==JUMP else 1
			for x in [-1,0,1]:r.objects.append([action,x,at,0.])
		OPEN:
			for x in [-1,0,1]:
				if x!=l:r.objects.append([[2,4,3][zone],x,at,0.])
		SIDE:
			r.objects.append([GATE,l,at,0.])
			trail=0
		RAMP:
			r.objects.append([ROOF,l,at,0.])
			# No lane lock. Either side can be abandoned at any time.
			for j in range(0,32,2):
				var token=SECRET if j==16 else COIN
				r.objects.append([token,l,at+j,elevation(j)+.87])
			for j in 3:r.objects.append([COIN,0,at+j*3,.86])
		RIDE:
			r.objects.append([AUTO if variant%2==0 else KITE,l,at,1.08])
			for j in 4:r.objects.append([COIN,l,at-8+j*2,.85])
		CHOICE:
			action=0 if beat in [5,8,12] else 1
			if beat==5:
				r.objects.append([3,l,at,0.])
				trail=0
				action=-1
			else:
				if l==0:l=side
				r.lane=l
				trail=l
				r.objects.append([action,l,at,0.])
				if beat in [8,9]:r.objects.append([0 if beat==8 else 4,-l,at,0.])
				for j in 2:r.objects.append([COIN,0,at-1+j*2,.85])
		BONUS:
			var pickup=6+equipment%6
			equipment+=1
			if beat==6 and sequence==0 and stage<=0:pickup=6
			r.objects.append([pickup,l,at,1.05])
	if not r.kind in [RAMP,RIDE]:
		for j in range(-2,3):
			if r.kind==BONUS and j==0:continue
			if action==0:height=2.36-abs(j)*.51
			elif action==1:height=.50
			r.objects.append([COIN,trail,at+j*1.78,height])
	previous=trail
	cursor+=gap
	index+=1
	return r
