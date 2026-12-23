extends SceneTree
## Perturb actual end-of-room states: either friend has fallen one landing
## below home, while the old role assigns the boots to the other friend.
const Navigator=preload("res://scripts/campaign_navigator.gd")
var app
var total=0
var passed=0
func _initialize():call_deferred("run")
func lower_landing(target:Vector2)->Rect2:
	var best=Rect2();var cost=INF
	for rect in app.room.surfaces:
		var gap=rect.position.y-target.y
		if gap<70 or gap>175 or rect.position.y>1300 or rect.size.x<110:continue
		var x=clampf(target.x,rect.position.x+30,rect.end.x-30)
		var score=absf(x-target.x)+gap
		if score<cost:best=rect;cost=score
	return best
func fixture(index:int,phase:int,owner:int,lower:Rect2,target:Vector2):
	app.set_physics_process(false);app.start_bot_room(index);app.bot.phase=phase
	for key in range(app.room.keys.size()):app.collected_keys[key]=app.room.key_owners[key]
	app.world.apply_links(app.world.link_states.map(func(_v):return 3));app.gate_open=true;app.gate_visual=1
	app.set_boots_owner(1-owner,false);app.transfer_left=0
	var x=clampf(target.x,lower.position.x+32,lower.end.x-32)
	for offset in [0,-40,40,-80,80,-120,120,-160,160,-200,200,-240,240,-280,280,-320,320]:
		var candidate=clampf(x+offset,lower.position.x+22,lower.end.x-22)
		app.actors[owner].position=Vector2(candidate,lower.position.y)
		if app.standing_fits(app.actors[owner]):x=candidate;break
	app.actors[owner].position=Vector2(x,lower.position.y)
	app.actors[1-owner].position=Vector2(x,lower.position.y) if owner==0 else target
	for actor in app.actors:actor.velocity=Vector2.ZERO;actor.reset_physics_interpolation()
	for frame in range(4):
		for actor in app.actors:actor.motor=0;actor.velocity.y=30;actor.step(1.0/120.0)
		await physics_frame
	app.set_physics_process(true)
func run():
	if DisplayServer.get_name()=="headless":Engine.physics_ticks_per_second=960;Engine.time_scale=8;Engine.max_physics_steps_per_frame=16
	app=load("res://main.tscn").instantiate();app.test_mode=true;root.add_child(app);app.set_process_input(false);app.progress.completed=range(120)
	var first=0;var last=120
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--from="):first=int(arg.trim_prefix("--from="))-1
		if arg.begins_with("--to="):last=int(arg.trim_prefix("--to="))
	for index in range(first,last):
		app.set_physics_process(false);app.start_bot_room(index)
		var cases=[]
		for phase in range(app.bot.plan.size()):
			var task=app.bot.plan[phase]
			if task.kind!="home" or int(task.get("boots",-1))!=1-int(task.owner):continue
			var target=Vector2(task.point[0],task.point[1]);var lower=lower_landing(target)
			if lower.has_area():cases.append({"phase":phase,"owner":int(task.owner),"lower":lower,"target":target})
		for scenario in cases:
			await fixture(index,scenario.phase,scenario.owner,scenario.lower,scenario.target)
			var owner=int(scenario.owner);var navigator=Navigator.new(app);var borrowed=app.bot.boots_needed(app.bot.current_step())==owner
			var alternate=not app.bot.recovery.plan(app.actors[owner],scenario.target).is_empty()
			if owner==0 and borrowed:app.pass_requested=true
			var reached=false;var returned=false
			var human_path=[]
			if "--trace" in OS.get_cmdline_user_args():print("FIXTURE ",index+1," ",app.actors[owner].position," height ",app.actors[owner].standing_height," footing ",app.bot.recovery.footholds(app.actors[owner])," clear ",app.bot.clear_handoff_point(app.actors[owner]))
			for frame in range(1800):
				if app.screen!="play":break
				var actor=app.actors[owner]
				if actor.grounded() and absf(actor.position.y-scenario.target.y)<20:reached=true
				if reached and (owner==1 or app.boots_owner==1):returned=true;break
				if owner==1:
					while not human_path.is_empty() and app.bot.recovery.reached(actor,human_path[0]):human_path.pop_front()
					if human_path.is_empty() and frame%60==0:human_path=app.bot.recovery.plan(actor,scenario.target)
					if "--trace" in OS.get_cmdline_user_args() and frame%120==0:print("HUMAN ",frame," boots ",app.boots_owner," pos ",actor.position," path ",human_path," botgoal ",app.bot.delivery_goal)
					if "--trace" in OS.get_cmdline_user_args() and frame==60:
						var nodes=app.bot.recovery.footholds(actor)
						print("NODES ",nodes," body ",actor.body_height," pos ",actor.position)
						for source in nodes:
							if absf(source.position.y-actor.position.y)>20 or actor.position.x<source.position.x or actor.position.x>source.end.x:continue
							for dest in nodes:
								if absf(dest.position.y-scenario.target.y)<20:print("EDGE ",source," to ",dest," = ",app.bot.recovery.edge(actor,source,dest)," obstacles ",app.bot.recovery.obstacles())
					if app.boots_owner!=1 and human_path.is_empty():app.key_direction=0;await physics_frame;continue
					var goal=human_path[0] if not human_path.is_empty() else {"owner":1,"key":-1,"kind":"home","point":[scenario.target.x,scenario.target.y]}
					navigator.begin_frame();navigator.drive(actor,goal);navigator.finish_frame()
					app.key_direction=navigator.direction_input;app.jump_requested=navigator.jump_requested;app.drop_requested=navigator.drop_requested
				await physics_frame
			total+=1
			var ok=(borrowed or alternate) and reached and returned
			if ok:passed+=1
			print("FINAL_LANDING ",JSON.stringify({"room":index+1,"actor":owner,"passed":ok,"requested_own_pair":borrowed,"reached":reached,"returned":returned,"screen":app.screen,"phase":app.bot.phase,"boots":app.boots_owner,"positions":app.actors.map(func(a):return str(a.position))}))
	print("RESULT ",passed,"/",total," actual campaign final-landing perturbations")
	quit(0 if passed==total else 1)
