extends RefCounted
## 0.50 garden toys. Each one plays on the difference between the friends:
## the boots are heavy and can jump; a barefoot friend is light and rolls.
##  - Seesaw: land hard on one end and the friend on the other end is flung.
##  - Crate: push it (slow, heavy), climb it, or park it on a switch.
##  - Twig bridge: holds a light barefoot friend, snaps under boots or a crate.
##  - Bloom bell: ring it to swap the pink and blue blossom platforms.
##  - Flood: taking the marked seed lets the pond rise. Climb home before it.
const Art=preload("res://scripts/garden_textures.gd")
const STOMP_SPEED=520.0
const CRATE_SIZE=Vector2(78,72)
const PUSH_SPEED=125.0
const PLANK_CREAK=0.32
const PLANK_REGROW=3.4
const BELL_HALF=38.0
const PINK=Color("f3a6b9")
const BLUE=Color("94c3ea")
const WOOD=Color("b07a45")
const WOOD_DARK=Color("6f4626")

var world
var app
var seesaws=[]
var crates=[]
var planks=[]
var bloom_sets=[[],[]]
var bells=[]
var bloom_state=0
var bloom_visual=0.0
var manual_bells=false
var flood={}
var flood_level=1440.0
var flood_started=-1.0
var flood_warned=false
var docks=[]
var remote_air=[false,false]
var remote_vy=[0.0,0.0]
var remote_y=[0.0,0.0]
var fling_event=[0,-1,0.0,0.0,0.0]
var applied_fling=0
var dust=[]
var chips=[]
var overlay:Node2D

func one_way(body:StaticBody2D):
	body.get_child(0).one_way_collision=true;body.get_child(0).one_way_collision_margin=10

func build(owner):
	world=owner;app=world.app
	var spec=app.room.get("toys",{})
	for s in spec.get("seesaws",[]):
		# The plank lies flush with the surface it sits on, so both friends can
		# walk or roll onto either end. The ends are the two halves.
		var rect=Rect2(float(s.x)-float(s.w)/2.0,float(s.y),float(s.w),20)
		var to=[]
		for t in s.get("to",[null,null]):to.append(null if t==null else Vector2(t[0],t[1]))
		seesaws.append({"rect":rect,"pivot":Vector2(float(s.x),float(s.y)),"to":to,"tilt":0.0,"kick":0.0,"side":0,"lob":float(s.get("lob",0))})
	for c in spec.get("crates",[]):
		var crate={"pos":Vector2(c[0],c[1]),"vy":0.0,"land":0.0,"push":0.0}
		crate.body=StaticBody2D.new();crate.body.collision_layer=1;crate.body.collision_mask=2
		var shape=CollisionShape2D.new();var box=RectangleShape2D.new();box.size=Vector2(CRATE_SIZE.x-8,20)
		shape.shape=box;shape.position=Vector2(0,-CRATE_SIZE.y+10);shape.one_way_collision=true;shape.one_way_collision_margin=10
		crate.body.add_child(shape);crate.body.position=crate.pos;world.add_child(crate.body)
		crates.append(crate)
	for p in spec.get("planks",[]):
		var rect=Rect2(p[0],p[1],p[2],28)
		var body=app.make_solid(rect);one_way(body)
		planks.append({"rect":rect,"body":body,"state":0,"t":0.0})
	var blooms=spec.get("blooms",{})
	if not blooms.is_empty():
		manual_bells=bool(blooms.get("manual",false))
		for k in range(2):
			for p in blooms.sets[k]:
				var rect=Rect2(p[0],p[1],p[2],34)
				var body=app.make_solid(rect);one_way(body)
				bloom_sets[k].append({"rect":rect,"body":body})
		for b in blooms.get("bells",[]):bells.append({"at":Vector2(b[0],b[1]),"held":false,"swing":0.0})
		bloom_state=int(blooms.get("start",0));bloom_visual=float(bloom_state)
		apply_blooms()
	flood=spec.get("flood",{})
	docks=spec.get("docks",[])
	overlay=Node2D.new();overlay.z_index=4;overlay.draw.connect(draw_overlay);world.add_child(overlay)

func active()->bool:
	return not (seesaws.is_empty() and crates.is_empty() and planks.is_empty() and bells.is_empty() and flood.is_empty())

func apply_blooms():
	for k in range(2):
		for b in bloom_sets[k]:b.body.collision_layer=1 if k==bloom_state else 0

