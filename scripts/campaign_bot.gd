extends RefCounted
## Mint follows the room's teamwork plan through the same inputs as Coral.
## The player keeps control of Coral throughout the run.
##
## The bot adapts to the player instead of waiting for exact positions.
## A player step counts as done as soon as its purpose is met (seed taken,
## switch held, friend reached), later player waypoints are accepted early,
## the boots travel only between friends standing together (Mint walks to
## Coral when she needs them), and a Mint that stops making progress recovers
## by itself rather than leaving the player stranded.
const Routes=preload("res://scripts/campaign_routes.gd")
const Navigator=preload("res://scripts/campaign_navigator.gd")
const Paint=preload("res://scripts/ui_paint.gd")
const Recovery=preload("res://scripts/companion_recovery.gd")
const Policy=preload("res://scripts/companion_policy.gd")
const BOT=0
const PLAYER=1

var app
var navigator
var recovery
var policy
var call_until=0.0
var airborne_for=0.0
var air_goal=Vector2.INF
var air_task={}
var plan:Array
var phase=0
var last_player_stop=Vector2.INF
var marker=Vector2.INF
var instruction=""
var mint_received_at=-INF
var step_clock=0.0
var progress_anchor=Vector2.INF
var progress_clock=0.0
var recover_flash=0.0
var team_wait_left=0.0
var manual_mint_at=-INF
var manual_mint_origin=Vector2.INF
var manual_mint_work=false
var manual_seed_count=0
var manual_handoff_phase=-1
var assist_marker=Vector2.INF
var assist_icon=""
var assist_hint=""
var barefoot_route_at=-INF
var barefoot_route_origin=Vector2.INF
var barefoot_route_target=Vector2.INF
var barefoot_route_exists=false
var barefoot_route_actor=-1
var delivery_goal=Vector2.INF
var delivery_checked_at=-INF
var delivery_receiver=Vector2.INF
var borrowed_travel={}

func request_wait():
	# Honour a short teamwork pause only on a permanent, sheltered landing.
	# Lifts, crumbling steps, active hazards and escape floods keep priority.
	var mint=app.actors[BOT]
	if not mint.grounded() or mint.windborne or app.world.hazards.active() or app.room.get("expert",false):return
	var support=navigator.stand_surface(mint)
	if support==Rect2() or not support in app.room.surfaces:return
	if app.world.lift_riders.has(BOT) or app.world.ferry_riders.has(BOT):return
	team_wait_left=2.0

func _init(owner):
	app=owner
	navigator=Navigator.new(owner)
	recovery=Recovery.new(self)
	policy=Policy.new(self)
	plan=Routes.for_room(app.level)

func current_step()->Dictionary:
	# A finished route is not proof that both actual bodies are still home.
	# Calls, voluntary exchanges and falls can invalidate a past home waypoint.
	if app.actors.size()==2 and app.gate_open and app.collected_keys.size()==app.room.keys.size() and app.world.links_ready():
		var ending=true
		for cursor in range(phase,plan.size()):
			if not plan[cursor].kind in ["home","walk","roll","land","drop"]:ending=false;break
		if ending and (phase>=plan.size() or app.world.in_home(app.actors[PLAYER])):
			for owner in [BOT,PLAYER]:
				if not app.world.in_home(app.actors[owner]):
					return {"owner":owner,"key":-1,"kind":"home","point":[app.room.home.get_center().x,app.room.get("home_y",1400.0)],"boots":app.boots_owner}
	return plan[phase] if phase<plan.size() else {}

## Who must wear the boots for this step; -1 means it does not matter.
func boots_needed(step:Dictionary)->int:
	if step.is_empty() or step.kind=="gate":return -1
	var support=seed_support_task(step)
	if not support.is_empty() and needs_climbing_pair(support):return int(support.owner)
	if needs_climbing_pair(step):return int(step.owner)
	# A nearby meeting walk does not require taking the pair back from the
	# human. Keep their chosen footwear until a real role-dependent action.
	if int(step.owner)==PLAYER and int(step.key)<0 and step.kind in ["walk","roll","land"] and app.boots_owner==PLAYER and int(step.get("boots",PLAYER))==BOT:
		var point=Vector2(step.point[0],step.point[1])
		if landing_reached(app.actors[PLAYER],point) and app.standing_obstacle(app.actors[PLAYER],point).is_empty():return PLAYER
	if step.has("boots"):
		return app.boots_owner if int(step.boots)<0 else int(step.boots)
	return 1-int(step.owner) if step.kind in ["roll","balance"] else int(step.owner)

func seed_support_task(task:Dictionary)->Dictionary:
	var key=int(task.get("key",-1))
	if key<0 or app.collected_keys.has(key) or not app.room.get("expert",false):return {}
	var rule=app.world.seals.rules(key)
	if not rule.has("pad") or app.world.seals.held(key):return {}
	var partner=int(rule.get("partner",-1))
	if partner<0:return {}
	return {"owner":partner,"key":-1,"kind":"walk","point":rule.pad,"boots":partner if rule.get("pad_boots",false) else 1-partner}

