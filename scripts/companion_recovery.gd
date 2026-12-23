extends RefCounted
## Replans from live footholds after a missed jump or changed boot ownership.
## Every edge is executed through ordinary movement, jump, drop or ride input.
const TRANSIT=["walk","roll","hold","home","land","launch","bounce","drop","hop","wind","stomp","ring"]
var owner_ref
var bot:
	get:return owner_ref.get_ref()
var app
var nav
var active=false
var path=[]
var active_task={}
var signature=""
var last_signature=""
var best_distance=INF
var stalled=0.0
var leg_distance=INF
var leg_stalled=0.0
var retries=0
var replans=0
var reason=""
var last_record=""
var diagnostic_events=[]
var observed_target=Vector2.INF
var leg_stage=""
var failed_until={}
var failure_count=0
var planning=false
var obstacle_snapshot=[]
var last_plan_at=-INF

func _init(owner):owner_ref=weakref(owner);app=owner.app;nav=owner.navigator
func task_id(task:Dictionary)->String:
	return str([bot.phase,app.boots_owner,task.get("kind",""),task.get("intent",task.get("point",[]))])
func reset():
	active=false;path.clear();active_task={};last_signature="";signature="";best_distance=INF;stalled=0;leg_distance=INF;leg_stalled=0;retries=0;reason="";observed_target=Vector2.INF
func approach_goal(actor,task:Dictionary,target:Vector2)->Vector2:
	# Recover to a mechanism's entrance; its normal driver still performs
	# the actual launch, stomp or bell operation after the approach.
	if task.kind=="hop" and not bot.landing_reached(actor,target):return Vector2(task.via[0],task.via[1])
	if task.kind=="wind":
		for flower in app.room.flowers:
			if flower.b.distance_to(target)<30:return flower.a
			if flower.a.distance_to(target)<30:return flower.b
	return target
func observe(actor,task:Dictionary,target:Vector2,delta:float):
	if not task.get("kind","") in TRANSIT or actor.windborne:return
	target=approach_goal(actor,task,target)
	if task.kind in ["wind","stomp","ring"] and actor.grounded() and actor.position.distance_to(target)<55:
		stalled=0;return
	var identity=task_id(task)
	if identity!=last_signature or observed_target.distance_to(target)>85:
		last_signature=identity;observed_target=target;best_distance=actor.position.distance_to(target);stalled=0
	var distance=actor.position.distance_to(target)
	if distance<best_distance-9:
		best_distance=distance;stalled=0
	else:stalled+=delta
	if not active and stalled>=1.6 and actor.grounded():
		start(actor,task,target)
func start(actor,task:Dictionary,target:Vector2):
	last_plan_at=app.run_seconds
	target=approach_goal(actor,task,target)
	signature=task_id(task);path=plan(actor,target);active=not path.is_empty()
	active_task=task.duplicate(true)
	stalled=0;best_distance=INF;leg_distance=INF;leg_stalled=0;replans+=1
	reason="replanning" if active else "blocked_route"
	record(actor,task)
