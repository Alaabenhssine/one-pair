extends RefCounted
## Obstacles and toys for the harder rooms: crumbling branches, patrolling
## beetles, wind gusts, falling acorns, colour lakes, bounce caps and fireflies.
## Every timed hazard follows the shared room clock, so both online peers see
## the same pattern, and every danger is telegraphed before it can hurt.

const MINT_WATER=Color("7cc9b4")
const CORAL_WATER=Color("f29a86")
const ACORN_WARN=0.95
const ACORN_FALL=0.55
const GUST_WARN=0.9
const CRUMBLE_SHAKE=0.6
const CRUMBLE_REGROW=2.6
const Art=preload("res://scripts/garden_textures.gd")
const THORN_ART=preload("res://assets/game/bramble-bed-v61.png")
const THORN_SOURCE=Rect2(380,268,800,326)

var world
var app
var spec:Dictionary={}
var crumbles=[]
var beetles=[]
var gusts=[]
var acorns=[]
var pools=[]
var caps=[]
var fireflies=[]
var mission:Dictionary={}
var collected_flies={}
var fly_bursts=[]
var splashes=[]
var debris=[]
var motes=[]
var cap_cooldown=[0.0,0.0]
var cap_hint_shown=false
var cap_pulse=[]
var knocked=-1
var knock_reason=""
var wade=[0.0,0.0]
var bite_pressure=[0.0,0.0]
var thorn_beds=[]
var static_bed_count=0
var floor_wake_at=-1.0
var stomp_grace=[0.0,0.0]
var trigger_times={}

func hazard_clock(after:int)->float:
	if after<0:return clock()
	return clock()-float(trigger_times[after]) if trigger_times.has(after) else -1.0

func enabled(hazard:Dictionary)->bool:
	return hazard_clock(int(hazard.get("after",-1)))>=0 and not app.collected_keys.has(int(hazard.get("until",-1)))

func thorns_awake()->bool:
	if not spec.has("floor_wake"):return true
	return floor_wake_at>=0 and clock()>=floor_wake_at


func build(owner):
	world=owner;app=world.app
	spec=app.room.get("hazards",{})
	mission=app.room.get("mission",{})
	for c in spec.get("crumble",[]):
		var rect=Rect2(c[0],c[1],c[2],46)
		var body=app.make_solid(rect)
		body.get_child(0).one_way_collision=true;body.get_child(0).one_way_collision_margin=10
		crumbles.append({"rect":rect,"body":body,"state":0,"t":0.0,"lifetime":float(c[3]) if c.size()>3 else CRUMBLE_SHAKE})
	for b in spec.get("beetles",[]):
		beetles.append({"y":float(b.y),"x0":float(b.x0),"x1":float(b.x1),"speed":float(b.get("speed",90)),"phase":float(b.get("phase",0)),"x":float(b.x0),"dir":1.0,"after":int(b.get("after",-1)),"until":int(b.get("until",-1)),"stompable":bool(b.get("stompable",false)),"squash":0.0})
	for g in spec.get("gusts",[]):
		gusts.append({"rect":Rect2(g.rect[0],g.rect[1],g.rect[2],g.rect[3]),"push":float(g.push),"period":float(g.period),"on":float(g.on),"phase":float(g.get("phase",0))})
	for a in spec.get("acorns",[]):
		var x=float(a.x);var top=float(a.get("top",160))
		acorns.append({"x":x,"top":top,"land":landing_y(x,top),"period":float(a.period),"phase":float(a.get("phase",0)),"after":int(a.get("after",-1)),"until":int(a.get("until",-1))})
	for p in spec.get("pools",[]):
		pools.append({"rect":Rect2(p.rect[0],p.rect[1]-34,p.rect[2],40),"y":float(p.rect[1]),"owner":int(p.owner)})
	static_bed_count=spec.get("thorn_beds",[]).size()
	for bed in spec.get("thorn_beds",[])+spec.get("awakening_beds",[]):
		var sections=maxi(1,ceili(float(bed[2])/210.0))
		var height=maxf(13,float(bed[2])/sections*THORN_SOURCE.size.y/THORN_SOURCE.size.x)
		thorn_beds.append(Rect2(bed[0],bed[1]+4-height,bed[2],height))
	for c in spec.get("caps",[]):
		caps.append({"at":Vector2(c[0],c[1]),"power":float(c[2]) if c.size()>2 else 980.0});cap_pulse.append(0.0)
	for f in spec.get("fireflies",[]):fireflies.append({"home":Vector2(f[0],f[1]),"pull":Vector2.ZERO})
	for n in range(18):motes.append(Vector2(fposmod(n*211.0,863),fposmod(n*367.0,1300)+100))

func active()->bool:
	return not (crumbles.is_empty() and beetles.is_empty() and gusts.is_empty() and acorns.is_empty() and pools.is_empty() and caps.is_empty() and fireflies.is_empty() and thorn_beds.is_empty())

func landing_y(x:float,top:float)->float:
	var best=1400.0
	for r in app.room.surfaces:
		if x>=r.position.x and x<=r.end.x and r.position.y>top and r.position.y<best:best=r.position.y
	for c in spec.get("crumble",[]):
		if x>=c[0] and x<=c[0]+c[2] and c[1]>top and c[1]<best:best=float(c[1])
	return best