func needs_climbing_pair(task:Dictionary)->bool:
	if not task.kind in ["home","walk","roll","hold","land"]:return false
	var owner=int(task.owner);var planned=int(task.get("boots",owner))
	if planned!=1-owner:return false
	var actor=app.actors[owner];var target=Vector2(task.point[0],task.point[1])
	# A detour can land above the goal before descending to its far bank.
	# Keep borrowed boots until the travel target is actually reached; changing
	# the role on that intermediate stone would send the pair back too early.
	if borrowed_travel.has(owner):
		var travel=borrowed_travel[owner]
		if int(travel.phase)!=phase or target.distance_to(travel.point)>8:borrowed_travel.erase(owner)
		elif actor.grounded() and actor.position.distance_to(target)<10:
			var main=current_step()
			if owner==BOT and int(task.get("key",-1))<0 and not is_switch_stop(target) and not main.is_empty() and int(main.owner)==BOT and Vector2(main.point[0],main.point[1]).distance_to(target)<8:return true
			borrowed_travel.erase(owner)
		else:return true
	if actor.windborne or not actor.grounded():return false
	if target.y>=actor.position.y-35 and not navigator.thorn_between(actor,target):return false
	# A barefoot role on the destination is not proof we are already there.
	# Borrow the pair for missing climb legs, then return it after landing.
	# Existing caps/flower routes remain available without borrowing boots.
	if not actor.shows_boots:
		if owner!=barefoot_route_actor or app.run_seconds-barefoot_route_at>.5 or actor.position.distance_to(barefoot_route_origin)>20 or target.distance_to(barefoot_route_target)>15:
			barefoot_route_at=app.run_seconds;barefoot_route_actor=owner;barefoot_route_origin=actor.position;barefoot_route_target=target
			barefoot_route_exists=not recovery.plan(actor,target).is_empty()
		if barefoot_route_exists:return false
	borrowed_travel[owner]={"phase":phase,"point":target}
	return true

func player_pass_ready()->bool:
	return app.transfer_left<=0 and (not app.pass_in_range() or app.standing_fits(app.actors[1-app.boots_owner]))

func player_pass():
	if app.transfer_left>0:return
	if not app.pass_in_range():
		call_until=app.run_seconds+15
		app.toast("Mint is bringing the boots. Wait on a safe landing." if app.boots_owner==BOT else "Calling Mint over. Meet to pass the boots.")
		return
	# A human request has priority over the plan in either direction. The same
	# distance and standing-clearance checks apply as in a two-human session.
	if not app.try_pass():return
	call_until=0;recovery.reset()
	team_wait_left=0
	if app.boots_owner==BOT:
		mint_received_at=app.run_seconds;manual_mint_at=app.run_seconds
		manual_mint_origin=app.actors[BOT].position;manual_mint_work=false
		manual_seed_count=app.collected_keys.size()
		manual_handoff_phase=phase
	else:manual_mint_at=-INF

func advance():
	var previous=current_step()
	if not previous.is_empty() and int(previous.owner)==BOT and app.boots_owner==BOT and is_finite(manual_mint_at):
		manual_mint_work=true # Holding a powered plate is useful work too.
	phase+=1;step_clock=0.0;progress_clock=0.0;progress_anchor=Vector2.INF

func set_phase(value:int):
	phase=value;step_clock=0.0;progress_clock=0.0;progress_anchor=Vector2.INF

func seed_footing_settled(actor,job:Dictionary)->bool:
	var goal=Vector2(job.point[0],job.point[1])
	if not actor.grounded() or absf(actor.position.y-goal.y)>20:return false
	var offset=absf(actor.position.x-goal.x)
	if offset<=11:return true
	if offset>45:return false
	# A collected pod can sit beside a crate. Completing it must not make
	# Mint walk through the crate to touch the old centre coordinate.
	var standing=Rect2(goal-Vector2(actor.half_width,actor.standing_height),Vector2(actor.half_width*2,actor.standing_height))
	for crate in app.world.toys.crates:
		var box=Rect2(crate.pos-Vector2(app.world.toys.CRATE_SIZE.x/2,app.world.toys.CRATE_SIZE.y),app.world.toys.CRATE_SIZE)
		if standing.intersects(box):return true
	return false

## A transit after Coral's completed job is a meeting, not a new mission.
## Only skip it on a real handoff; unfinished seeds and mechanisms stay required.
func handoff_index()->int:
	var cursor=phase
	while cursor<plan.size() and int(plan[cursor].owner)==PLAYER:
		var task=plan[cursor]
		if int(task.key)>=0 or not task.kind in ["walk","roll","hop","drop","land"]:return -1
		cursor+=1
	if cursor>=plan.size() or int(plan[cursor].owner)!=BOT:return -1
	var coral=app.actors[PLAYER];var landing=Vector2(plan[cursor-1].point[0],plan[cursor-1].point[1])
	# An unfinished climb or disconnected crossing still needs the player's
	# boots. Do not ask for them merely because Mint works after that jump.
	if landing.y<coral.position.y-28:return -1
	if coral.grounded() and absf(landing.y-coral.position.y)<24:
		var footing=navigator.stand_surface(coral)
		if footing!=Rect2() and not footing.grow(12).has_point(landing+Vector2(0,2)):return -1
	return cursor

