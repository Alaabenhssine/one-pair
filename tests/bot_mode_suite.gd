extends SceneTree

var app
var passed=0
var failures=0

func _initialize():
	call_deferred("run")

func check(ok:bool,message:String):
	if ok:passed+=1
	else:failures+=1
	print("PASS: " if ok else "FAIL: ",message)

func frames(count:int):
	for i in range(count):await physics_frame

func touch(at:Vector2,pressed:bool):
	var input=InputEventScreenTouch.new()
	input.index=1
	input.position=at+app.position
	input.pressed=pressed
	app._input(input)

func run():
	app=load("res://main.tscn").instantiate()
	app.test_mode=true
	root.add_child(app)
	app.set_process_input(false)
	app.coop.endpoint=""
	app.progress.completed=[0]
	app.open_online_room(1)
	var button=app.coop_ui.BOT_ROOM.get_center()
	touch(button,true)
	touch(button,false)
	check(app.screen=="play" and app.bot and app.solo_controlled==1 and app.coop.socket==null,"Play with Bot launches offline and assigns Coral to the player")
	var mint_start:Vector2=app.actors[0].position
	var coral_start:Vector2=app.actors[1].position
	await frames(55)
	check(app.actors[0].position.distance_to(mint_start)>10 and absf(app.actors[1].position.x-coral_start.x)<4,"Mint moves autonomously while Coral waits for player input")
	app.action("swap_control")
	check(app.solo_controlled==1,"Character switching cannot replace the bot")
	var pass_button=preload("res://scripts/temple_hud.gd").CONTROLS.pass.get_center()
	touch(pass_button,true)
	touch(pass_button,false)
	await frames(4)
	# Requests are now free-choice; return to a clean attempt for the normal
	# automatic delivery check, regardless of whether that tap was in range.
	app.start_bot_room(1)
	for i in range(700):
		if app.boots_owner==1:break
		await physics_frame
	check(app.boots_owner==1 and app.pass_distance()<=app.PASS_RANGE+20,"Mint walks over to Coral and hands her the boots up close")
	await frames(45)
	touch(pass_button,true);touch(pass_button,false);await frames(45)
	check(app.boots_owner==0,"A deliberate handoff gives Mint the boots instead of rejecting the player's choice")
	touch(pass_button,true);touch(pass_button,false);await frames(4)
	check(app.boots_owner==1,"PASS also requests the pair back without waiting for the planned turn")
	var position:Vector2=app.actors[1].position
	var left=preload("res://scripts/temple_hud.gd").CONTROLS.left.get_center()
	touch(left,true)
	await frames(23)
	touch(left,false)
	check(app.actors[1].position.x<position.x-9 and app.solo_controlled==1,"Touch input steers only Coral")
	app.action("pause")
	var paused_phase=app.bot.phase
	await frames(40)
	check(app.screen=="pause" and app.bot.phase==paused_phase,"Pausing freezes the bot as well as the player")
	app.action("resume")
	app.fail_room(1,"fall")
	await frames(125)
	check(app.screen=="retry","Bot mode uses the normal knockout and retry flow")
	app.action("restart")
	check(app.screen=="play" and app.bot and app.bot.phase==0 and app.level==1,"Retry starts a fresh bot attempt in the same room")
	app.complete_room()
	app.action("next")
	check(app.level==2 and app.bot and app.solo_controlled==1,"Finishing a room keeps the bot for the next room")
	app.start_room(0)
	check(app.bot==null and app.solo_controlled==app.boots_owner,"Other play sessions do not inherit the bot")
	print("RESULT ",passed,"/",passed+failures)
	quit(0 if failures==0 else 1)