func body(actor)->Rect2:
	return Rect2(actor.position-Vector2(actor.half_width,actor.body_height),Vector2(actor.half_width*2,actor.body_height))

func clock()->float:return app.run_seconds

## Solid platforms the route driver and recovery code may stand on.
func solid_rects()->Array:
	var out=[]
	for c in crumbles:
		if c.state<2:out.append(c.rect)
	return out

# ---------------------------------------------------------------- timelines
func beetle_x(b:Dictionary,t:float)->Vector2:
	if int(b.get("after",-1))>=0:t-=float(trigger_times.get(int(b.after),t))
	var span=maxf(1.0,b.x1-b.x0);var d=fposmod(t*b.speed+b.phase,span*2.0)
	return Vector2(b.x0+d,1.0) if d<span else Vector2(b.x0+span*2.0-d,-1.0)

func gust_state(g:Dictionary,t:float)->float:
	## 1 while blowing, 0..1 while warning (rising), 0 when calm.
	var p=fposmod(t+g.phase,g.period)
	if p<g.on:return 1.0
	var until=g.period-p
	return 1.0-clampf(until/GUST_WARN,0,1) if until<GUST_WARN else 0.0

func gust_blowing(g:Dictionary,t:float)->bool:return fposmod(t+g.phase,g.period)<g.on

func acorn_phase(a:Dictionary,t:float)->float:
	if app.collected_keys.has(int(a.get("until",-1))):return -1.0
	var after=int(a.get("after",-1))
	if after>=0:
		if not trigger_times.has(after):return -1.0
		t-=float(trigger_times[after])
	return fposmod(t+a.phase,a.period)

func acorn_y(a:Dictionary,p:float)->float:
	if p<ACORN_WARN:return a.top
	var f=clampf((p-ACORN_WARN)/ACORN_FALL,0,1)
	return lerpf(a.top,a.land-14,f*f)

func acorn_falling(a:Dictionary,p:float)->bool:return p>=ACORN_WARN and p<ACORN_WARN+ACORN_FALL

# ---------------------------------------------------------------- simulation
func seed_window(index:int)->Vector3:
	var window:Vector3=app.room.get("seed_traps",{}).get(index,Vector3.ZERO)
	return window

func seed_phase(index:int, at:float)->float:
	var window=seed_window(index)
	return fposmod(at+window.z,window.x) if window.x>0 else 0.0

func seed_available(index:int)->bool:
	var window=seed_window(index)
	return window.x==0 or seed_phase(index,clock())<window.y

func seed_warning(index:int)->bool:
	var window=seed_window(index)
	return window.x>0 and seed_phase(index,clock())>=window.y-0.48 and seed_available(index)
func frozen()->bool:return app.screen=="knockout"

func seed_drag(actor, direction:float)->float:
	if not actor.grounded() or direction==0.0:return direction
	for index in app.room.get("seed_modes",{}):
		if app.room.seed_modes[index]!="roots" or app.room.key_owners[index]!=actor.identity or app.collected_keys.has(index) or seed_available(index):continue
		var seed:Vector2=app.room.keys[index]
		if absf(actor.position.y-seed.y)<actor.body_height+35 and absf(actor.position.x-seed.x)<63 and direction*(seed.x-actor.position.x)>0:
			return direction*0.40
	return direction

func hit(actor,reason:String):
	if app.screen!="play":return
	if app.coop and app.coop.active and actor.network_remote:return
	knocked=actor.identity;knock_reason=reason
	if reason=="splash":splashes.append({"at":actor.position,"age":0.0,"color":MINT_WATER if actor.identity==1 else CORAL_WATER})
	app.fail_room(actor.identity,reason)