func manual_return_blocked()->bool:
	# Respect a deliberate gift, but never retain the pair indefinitely when
	# only the player's next job can make progress.
	return is_finite(manual_mint_at) and app.boots_owner==BOT and (app.run_seconds-manual_mint_at<0.65 or (not manual_mint_work and app.run_seconds-manual_mint_at<2.0))

func landing_reached(actor,target:Vector2)->bool:
	if not actor.grounded() or absf(actor.position.y-target.y)>20:return false
	var footing=navigator.stand_surface(actor)
	if footing==Rect2():return false
	# Meeting and transit jobs describe a landing, not a hidden pixel. Joined
	# stones count together; disconnected ledges at the same height do not.
	var expanded=true
	var floors=app.room.surfaces+app.world.route_rects()
	while expanded:
		expanded=false
		for rect in floors:
			if absf(rect.position.y-footing.position.y)>8 or footing.encloses(rect):continue
			if rect.position.x-footing.end.x>6 or footing.position.x-rect.end.x>6:continue
			if actor.shows_boots and app.world.toys.planks.any(func(plank):return plank.rect==rect):continue
			footing=footing.merge(rect);expanded=true
	return footing.grow(3).has_point(Vector2(target.x,footing.position.y+1))

func request_handoff_hint():
	assist_icon="boot";assist_marker=app.actors[BOT].position-Vector2(0,app.actors[BOT].body_height+25)
	assist_hint="Mint needs the boots. Move closer and tap PASS BOOTS."
	var meeting=Vector2.INF;var rendezvous=handoff_index()
	if rendezvous>phase:meeting=Vector2(plan[rendezvous-1].point[0],plan[rendezvous-1].point[1])
	elif phase>0 and int(plan[phase-1].owner)==PLAYER:meeting=Vector2(plan[phase-1].point[0],plan[phase-1].point[1])
	if meeting.is_finite() and meeting.distance_to(app.actors[BOT].position)<app.PASS_RANGE-4:
		assist_marker=meeting-Vector2(0,22)
		assist_hint="Bring the boots to the glowing marker, then tap PASS."
	# Only move on the current solid footing; a barefoot friend cannot jump
	# after a player who has climbed several floors away with the only boots.
	var mint=app.actors[BOT]
	if mint.grounded() and not mint.windborne:
		if not app.standing_fits(mint):
			var clear=clear_handoff_point(mint)
			if clear.is_finite():
				assist_marker=clear-Vector2(0,22);assist_hint="Mint is rolling clear of the arch to receive the boots."
				navigator.move_x(mint,clear.x);return
		var footing=navigator.stand_surface(mint)
		if footing!=Rect2():
			var at=Vector2(clampf(app.actors[PLAYER].position.x,footing.position.x+26,footing.end.x-26),mint.position.y)
			if not app.world.hazards.unsafe_ahead(mint,at):navigator.move_x(mint,at.x)
	var coral=app.actors[PLAYER]
	if coral.grounded():
		var footing=navigator.stand_surface(coral)
		if footing!=Rect2():
			var on_your_landing=Vector2(clampf(mint.position.x,footing.position.x+24,footing.end.x-24),coral.position.y)
			if on_your_landing.distance_to(mint.position)<app.PASS_RANGE-5:
				assist_marker=on_your_landing-Vector2(0,22);assist_hint="Meet at the glowing boots on your landing, then tap PASS."

func clear_handoff_point(actor)->Vector2:
	var footing=navigator.stand_surface(actor)
	if footing==Rect2():return Vector2.INF
	var best=Vector2.INF;var distance=INF
	for x in range(int(footing.position.x)+24,int(footing.end.x)-23,12):
		var point=Vector2(x,footing.position.y)
		if not app.standing_obstacle(actor,point).is_empty() or app.world.hazards.unsafe_ahead(actor,point):continue
		if actor.position.distance_to(point)<distance:distance=actor.position.distance_to(point);best=point
	return best

func delivery_landing(mint,coral,fallback:Vector2)->Vector2:
	if fallback.distance_to(coral.position)<=app.PASS_RANGE-4:return fallback
	if app.run_seconds-delivery_checked_at<.5 and delivery_receiver.distance_to(coral.position)<25 and delivery_goal.is_finite():return delivery_goal
	delivery_checked_at=app.run_seconds;delivery_receiver=coral.position;delivery_goal=fallback
	var candidates=[]
	for rect in recovery.footholds(mint):
		if rect.position.y<mint.position.y-10 or rect.position.y>coral.position.y+12:continue
		var point=Vector2(clampf(coral.position.x,rect.position.x+18,rect.end.x-18),rect.position.y)
		if point.distance_to(coral.position)>app.PASS_RANGE-10:continue
		candidates.append({"point":point,"cost":mint.position.distance_to(point)+maxf(0,point.y-mint.position.y)*2})
	candidates.sort_custom(func(a,b):return a.cost<b.cost)
	for candidate in candidates.slice(0,4):
		if not recovery.plan(mint,candidate.point).is_empty():delivery_goal=candidate.point;break
	return delivery_goal