func follow(actor,task:Dictionary,delta:float)->bool:
	if not active:return false
	if task_id(task)!=signature:reset();return false
	if task.has("intent") and Vector2(task.point[0],task.point[1]).distance_to(Vector2(active_task.point[0],active_task.point[1]))>85:
		start(actor,task,Vector2(task.point[0],task.point[1]))
		if not active:return false
	if actor.windborne:
		nav.direction_input=app.world.playful.steer_input(actor);return true
	while not path.is_empty() and reached(actor,path[0]):
		path.pop_front();leg_distance=INF;leg_stalled=0;leg_stage=""
	if path.is_empty():
		active=false;reason="";stalled=0;best_distance=INF;return false
	var leg=path[0];var point=Vector2(leg.point[0],leg.point[1])
	bot.air_goal=nav.transports.aim(actor,leg) if leg.kind=="lift_route" else point
	bot.air_task=leg
	var execution=point;var stage="landing"
	if leg.kind in ["hop","bounce"] and actor.grounded() and leg.has("via") and absf(actor.position.y-float(leg.via[1]))<18:
		execution=Vector2(leg.via[0],leg.via[1]);stage="takeoff"
	if leg.kind=="lift_route":
		stage=leg.get("_ride_phase","boarding")
		if stage=="boarding":execution=Vector2(leg.boarding[0],leg.boarding[1])
		if stage=="riding":execution=Vector2(actor.position.x,point.y)
		if stage=="boarding" and actor.grounded() and actor.position.distance_to(execution)<35:leg_stalled=0
		if app.room.lift.get("mode","")=="partner" and nav.transports.aboard(actor) and not app.world.lift_active:leg_stalled=0
	if stage!=leg_stage:leg_stage=stage;leg_distance=INF;leg_stalled=0
	var distance=actor.position.distance_to(execution)
	if distance<leg_distance-7:leg_distance=distance;leg_stalled=0
	else:leg_stalled+=delta
	if leg.kind in ["hop","bounce","launch"]:
		if not actor.grounded():leg._was_airborne=true
		elif leg.get("_was_airborne",false):
			leg._was_airborne=false;leg._misses=int(leg.get("_misses",0))+1
			if int(leg._misses)>=2 and leg.has("_edge_key"):
				failed_until[leg._edge_key]=app.run_seconds+8;failure_count+=1;active=false
				start(actor,task,Vector2(task.point[0],task.point[1]));return false
	if leg_stalled>2.8 and actor.grounded():
		retries+=1;active=false;start(actor,task,Vector2(task.point[0],task.point[1]));return false
	if not nav.should_wait(actor,leg):nav.drive(actor,leg)
	bot.mark_mechanism_help(leg)
	if leg.kind=="lift_route" and bot.assist_hint.is_empty():bot.assist_hint="Mint is riding to the next landing." if stage=="riding" else "Mint is waiting for the lift to line up." if stage=="boarding" else "Mint is stepping off the lift."
	if bot.assist_hint.is_empty():bot.assist_hint="Mint is taking another path to the next landing."
	return true
func reached(actor,leg:Dictionary)->bool:
	if leg.kind=="lift_route":return nav.transports.arrived(actor,leg)
	return actor.grounded() and absf(actor.position.y-float(leg.point[1]))<18 and Rect2(leg.landing[0],leg.landing[1],leg.landing[2],leg.landing[3]).grow(3).has_point(actor.position+Vector2(0,2))

func obstacles()->Array:
	if planning:return obstacle_snapshot
	var solids=app.room.ceilings.duplicate()
	if app.gate and app.gate.collision_layer!=0:solids.append(app.room.gate)
	for crate in app.world.toys.crates:
		solids.append(Rect2(crate.pos-Vector2(app.world.toys.CRATE_SIZE.x/2,app.world.toys.CRATE_SIZE.y),app.world.toys.CRATE_SIZE))
	for i in range(app.world.playful.thorn_bodies.size()):
		if app.world.playful.thorn_bodies[i].collision_layer!=0:solids.append(app.room.brambles[i].rect)
	for i in range(app.room.links.size()):
		if app.room.links[i].kind=="vine" and app.world.link_bodies[i].collision_layer!=0:solids.append(app.room.links[i].rect)
	return solids
func footholds(actor)->Array:
	var raw=app.room.surfaces+app.world.route_rects()+[Rect2(0,1400,863,65)]
	if app.world.lift_body:raw.append(Rect2(app.world.lift_body.position,app.room.lift.rect.size))
	if app.world.ferry_body:raw.append(Rect2(app.world.ferry_body.position,app.room.ferry.rect.size))
	var solids=obstacles();var result=[]
	for rect in raw:
		if rect.size.x<36:continue
		if actor.shows_boots and app.world.toys.planks.any(func(plank):return plank.rect==rect):continue
		if app.world.toys.flood_rising() and rect.position.y-actor.body_height*.45>app.world.toys.flood_level-12:continue
		var cuts=[]
		for solid in solids:
			if solid==rect:continue
			if solid.position.y<rect.position.y-5 and solid.end.y>rect.position.y-actor.body_height+5:
				cuts.append(Vector2(solid.position.x-actor.half_width-4,solid.end.x+actor.half_width+4))
		for i in range(app.world.hazards.thorn_beds.size()):
			if i>=app.world.hazards.static_bed_count and not app.world.hazards.thorns_awake():continue
			var bed=app.world.hazards.thorn_beds[i]
			if absf(rect.position.y-bed.end.y)<20:cuts.append(Vector2(bed.position.x-actor.half_width-8,bed.end.x+actor.half_width+8))
		for pool in app.world.hazards.pools:
			if pool.owner!=actor.identity and absf(rect.position.y-pool.y)<20:cuts.append(Vector2(pool.rect.position.x-10,pool.rect.end.x+10))
		var spans=[Vector2(maxf(22,rect.position.x),minf(841,rect.end.x))]
		for cut in cuts:
			var next=[]
			for span in spans:
				if cut.y<=span.x or cut.x>=span.y:next.append(span);continue
				if cut.x>span.x+36:next.append(Vector2(span.x,cut.x))
				if cut.y<span.y-36:next.append(Vector2(cut.y,span.y))
			spans=next
		for span in spans:
			var floor=Rect2(span.x,rect.position.y,span.y-span.x,rect.size.y)
			if floor.size.x>=36 and not result.has(floor):result.append(floor)
	return result.slice(0,64)