func update(delta:float):
	var t=clock()
	if not app.coop.active or app.coop.is_host():
		for index in app.collected_keys:
			if not trigger_times.has(int(index)):trigger_times[int(index)]=t
	if spec.has("floor_wake") and floor_wake_at<0 and (not app.coop.active or app.coop.is_host()):
		var wake=spec.floor_wake
		if app.collected_keys.has(int(wake.after)):
			floor_wake_at=t+float(wake.get("delay",1.2))
			app.toast("The roots are waking. Keep to the high route!")
	for i in range(2):cap_cooldown[i]=maxf(0,cap_cooldown[i]-delta);wade[i]=maxf(0,wade[i]-delta);stomp_grace[i]=maxf(0,stomp_grace[i]-delta)
	for i in range(cap_pulse.size()):cap_pulse[i]=maxf(0,cap_pulse[i]-delta)
	for b in beetles:
		var at=beetle_x(b,t);b.x=at.x;b.dir=at.y;b.squash=maxf(0,float(b.squash)-delta)
	for c in crumbles:update_crumble(c,delta)
	for actor in app.actors:
		if actor.network_remote:continue
		apply_gusts(actor,delta,t)
		var box=body(actor).grow(-6)
		if not actor.windborne:
			for i in range(thorn_beds.size()):
				if i>=static_bed_count and not thorns_awake():continue
				if thorn_beds[i].grow(-5).intersects(box):hit(actor,"thorns");return
		var pressing_pod=false
		if actor.grounded() and absf(actor.motor)>0.20:
			for index in app.room.get("seed_modes",{}):
				if app.room.seed_modes[index]!="snap" or app.collected_keys.has(index) or app.room.key_owners[index]!=actor.identity or seed_available(index):continue
				# A bite requires walking into the shut mouth. Landing on
				# the ledge, retreating, and waiting beside the stem are safe.
				var seed:Vector2=app.room.keys[index]
				if actor.motor*(seed.x-actor.position.x)>0 and box.has_point(seed):pressing_pod=true;break
		var id=actor.identity
		bite_pressure[id]=bite_pressure[id]+delta if pressing_pod else 0.0
		if bite_pressure[id]>=0.08:hit(actor,"snap");return
		if not actor.windborne:
			for b in beetles:
				if not enabled(b):continue
				if stomp_grace[actor.identity]>0:continue
				if b.stompable and actor.grounded() and actor.position.y<b.y-25:continue
				if Rect2(b.x-30,b.y-40,60,38).intersects(box):
					if b.stompable and actor.shows_boots and actor.velocity.y>60 and actor.position.y<b.y-13:
						actor.velocity.y=-430;actor.jump_buffer=0;actor.coyote=0;actor.feet_ready=false;actor.takeoff_pulse=.16
						stomp_grace[actor.identity]=.28;b.squash=.28
						app.play_sound("bounce");world.delight.burst(Vector2(b.x,b.y-24),7);actor.react("joy",.45)
					else:hit(actor,"beetle");return
		for a in acorns:
			if actor.position.y>a.land+10:continue # The landing shelf shields bodies below it.
			var p=acorn_phase(a,t)
			if acorn_falling(a,p) and Rect2(a.x-15,acorn_y(a,p)-16,30,32).intersects(box):hit(actor,"acorn");return
		for pool in pools:
			if actor.windborne:continue
			var inside=actor.position.x>pool.rect.position.x+14 and actor.position.x<pool.rect.end.x-14 and absf(actor.position.y-pool.y)<16
			if inside and pool.owner!=actor.identity:hit(actor,"splash");return
			if inside and absf(actor.velocity.x)>20:wade[actor.identity]=0.25
	collect_fireflies(delta)
	advance_effects(delta)

func update_crumble(c:Dictionary,delta:float):
	match int(c.state):
		0:
			for actor in app.actors:
				if actor.grounded() and absf(actor.position.y-c.rect.position.y)<8 and actor.position.x>c.rect.position.x-8 and actor.position.x<c.rect.end.x+8:
					c.state=1;c.t=c.lifetime;app.play_sound("blocked");break
		1:
			c.t-=delta
			if c.t<=0:
				c.state=2;c.t=CRUMBLE_REGROW;c.body.collision_layer=0
				if not app.progress.reduced_motion:
					for n in range(7):debris.append({"at":c.rect.position+Vector2(c.rect.size.x*(n+0.5)/7.0,18),"v":Vector2((n-3)*22,-40-n*9),"age":0.0})
		2:
			c.t-=delta
			var blocked=false
			for actor in app.actors:
				if c.rect.grow(18).intersects(body(actor)):blocked=true
			if c.t<=0 and not blocked:c.state=0;c.body.collision_layer=1

func apply_gusts(actor,delta:float,t:float):
	if actor.windborne:return
	for g in gusts:
		if not gust_blowing(g,t):continue
		var box=body(actor)
		if g.rect.intersects(box):
			# A gentle shove that moves the body with collision, never through walls.
			actor.move_and_collide(Vector2(g.push*delta,0))

func cap_at(actor)->int:
	if not actor.grounded() or cap_cooldown[actor.identity]>0:return -1
	for i in range(caps.size()):
		var at:Vector2=caps[i].at
		if absf(actor.position.y-at.y)<10 and absf(actor.position.x-at.x)<34:
			return i
	return -1

func request_bounce(actor)->bool:
	var cap=cap_at(actor)
	if cap<0:return false
	# Purple caps bounce barefoot friends only; gold springs need the boots.
	if actor.shows_boots:
		if not cap_hint_shown and actor.locally_controlled and not actor.network_remote:
			cap_hint_shown=true;app.toast("Purple caps only bounce barefoot friends.")
		return false
	actor.velocity.y=-caps[cap].power
	actor.jump_buffer=0;actor.coyote=0;actor.step_lift_left=0
	actor.takeoff_pulse=0.16;cap_pulse[cap]=0.4;cap_cooldown[actor.identity]=0.35
	app.play_sound("bounce")
	return true

func mission_open()->bool:
	if mission.has("link"):return (world.link_states[int(mission.link)]&2)>0
	return not mission.get("seeds",false) or app.collected_keys.size()==app.room.keys.size()

func mission_status()->String:
	if mission.is_empty():return ""
	if all_fireflies():return "%s complete"%mission.name
	if not mission_open():return "Ring the crossing bell to free the fireflies" if mission.has("link") else "Find both seeds to free the fireflies"
	return "%s  ·  %d/%d"%[mission.name,collected_flies.size(),fireflies.size()]