func mark_required_plate(task:Dictionary)->bool:
	var key=int(task.get("key",-1))
	if key<0 or not app.room.get("expert",false) or app.collected_keys.has(key):return false
	var rule=app.world.seals.rules(key)
	if int(rule.get("partner",-1))!=PLAYER or not rule.has("pad") or app.world.seals.held(key):return false
	assist_marker=app.world.seals.pad(key).get_center()-Vector2(0,12);assist_icon="footprints"
	assist_hint="Hold the glowing leaf while Mint collects the next pod."
	return true

func help_player_seed(task:Dictionary):
	var key=int(task.get("key",-1))
	if key<0 or not app.room.get("expert",false) or app.collected_keys.has(key):return
	var rule=app.world.seals.rules(key)
	if int(rule.get("partner",-1))!=BOT or not rule.has("pad"):return
	var mint=app.actors[BOT]
	var helper=seed_support_task(task)
	if helper.is_empty():return
	if rule.has("pad_boots") and mint.shows_boots!=bool(rule.pad_boots) and not needs_climbing_pair(helper):return
	if app.world.seals.held(key):return
	var point=Vector2(rule.pad[0],rule.pad[1])
	air_goal=point
	air_task=helper
	drive_task(mint,helper,app.get_physics_process_delta_time())

func drive_task(actor,task:Dictionary,delta:float)->bool:
	var point=Vector2(task.point[0],task.point[1]);air_goal=point;air_task=task
	if recovery.follow(actor,task,delta):return false
	if navigator.thorn_between(actor,point) and task.kind in Recovery.TRANSIT and app.run_seconds-recovery.last_plan_at>.8:
		recovery.start(actor,task,point)
		if recovery.follow(actor,task,delta):return false
	if navigator.should_wait(actor,task):
		recovery.observe(actor,task,point,delta)
		if navigator.thorn_between(actor,point):assist_hint="Mint is finding a safe way around the thorns."
		return false
	var done=navigator.drive(actor,task)
	if not done:recovery.observe(actor,task,point,delta)
	return done

func mark_mechanism_help(task:Dictionary):
	# Explain a real cooperation dependency, rather than labelling every
	# deliberate wait as an AI failure. The matching physical pad is marked.
	var pads=[];var hint=""
	if task.kind=="stomp" and not navigator.seesaw_ready(app.actors[BOT],task):
		var point=navigator.flyer_wait_point(task)
		if point.is_finite():
			assist_marker=point-Vector2(0,12);assist_icon="footprints"
			assist_hint="Stand on the glowing seesaw end. Mint will launch you."
	if task.kind in ["board","ride","lift_route"] and app.room.lift.get("mode","")=="partner" and not app.world.lift_active:
		pads=app.room.lift.get("pads",[]);hint="Hold the glowing leaf to lift Mint."
	elif task.kind in ["board_ferry","ferry"] and app.room.ferry.get("mode","")=="partner":
		pads=app.room.ferry.get("pads",[]);hint="Hold the glowing leaf to bring Mint's carriage across."
	elif task.kind=="wind":
		for i in range(app.room.flowers.size()):
			var flower=app.room.flowers[i]
			if flower.b.distance_to(Vector2(task.point[0],task.point[1]))<30 and app.world.playful.flower_power[i]==0:
				pads=flower.pads;hint="Hold the glowing leaf to open Mint's flower ride.";break
	elif task.kind.begins_with("balance") and app.world.ferry_body:
		var other=app.world.ferry_body if task.point[0]<431 else app.world.lift_body
		var riders=app.world.ferry_riders if task.point[0]<431 else app.world.lift_riders
		if riders.is_empty():
			assist_marker=other.position+Vector2(app.room.ferry.rect.size.x/2,-18)
			assist_icon="footprints";assist_hint="Stand on the other basket to balance Mint's lift."
	if pads.is_empty():return
	for pad in pads:
		if app.world.on_pad(app.actors[PLAYER],pad) or app.world.toys.crate_on(pad)>=0:return
	assist_marker=pads[0].get_center()-Vector2(0,12);assist_icon="footprints";assist_hint=hint