## Surfaces the route driver may stand on right now.
func solid_rects(with_planks:bool=true)->Array:
	var out=[]
	for p in planks:
		if p.state<2 and with_planks:out.append(p.rect)
	for b in bloom_sets[bloom_state]:out.append(b.rect)
	for c in crates:out.append(crate_top(c))
	return out

func crate_rect(c)->Rect2:return Rect2(c.pos.x-CRATE_SIZE.x/2,c.pos.y-CRATE_SIZE.y,CRATE_SIZE.x,CRATE_SIZE.y)
func crate_top(c)->Rect2:return Rect2(c.pos.x-CRATE_SIZE.x/2+4,c.pos.y-CRATE_SIZE.y,CRATE_SIZE.x-8,20)

## A crate resting on a switch holds it like a friend would.
func crate_on(pad:Rect2)->int:
	for i in range(crates.size()):
		var c=crates[i]
		if c.vy==0 and absf(c.pos.x-pad.get_center().x)<pad.size.x*0.45 and absf(c.pos.y-pad.get_center().y)<20:return i
	return -1

# ------------------------------------------------------------------ update
func update(delta:float,authoritative:bool):
	bloom_visual=move_toward(bloom_visual,float(bloom_state),delta*4.0)
	for s in seesaws:s.kick=maxf(0,s.kick-delta)
	for b in bells:b.swing=maxf(0,b.swing-delta)
	for c in crates:c.land=maxf(0,c.land-delta);c.push=maxf(0,c.push-delta)
	advance_effects(delta)
	track_remote(delta)
	if authoritative:
		update_planks(delta)
		update_bells()
		update_crates(delta)
		update_seesaws()
	else:
		apply_fling_event()
		block_local(delta)
	settle_seesaws(delta)
	update_flood()
	overlay.queue_redraw()

func track_remote(delta:float):
	for actor in app.actors:
		if not actor.network_remote:continue
		var id=actor.identity
		remote_vy[id]=(actor.position.y-remote_y[id])/maxf(delta,0.001)
		remote_y[id]=actor.position.y

func landing(actor)->float:
	if not actor.network_remote:return actor.landed_speed
	var id=actor.identity;var air=not actor.grounded()
	var speed=0.0
	if remote_air[id] and not air:speed=maxf(remote_vy[id],STOMP_SPEED if remote_vy[id]>260 else 0.0)
	remote_air[id]=air
	return speed

func end_of(s,actor)->int:
	if not actor.grounded() or actor.windborne or absf(actor.position.y-s.rect.position.y)>10:return 0
	if actor.position.x<s.rect.position.x-4 or actor.position.x>s.rect.end.x+4:return 0
	if actor.position.x<s.pivot.x-26:return -1
	if actor.position.x>s.pivot.x+26:return 1
	return 0

func update_seesaws():
	for actor in app.actors:
		var land=landing(actor)
		if land<STOMP_SPEED:continue
		for s in seesaws:
			var side=end_of(s,actor)
			if side==0:continue
			s.kick=0.42;s.side=side
			puff(Vector2(s.pivot.x+side*s.rect.size.x*0.38,s.pivot.y),7)
			app.play_sound("bounce")
			for other in app.actors:
				if other==actor or end_of(s,other)!=-side:continue
				var target=s.to[0 if side>0 else 1]
				if target==null:continue
				fling(other,target,s.lob)

func fling(actor,target:Vector2,lob:float):
	if actor.network_remote:
		fling_event=[fling_event[0]+1,actor.identity,target.x,target.y,lob]
	else:world.playful.launch(actor,target,lob)
	if actor.locally_controlled and not app.bot:app.toast("Wheee!")

func apply_fling_event():
	if int(fling_event[0])<=applied_fling:return
	applied_fling=int(fling_event[0])
	var actor=app.actors[clampi(int(fling_event[1]),0,1)]
	if not actor.network_remote:world.playful.launch(actor,Vector2(fling_event[2],fling_event[3]),float(fling_event[4]) if fling_event.size()>4 else 0.0)

func settle_seesaws(delta:float):
	for s in seesaws:
		var weight=0.0
		for actor in app.actors:
			var side=end_of(s,actor)
			weight+=side*(1.0 if actor.shows_boots else 0.55)
		var rest=clampf(weight,-1,1)*0.55
		if s.kick>0:rest=float(s.side)
		s.tilt=move_toward(s.tilt,rest,delta*(9.0 if s.kick>0 else 3.0))

