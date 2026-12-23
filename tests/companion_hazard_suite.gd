extends SceneTree
## A deliberately blocked path on Room 1's real floor. Movement and hazard
## contact remain live; the added thorn bed is a test fixture, not a room edit.
var app
var passed=0
var failed=0
func _initialize():call_deferred("run")
func check(ok:bool,message:String):
	if ok:passed+=1
	else:failed+=1
	print("PASS " if ok else "FAIL ",message)
func setup(boots:int):
	app.set_physics_process(false);app.start_bot_room(0)
	app.bot.plan=[{"owner":0,"key":-1,"kind":"walk","point":[390,1400],"boots":1 if boots==1 else 0}];app.bot.phase=0
	app.set_boots_owner(boots,false);app.transfer_left=0
	app.world.hazards.thorn_beds.append(Rect2(225,1372,60,32));app.world.hazards.static_bed_count=app.world.hazards.thorn_beds.size()
	for id in range(2):
		app.actors[id].position=Vector2(100 if id==0 else 40,1400);app.actors[id].velocity=Vector2.ZERO;app.actors[id].reset_physics_interpolation()
	for frame in range(4):
		for actor in app.actors:actor.velocity.y=30;actor.step(1.0/120.0)
		await physics_frame
	app.set_physics_process(true)
func run():
	if DisplayServer.get_name()=="headless":Engine.physics_ticks_per_second=960;Engine.time_scale=8;Engine.max_physics_steps_per_frame=16
	app=load("res://main.tscn").instantiate();app.test_mode=true;root.add_child(app);app.set_process_input(false)
	await setup(0)
	if "--trace" in OS.get_cmdline_user_args():
		print("FLOORS ",app.bot.recovery.footholds(app.actors[0])," solids ",app.bot.recovery.obstacles()," size ",app.actors[0].half_width," speed ",app.Friend.WALK_SPEED*app.actors[0].unit*app.actors[0].pace)
	check(app.bot.navigator.thorn_between(app.actors[0],Vector2(390,1400)),"Mint notices the permanent thorns instead of waiting for them to switch off")
	var jumped=false
	for frame in range(1500):
		jumped=jumped or app.actors[0].velocity.y< -300
		if "--trace" in OS.get_cmdline_user_args() and frame%30==0:print("THORN ",frame," ",app.actors[0].position," ",app.actors[0].velocity," phase ",app.bot.phase," route ",app.bot.recovery.path," state ",app.bot.recovery.reason)
		if app.screen!="play" or app.bot.phase>0:break
		await physics_frame
	check(app.screen=="play" and app.bot.phase>0 and jumped,"Booted Mint replans a real jump over the blocked floor and survives")
	await setup(1)
	for frame in range(180):await physics_frame
	check(app.screen=="play" and app.boots_owner==1 and app.actors[0].position.x<195 and app.bot.assist_icon=="boot","Barefoot Mint asks for a physical handoff instead of rolling into thorns")
	app.pass_requested=true
	for frame in range(1500):
		if "--trace" in OS.get_cmdline_user_args() and frame%120==0:print("GIFT ",frame," ",app.actors[0].position," boots ",app.boots_owner," phase ",app.bot.phase," travel ",app.bot.borrowed_travel," route ",app.bot.recovery.path," hint ",app.bot.assist_hint)
		if app.screen!="play" or app.bot.phase>0:break
		await physics_frame
	check(app.screen=="play" and app.bot.phase>0 and app.boots_owner==0,"Giving Mint the boots resumes the blocked job without a restart")
	print("RESULT ",passed,"/",passed+failed," hazard decision checks")
	quit(0 if failed==0 else 1)