func meet_player(delta:float)->bool:
	if call_until<=app.run_seconds:return false
	if policy.defer_call():call_until=maxf(call_until,app.run_seconds+3);return true
	var mint=app.actors[BOT];var coral=app.actors[PLAYER]
	if app.pass_in_range():
		if not mint.grounded() or not coral.grounded() or app.transfer_left>0:return true
		if app.boots_owner==BOT:
			if app.standing_fits(coral):
				app.try_pass();manual_mint_at=-INF;call_until=0;recovery.reset()
			else:assist_hint="Roll into open space so Mint can give you the boots."
		else:
			call_until=0;assist_hint="Mint is close. Tap PASS to hand over the boots."
		return true
	var point=coral.position+Vector2(-40 if mint.position.x<coral.position.x else 40,0)
	var request={"owner":BOT,"key":-1,"kind":"walk","intent":"call","point":[point.x,point.y]}
	air_goal=point
	air_task=request
	drive_task(mint,request,delta)
	assist_hint="Mint is coming with the boots. Stay on a safe landing." if app.boots_owner==BOT else "Mint is coming closer for your handoff."
	if recovery.reason=="blocked_route" and not mint.shows_boots:
		request_handoff_hint();assist_hint="Mint cannot jump without boots. Meet at the glowing marker."
	return true

func step():
	navigator.begin_frame()
	navigator.age=int(step_clock*120.0)
	marker=Vector2.INF;assist_marker=Vector2.INF;assist_icon="";assist_hint=""
	policy.intent=""
	var delta=app.get_physics_process_delta_time()
	var mint=app.actors[BOT]
	airborne_for=0.0 if mint.grounded() else airborne_for+delta
	# Boot exchanges and phase changes cannot cancel a committed jump or
	# seesaw flight. Finish steering onto its landing before choosing a job.
	if mint.windborne:
		navigator.direction_input=app.world.playful.steer_input(mint);navigator.finish_frame();return
	if not mint.grounded() and airborne_for>.025 and air_goal.is_finite():
		if recovery.active and recovery.follow(mint,recovery.active_task,delta):navigator.finish_frame();return
		if not air_task.is_empty() and air_task.kind in ["ferry","board_ferry","board","ride","bounce","lift_route"]:
			navigator.drive(mint,air_task);navigator.finish_frame();return
		var airborne_task=current_step()
		if not airborne_task.is_empty() and int(airborne_task.owner)==BOT and call_until<=app.run_seconds:
			recovery.observe(mint,airborne_task,Vector2(airborne_task.point[0],airborne_task.point[1]),delta)
		navigator.move_x(mint,air_goal.x);navigator.finish_frame();return
	if team_wait_left>0:
		team_wait_left=maxf(0,team_wait_left-delta);navigator.finish_frame();return
	step_clock+=delta;recover_flash=maxf(0,recover_flash-delta)
	if app.boots_owner==BOT and app.collected_keys.size()>manual_seed_count:manual_mint_work=true
	if meet_player(delta):navigator.finish_frame();return
	skip_satisfied()
	policy.reconcile()
	var task=current_step()
	if task.is_empty():
		instruction="Meet Mint at the open door."
		marker=Vector2(app.room.home.get_center().x,app.room.get("home_y",1400.0))
		return

	var is_player=int(task.owner)==PLAYER
	var actor=app.actors[int(task.owner)]
	var target=Vector2(task.point[0],task.point[1])
	if policy.drive_operator(task,delta):navigator.finish_frame();return
	if task.kind=="gate":
		instruction="Hold your leaf switch with Mint until the door opens."
		marker=player_pad()
		if app.gate_open:
			advance()
		elif challenge() and phase>=2 and plan[phase-2].kind=="hold_exit":
			navigator.drive(app.actors[BOT],plan[phase-2])
			navigator.finish_frame()
		return

	var desired=boots_needed(task)
	var handoff=handoff_index() if is_player else -1
	if handoff>=0 and boots_needed(plan[handoff])==BOT and app.boots_owner==PLAYER:
		request_handoff_hint();instruction=assist_hint;navigator.finish_frame();return
	if app.boots_owner!=desired:
		handle_boots(desired,is_player)
		navigator.finish_frame()
		return

	if is_player:
		if player_reached(actor,task,target):
			last_player_stop=target
			advance()
		else:
			guide_player(actor,task,target)
			if not policy.prepare_ahead(task,delta):help_player_seed(task)
			if task.kind=="hold" and not is_switch_stop(target) and not app.pass_in_range() and actor.grounded():
				var meeting={"owner":BOT,"key":-1,"kind":"walk","point":[actor.position.x,actor.position.y]}
				if not recovery.follow(app.actors[BOT],meeting,delta):
					navigator.walk(app.actors[BOT],actor.position);recovery.observe(app.actors[BOT],meeting,actor.position,delta)
			if int(task.key)>=0 and app.room.get("expert",false) and app.world.seals.held(int(task.key)):
				assist_hint="Mint is holding your leaf. Collect your glowing pod."
		navigator.finish_frame()
		return

	var holds_switch=last_player_stop!=Vector2.INF and is_switch_stop(last_player_stop)
	air_goal=target
	air_task=task
	if holds_switch and not app.gate_open:
		marker=last_player_stop
		instruction="Stay on the marked switch to keep Mint's path open."
	elif app.gate_open:
		instruction="Mint is heading home. Meet at the open door."
	elif task.kind=="stomp" and int(task.flyer)==PLAYER:
		instruction="Stay on your seesaw end. Mint will fling you!"
		marker=app.actors[PLAYER].position
	else:
		instruction="Mint is working on the next step."
	var needs_plate=mark_required_plate(task)
	if not needs_plate:mark_mechanism_help(task)
	if needs_plate and actor.grounded() and actor.position.distance_to(target)<45:
		instruction=assist_hint;progress_clock=0;navigator.finish_frame();return
	if drive_task(actor,task,delta):
		navigator.direction_input=0
		advance()
	navigator.finish_frame()