func collect_fireflies(delta:float):
	if not mission_open():return
	var shared=app.coop and app.coop.active
	if shared and not app.coop.is_host():
		if app.coop.latest_world.is_empty() or app.coop.latest_world.has("flies"):return
	for i in range(fireflies.size()):
		if collected_flies.has(i):continue
		var f=fireflies[i];var nearest=null;var distance=INF
		for actor in app.actors:
			var center=actor.position-Vector2(0,actor.body_height*0.5)
			var d=center.distance_to(f.home+f.pull)
			if d<distance:distance=d;nearest=center
		# Fireflies drift toward a friend who comes close, then pop with a chime.
		if nearest!=null and distance<80:f.pull=f.pull.move_toward(nearest-f.home,delta*260)
		else:f.pull=f.pull.move_toward(Vector2.ZERO,delta*120)
		if distance<38:catch_firefly(i)

func catch_firefly(index:int):
	if index<0 or index>=fireflies.size() or collected_flies.has(index):return
	collected_flies[index]=true
	var fly=fireflies[index]
	fly_bursts.append({"at":fly.home+fly.pull,"age":0.0})
	app.play_sound("win" if not mission.is_empty() and all_fireflies() else "leaf")

func advance_effects(delta:float):
	for b in fly_bursts:b.age+=delta
	fly_bursts=fly_bursts.filter(func(b):return b.age<0.7)
	for s in splashes:s.age+=delta
	splashes=splashes.filter(func(s):return s.age<0.8)
	for d in debris:d.age+=delta;d.v.y+=900*delta;d.at+=d.v*delta
	debris=debris.filter(func(d):return d.age<1.0)

func all_fireflies()->bool:return collected_flies.size()>=fireflies.size()

func crossing_warning(actor)->String:
	if not actor.grounded():return ""
	for acorn in acorns:
		if absf(actor.position.y-acorn.land)<23 and absf(actor.position.x-acorn.x)<140 and acorn_phase(acorn,clock())<ACORN_WARN+ACORN_FALL:
			return "Acorn above the shadow. Cross after it lands."
	for gust in gusts:
		if gust.rect.grow(72).intersects(body(actor)) and gust_state(gust,clock())>0.25:
			return "Wind across the path. Wait for the leaves to settle."
	return ""

# ---------------------------------------------------------------- route aid
## Used by automated route tests: would walking toward target_x now meet a hazard?
func unsafe_ahead(actor,target:Vector2)->bool:
	var t=clock();var x=actor.position.x;var y=actor.position.y
	var direction=signf(target.x-x);var speed=195.0*actor.unit*actor.pace
	# Dropping leaves this floor at once: only the next moment there matters.
	var dropping=target.y>y+35
	var horizon=4 if dropping else 15
	if app.room.get("expert",false):
		for gate in app.room.brambles:
			if app.collected_keys.has(int(gate.get("until",-1))):continue
			var gt=hazard_clock(int(gate.get("after",-1)))
			if gt<0:continue
			if y<gate.rect.position.y or y-actor.body_height>gate.rect.end.y:continue
			var center=gate.rect.get_center().x
			if direction*(center-x)<0 or direction*(center-target.x)>0:continue
			var near=absf(center-x)-actor.half_width-24
			if near>135:continue
			var enter=maxf(0,near/speed);var exit=(absf(center-x)+actor.half_width+32)/speed
			for n in range(9):
				var at=lerpf(enter,exit,float(n)/8)
				if fposmod(gt+at+gate.phase,gate.period)>=gate.opening-.1:return true
	for b in beetles:
		if not enabled(b):continue
		if absf(b.y-y)>22 and absf(b.y-target.y)>22:continue
		if actor.shows_boots:continue # booted friends hop beetles (see navigator)
		for n in range(1,horizon):
			var dt=n*0.1;var future=x+direction*minf(absf(target.x-x),speed*dt)
			var fy=y if absf(future-target.x)>60 else target.y
			if absf(b.y-fy)>22:continue
			if absf(beetle_x(b,t+dt).x-future)<30+actor.half_width+14:return true
	for a in acorns:
		if hazard_clock(int(a.get("after",-1)))<0:continue
		# An acorn can hit anywhere along its column, bridges included.
		var spans=func(v):return v>=a.top-30 and v<=a.land+30
		if not spans.call(y) and not spans.call(target.y):continue
		# Dropping clears a column at this floor immediately. Waiting beneath
		# the acorn instead would strand a friend on the departing shelf.
		if dropping and absf(a.x-x)<70:continue
		if absf(a.x-x)<70 and absf(target.x-a.x)>absf(x-a.x)+15 and signf(target.x-a.x)==signf(x-a.x):continue
		for n in range(0,14):
			var dt=n*0.1;var future=x+direction*minf(absf(target.x-x),speed*dt)
			var p=acorn_phase(a,t+dt)
			if p>=0 and (p<ACORN_WARN+ACORN_FALL+0.18 or p>a.period-.18) and absf(future-a.x)<62:return true
	for g in gusts:
		var box=body(actor)
		if g.rect.intersects(box):continue
		for n in range(0,16):
			var dt=n*0.1;var future=x+direction*minf(absf(target.x-x),speed*dt)
			var probe=Rect2(future-actor.half_width,y-actor.body_height,actor.half_width*2,actor.body_height)
			if g.rect.intersects(probe) and gust_blowing(g,t+dt):return true
	return false

