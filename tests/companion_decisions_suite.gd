extends SceneTree
## Player interruptions and missing cooperation, rather than ideal route input.
const Navigator=preload("res://scripts/campaign_navigator.gd")
var app
var passed=0
var failed=0
func _initialize():call_deferred("run")
func check(ok:bool,message:String):
	if ok:passed+=1
	else:failed+=1
	print("PASS " if ok else "FAIL ",message)
func settle(a:Vector2,b:Vector2):
	app.set_physics_process(false)
	for id in range(2):
		app.actors[id].position=a if id==0 else b;app.actors[id].velocity=Vector2.ZERO;app.actors[id].reset_physics_interpolation()
	for frame in range(4):
		for actor in app.actors:actor.motor=0;actor.velocity.y=30;actor.step(1.0/120.0)
		await physics_frame
	app.set_physics_process(true)
func past_seeds(phase:int):
	for i in range(phase):
		var task=app.bot.plan[i]
		if int(task.key)>=0:app.collected_keys[int(task.key)]=int(task.owner)
func floor_near(point:Vector2)->Rect2:
	for rect in app.room.surfaces+[Rect2(0,1400,863,65)]:
		if absf(rect.position.y-point.y)<15 and point.x>=rect.position.x and point.x<=rect.end.x:return rect
	return Rect2()
func displaced_pad(pad:Rect2)->Vector2:
	var rect=floor_near(pad.get_center())
	if not rect.has_area() or rect.size.x<160:return Vector2.INF
	for direction in [1,-1]:
		var x=clampf(pad.get_center().x+direction*85,rect.position.x+26,rect.end.x-26)
		if absf(x-pad.get_center().x)>pad.size.x*.5+10:return Vector2(x,rect.position.y)
	return Vector2.INF