func heavy_on(rect:Rect2)->bool:
	for actor in app.actors:
		if actor.shows_boots and actor.grounded() and absf(actor.position.y-rect.position.y)<8 and actor.position.x>rect.position.x-6 and actor.position.x<rect.end.x+6:return true
	for c in crates:
		if c.vy==0 and absf(c.pos.y-rect.position.y)<3 and c.pos.x+CRATE_SIZE.x/2-14>rect.position.x and c.pos.x-CRATE_SIZE.x/2+14<rect.end.x:return true
	return false

func update_planks(delta:float):
	for p in planks:
		match int(p.state):
			0:
				if heavy_on(p.rect):
					p.state=1;p.t=PLANK_CREAK;app.play_sound("blocked")
					var booted=app.actors.any(func(a):return a.shows_boots and a.locally_controlled and absf(a.position.y-p.rect.position.y)<8)
					if booted and not app.bot:app.toast("Too heavy! Twig bridges only hold barefoot friends.")
			1:
				p.t-=delta
				if p.t<=0:
					p.state=2;p.t=PLANK_REGROW;p.body.collision_layer=0
					if not app.progress.reduced_motion:
						for n in range(8):chips.append({"at":p.rect.position+Vector2(p.rect.size.x*(n+0.5)/8.0,10),"v":Vector2((n-3.5)*24,-70-n*7),"age":0.0,"spin":n})
			2:
				p.t-=delta
				var blocked=false
				# Only a body inside the twig (below its walking line) blocks regrowth;
				# a friend waiting on the bank beside it does not.
				var core=Rect2(p.rect.position+Vector2(0,6),p.rect.size-Vector2(0,6))
				for actor in app.actors:
					if core.intersects(world.hazards.body(actor)):blocked=true
				for c in crates:
					if p.rect.grow(6).intersects(crate_rect(c)):blocked=true
				if p.t<=0 and not blocked:p.state=0;p.body.collision_layer=1

func update_bells():
	if manual_bells:return
	for b in bells:
		var pressed=false
		for actor in app.actors:
			if actor.grounded() and absf(actor.position.y-b.at.y)<14 and absf(actor.position.x-b.at.x)<BELL_HALF:pressed=true
		for c in crates:
			if c.vy==0 and absf(c.pos.y-b.at.y)<4 and absf(c.pos.x-b.at.x)<BELL_HALF:pressed=true
		if pressed and not b.held:
			bloom_state=1-bloom_state;apply_blooms();b.swing=0.7;app.play_sound("pass")
		b.held=pressed

func bell_at(actor)->int:
	if not manual_bells or not actor.grounded():return -1
	for i in range(bells.size()):
		if absf(actor.position.y-bells[i].at.y)<18 and absf(actor.position.x-bells[i].at.x)<BELL_HALF+15:return i
	return -1

func request_bell(actor,index:int=-1)->bool:
	var found=bell_at(actor)
	if found<0 or (index>=0 and index!=found):return false
	if app.coop and app.coop.active and not app.coop.is_host():
		app.coop.send({"t":"bell","epoch":app.coop.epoch,"index":found})
		return true
	bloom_state=1-bloom_state;apply_blooms();bells[found].swing=0.7
	app.play_sound("pass")
	return true

func blockers(c,skip:int)->Array:
	var out=[]
	for r in app.room.surfaces:out.append(r)
	for r in world.hazards.solid_rects():out.append(r)
	for p in planks:
		if p.state<2:out.append(p.rect)
	for b in bloom_sets[bloom_state]:out.append(b.rect)
	for i in range(world.link_bodies.size()):
		var link=app.room.links[i]
		if link.kind=="vine" and world.link_bodies[i].collision_layer!=0:out.append(link.rect)
		if link.kind=="bridge" and world.link_bodies[i].collision_layer!=0:out.append(link.rect)
	for i in range(world.playful.thorn_bodies.size()):
		if world.playful.thorn_bodies[i].collision_layer!=0:out.append(app.room.brambles[i].rect)
	for i in range(crates.size()):
		if i!=skip:out.append(crate_rect(crates[i]))
	return out

func support_under(c,skip:int)->float:
	var best=1400.0;var half=CRATE_SIZE.x/2-12
	var surfaces=blockers(c,skip)
	if world.lift_body:surfaces.append(Rect2(world.lift_body.position,app.room.lift.rect.size))
	if world.ferry_body:surfaces.append(Rect2(world.ferry_body.position,app.room.ferry.rect.size))
	for r in surfaces:
		if r.position.y>=c.pos.y-2 and r.position.y<best and r.end.x>c.pos.x-half and r.position.x<c.pos.x+half:best=r.position.y
	return best