# ---------------------------------------------------------------- drawing
func draw_seed_trap(canvas:CanvasItem,index:int,at:Vector2):
	var window=seed_window(index)
	if window.x==0:return
	var closed=not seed_available(index)
	var mode=app.room.seed_modes.get(index,"pod")
	var tint=(Color("bfa1d7") if mode=="roots" else Color("e48c69")) if closed else Color("f4c275") if seed_warning(index) else Color("b2dfb0")
	var phase=seed_phase(index,clock())
	var closure=1.0 if closed else maxf(1.0-smoothstep(0.0,0.22,phase),smoothstep(window.y-0.42,window.y,phase))
	if app.progress.reduced_motion:closure=float(closed)
	# The stone rim is stationary and the paired leaves fold over the seed.
	Art.prop(canvas,1,Rect2(at+Vector2(-36,16),Vector2(72,24)),Color("e3c8a1"))
	for side in [-1,1]:
		var spread=lerpf(34.0,14.0,closure)
		var turn=float(side)*lerpf(0.74,0.28,closure)
		canvas.draw_set_transform(at+Vector2(side*spread,4),turn,Vector2.ONE)
		Art.detail(canvas,6,Rect2(-15,-24,30,48),tint)
		canvas.draw_set_transform(Vector2.ZERO,0,Vector2.ONE)
	var remaining=(window.x-seed_phase(index,clock()))/(window.x-window.y) if closed else 1.0-seed_phase(index,clock())/window.y
	canvas.draw_arc(at,36,-PI/2,-PI/2+TAU*clampf(remaining,0,1),32,tint,3,true)
	if closed and mode=="roots":
		for side in [-1,1]:
			canvas.draw_line(at+Vector2(side*22,27),at+Vector2(side*57,38),Color("8d689f"),4,true)

func draw(canvas:CanvasItem):
	var t=clock();var calm=app.progress.reduced_motion;var e=app.elapsed
	# Drifting pollen keeps the empty sky alive.
	if not calm and active():
		for i in range(motes.size()):
			var m:Vector2=motes[i]
			var at=Vector2(fposmod(m.x+e*(9+i%5*3),863),fposmod(m.y-e*(14+i%4*4),1300)+100)
			at.x+=sin(e*1.3+i)*10
			canvas.draw_circle(at,2.2+i%3,Color(1,0.96,0.78,0.28+0.12*sin(e*2+i)))
	for pool in pools:draw_pool(canvas,pool,t)
	for bed_index in range(thorn_beds.size()):
		var bed=thorn_beds[bed_index]
		var sections=maxi(1,ceili(bed.size.x/210.0))
		var width=bed.size.x/sections
		var height=width*THORN_SOURCE.size.y/THORN_SOURCE.size.x
		var reveal=1.0
		if bed_index>=static_bed_count and spec.has("floor_wake"):
			var wake=spec.floor_wake
			var growth=0.0 if floor_wake_at<0 else smoothstep(floor_wake_at-float(wake.get("delay",1.8)),floor_wake_at,t)
			reveal=lerpf(.28,1.0,growth)
		for i in range(sections):
			var crop=Rect2(THORN_SOURCE.position+Vector2(0,THORN_SOURCE.size.y*(1-reveal)),THORN_SOURCE.size*Vector2(1,reveal))
			canvas.draw_texture_rect_region(THORN_ART,Rect2(bed.position.x+i*width,bed.end.y-height*reveal,width,height*reveal),crop,Color.WHITE if bed_index<static_bed_count or thorns_awake() else Color(.73,.85,.59,.35+.5*(reveal-.28)/.72))
	for g in gusts:draw_gust(canvas,g,t)
	for c in crumbles:draw_crumble(canvas,c)
	for d in debris:
		var fade=1.0-d.age
		canvas.draw_rect(Rect2(d.at-Vector2(7,5),Vector2(14,10)),Color(0.55,0.38,0.24,fade))
	for i in range(caps.size()):draw_cap(canvas,caps[i].at,cap_pulse[i])
	for b in beetles:
		if enabled(b):draw_beetle(canvas,b,e)
	for a in acorns:
		if acorn_phase(a,t)>=0:draw_acorn(canvas,a,acorn_phase(a,t))
	for i in range(fireflies.size() if mission_open() else 0):
		if collected_flies.has(i):continue
		var f=fireflies[i];var at=f.home+f.pull
		if not calm:at+=Vector2(sin(e*1.7+i*1.3)*7,cos(e*2.3+i)*6)
		var pulse=0.5+0.5*sin(e*4.0+i*0.9)
		if not mission.is_empty():
			for n in range(3):
				var spark=at+Vector2.from_angle(n*TAU/3+(0.0 if calm else e*0.9))*(22+3*pulse)
				star(canvas,spark,4,Color("f7dc85"))
		canvas.draw_circle(at,34,Color(1,0.9,0.35,0.10+0.08*pulse))
		canvas.draw_circle(at,19,Color(1,0.86,0.3,0.30+0.18*pulse))
		canvas.draw_circle(at,9,Color("fff6c4"))
		canvas.draw_circle(at+Vector2(0,4),5,Color("f0a830"))
		for side in [-1,1]:
			canvas.draw_set_transform(at+Vector2(side*6,-5),side*(0.5+0.35*sin(e*30+i)),Vector2(1,0.55))
			canvas.draw_circle(Vector2.ZERO,6,Color(1,1,1,0.55))
			canvas.draw_set_transform(Vector2.ZERO,0,Vector2.ONE)
	for b in fly_bursts:
		var k=b.age/0.7
		for n in range(8):
			var at=b.at+Vector2.from_angle(n*TAU/8+k)*(10+k*70)
			canvas.draw_circle(at,4*(1-k),Color(1,0.92,0.4,1-k))
		canvas.draw_arc(b.at,14+k*40,0,TAU,28,Color(1,0.95,0.6,0.7*(1-k)),3,true)
	for s in splashes:
		var k=s.age/0.8
		for n in range(9):
			var a=PI+n*PI/8
			var at=s.at+Vector2(cos(a)*(20+k*60),sin(a)*(30+k*70)+k*k*120)
			canvas.draw_circle(at,6*(1-k),Color(s.color,1-k))
	if app.screen=="knockout" and not app.progress.reduced_motion:
		var actor=app.actors[app.retry_actor];var k=actor.knock_progress
		var head=actor.position-Vector2(0,actor.body_height+18)
		canvas.draw_arc(actor.position-Vector2(0,actor.body_height*0.5),actor.body_height*0.6+k*30,0,TAU,40,Color(1,0.45,0.35,0.6*(1-k)),6,true)
		for n in range(3):
			var at=head+Vector2.from_angle(e*7+n*TAU/3)*Vector2(38,12)
			star(canvas,at,9,Color("ffd75e"))