## The boots must change feet. They only pass between friends standing close.
func handle_boots(desired:int,is_player:bool):
	var mint=app.actors[BOT];var coral=app.actors[PLAYER]
	if desired==BOT:
		marker=mint.position;request_handoff_hint();instruction=assist_hint
		if needs_climbing_pair(current_step()):
			assist_hint="Mint needs the boots to climb back to the next landing. Meet and tap PASS."
			instruction=assist_hint
		return
	# Mint holds the boots and Coral needs them.
	if manual_return_blocked():
		instruction="Mint has the boots you passed. Tap PASS whenever you want them back."
		assist_hint=instruction
		return
	if app.run_seconds-mint_received_at<0.85 or app.transfer_left>0:
		instruction="Mint has the boots. Coral is next."
		return
	if app.pass_in_range():
		if not mint.grounded() or not coral.grounded() or mint.windborne or coral.windborne:
			instruction="Land safely first. The boots are ready when we stand together."
			return
		if app.standing_fits(coral):
			if app.try_pass():instruction="The boots are yours."
		else:
			instruction="Roll into open space so Mint can pass you the boots."
			assist_marker=clear_handoff_point(coral)-Vector2(0,22);assist_icon="boot"
			assist_hint="Roll to the glowing boots marker so there is room to stand."
		return
	# Mint carries the boots over; she is booted, so she can reach Coral.
	instruction="Mint is bringing you the boots. Wait where you are."
	var goal=coral.position
	if coral.grounded():
		if challenge() and mint.grounded() and absf(mint.position.y-coral.position.y)>80 and absf(mint.position.y-coral.position.y)<=175:
			var support=navigator.stand_surface(mint)
			if support!=Rect2():goal=Vector2(clampf(coral.position.x,support.position.x+16,support.end.x-16),mint.position.y)
			goal=delivery_landing(mint,coral,goal)
		else:goal+=Vector2(40.0 if mint.position.x>goal.x else -40.0,0)
		air_goal=goal
		var carry={"owner":BOT,"key":-1,"kind":"walk","intent":"delivery","point":[goal.x,goal.y]}
		air_task=carry
		drive_task(mint,carry,app.get_physics_process_delta_time())

## Player steps are judged by their purpose, not an exact pixel.
func skip_satisfied():
	# A collected seed is durable proof, wherever the player has moved since.
	# Reconcile the finished leg before interpreting any recorded waypoints.
	var frontier=phase
	for cursor in range(phase,plan.size()):
		var job=plan[cursor]
		if job.kind=="cross" and job.has("link") and (int(app.world.link_states[int(job.link)])&2)==0:break
		if int(job.key)>=0:
			if not app.collected_keys.has(int(job.key)):break
			if int(job.owner)==BOT:
				# Mint must finish her footing and disembark a moving deck. Picking
				# up a pod with the edge of her body is not proof she has landed.
				if not seed_footing_settled(app.actors[BOT],job):break
			frontier=cursor+1
	if frontier>phase:set_phase(frontier)
	var guard=0
	while phase<plan.size() and guard<32:
		guard+=1
		var task=plan[phase]
		if int(task.owner)!=PLAYER or task.kind=="gate":return
		if player_reached(app.actors[PLAYER],task,Vector2(task.point[0],task.point[1])):
			last_player_stop=app.actors[PLAYER].position;advance();continue
		var handoff=handoff_index()
		if handoff>=0 and manual_handoff_phase>=phase and manual_handoff_phase<handoff and app.boots_owner==BOT and boots_needed(plan[handoff])==BOT:
			set_phase(handoff);return
		var done=false
		# Accept any later consecutive player waypoint the player already reached.
		var j=phase
		var furthest=-1
		while j<plan.size() and int(plan[j].owner)==PLAYER and plan[j].kind!="gate":
			# A toy job (push, throw, bell) must really happen before later stops count.
			if plan[j].kind in ["push","stomp","ring","hold","hold_exit","cross"]:
				if player_reached(app.actors[PLAYER],plan[j],Vector2(plan[j].point[0],plan[j].point[1])):furthest=j;j+=1;continue
				break
			if int(plan[j].key)>=0 and not app.collected_keys.has(int(plan[j].key)):
				if player_reached(app.actors[PLAYER],plan[j],Vector2.ZERO):furthest=j
				break
			if player_reached(app.actors[PLAYER],plan[j],Vector2(plan[j].point[0],plan[j].point[1])):furthest=j
			j+=1
		if furthest>=0:
			last_player_stop=Vector2(plan[furthest].point[0],plan[furthest].point[1])
			phase=furthest+1;step_clock=0.0;done=true
		if not done:return