func free_run(c,skip:int,dir:float,amount:float,pusher)->float:
	var half=CRATE_SIZE.x/2
	var limit=(863.0-(c.pos.x+half)) if dir>0 else (c.pos.x-half)
	var top=c.pos.y-CRATE_SIZE.y+4;var bottom=c.pos.y-4
	var walls=blockers(c,skip)
	for r in walls:
		if r.end.y<=top or r.position.y>=bottom:continue
		if dir>0 and r.position.x>=c.pos.x+half-2:limit=minf(limit,r.position.x-(c.pos.x+half))
		elif dir<0 and r.end.x<=c.pos.x-half+2:limit=minf(limit,(c.pos.x-half)-r.end.x)
	for actor in app.actors:
		# Never shove the other friend: a friend ahead of the crate stops it.
		if actor==pusher or actor.windborne:continue
		var b=world.hazards.body(actor).grow(-4)
		if b.end.y<=top or b.position.y>=bottom:continue
		if (actor.position.x-c.pos.x)*dir>0:
			limit=minf(limit,maxf(0.0,(b.position.x-(c.pos.x+half)) if dir>0 else ((c.pos.x-half)-b.end.x)))
	return clampf(minf(amount,limit),0,amount)

func riders_of(c)->Array:
	var out=[]
	for actor in app.actors:
		if actor.grounded() and absf(actor.position.y-(c.pos.y-CRATE_SIZE.y))<6 and absf(actor.position.x-c.pos.x)<CRATE_SIZE.x/2+6:out.append(actor)
	return out

func move_crate(c,motion:Vector2):
	if motion.is_zero_approx():return
	var deck=Rect2(c.pos-Vector2(CRATE_SIZE.x/2,CRATE_SIZE.y),CRATE_SIZE)
	for actor in riders_of(c):world.carry(actor,motion,deck)
	c.pos+=motion

func update_crates(delta:float):
	for i in range(crates.size()):
		var c=crates[i]
		var support=support_under(c,i)
		if c.pos.y<support-0.5:
			c.vy=minf(c.vy+1400.0*delta,1100.0)
			var next=minf(c.pos.y+c.vy*delta,support)
			# A falling crate settles on a friend's head instead of passing through.
			for actor in app.actors:
				var head=world.hazards.body(actor).position.y
				if absf(actor.position.x-c.pos.x)<CRATE_SIZE.x/2+actor.half_width-8 and c.pos.y<=head+4 and next>head:next=head;c.vy=0
			if next>=support-0.5 and c.vy>300:
				c.land=0.3;puff(c.pos,6);app.play_sound("blocked")
			move_crate(c,Vector2(0,next-c.pos.y))
			if c.pos.y>=support-0.5:c.vy=0
		else:
			c.vy=0;c.pos.y=support
		for dock in docks:
			if int(dock.crate)==i and c.vy==0 and c.pos.distance_to(Vector2(dock.x,dock.y))<10:
				if not c.get("docked",false):
					c.docked=true;puff(c.pos,6);app.play_sound("pass")
				c.pos=Vector2(dock.x,dock.y)
		if not c.get("docked",false):push(c,i,delta)
		c.body.position=c.pos

func push(c,i:int,delta:float):
	var rect=crate_rect(c)
	for actor in app.actors:
		if actor.windborne:continue
		var feet=actor.position.y
		# Standing on top, or passing beneath a crate on a ledge, is not a push.
		if feet<=rect.position.y+10 or feet-actor.body_height>=rect.end.y-4:continue
		var overlap=actor.half_width+CRATE_SIZE.x/2-absf(actor.position.x-c.pos.x)
		if overlap<=0:continue
		var dir=signf(c.pos.x-actor.position.x)
		if dir==0:dir=1.0
		var moved=0.0
		if c.vy==0 and actor.grounded() and absf(feet-c.pos.y)<14 and actor.motor*dir>0.15:
			moved=free_run(c,i,dir,minf(overlap,PUSH_SPEED*delta),actor)
			if moved>0:move_crate(c,Vector2(dir*moved,0));c.push=0.15
		var rest=overlap-moved
		if rest>0.01 and not actor.network_remote:
			actor.position.x=clampf(actor.position.x-dir*rest,actor.half_width,863.0-actor.half_width)
			if actor.velocity.x*dir>0:actor.velocity.x=dir*minf(absf(actor.velocity.x),PUSH_SPEED)