func star(canvas:CanvasItem,at:Vector2,size:float,color:Color):
	var points=PackedVector2Array()
	for n in range(10):points.append(at+Vector2.from_angle(-PI/2+n*PI/5)*(size if n%2==0 else size*0.45))
	canvas.draw_colored_polygon(points,color)

func draw_pool(canvas:CanvasItem,pool:Dictionary,t:float):
	var color=MINT_WATER if pool.owner==0 else CORAL_WATER
	var r:Rect2=pool.rect;var y=pool.y;var e=app.elapsed;var calm=app.progress.reduced_motion
	var x0=r.position.x;var w=r.size.x
	# Basin cut into the ground: dark rim, deep water, bright surface line.
	var rim=PackedVector2Array();var water=PackedVector2Array()
	for n in range(33):
		var k=n/32.0;var bowl=sin(k*PI)
		rim.append(Vector2(x0-10+(w+20)*k,y-12+bowl*58))
	canvas.draw_colored_polygon(rim,Color("5b4a36"))
	# Waves fade toward the banks so the surface never crosses the bowl.
	for n in range(33):
		var k=n/32.0;var wobble=0.0 if calm else sin(e*2.4+k*14)*3.0*sin(k*PI)
		water.append(Vector2(x0+w*k,y-10+wobble))
	for n in range(31,0,-1):
		var k=n/32.0
		water.append(Vector2(x0+w*k,y-8+sin(k*PI)*50))
	canvas.draw_colored_polygon(water,color.darkened(0.12))
	var shine=PackedVector2Array()
	for n in range(33):shine.append(water[n])
	for n in range(31,0,-1):
		var k=n/32.0
		shine.append(Vector2(x0+w*k,y-4+sin(k*PI)*18))
	canvas.draw_colored_polygon(shine,color.lightened(0.18))
	canvas.draw_polyline(water.slice(0,33),Color(1,1,1,0.85),3,true)
	if not calm:
		for n in range(4):
			var k=fposmod(e*0.18+n*0.27,1.0)
			var at=Vector2(x0+w*(0.12+0.76*k),y+8+sin(k*PI)*16)
			canvas.draw_line(at-Vector2(14,0),at+Vector2(14,0),Color(1,1,1,0.45*sin(k*PI)),2.5,true)
	# Lily pads tinted in the owner's colour.
	for n in range(maxi(1,int(w/80))):
		var at=Vector2(x0+40+n*80+(0.0 if calm else sin(e*1.2+n)*4),y-7)
		canvas.draw_set_transform(at,0.3*n,Vector2(1,0.36))
		canvas.draw_circle(Vector2.ZERO,17,color.darkened(0.45));canvas.draw_circle(Vector2(2,-2),14,Color("8fc27a").lerp(color,0.35))
		canvas.draw_set_transform(Vector2.ZERO,0,Vector2.ONE)
	# Reeds at both banks and a little face sign: "this lake belongs to me".
	for side in [0,1]:
		var bx=x0-6 if side==0 else x0+w+6
		for n in range(3):
			var sway=0.0 if calm else sin(e*1.8+n+side)*4
			var base=Vector2(bx+(n-1)*7,y-6)
			var tip=base+Vector2(sway+(n-1)*4,-42-n*9)
			canvas.draw_line(base,tip,Color("5f8f4e"),3,true)
			if n==1:canvas.draw_line(tip+Vector2(0,6),tip+Vector2(0,20),color.darkened(0.3),7,true)
	var post=Vector2(x0+w*0.5,y-58)
	canvas.draw_line(Vector2(post.x,y-8),post,Color("7a5636"),5,true)
	canvas.draw_circle(post,22,Color("fff8e6"));canvas.draw_circle(post,18,color)
	canvas.draw_circle(post+Vector2(-6,-3),2.8,Color("193f38"));canvas.draw_circle(post+Vector2(6,-3),2.8,Color("193f38"))
	canvas.draw_arc(post+Vector2(0,2),7,0.25,PI-0.25,12,Color("193f38"),2,true)
	if pool.owner==0:
		canvas.draw_line(post+Vector2(0,-18),post+Vector2(5,-29),color.darkened(0.25),4,true)
	for actor in app.actors:
		if wade[actor.identity]>0 and actor.identity==pool.owner and not calm:
			for n in range(3):
				var k=fposmod(e*1.4+n*0.33,1.0)
				canvas.draw_arc(Vector2(actor.position.x,y-8),14+k*44,PI*1.05,TAU-0.05,18,Color(1,1,1,0.7*(1-k)),2.5,true)