func run():
	if DisplayServer.get_name()=="headless":Engine.physics_ticks_per_second=960;Engine.time_scale=8;Engine.max_physics_steps_per_frame=16
	app=load("res://main.tscn").instantiate();app.test_mode=true;root.add_child(app);app.set_process_input(false);app.progress.completed=range(120)
	app.start_bot_room(11);app.bot.phase=2;app.collected_keys={0:1};app.set_boots_owner(0,false)
	await settle(Vector2(552,1400),Vector2(700,1400))
	var jumps=0;var was_up=false
	for frame in range(360):
		var up=app.actors[0].velocity.y< -300
		if up and not was_up:jumps+=1
		was_up=up;await physics_frame
	check(jumps==0,"Mint does not repeatedly stomp a seesaw whose other end is empty")
	check(app.bot.assist_marker.is_finite(),"The missing seesaw partner gets an actual readiness marker")
	var human=Navigator.new(app);var launched=false
	for frame in range(900):
		if app.screen!="play":break
		if app.actors[1].windborne:launched=true;app.key_direction=app.world.playful.steer_input(app.actors[1])
		elif app.actors[1].position.y<1200:app.key_direction=0;break
		else:
			human.begin_frame();human.walk(app.actors[1],Vector2(388,1400));app.key_direction=human.direction_input
		await physics_frame
	check(launched,"Mint launches the partner once the real opposite end is occupied")
	app.set_physics_process(false);app.start_bot_room(11);app.bot.phase=9;app.collected_keys={0:1,1:1,2:0};app.set_boots_owner(0,false)
	await settle(Vector2(265,1030),Vector2(140,1030))
	for frame in range(420):await physics_frame
	check(app.actors[0].position.x>480 and absf(app.actors[0].position.y-1030)<20,"Mint prepares the next useful landing while the player is still travelling")
	app.set_physics_process(false);app.start_bot_room(11);app.bot.phase=18;app.collected_keys={0:1,1:1,2:0,3:0};app.set_boots_owner(1,false)
	await settle(Vector2(650,610),Vector2(790,610))
	for frame in range(360):
		if app.screen!="play" or app.collected_keys.has(4):break
		await physics_frame
	check(app.collected_keys.has(4),"Mint helps the pod where the player actually arrived without demanding the old lower waypoints")
	var bridge={};var lift={}
	for index in range(120):
		app.set_physics_process(false);app.start_bot_room(index)
		for phase in range(app.bot.plan.size()):
			var task=app.bot.plan[phase]
			if bridge.is_empty() and task.kind=="cross" and task.has("link"):
				var link=app.room.links[int(task.link)];var away=displaced_pad(link.pad)
				if away.is_finite() and link.pad.get_center().y<1300:bridge={"room":index,"phase":phase,"away":away}
			if lift.is_empty() and task.kind=="ride" and app.room.lift.get("mode","")=="partner":
				for pad in app.room.lift.pads:
					var away=displaced_pad(pad)
					if away.is_finite() and pad.get_center().y<1300:lift={"room":index,"phase":phase,"away":away}
		if not bridge.is_empty() and not lift.is_empty():break
	check(not bridge.is_empty(),"An actual campaign bridge interruption fixture is available")
	if not bridge.is_empty():
		app.start_bot_room(bridge.room);app.bot.phase=bridge.phase;past_seeds(bridge.phase)
		var task=app.bot.current_step();app.set_boots_owner(int(task.boots),false);app.transfer_left=0
		var link=app.room.links[int(task.link)];var right=link.goal.get_center().x>link.rect.get_center().x
		for i in range(int(task.link)):app.world.link_states[i]=3
		await settle(bridge.away,Vector2(link.rect.position.x-32 if right else link.rect.end.x+32,link.rect.position.y))
		var called=false;var protected=true;var pause_frames=0
		for frame in range(1500):
			if app.screen!="play" or (int(app.world.link_states[int(task.link)])&2)>0:break
			if not called and absf(app.actors[1].position.x-link.rect.get_center().x)<24 and app.pass_distance()>app.PASS_RANGE:
				app.bot.player_pass();called=true
			if called and pause_frames<90:
				pause_frames+=1;app.key_direction=0
				protected=protected and app.world.on_pad(app.actors[0],link.pad)
				await physics_frame;continue
			human.begin_frame();human.drive(app.actors[1],task);app.key_direction=human.direction_input if app.world.link_bodies[int(task.link)].collision_layer!=0 else 0
			await physics_frame
		check((int(app.world.link_states[int(task.link)])&2)>0,"Mint restores a displaced bridge switch and the partner crosses without a restart")
		check(called and protected,"A distant boot call cannot pull Mint off the switch while the player is still crossing")
		for frame in range(4):await physics_frame
		check(app.bot.phase>int(bridge.phase),"A real crossing by the human satisfies the old bot crossing job")
	check(not lift.is_empty(),"An actual campaign partner-lift interruption fixture is available")
	if not lift.is_empty():
		app.start_bot_room(lift.room);app.bot.phase=lift.phase;past_seeds(lift.phase)
		var task=app.bot.current_step();app.set_boots_owner(int(task.boots),false);app.transfer_left=0
		var rect=app.room.lift.rect
		await settle(lift.away,Vector2(rect.get_center().x,rect.position.y))
		for frame in range(1500):
			if app.screen!="play" or app.actors[1].position.y<float(task.point[1])+18:break
			await physics_frame
		check(app.actors[1].position.y<float(task.point[1])+18,"Mint restores lift power after leaving its switch")
	app.set_physics_process(false);app.start_bot_room(105);app.bot.phase=20;past_seeds(20);app.set_boots_owner(0,false)
	await settle(Vector2(411,800),Vector2(650,800))
	var available=true;var met=false
	for frame in range(180):
		if app.bot.phase>20:met=app.pass_in_range();break
		available=available and app.actors[0].position.x>370 and absf(app.actors[0].position.y-800)<18
		await physics_frame
	check(available and met,"Mint stays on the meeting landing and only departs after reaching the actual partner")
	app.set_physics_process(false);app.start_bot_room(115);app.bot.phase=19;past_seeds(19);app.set_boots_owner(1,false)
	await settle(Vector2(665,780),Vector2(667,780))
	app.world.lift_riders=[1]
	check(app.bot.policy.choose_operator(app.bot.current_step()).is_empty(),"Standing on a solid bank above a docked lift is not mistaken for asking Mint to operate it")
	check(app.bot.policy.choose_operator({"owner":1,"kind":"home","point":[411,500]}).get("id","")=="lift","An unfinished upward job on that boarding bank asks Mint for real lift help")
	print("RESULT ",passed,"/",passed+failed," companion decision checks")
	quit(0 if failed==0 else 1)