func player_pad()->Vector2:
	if app.room.switches.size()>PLAYER:return app.room.switches[PLAYER].get_center()
	return last_player_stop

## If Mint stops making progress, she finds her own way to the step's target.
func watch_progress(actor,task:Dictionary,target:Vector2,delta:float):
	if app.screen=="play":recovery.observe(actor,task,target,delta)

func player_reached(actor,task:Dictionary,target:Vector2)->bool:
	if int(task.key)>=0:return app.collected_keys.has(int(task.key))
	if task.kind=="board_ferry":
		return app.world.ferry_body!=null and aboard(actor,Rect2(app.world.ferry_body.position,app.room.ferry.rect.size))
	if task.kind=="hold":
		if is_switch_stop(target):
			for pad in all_pads():
				if pad.get_center().distance_to(target)<35 and app.world.on_pad(actor,pad):return true
			return false
		return landing_reached(actor,target) and app.pass_in_range()
	if task.kind=="home":return actor.grounded() and app.world.in_home(actor)
	if task.kind=="hold_exit":return app.world.on_pad(actor,app.room.switches[int(task.switch)])
	if task.kind=="shelter":return actor.grounded() and actor.position.distance_to(target)<12
	if task.kind=="cross" and task.has("link"):
		return (int(app.world.link_states[int(task.link)])&2)!=0
	if task.kind=="stomp":return navigator.flung(task)
	if task.kind=="ring":return app.world.toys.bloom_state==int(task.state)
	if task.kind=="push":
		var c=app.world.toys.crates[int(task.crate)]
		if c.vy!=0:return false
		# Pushed off an edge: done once it has landed where the plan expects.
		if not challenge() and absf(c.pos.y-target.y)<10 and target.y>actor.position.y+40 and actor.grounded():return true
		return absf(c.pos.x-target.x)<18 and absf(c.pos.y-target.y)<10
	if task.kind in ["board","ride"]:
		var lift=app.world.lift_body
		if lift==null:return false
		var deck=Rect2(lift.position,app.room.lift.rect.size)
		return actor.grounded() and aboard(actor,deck) and absf(actor.position.y-deck.position.y)<4 and (task.kind=="board" or absf(actor.position.y-target.y)<18)
	if task.kind.begins_with("balance"):
		var lift=app.world.lift_body if target.x<431 else app.world.ferry_body
		if lift==null:return false
		var deck=Rect2(lift.position,app.room.lift.rect.size)
		return actor.grounded() and aboard(actor,deck) and (task.kind=="balance_board" or absf(actor.position.y-target.y)<18)
	if not actor.grounded():return false
	if task.kind in ["walk","roll","land"]:
		if is_switch_stop(target):
			for pad in all_pads():
				if pad.get_center().distance_to(target)<35 and app.world.on_pad(actor,pad):return true
		for seesaw in app.world.toys.seesaws:
			if absf(target.y-seesaw.rect.position.y)>14 or target.x<seesaw.rect.position.x or target.x>seesaw.rect.end.x:continue
			var side=signf(target.x-seesaw.pivot.x)
			if absf(target.x-seesaw.pivot.x)>26:return app.world.toys.end_of(seesaw,actor)==int(side)
	if is_switch_stop(target) and (not app.room.get("expert",false) or task.kind in ["hold","hold_exit"]):
		# Any part of the switch counts.
		for pad in all_pads():
			# Same footprint the door and mechanisms use (40% of the pad width).
			if pad.get_center().distance_to(target)<35 and absf(actor.position.x-pad.get_center().x)<=pad.size.x*0.36 and absf(actor.position.y-pad.get_center().y)<15:return true
	return absf(actor.position.x-target.x)<(12 if challenge() else 34) and absf(actor.position.y-target.y)<20

func aboard(actor,deck:Rect2)->bool:
	return absf(actor.position.y-deck.position.y)<12 and actor.position.x>deck.position.x+8 and actor.position.x<deck.end.x-8

func all_pads()->Array:
	var pads=app.room.switches.duplicate()
	pads.append_array(app.room.lift.get("pads",[]))
	pads.append_array(app.room.ferry.get("pads",[]))
	for link in app.room.links:pads.append(link.pad)
	for flower in app.room.flowers:pads.append_array(flower.pads)
	pads.append_array(app.world.seals.all_pads())
	return pads

func is_switch_stop(point:Vector2)->bool:
	return all_pads().any(func(pad):return pad.get_center().distance_to(point+Vector2(0,-30))<40 or pad.get_center().distance_to(point)<35)

