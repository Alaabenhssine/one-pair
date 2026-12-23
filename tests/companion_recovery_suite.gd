extends SceneTree
var app
var passed=0
var failed=0
func _initialize():call_deferred("run")
func check(ok:bool,text:String):
	if ok:passed+=1
	else:failed+=1
	print("PASS " if ok else "FAIL ",text)
func setup_room(high=false):
	app.set_physics_process(false)
	app.start_bot_room(10);app.collected_keys={0:0,1:1,2:0,3:1} if high else {0:0,1:1};app.bot.phase=14 if high else 6
	app.set_boots_owner(0,false);app.transfer_left=0
	for i in range(2):
		app.actors[i].position=Vector2(250,1250) if i==0 else Vector2(630,800) if high else Vector2(310,1100)
		app.actors[i].velocity=Vector2.ZERO;app.actors[i].reset_physics_interpolation()
	for frame in range(4):
		for actor in app.actors:actor.motor=0;actor.velocity.y=30;actor.step(1.0/120.0)
		await physics_frame
	app.set_physics_process(true)
func run():
	if DisplayServer.get_name()=="headless":Engine.physics_ticks_per_second=960;Engine.time_scale=8;Engine.max_physics_steps_per_frame=16
	app=load("res://main.tscn").instantiate();app.test_mode=true;root.add_child(app);app.set_process_input(false);app.progress.completed=range(120)
	await setup_room(true)
	var path=app.bot.recovery.plan(app.actors[0],Vector2(470,650))
	check(path.size()>=2,"A missed climb gets an intermediate foothold rather than another impossible direct jump")
	# Fault injection: the task is four landings above the actual body. No
	# intervening route waypoints are supplied to the shipping companion.
	app.bot.plan=[{"owner":0,"key":-1,"boots":0,"kind":"walk","point":[470,650]}];app.bot.phase=0
	for frame in range(2400):
		if app.bot.phase>0 or app.screen!="play":break
		if "--trace" in OS.get_cmdline_user_args() and frame%120==0:print("REC ",frame," phase ",app.bot.phase," pos ",app.actors[0].position," v ",app.actors[0].velocity," stall ",app.bot.recovery.stalled," replan ",app.bot.recovery.replans," springs ",app.room.springs)
		await physics_frame
	check(app.bot.phase>0 and app.actors[0].grounded() and absf(app.actors[0].position.y-650)<20,"Mint climbs four landings without intervening waypoints, using movement inputs")
	check(app.bot.recovery.replans>0,"The stalled attempt actually used live replanning")
	await setup_room(true)
	app.bot.player_pass()
	check(app.boots_owner==0 and app.bot.call_until>app.run_seconds,"A distant boot request starts a meeting without teleporting the pair")
	for frame in range(1800):
		if app.boots_owner==1 or app.screen!="play":break
		await physics_frame
	check(app.boots_owner==1 and app.pass_in_range(),"Mint brings the boots across several landings and exchanges them nearby")
	await setup_room(true)
	app.set_boots_owner(1,false);app.transfer_left=0;app.bot.player_pass()
	for frame in range(360):await physics_frame
	check(app.boots_owner==1 and app.actors[0].position.y>1150,"A barefoot call cannot steal the player's boots or fake a climb")
	check(app.bot.assist_marker.is_finite() and app.bot.assist_hint.contains("cannot jump"),"An impossible barefoot meeting shows what the player needs to do")
	await setup_room()
	app.bot.phase=5
	var swapped=false
	for frame in range(600):
		if not swapped and not app.actors[0].grounded() and app.actors[0].velocity.y< -100 and app.pass_in_range():
			app.bot.player_pass();swapped=true
		if swapped and app.actors[0].grounded():break
		await physics_frame
	check(swapped and app.boots_owner==1,"The human can take the pair during Mint's jump")
	check(app.actors[0].grounded() and app.actors[0].position.y<1130,"Mint keeps steering to a real landing after losing the boots in mid-air")
	app.bot.player_pass()
	for frame in range(1600):
		if app.collected_keys.has(2) or app.screen!="play":break
		await physics_frame
	check(app.collected_keys.has(2),"Returning the boots resumes the interrupted job instead of stranding Mint")
	app.start_bot_room(10)
	app.bot.manual_mint_at=app.run_seconds;app.bot.manual_mint_work=false
	check(app.bot.manual_return_blocked(),"A deliberate gift is protected during its animation")
	app.run_seconds+=2.1
	check(not app.bot.manual_return_blocked(),"An unused gift cannot deadlock the next player turn indefinitely")
	# Isolated transport fixture on real Room 11 footholds. This exercises
	# the game's powered-ride implementation; campaign layouts are unchanged.
	await setup_room()
	app.set_boots_owner(1,false);app.transfer_left=0
	var ride={"a":Vector2(250,1250),"b":Vector2(470,650),"pads":[Rect2(276,1094,68,12)]}
	app.room.flowers.append(ride);app.world.playful.flower_power.append(0)
	app.bot.plan=[{"owner":0,"key":-1,"boots":1,"kind":"roll","point":[470,650]}];app.bot.phase=0
	var flight_seen=false
	for frame in range(2400):
		flight_seen=flight_seen or app.actors[0].windborne
		if app.bot.phase>0 or app.screen!="play":break
		await physics_frame
	check(app.bot.phase>0 and app.actors[0].position.distance_to(ride.b)<25,"A barefoot companion can replan through a powered flower and land on its far bank")
	check(app.boots_owner==1 and app.bot.recovery.replans>0 and flight_seen,"Transport recovery uses the real flight system without taking the player's boots")
	print("RESULT ",passed,"/",passed+failed," live companion recovery checks")
	quit(0 if failed==0 else 1)