## Online guest: crates are solid sideways for the local friend; the host
## moves them. A pushing friend may lean in a little so the host sees it.
func block_local(_delta:float):
	for c in crates:
		c.body.position=c.pos
		var rect=crate_rect(c)
		for actor in app.actors:
			if actor.network_remote or actor.windborne:continue
			var feet=actor.position.y
			if feet<=rect.position.y+10 or feet-actor.body_height>=rect.end.y-4:continue
			var overlap=actor.half_width+CRATE_SIZE.x/2-absf(actor.position.x-c.pos.x)
			if overlap<=0:continue
			var dir=signf(c.pos.x-actor.position.x)
			var lean=10.0 if actor.motor*dir>0.15 else 0.0
			if overlap>lean:actor.position.x-=dir*(overlap-lean)

func update_flood():
	if flood.is_empty():return
	var after=int(flood.get("after",-1))
	if flood_started<0 and (after<0 or app.collected_keys.has(after)):
		flood_started=app.run_seconds
		if not flood_warned:
			flood_warned=true;app.toast("The pond is rising! Climb home together.");app.play_sound("blocked")
	if flood_started<0:return
	var t=app.run_seconds-flood_started-float(flood.get("delay",1.2))
	flood_level=maxf(float(flood.get("top",900)),1406.0-maxf(0.0,t)*float(flood.get("speed",20)))
	if app.screen!="play":return
	for actor in app.actors:
		if actor.network_remote or actor.windborne:continue
		if actor.position.y-actor.body_height*0.45>flood_level:
			world.hazards.hit(actor,"flood");return

func flood_rising()->bool:return flood_started>=0

# ------------------------------------------------------------------ online
func shared_state()->Dictionary:
	var crate_data=[]
	for c in crates:crate_data.append_array([snappedf(c.pos.x,0.1),snappedf(c.pos.y,0.1)])
	return {"crates":crate_data,"planks":planks.map(func(p):return int(p.state)),"bloom":bloom_state,"fling":fling_event.duplicate()}

func apply_shared(data:Dictionary):
	var crate_data=data.get("crates",[])
	for i in range(mini(crates.size(),crate_data.size()/2)):
		var next=Vector2(float(crate_data[i*2]),float(crate_data[i*2+1]))
		if next.y-crates[i].pos.y>2 and crates[i].vy==0:crates[i].land=0.0
		crates[i].pos=next
	var plank_data=data.get("planks",[])
	for i in range(mini(planks.size(),plank_data.size())):
		planks[i].state=int(plank_data[i]);planks[i].body.collision_layer=0 if planks[i].state==2 else 1
	var next_bloom=int(data.get("bloom",bloom_state))
	if next_bloom!=bloom_state:
		bloom_state=next_bloom;apply_blooms()
		for b in bells:b.swing=0.7
		app.play_sound("pass")
	var event=data.get("fling",[])
	if event is Array and event.size()>=4:fling_event=event

# ------------------------------------------------------------------ effects
func puff(at:Vector2,count:int):
	if app.progress.reduced_motion:return
	for n in range(count):dust.append({"at":at+Vector2((n-count/2.0)*9,-4),"v":Vector2((n-count/2.0)*30,-30-randf()*40),"age":0.0})

func advance_effects(delta:float):
	for d in dust:d.age+=delta;d.at+=d.v*delta;d.v*=0.92
	dust=dust.filter(func(d):return d.age<0.6)
	for c in chips:c.age+=delta;c.v.y+=1100*delta;c.at+=c.v*delta
	chips=chips.filter(func(c):return c.age<0.9)

# ------------------------------------------------------------------ drawing
func draw(canvas:CanvasItem):
	for dock in docks:
		var parked=crates[int(dock.crate)].pos.distance_to(Vector2(dock.x,dock.y))<10
		Art.platform(canvas,Rect2(float(dock.x)-51,float(dock.y)+5,102,12),1)
		if not parked:
			Art.detail(canvas,6,Rect2(float(dock.x)-9,float(dock.y)-24,18,23),Color(1,1,1,0.8))
	var time=0.0 if app.progress.reduced_motion else app.elapsed
	for b in bloom_sets[1-bloom_state]:draw_bloom(canvas,b.rect,1-bloom_state,false,time)
	for b in bloom_sets[bloom_state]:draw_bloom(canvas,b.rect,bloom_state,true,time)
	for b in bells:draw_bell(canvas,b,time)
	for p in planks:draw_plank(canvas,p,time)
	for s in seesaws:draw_seesaw(canvas,s)

