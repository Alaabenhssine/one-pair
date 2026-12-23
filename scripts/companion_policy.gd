extends RefCounted
## Live teamwork priorities layered over the room's physical mechanism route.
## A human can change the order, become the rider, or take a different landing.
var owner_ref
var bot:
	get:return owner_ref.get_ref()
var app
var prepared=-1
var prepared_task={}
var intent=""
var operator_bridge=-1
var operator_id=""
var operator_pad=Rect2()
var stage_checked_at=-INF
var stage_candidate=-1
var stage_origin=Vector2.INF
var stage_can_reach=false

func _init(owner):owner_ref=weakref(owner);app=owner.app

func reconcile():
	if prepared<0 and stage_candidate>=bot.phase and stage_candidate>=0:
		var staged=bot.plan[stage_candidate];var point=Vector2(staged.point[0],staged.point[1])
		if app.actors[0].grounded() and app.actors[0].position.distance_to(point)<18:prepared=stage_candidate;prepared_task=staged
	# A real crossing by either friend solves a bridge, regardless of the old
	# assignment. Do not ask the other friend to repeat a solved operation.
	if bot.phase<bot.plan.size():
		var task=bot.plan[bot.phase]
		if task.kind=="cross" and task.has("link") and (int(app.world.link_states[int(task.link)])&2)>0:bot.advance()
	if prepared>=bot.phase and not prepared_task.is_empty() and bot.phase<bot.plan.size() and int(bot.plan[bot.phase].owner)==0:
		var valid=true
		for index in range(bot.phase,prepared+1):
			var job=bot.plan[index]
			if int(job.owner)!=0 or int(job.key)>=0 or not job.kind in ["walk","roll","land"]:valid=false;break
		var point=Vector2(prepared_task.point[0],prepared_task.point[1])
		if valid and app.actors[0].grounded() and app.actors[0].position.distance_to(point)<18:
			bot.set_phase(prepared+1);prepared=-1;prepared_task={}
	# If the human is already on the pod's landing, make its actual support
	# job current. Returning to earlier traversal coordinates adds no progress.
	var index=bot.phase
	while index<bot.plan.size():
		var job=bot.plan[index]
		if int(job.owner)!=1:break
		if int(job.key)>=0:
			var point=Vector2(job.point[0],job.point[1])
			if index>bot.phase and app.world.seals.prerequisites(int(job.key)) and bot.landing_reached(app.actors[1],point):
				bot.set_phase(index);bot.last_player_stop=app.actors[1].position
			break
		if not job.kind in ["walk","roll","land","drop","hop"]:break
		index+=1

func on_bridge(actor,rect:Rect2)->bool:
	var crossing_height=absf(actor.position.y-rect.position.y)<18 if actor.grounded() else actor.position.y>rect.position.y-240 and actor.position.y<rect.position.y+30
	return actor.position.x>rect.position.x-8 and actor.position.x<rect.end.x+8 and crossing_height

func on_bank(actor)->bool:
	if not actor.grounded():return false
	for bank in app.room.surfaces:
		if absf(actor.position.y-bank.position.y)<8 and actor.position.x>bank.position.x+8 and actor.position.x<bank.end.x-8:return true
	return false

func defer_call()->bool:
	var mint=app.actors[0];var player=app.actors[1]
	for i in range(app.room.links.size()):
		var link=app.room.links[i]
		if link.kind=="bridge" and (int(app.world.link_states[i])&2)==0 and app.world.on_pad(mint,link.pad) and on_bridge(player,link.rect):
			intent="protect_crossing";bot.assist_hint="Mint is keeping the bridge open until you reach the bank.";return true
	if app.room.lift.get("mode","")=="partner" and app.world.lift_riders.has(1) and absf(app.world.lift_position-float(app.room.lift.top))>18:
		for pad in app.room.lift.pads:
			if app.world.on_pad(mint,pad):intent="protect_ride";bot.assist_hint="Mint will bring the boots after your lift reaches its landing.";return true
	if app.room.ferry.get("mode","")=="partner" and app.world.ferry_riders.has(1):
		for pad in app.room.ferry.get("pads",[]):
			if app.world.on_pad(mint,pad):intent="protect_ride";bot.assist_hint="Step onto the bank first. Mint is holding your carriage.";return true
	return false