func guide_player(actor,task:Dictionary,target:Vector2):
	marker=target
	if int(task.key)>=0 and int(task.key)<app.room.keys.size():marker=app.room.keys[int(task.key)]+Vector2(0,40)
	if task.kind=="wind":
		var entry=app.world.playful.flower_at(actor)
		if not entry.is_empty() and entry.to.distance_to(target)<32:
			instruction="Tap RIDE to take the flower path."
		else:
			for flower in app.room.flowers:
				if flower.b.distance_to(target)<32:marker=flower.a;break
			instruction="Go to the marked flower, then tap RIDE."
	elif task.kind in ["board","ride"]:
		var lift=app.world.lift_body
		if lift!=null:
			var deck=Rect2(lift.position,app.room.lift.rect.size)
			if aboard(actor,deck):
				instruction="Stay on the lift until it reaches the marked landing."
			else:
				marker=Vector2(deck.get_center().x,app.room.lift.rect.position.y)
				instruction="Go to the marked lift shaft and board when the deck comes down."
	elif task.kind in ["ferry","board_ferry"]:
		var ferry=app.world.ferry_body
		if ferry!=null and not aboard(actor,Rect2(ferry.position,app.room.ferry.rect.size)):
			instruction="Board the ferry when it lines up with your bank."
			marker=Vector2(clampf(actor.position.x,app.room.ferry.rect.position.x,app.room.ferry.end_x+app.room.ferry.rect.size.x),app.room.ferry.rect.position.y)
		else:instruction="Stay aboard until the ferry reaches the marked bank."
	elif task.kind=="cross":
		instruction="Walk across the wooden deck to the marked bank."
	elif task.kind=="home":
		instruction="Meet Mint at the open door."
	elif task.kind=="bounce":
		var via=Vector2(task.via[0],task.via[1])
		if actor.position.y>target.y+40:
			marker=via
			instruction="Stand on the purple cap and tap JUMP to bounce up."
		else:instruction="Land on the marked ledge."
	elif task.kind=="hop":
		marker=Vector2(task.via[0],task.via[1]) if actor.position.y>target.y+30 else target
		instruction="Jump from the clear edge onto the branch."
	elif task.kind=="stomp":
		if actor.shows_boots:instruction="Stand on the marked seesaw end and JUMP to fling Mint!"
		else:instruction="Roll off onto the marked seesaw end to fling Mint!"
	elif task.kind=="push":
		instruction="Push the crate to the marker. It's heavy, so lean on it."
	elif task.kind=="ring":
		instruction="Step on the bell to swap the pink and blue blossoms."
	elif task.kind=="launch":
		var nearest=navigator.nearest_spring(actor) if actor.grounded() else Vector2.INF
		if nearest.is_finite():
			marker=nearest
			instruction="Stand on the gold spring and tap JUMP."
		else:
			instruction="Land on the marked ledge."
	elif task.kind=="hold_exit" or is_switch_stop(target):
		instruction="Stand on the marked leaf switch and stay there."
	elif task.kind=="shelter":
		instruction="Roll clear of the falling acorn and wait on the far ledge."
	elif int(task.key)>=0:
		instruction="Grab Coral's seed." if app.room.get("seed_traps",{}).is_empty() else "Pick up Coral's seed when its pod opens."
	elif task.kind=="roll" and target.y>actor.position.y+40:
		instruction="Roll to the marker. Use DROP to fall through a ledge."
	elif task.kind=="roll":
		instruction="Roll to the marked spot."
	elif target.y<actor.position.y-40:
		instruction="Jump up to the marked ledge."
	elif target.y>actor.position.y+40:
		instruction="Move toward the marker. Use DROP on a ledge you can pass through."
	else:
		instruction="Move to the marked spot."

func route_guidance_enabled()->bool:
	return not app.room.get("expert",false)

func draw_marker(canvas:CanvasItem):
	if assist_marker.is_finite():
		var pulse=0.0 if app.progress.reduced_motion else sin(app.elapsed*4)*3
		var at=assist_marker+Vector2(0,-25+pulse)
		canvas.draw_circle(at,28,Color(.98,.96,.84,.85))
		Paint.emoji(canvas,assist_icon,at,40,false)
	if not route_guidance_enabled():return
	if challenge() and step_clock<12:return
	if recover_flash>0:
		var mint=app.actors[BOT]
		for n in range(6):
			var a=n*TAU/6+recover_flash*4
			canvas.draw_circle(mint.position+Vector2(cos(a),sin(a)*0.6)*(30+(0.8-recover_flash)*50)-Vector2(0,40),5,Color(1,0.95,0.7,recover_flash))
	if not marker.is_finite():return
	var bounce=0.0 if app.progress.reduced_motion else sin(app.elapsed*4.0)*3.0
	var at=marker+Vector2(0,-13+bounce)
	var arrow=PackedVector2Array([at+Vector2(-13,-16),at+Vector2(13,-16),at])
	canvas.draw_colored_polygon(arrow,Color("ffe39b"))
	arrow.append(arrow[0])
	canvas.draw_polyline(arrow,Color("735839"),2,true)

func challenge()->bool:
	return bool(app.room.get("challenge_rules",app.level>=60))
