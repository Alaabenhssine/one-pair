extends SceneTree
var app
var passed=0
var failed=0
func _initialize():call_deferred("run")
func check(ok:bool,message:String):
	if ok:passed+=1
	else:failed+=1
	print("PASS " if ok else "FAIL ",message)
func place(a:Vector2,b:Vector2):
	app.set_physics_process(false)
	for id in range(2):app.actors[id].position=a if id==0 else b;app.actors[id].velocity=Vector2.ZERO;app.actors[id].reset_physics_interpolation()
	for frame in range(4):
		for actor in app.actors:actor.velocity.y=30;actor.step(1.0/120.0)
		await physics_frame
	app.set_physics_process(true)
func run():
	if DisplayServer.get_name()=="headless":Engine.physics_ticks_per_second=960;Engine.time_scale=8;Engine.max_physics_steps_per_frame=16
	app=load("res://main.tscn").instantiate();app.test_mode=true;root.add_child(app);app.set_process_input(false);app.progress.completed=range(120)
	for index in [18,23]:
		app.set_physics_process(false);app.start_bot_room(index)
		var spec=app.room.lift;var body=spec.rect;var destination=Rect2()
		for rect in app.room.surfaces:
			if absf(rect.position.y-float(spec.top))<18 and maxf(rect.position.x-body.end.x,body.position.x-rect.end.x)<40 and rect.size.x>100:destination=rect;break
		check(destination.has_area(),"Room %d has an actual lift exit bank"%(index+1))
		if not destination.has_area():continue
		var target=app.bot.navigator.transports.exit_point(destination,body)
		app.set_boots_owner(1,false);app.transfer_left=0
		app.bot.plan=[{"owner":0,"key":-1,"kind":"walk","point":[target.x,target.y],"boots":1}];app.bot.phase=0
		var player=app.room.coral
		if spec.get("mode","")=="partner":player=spec.pads[0].get_center()
		await place(Vector2(body.get_center().x,body.position.y),player)
		var path=app.bot.recovery.plan(app.actors[0],target)
		check(path.any(func(leg):return leg.kind=="lift_route"),"Room %d recovery discovers the real lift without an authored ride instruction"%(index+1))
		app.bot.recovery.start(app.actors[0],app.bot.current_step(),target)
		for frame in range(2500):
			if app.screen!="play" or app.bot.phase>0:break
			if "--trace" in OS.get_cmdline_user_args() and frame%120==0:print("RIDE ",index+1," ",frame," actor ",app.actors[0].position," deck ",app.world.lift_position," target ",target," phase ",app.bot.phase," route ",app.bot.recovery.path," reason ",app.bot.recovery.reason)
			await physics_frame
		check(app.bot.phase>0 and absf(app.actors[0].position.y-target.y)<18,"Room %d barefoot Mint rides and disembarks on the real bank"%(index+1))
		check(app.boots_owner==1 and app.bot.navigator.transports.rides_started>0,"Room %d uses platform motion rather than borrowing the player's boots"%(index+1))
	app.set_physics_process(false);app.start_bot_room(80);app.bot=null
	var returned=app.room.lift.rect
	app.set_boots_owner(0,false);app.world.lift_direction=1
	await place(Vector2(returned.get_center().x,returned.position.y),app.room.lift.pads[0].get_center())
	check(app.world.platform_riders(Rect2(app.world.lift_body.position,returned.size)).has(0),"A returned lift accepts its next passenger despite its old downward direction")
	for frame in range(60):await physics_frame
	check(app.actors[0].position.y<returned.position.y-50,"The next passenger actually rises from the boarding bank")
	app.set_physics_process(false);app.start_bot_room(23);app.bot=null
	var top=float(app.room.lift.top)
	# Isolated shared-bank geometry: a real solid bank overlaps the lift exit.
	# It exercises station contact semantics without altering campaign rooms.
	var shared_bank=Rect2(600,top,190,46);app.room.surfaces.append(shared_bank)
	var bank_body=app.make_solid(shared_bank);bank_body.get_child(0).one_way_collision=true;bank_body.get_child(0).one_way_collision_margin=10
	app.world.lift_position=top;app.world.lift_body.position.y=top;app.world.lift_phase=PI;app.world.lift_direction=1
	await place(Vector2(675,top),Vector2(100,1400))
	var bank_pose=app.actors[0].position
	var riders=app.world.platform_riders(Rect2(app.world.lift_body.position,app.room.lift.rect.size))
	check(not riders.has(0),"The shared-bank fixture is not mistaken for a departing lift")
	for frame in range(120):await physics_frame
	check(absf(app.actors[0].position.y-bank_pose.y)<3,"Mint stays on the upper bank when the lift descends")
	print("RESULT ",passed,"/",passed+failed," companion transport checks")
	quit(0 if failed==0 else 1)