func choose_operator(task:Dictionary)->Dictionary:
	var mint=app.actors[0];var player=app.actors[1]
	if operator_bridge>=0:
		var link=app.room.links[operator_bridge]
		if (int(app.world.link_states[operator_bridge])&2)>0:operator_bridge=-1
		else:
			var entry=link.rect.position.x if link.goal.get_center().x>link.rect.get_center().x else link.rect.end.x
			var waiting=player.grounded() and absf(player.position.y-link.rect.position.y)<20 and absf(player.position.x-entry)<125
			if waiting or on_bridge(player,link.rect) or app.world.bridge_crossers[operator_bridge].has(1):
				return {"id":"bridge_%d"%operator_bridge,"pads":[link.pad],"label":"Mint is holding the bridge. Keep going to the far bank."}
			operator_bridge=-1
	for i in range(app.room.links.size()):
		var link=app.room.links[i]
		if link.kind!="bridge" or (int(app.world.link_states[i])&2)>0 or not app.world.link_available(i):continue
		if app.world.on_pad(player,link.pad) or on_bridge(mint,link.rect):continue
		var right=link.goal.get_center().x>link.rect.get_center().x
		var entry=link.rect.position.x if right else link.rect.end.x
		var moving_in=app.key_direction*(1 if right else -1)>.2
		var mint_on_far_bank=mint.position.x>link.rect.end.x+10 if right else mint.position.x<link.rect.position.x-10
		if on_bridge(player,link.rect) or (player.grounded() and absf(player.position.y-link.rect.position.y)<20 and absf(player.position.x-entry)<125 and (moving_in or mint_on_far_bank)):
			operator_bridge=i
			return {"id":"bridge_%d"%i,"pads":[link.pad],"label":"Mint is holding the bridge. Keep going to the far bank."}
	# At an overlapping boarding bank, the player's actual upward job is
	# evidence they need the lift. A completed job on that bank is not.
	var wants_lift=int(task.get("owner",0))==1 and task.get("kind","") in ["home","walk","roll","land"] and float(task.point[1])<player.position.y-35
	if app.room.lift.get("mode","")=="partner" and app.world.lift_riders.has(1) and not app.world.lift_riders.has(0) and (not on_bank(player) or wants_lift):
		return {"id":"lift","pads":app.room.lift.pads,"label":"Mint is powering your lift. Stay aboard until it reaches the landing."}
	if app.room.ferry.get("mode","")=="partner" and app.world.ferry_riders.has(1) and not app.world.ferry_riders.has(0):
		return {"id":"ferry","pads":app.room.ferry.get("pads",[]),"label":"Mint is pulling your carriage. Step onto the bank when it arrives."}
	if int(task.get("owner",0))==1:
		if task.kind in ["board","ride"] and app.room.lift.get("mode","")=="partner":return {"id":"lift","pads":app.room.lift.pads,"label":"Mint is preparing your lift."}
		if task.kind in ["board_ferry","ferry"] and app.room.ferry.get("mode","")=="partner":return {"id":"ferry","pads":app.room.ferry.get("pads",[]),"label":"Mint is preparing your carriage."}
	return {}

func drive_operator(task:Dictionary,delta:float)->bool:
	var job=choose_operator(task)
	if job.is_empty() or job.pads.is_empty():operator_id="";return false
	if operator_id!=job.id:
		operator_id=job.id;operator_pad=job.pads[0]
		for pad in job.pads:
			if pad.get_center().distance_to(app.actors[0].position)<operator_pad.get_center().distance_to(app.actors[0].position):operator_pad=pad
	intent="operate_"+operator_id
	var point=operator_pad.get_center()
	var goal={"owner":0,"key":-1,"kind":"walk","point":[point.x,point.y],"boots":1}
	if bot.needs_climbing_pair(goal) and app.boots_owner!=0:
		bot.request_handoff_hint();return true
	bot.air_goal=point
	bot.air_task=goal
	if not app.world.on_pad(app.actors[0],operator_pad):
		bot.drive_task(app.actors[0],goal,delta)
	else:
		bot.navigator.direction_input=0;bot.manual_mint_work=true
	bot.assist_hint=job.label
	if operator_bridge>=0:
		if not app.world.on_pad(app.actors[0],operator_pad):bot.assist_hint="Mint is reaching the leaf. Wait for the bridge to grow."
		elif app.world.link_bodies[operator_bridge].collision_layer==0:bot.assist_hint="Mint is opening the bridge. Wait for the vines to settle."
	return true

func prepare_ahead(task:Dictionary,delta:float)->bool:
	if int(task.owner)!=1 or int(task.key)>=0 or not task.kind in ["walk","roll","land","drop"]:return false
	if bot.is_switch_stop(Vector2(task.point[0],task.point[1])):return false
	var cursor=bot.phase
	while cursor<bot.plan.size() and int(bot.plan[cursor].owner)==1:
		var job=bot.plan[cursor]
		if int(job.key)>=0 or not job.kind in ["walk","roll","land","drop"]:return false
		cursor+=1
	var candidate=-1
	while cursor<bot.plan.size():
		var job=bot.plan[cursor]
		if int(job.owner)!=0 or int(job.key)>=0 or not job.kind in ["walk","roll","land"]:break
		if bot.boots_needed(job)!=app.boots_owner:break
		candidate=cursor;cursor+=1
	if candidate<0:return false
	var goal=bot.plan[candidate];var point=Vector2(goal.point[0],goal.point[1]);var mint=app.actors[0]
	if candidate!=stage_candidate or mint.position.distance_to(stage_origin)>70 or app.run_seconds-stage_checked_at>2:
		stage_candidate=candidate;stage_origin=mint.position;stage_checked_at=app.run_seconds
		stage_can_reach=bot.landing_reached(mint,point) or not bot.recovery.plan(mint,point).is_empty()
	if not stage_can_reach:return false
	intent="prepare_next_landing";bot.air_goal=point;bot.air_task=goal
	if mint.grounded() and mint.position.distance_to(point)<14:
		prepared=candidate;prepared_task=goal;bot.manual_mint_work=true
		return true
	bot.drive_task(mint,goal,delta)
	return true