func arc_clear(actor,from:Vector2,to:Vector2,power:float,seconds:float)->bool:
	var solids=obstacles()
	var speed=app.Friend.WALK_SPEED*actor.unit*actor.pace
	for i in range(1,25):
		var t=seconds*float(i)/24.0
		var at=Vector2(move_toward(from.x,to.x,speed*maxf(0,t-.03)),from.y-power*t+600*t*t)
		var body=Rect2(at-Vector2(actor.half_width-2,actor.body_height-4),Vector2(actor.half_width*2-4,actor.body_height-5))
		for solid in solids:
			if body.intersects(solid):return false
	return true
func edge(actor,source:Rect2,dest:Rect2)->Dictionary:
	var margin=minf(26,minf(source.size.x,dest.size.x)*.25)
	var x0=clampf(dest.get_center().x,source.position.x+margin,source.end.x-margin)
	var x1=clampf(x0,dest.position.x+margin,dest.end.x-margin)
	var from=Vector2(x0,source.position.y);var to=Vector2(x1,dest.position.y)
	var rise=from.y-to.y;var speed=app.Friend.WALK_SPEED*actor.unit*actor.pace
	var result={"owner":0,"key":-1,"kind":"walk","point":[to.x,to.y],"landing":[dest.position.x,dest.position.y,dest.size.x,dest.size.y]}
	var gap=maxf(dest.position.x-source.end.x,source.position.x-dest.end.x)
	if absf(rise)<15 and gap<=6:return result
	var options=[]
	if rise< -25:options.append({"power":0.0,"kind":"drop","from":from})
	if actor.shows_boots:
		options.append({"power":740.0,"kind":"hop","from":from})
		# A low arch may require taking off from its clear side, landing on
		# the roof, then jumping again. A single centre-to-centre arc misses it.
		for x in [source.position.x+margin,source.end.x-margin]:
			if absf(x-from.x)>10:options.append({"power":740.0,"kind":"hop","from":Vector2(x,source.position.y)})
	for cap in app.world.hazards.caps:
		if absf(cap.at.y-source.position.y)<15 and cap.at.x>=source.position.x and cap.at.x<=source.end.x:
			options.append({"power":cap.power,"kind":"bounce","from":cap.at})
	if actor.shows_boots:
		for spring in app.room.springs:
			if absf(spring.end.y-source.position.y)<15 and source.grow(5).has_point(Vector2(spring.get_center().x,source.position.y+2)):
				options.append({"power":1250.0,"kind":"launch","from":Vector2(spring.get_center().x,source.position.y)})
	for option in options:
		var power=float(option.power);var discriminant=power*power-2400.0*rise
		if discriminant<0:continue
		var seconds=(power+sqrt(discriminant))/1200.0
		if seconds<.08 or seconds>2.5:continue
		var origin:Vector2=option.from
		var landing=Vector2(clampf(origin.x,dest.position.x+margin,dest.end.x-margin),dest.position.y)
		if absf(origin.x-landing.x)>speed*maxf(.08,seconds-.10)*.86:continue
		if not arc_clear(actor,origin,landing,power,seconds):continue
		result.kind=option.kind;result.point=[landing.x,landing.y]
		if option.kind=="bounce":result.via=[origin.x,origin.y]
		if option.kind=="hop":result.via=[origin.x,origin.y];result.settle=true
		result._edge_key=str([source,dest,option.kind,origin,power,actor.shows_boots])
		if float(failed_until.get(result._edge_key,-INF))>app.run_seconds:continue
		return result
	# Existing flower rides are valid routes for a barefoot friend too. Their
	# real power checks and flight animation remain in the ordinary driver.
	for flower in app.room.flowers:
		for reverse in [false,true]:
			var entry=flower.b if reverse else flower.a
			var exit=flower.a if reverse else flower.b
			if absf(entry.y-source.position.y)>15 or entry.x<source.position.x+8 or entry.x>source.end.x-8:continue
			if absf(exit.y-dest.position.y)>15 or exit.x<dest.position.x+8 or exit.x>dest.end.x-8:continue
			result.kind="wind";result.point=[exit.x,exit.y];return result
	var lift_edge=nav.transports.edge(actor,source,dest)
	if not lift_edge.is_empty():return lift_edge
	if app.world.ferry_body and app.room.ferry.get("mode","")!="balance":
		var spec=app.room.ferry
		if absf(source.position.y-spec.rect.position.y)<15 and absf(dest.position.y-spec.rect.position.y)<15:
			var low=spec.rect.position.x;var high=float(spec.end_x)+spec.rect.size.x
			var source_left=source.end.x>=low-18 and source.position.x<low
			var source_right=source.position.x<=high+18 and source.end.x>high
			var dest_left=dest.end.x>=low-18 and dest.position.x<low
			var dest_right=dest.position.x<=high+18 and dest.end.x>high
			var onboard=source==Rect2(app.world.ferry_body.position,spec.rect.size)
			if (source_left and dest_right) or (source_right and dest_left) or (onboard and (dest_left or dest_right)):
				result.kind="ferry";result.point=[clampf(high+30,dest.position.x+18,dest.end.x-18) if dest_right else clampf(low-30,dest.position.x+18,dest.end.x-18),dest.position.y];return result
	return {}
