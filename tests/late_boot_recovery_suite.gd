extends SceneTree
const Navigator=preload("res://scripts/campaign_navigator.gd")
var app
var passed=0
var failed=0
func _initialize():call_deferred("run")
func check(ok:bool,message:String):
	if ok:passed+=1
	else:failed+=1
	print("PASS " if ok else "FAIL ",message)
func setup_recorded_stall():
	app.set_physics_process(false);app.start_bot_room(11)
	app.collected_keys={0:1,1:1,2:0,3:0,4:1,5:0};app.bot.phase=24
	app.set_boots_owner(1,false);app.transfer_left=0
	app.actors[0].position=Vector2(632.7623,610);app.actors[1].position=Vector2(741.9675,610)
	for actor in app.actors:actor.velocity=Vector2.ZERO;actor.reset_physics_interpolation()
	for frame in range(4):
		for actor in app.actors:actor.velocity.y=30;actor.step(1.0/120.0)
		await physics_frame
	app.set_physics_process(true)
func run():
	if DisplayServer.get_name()=="headless":Engine.physics_ticks_per_second=960;Engine.time_scale=8;Engine.max_physics_steps_per_frame=16
	app=load("res://main.tscn").instantiate();app.test_mode=true;root.add_child(app);app.set_process_input(false);app.progress.completed=range(120)
	await setup_recorded_stall()
	check(app.bot.boots_needed(app.bot.current_step())==0,"Recorded Room 12: Mint asks for climbing boots despite the old final role")
	app.pass_requested=true
	var climbed=false;var returned=false;var stranded_again=false
	for frame in range(1800):
		if app.screen!="play":break
		if app.actors[0].grounded() and absf(app.actors[0].position.y-450)<20:climbed=true
		if climbed and app.boots_owner==1:returned=true;break
		await physics_frame
	check(climbed,"A deliberate gift lets Mint climb to the actual final landing")
	check(returned and app.actors[0].position.y<470,"Mint returns the pair nearby without abandoning the landing it just earned")
	var navigator=Navigator.new(app)
	for frame in range(1500):
		if app.screen!="play":break
		navigator.begin_frame();navigator.drive(app.actors[1],{"owner":1,"boots":1,"key":-1,"kind":"home","point":[590,450]});navigator.finish_frame()
		app.key_direction=navigator.direction_input;app.jump_requested=navigator.jump_requested;app.drop_requested=navigator.drop_requested
		if climbed and app.actors[0].grounded() and app.actors[0].position.y>500:stranded_again=true
		await physics_frame
	check(app.screen in ["reunion","clear"],"The actual player's recorded all-seeds stall reaches room completion")
	check(not stranded_again,"The final exchange does not send Mint back down after the player climbs")
	# Mid-room variant: the helper has lost height below a required leaf.
	# Borrow for travel, then honour the actual barefoot plate requirement.
	app.set_physics_process(false);app.start_bot_room(11);app.bot.phase=20
	app.collected_keys={0:1,1:1,2:0,3:0};app.set_boots_owner(1,false);app.transfer_left=0
	app.actors[0].position=Vector2(600,860);app.actors[1].position=Vector2(672,700)
	for actor in app.actors:actor.velocity=Vector2.ZERO;actor.reset_physics_interpolation()
	for frame in range(4):
		for actor in app.actors:actor.velocity.y=30;actor.step(1.0/120.0)
		await physics_frame
	check(app.bot.boots_needed(app.bot.current_step())==0,"A stranded plate helper asks to borrow boots before the player's pod job")
	app.set_physics_process(true);app.pass_requested=true
	for frame in range(1800):
		if app.screen!="play" or (app.boots_owner==1 and app.world.seals.held(4)):break
		await physics_frame
	check(app.boots_owner==1 and app.world.seals.held(4),"Mint climbs back, returns the pair, and holds the real barefoot leaf")
	check(not app.actors[0].shows_boots,"Borrowing for travel never bypasses the plate's barefoot rule")
	for frame in range(1500):
		if app.screen!="play" or app.collected_keys.has(4):break
		navigator.begin_frame();navigator.drive(app.actors[1],{"owner":1,"boots":1,"key":4,"kind":"walk","point":[790,610]});navigator.finish_frame()
		app.key_direction=navigator.direction_input;app.jump_requested=navigator.jump_requested
		await physics_frame
	check(app.collected_keys.has(4),"The recovered helper allows the actual powered pod to be collected")
	await setup_recorded_stall();app.bot.phase=app.bot.plan.size();app.gate_open=true;app.gate_visual=1
	check(not app.bot.current_step().is_empty(),"An exhausted route rechecks the actual bodies instead of abandoning a missing friend")
	app.pass_requested=true
	var rejoined=false
	for frame in range(2200):
		if app.screen!="play":break
		if app.actors[0].grounded() and app.actors[0].position.y<470:rejoined=true
		if rejoined and app.boots_owner==1:break
		await physics_frame
	check(rejoined and app.boots_owner==1,"A call after the old home step can still recover Mint and return the pair")
	for frame in range(1500):
		if app.screen!="play":break
		navigator.begin_frame();navigator.drive(app.actors[1],{"owner":1,"key":-1,"kind":"home","point":[590,450]});navigator.finish_frame()
		app.key_direction=navigator.direction_input;app.jump_requested=navigator.jump_requested
		await physics_frame
	check(app.screen in ["reunion","clear"],"Both friends finish after invalidating a previously completed route")
	print("RESULT ",passed,"/",passed+failed," recorded final-climb checks")
	quit(0 if failed==0 else 1)