func draw_gust(canvas:CanvasItem,g:Dictionary,t:float):
	var s=gust_state(g,t);if s<=0.01:return
	var r:Rect2=g.rect;var dir=signf(g.push);var e=app.elapsed
	var blowing=gust_blowing(g,t)
	var alpha=(0.75 if blowing else 0.35*s)
	var ink=Color(0.30,0.55,0.62)
	if blowing:canvas.draw_rect(r,Color(0.75,0.9,1.0,0.10))
	# Warning: a faint swirl gathers at the source edge before the gust arrives.
	var source=Vector2(r.position.x if dir>0 else r.end.x,r.get_center().y)
	if not blowing:
		canvas.draw_arc(source,16+12*s,e*5,e*5+PI*1.4,20,Color(ink,0.7*s),5,true)
		canvas.draw_arc(source,8+6*s,-e*6,-e*6+PI*1.2,14,Color(ink,0.6*s),4,true)
	for n in range(7):
		var lane=r.position.y+r.size.y*(n+0.5)/7.0
		var travel=fposmod(e*(520 if blowing else 140)+n*137,r.size.x+180)-90
		var x=r.position.x+travel if dir>0 else r.end.x-travel
		if app.progress.reduced_motion:x=r.get_center().x+(n-3)*30
		var points=PackedVector2Array()
		for k in range(8):points.append(Vector2(x-dir*k*12,lane+sin(k*0.8+e*6+n)*5))
		canvas.draw_polyline(points,Color(ink,alpha*0.5),7,true)
		canvas.draw_polyline(points,Color(1,1,1,alpha),3,true)
		if blowing and n%2==0:
			var leaf_at=Vector2(x+dir*12,lane)
			canvas.draw_set_transform(leaf_at,e*8+n,Vector2(1,0.5))
			canvas.draw_circle(Vector2.ZERO,6,Color("8fc27a"))
			canvas.draw_set_transform(Vector2.ZERO,0,Vector2.ONE)

func draw_crumble(canvas:CanvasItem,c:Dictionary):
	var rect:Rect2=c.rect
	match int(c.state):
		0:
			world.slab(rect,canvas)
			for n in range(3):
				var x=rect.position.x+rect.size.x*(n+1)/4.0
				canvas.draw_polyline(PackedVector2Array([Vector2(x,rect.position.y+6),Vector2(x+6,rect.position.y+16),Vector2(x-3,rect.position.y+27)]),Color(0.35,0.22,0.12,0.75),2.5,true)
		1:
			var jitter=Vector2.ZERO if app.progress.reduced_motion else Vector2(sin(app.elapsed*70)*3,0)
			var shifted=rect;shifted.position+=jitter
			world.slab(shifted,canvas)
			for n in range(4):
				var x=shifted.position.x+shifted.size.x*(n+0.5)/4.0
				canvas.draw_line(Vector2(x,shifted.position.y+4),Vector2(x+8,shifted.end.y-8),Color(0.3,0.18,0.1,0.9),3,true)
		2:
			var regrow=1.0-clampf(c.t/CRUMBLE_REGROW,0,1)
			if regrow>0.6:
				var ghost=rect
				canvas.draw_rect(ghost,Color(0.55,0.75,0.45,(regrow-0.6)*0.6))
			# Little sprouts show where the branch will grow back.
			for n in range(4):
				var at=Vector2(rect.position.x+rect.size.x*(n+0.5)/4.0,rect.position.y+20)
				canvas.draw_line(at,at-Vector2(0,10*regrow),Color("6aa45c"),3,true)
				canvas.draw_circle(at-Vector2(0,10*regrow),3*regrow,Color("8fc27a"))

func draw_cap(canvas:CanvasItem,at:Vector2,pulse:float):
	var squash=sin(pulse/0.4*PI)*0.35 if pulse>0 and not app.progress.reduced_motion else 0.0
	var wobble=0.0 if app.progress.reduced_motion else sin(app.elapsed*3)*0.04
	canvas.draw_rect(Rect2(at.x-7,at.y-22,14,22),Color("f4e6cf"))
	canvas.draw_set_transform(at+Vector2(0,-24+squash*12),wobble,Vector2(1+squash,0.62-squash*0.5))
	canvas.draw_circle(Vector2.ZERO,38,Color("8d4fa0"));canvas.draw_circle(Vector2(0,-5),34,Color("c47ad6"))
	for p in [Vector2(-15,-14),Vector2(10,-20),Vector2(20,-4),Vector2(-24,0)]:canvas.draw_circle(p,6,Color("f7e6ff"))
	canvas.draw_set_transform(Vector2.ZERO,0,Vector2.ONE)