## Crates, dust and chips draw after caps and pads so they sit on top.
func draw_front(canvas:CanvasItem):
	for c in crates:draw_crate(canvas,c)
	for d in dust:canvas.draw_circle(d.at,4+d.age*14,Color(0.94,0.88,0.76,0.55*(1-d.age/0.6)))
	for c in chips:
		var a=1.0-c.age/0.9
		canvas.draw_set_transform(c.at,c.age*6+c.spin,Vector2.ONE)
		canvas.draw_rect(Rect2(-9,-3,18,6),Color(WOOD,a))
		canvas.draw_set_transform(Vector2.ZERO,0,Vector2.ONE)

func soft_rect(canvas:CanvasItem,rect:Rect2,color:Color,radius:float,border:Color=Color(0,0,0,0),width:int=0):
	var box=StyleBoxFlat.new();box.bg_color=color;box.set_corner_radius_all(int(radius))
	if width>0:box.border_color=border;box.set_border_width_all(width)
	box.anti_aliasing=true
	canvas.draw_style_box(box,rect)

func draw_seesaw(canvas:CanvasItem,s:Dictionary):
	var p:Vector2=s.pivot;var w:float=s.rect.size.x
	# A chunky catapult board: stone wedge, gold hinge, plank, two seats.
	var wedge=PackedVector2Array([p+Vector2(-46,30),p+Vector2(0,-4),p+Vector2(46,30)])
	canvas.draw_colored_polygon(wedge,Color("cdb994"))
	canvas.draw_polyline(PackedVector2Array([wedge[0],wedge[1],wedge[2]]),Color("8f7d5c"),3,true)
	canvas.draw_line(p+Vector2(-30,24),p+Vector2(30,24),Color(1,1,1,0.25),3,true)
	var angle=s.tilt*0.09
	canvas.draw_set_transform(p+Vector2(0,2),angle,Vector2.ONE)
	soft_rect(canvas,Rect2(-w/2,-2,w,24),Color(0,0,0,0.14),12)
	soft_rect(canvas,Rect2(-w/2,-10,w,26),Color("c98a4c"),12,WOOD_DARK,3)
	canvas.draw_line(Vector2(-w/2+14,-4),Vector2(w/2-14,-4),Color(1,0.88,0.64,0.7),3,true)
	for k in [-1,1]:
		var x=k*w*0.22
		canvas.draw_line(Vector2(x,-8),Vector2(x,13),Color(WOOD_DARK,0.5),2,true)
	canvas.draw_circle(Vector2(0,3),9,Color("e8c062"));canvas.draw_circle(Vector2(0,3),9,Color("9b7424"),false,2,true)
	for side in [-1,1]:
		var at=Vector2(side*(w/2-30),3)
		var target=s.to[0 if side<0 else 1]
		var seat=Color("fbe7a1") if target!=null else Color("e9d9bd")
		canvas.draw_circle(at,15,seat);canvas.draw_circle(at,15,Color("9b7424"),false,3,true)
		if target!=null:
			# This seat flies: an upward chevron toward its landing.
			var dir=signf(target.x-(p.x+side*(w/2-30)))
			canvas.draw_colored_polygon(PackedVector2Array([at+Vector2(-8*dir,7),at+Vector2(8*dir,-1),at+Vector2(-8*dir,-9)]),Color("b25b2a"))
		else:
			# This seat is where you land hard.
			canvas.draw_colored_polygon(PackedVector2Array([at+Vector2(-8,-6),at+Vector2(8,-6),at+Vector2(0,7)]),Color("6b5a40"))
	canvas.draw_set_transform(Vector2.ZERO,0,Vector2.ONE)
	# A dotted arc previews each fling so the plan reads at a glance.
	var time=0.0 if app.progress.reduced_motion else app.elapsed
	for k in range(2):
		var target=s.to[k]
		if target==null:continue
		var from=p+Vector2((-1 if k==0 else 1)*(w/2-30),-34)
		var arc=absf(from.y-target.y)*0.5+120.0+s.lob
		for n in range(1,15):
			var t=n/15.0
			var at=Vector2(lerpf(from.x,target.x,t),lerpf(from.y,target.y-34,t)-4.0*arc*t*(1.0-t))
			var glow=0.55+0.45*sin(time*4.0-n*0.6)
			canvas.draw_circle(at,4.2,Color(0.45,0.3,0.15,0.35*glow))
			canvas.draw_circle(at,3.0,Color(1,0.96,0.78,0.9*glow))