func plan(actor,target:Vector2)->Array:
	for key in failed_until.keys():
		if float(failed_until[key])<=app.run_seconds:failed_until.erase(key)
	obstacle_snapshot=obstacles();planning=true
	var result=plan_now(actor,target)
	planning=false
	return result
func plan_now(actor,target:Vector2)->Array:
	var nodes=footholds(actor);var start=-1;var finish=-1;var nearest=INF;var start_distance=INF
	for i in range(nodes.size()):
		var rect:Rect2=nodes[i]
		# The capsule can settle closer to an arch than our conservative box
		# model. Step back into the safe span instead of declaring no start node.
		var inset=minf(12,rect.size.x*.2)
		var distance_from=absf(actor.position.x-clampf(actor.position.x,rect.position.x+inset,rect.end.x-inset))
		if absf(actor.position.y-rect.position.y)<25 and distance_from<=actor.half_width+18 and distance_from<start_distance:start=i;start_distance=distance_from
		if absf(target.y-rect.position.y)<20:
			var distance=absf(target.x-clampf(target.x,rect.position.x+12,rect.end.x-12))
			if distance<nearest:nearest=distance;finish=i
	if start<0 or finish<0 or nearest>70 or start==finish:return []
	var costs={start:0.0};var previous={};var actions={};var open=[start];var visited={}
	while not open.is_empty():
		var current=int(open[0])
		for candidate in open:
			if float(costs[candidate])<float(costs[current]):current=int(candidate)
		open.erase(current)
		if current==finish:break
		visited[current]=true
		for next in range(nodes.size()):
			if next==current or visited.has(next):continue
			var action=edge(actor,nodes[current],nodes[next])
			if action.is_empty():continue
			var cost=float(costs[current])+nodes[current].get_center().distance_to(nodes[next].get_center())+80
			if cost>=float(costs.get(next,INF)):continue
			costs[next]=cost;previous[next]=current;actions[next]=action
			if not open.has(next):open.append(next)
	if not previous.has(finish):return []
	var result=[];var cursor=finish
	while cursor!=start and result.size()<12:
		result.push_front(actions[cursor]);cursor=int(previous[cursor])
	return result if cursor==start else []
func record(actor,task:Dictionary):
	var key=str([app.level,bot.phase,reason])
	if key==last_record:return
	last_record=key
	diagnostic_events.append({"room":app.level+1,"phase":bot.phase,"state":reason,"boots":app.boots_owner,"mint":[actor.position.x,actor.position.y],"player":[app.actors[1].position.x,app.actors[1].position.y],"seeds":app.collected_keys.keys(),"task":task,"planned_legs":path.size()})
	while diagnostic_events.size()>24:diagnostic_events.pop_front()
	if app.test_mode or app.capture_mode or app.demo_mode:return
	var file=FileAccess.open("user://companion-recovery.json",FileAccess.WRITE)
	if file:file.store_string(JSON.stringify({"version":68,"events":diagnostic_events}));file.close()