func draw_beetle(canvas:CanvasItem,b:Dictionary,e:float):
	## Drawn in local units around the feet, then scaled up as one piece.
	var d=b.dir;var calm=app.progress.reduced_motion
	var step=0.0 if calm else sin(e*14)
	var compression=sin(clampf(float(b.get("squash",0))/.28,0,1)*PI)*.38
	var base=Transform2D(0,Vector2(1.35*(1+compression*.4),1.35*(1-compression)),0,Vector2(b.x,b.y))
	var local=func(at:Vector2,angle:float=0.0,size:Vector2=Vector2.ONE):canvas.draw_set_transform_matrix(base*Transform2D(angle,size,0,at))
	local.call(Vector2(0,-2),0.0,Vector2(1,0.3));canvas.draw_circle(Vector2.ZERO,24,Color(0,0,0,0.2))
	local.call(Vector2.ZERO)
	for n in range(3):
		var x=(n-1)*12
		canvas.draw_line(Vector2(x,-10),Vector2(x+(4 if n%2==0 else -4)*step-d*3,-1),Color("2c2230"),2.5,true)
	local.call(Vector2(0,-16+(0.0 if calm else -absf(step)*1.2)),0.0,Vector2(1,0.72))
	canvas.draw_circle(Vector2.ZERO,21,Color("3d2c4f"))
	canvas.draw_circle(Vector2(-d*3,-3),18,Color("7a55b5"))
	canvas.draw_line(Vector2(-d*3,-20),Vector2(-d*3,15),Color("3d2c4f"),2,true)
	for p in [Vector2(-9,-5),Vector2(6,-10),Vector2(8,5),Vector2(-7,8)]:canvas.draw_circle(p,3.4,Color("f3c849"))
	canvas.draw_circle(Vector2(-7,-10),5,Color(1,1,1,0.35))
	local.call(Vector2(d*20,-13))
	canvas.draw_circle(Vector2.ZERO,8.5,Color("2c2230"))
	canvas.draw_circle(Vector2(d*2.5,-2.5),3,Color.WHITE);canvas.draw_circle(Vector2(d*3.4,-2.5),1.5,Color("193f38"))
	for side in [-1,1]:canvas.draw_line(Vector2(0,-5),Vector2(d*8+side*3,-14),Color("2c2230"),1.8,true)
	canvas.draw_set_transform(Vector2.ZERO,0,Vector2.ONE)

func draw_acorn(canvas:CanvasItem,a:Dictionary,p:float):
	var land=Vector2(a.x,a.land)
	if p<ACORN_WARN+ACORN_FALL:
		# Shadow grows on the landing spot: the warning is longer than the fall.
		var k=clampf(p/(ACORN_WARN+ACORN_FALL),0,1)
		canvas.draw_set_transform(land+Vector2(0,-3),0,Vector2(1,0.28))
		canvas.draw_circle(Vector2.ZERO,10+30*k,Color(0.15,0.05,0.05,0.12+0.3*k))
		canvas.draw_set_transform(Vector2.ZERO,0,Vector2.ONE)
		if p<ACORN_WARN:
			var flash=0.5+0.5*sin(app.elapsed*14) if p>ACORN_WARN*0.5 else 0.3
			canvas.draw_circle(land+Vector2(0,-46),11,Color(1,0.45,0.3,0.25+0.5*flash))
			canvas.draw_line(land+Vector2(0,-54),land+Vector2(0,-44),Color.WHITE,3,true);canvas.draw_circle(land+Vector2(0,-39),1.8,Color.WHITE)
	var hanging=p<ACORN_WARN
	var y=acorn_y(a,p)
	if p>=ACORN_WARN+ACORN_FALL:
		var k=(p-ACORN_WARN-ACORN_FALL)/0.35
		if k<1:
			for n in range(6):canvas.draw_circle(land+Vector2((n-2.5)*12*k*2,-6-sin(n)*8*k),4*(1-k),Color(0.55,0.35,0.2,1-k))
		y=a.top
		hanging=true
	var at=Vector2(a.x,y)
	if hanging:
		canvas.draw_line(Vector2(a.x,a.top-60),at+Vector2(0,-14),Color("6b4a2f"),2,true)
		if p>ACORN_WARN*0.6 and p<ACORN_WARN and not app.progress.reduced_motion:at.x+=sin(app.elapsed*40)*3
	canvas.draw_set_transform(at,0,Vector2(1,1.15))
	canvas.draw_circle(Vector2(0,3),13,Color("b47a3c"));canvas.draw_circle(Vector2(-4,1),6,Color(1,1,1,0.25))
	canvas.draw_set_transform(Vector2.ZERO,0,Vector2.ONE)
	canvas.draw_rect(Rect2(at.x-15,at.y-13,30,10),Color("6b4a2f"))
	canvas.draw_line(at+Vector2(0,-13),at+Vector2(3,-20),Color("6b4a2f"),3,true)