func draw_crate(canvas:CanvasItem,c:Dictionary):
	var r=crate_rect(c)
	var squash=c.land/0.3
	r=Rect2(r.position.x-squash*4,r.position.y+squash*6,r.size.x+squash*8,r.size.y-squash*6)
	canvas.draw_set_transform(Vector2(c.pos.x,c.pos.y-2),0,Vector2(1,0.22))
	canvas.draw_circle(Vector2.ZERO,CRATE_SIZE.x*0.52,Color(0.16,0.22,0.15,0.22))
	canvas.draw_set_transform(Vector2.ZERO,0,Vector2.ONE)
	soft_rect(canvas,r,WOOD,12,WOOD_DARK,4)
	soft_rect(canvas,Rect2(r.position+Vector2(8,8),r.size-Vector2(16,16)),Color("c38c52"),8)
	for k in range(1,3):
		var y=r.position.y+r.size.y*k/3.0
		canvas.draw_line(Vector2(r.position.x+9,y),Vector2(r.end.x-9,y),Color(WOOD_DARK,0.55),3,true)
	canvas.draw_line(r.position+Vector2(12,12),r.end-Vector2(12,12),Color(WOOD_DARK,0.65),5,true)
	canvas.draw_line(r.position+Vector2(4,6),Vector2(r.end.x-4,r.position.y+6),Color(1,0.86,0.6,0.6),3,true)
	for corner in [r.position+Vector2(9,9),Vector2(r.end.x-9,r.position.y+9),Vector2(r.position.x+9,r.end.y-9),r.end-Vector2(9,9)]:
		canvas.draw_circle(corner,4.5,Color("e8c062"))
	Art.detail(canvas,6,Rect2(r.get_center()-Vector2(11,15),Vector2(22,30)),Color(1,1,1,0.9))
	for side in [-1,1]:
		var leaf=Vector2(r.get_center().x+side*(r.size.x/2-10),r.position.y+2)
		canvas.draw_circle(leaf,7,Color("7fae5a"));canvas.draw_circle(leaf+Vector2(-side*7,2),5,Color("93c46b"))

func draw_plank(canvas:CanvasItem,p:Dictionary,time:float):
	var rect:Rect2=p.rect
	if p.state==2:
		# A faint outline regrows, with a ring counting down to the new twig.
		var box=StyleBoxFlat.new();box.bg_color=Color(0.55,0.4,0.25,0.12);box.set_corner_radius_all(10)
		box.border_color=Color(0.55,0.4,0.25,0.35);box.set_border_width_all(2);canvas.draw_style_box(box,rect)
		var at=rect.get_center()-Vector2(0,26);var f=clampf(1.0-p.t/PLANK_REGROW,0,1)
		canvas.draw_arc(at,11,-PI/2,-PI/2+TAU*f,24,Color("93c46b"),3,true)
		return
	var wobble=sin(time*55.0)*2.0 if p.state==1 else 0.0
	var r=Rect2(rect.position+Vector2(wobble,0),rect.size)
	# Two braided twigs with leaves: visibly thinner than any stone or log.
	var mid=r.position.y+r.size.y*0.45
	for k in range(2):
		var pts=PackedVector2Array()
		for n in range(21):
			var x=lerpf(r.position.x+6,r.end.x-6,n/20.0)
			pts.append(Vector2(x,mid+sin(n*0.9+k*PI)*4.0+k*3))
		canvas.draw_polyline(pts,Color("8a5a30") if k==0 else Color("a8743f"),7,true)
	canvas.draw_line(Vector2(r.position.x+8,mid-5),Vector2(r.end.x-8,mid-5),Color(1,0.85,0.6,0.35),2,true)
	var leaves=int(r.size.x/55.0)
	for n in range(leaves+1):
		var x=lerpf(r.position.x+14,r.end.x-14,float(n)/maxf(1,leaves))
		var at=Vector2(x,mid+(-8 if n%2==0 else 9))
		canvas.draw_set_transform(at,0.6 if n%2==0 else -0.6,Vector2(1,0.55))
		canvas.draw_circle(Vector2.ZERO,8,Color("86b95f"))
		canvas.draw_set_transform(Vector2.ZERO,0,Vector2.ONE)
	if p.state==1:
		for n in range(3):
			var x=r.position.x+r.size.x*(0.3+n*0.2)
			canvas.draw_line(Vector2(x,mid-9),Vector2(x+6,mid+2),Color("4e2f15"),2,true)
			canvas.draw_line(Vector2(x+6,mid+2),Vector2(x+1,mid+10),Color("4e2f15"),2,true)

func draw_bloom(canvas:CanvasItem,rect:Rect2,kind:int,solid:bool,time:float):
	var tint=PINK if kind==0 else BLUE
	var appear=1.0-absf(bloom_visual-float(kind))
	if solid:
		var lift=(1.0-appear)*6.0
		var r=Rect2(rect.position+Vector2(0,lift),rect.size)
		soft_rect(canvas,Rect2(r.position+Vector2(0,7),r.size),Color(0.18,0.22,0.16,0.18),16)
		if app.room.get("challenge_rules",false):
			Art.platform(canvas,r,0,Color("f0b3b5") if kind==0 else Color("b0d2e8"))
		else:
			soft_rect(canvas,r,tint,16,tint.darkened(0.32),3)
			soft_rect(canvas,Rect2(r.position+Vector2(10,5),Vector2(r.size.x-20,9)),Color(1,1,1,0.35),5)
		for side in [0,1]:
			var at=Vector2(r.position.x+12 if side==0 else r.end.x-12,r.position.y+6)
			for petal in range(5):canvas.draw_circle(at+Vector2.from_angle(petal*TAU/5+time*0.4)*7,5.5,Color(1,1,1,0.92))
			canvas.draw_circle(at,4,Color("f2c54e"))
	else:
		var a=0.32+0.08*sin(time*2.4)
		var box=StyleBoxFlat.new();box.bg_color=Color(tint,0.10);box.set_corner_radius_all(16)
		box.border_color=Color(tint.darkened(0.15),a);box.set_border_width_all(2);canvas.draw_style_box(box,rect)
		for n in range(int(rect.size.x/34.0)):
			canvas.draw_circle(Vector2(rect.position.x+17+n*34,rect.get_center().y),3,Color(tint,a))

func draw_bell(canvas:CanvasItem,b:Dictionary,time:float):
	var tint=PINK if bloom_state==0 else BLUE
	var at:Vector2=b.at
	canvas.draw_set_transform(at+Vector2(0,-3),0,Vector2(1,0.3))
	canvas.draw_circle(Vector2.ZERO,BELL_HALF,tint.darkened(0.25))
	canvas.draw_circle(Vector2.ZERO,BELL_HALF-6,tint)
	canvas.draw_set_transform(Vector2.ZERO,0,Vector2.ONE)
	var swing=sin(time*18.0)*0.12*(b.swing/0.7)
	canvas.draw_set_transform(at+Vector2(0,-88),swing,Vector2.ONE)
	Art.prop(canvas,4,Rect2(Vector2(-36,0),Vector2(72,84)))
	canvas.draw_set_transform(Vector2.ZERO,0,Vector2.ONE)
	if b.swing>0 and not app.progress.reduced_motion:
		var f=1.0-b.swing/0.7
		for k in range(2):canvas.draw_arc(at+Vector2(0,-48),26+f*40+k*14,-2.4,-0.7,12,Color(tint,0.6*(1-f)),3,true)

func draw_overlay():
	if flood.is_empty() or flood_started<0:return
	var time=0.0 if app.progress.reduced_motion else app.elapsed
	var level=flood_level
	if level>1460:return
	var pts=PackedVector2Array()
	for n in range(30):
		var x=n*863.0/29.0
		pts.append(Vector2(x,level+sin(x*0.025+time*2.4)*5.0))
	var body=pts.duplicate();body.append(Vector2(863,1465));body.append(Vector2(0,1465))
	overlay.draw_colored_polygon(body,Color(0.36,0.68,0.78,0.52))
	overlay.draw_polyline(pts,Color(0.92,0.98,1.0,0.85),4,true)
	for n in range(10):
		var x=fposmod(n*91.0+time*14.0,863.0);var y=level+18+fposmod(n*37.0-time*30.0,maxf(30,1465-level-20))
		overlay.draw_circle(Vector2(x,y),2.5+n%3,Color(1,1,1,0.3))

## The seed that starts a flood wears a water-drop badge.
func draw_flood_badge(canvas:CanvasItem,at:Vector2):
	var c=at+Vector2(24,-26)
	canvas.draw_circle(c,11,Color("5aa9c6"))
	canvas.draw_colored_polygon(PackedVector2Array([c+Vector2(-7,-3),c+Vector2(0,-17),c+Vector2(7,-3)]),Color("5aa9c6"))
	canvas.draw_circle(c+Vector2(-3,-1),3,Color(1,1,1,0.7))
