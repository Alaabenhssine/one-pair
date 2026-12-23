extends SceneTree

var app
var checks:=0
var failures:=0

func _initialize():call_deferred("run")

func frames(count:int):
	for index in range(count):await physics_frame

func tap(rect:Rect2):
	for pressed in [true,false]:
		var event=InputEventScreenTouch.new()
		event.position=rect.get_center()+app.position
		event.pressed=pressed
		app._input(event)

func check(ok:bool,message:String):
	checks+=1
	if not ok:failures+=1
	print("PASS " if ok else "FAIL ",message)

func run():
	app=load("res://main.tscn").instantiate()
	app.test_mode=true
	root.add_child(app)
	app.set_process_input(false)
	await frames(4)
	var outcome=app.RoomOutcome
	app.start_bot_room(0)
	app.set_screen("reunion")
	app.complete_room()
	check(app.screen=="clear" and app.clear_auto_left>0 and app.hit(outcome.CLEAR_HITS.replay.get_center())=="stay_result","Story clears present the Stay action during the auto-next countdown")
	tap(outcome.CLEAR_HITS.replay)
	check(app.screen=="clear" and app.clear_auto_left==0 and app.hit(outcome.CLEAR_HITS.replay.get_center())=="restart","Stay keeps the recap open and exposes Replay")
	tap(outcome.CLEAR_HITS.share)
	check(app.screen=="share","Share opens the room's share card")
	app.back()
	check(app.screen=="clear","Back returns to the same result")
	tap(outcome.CLEAR_HITS.replay)
	check(app.screen=="play" and app.level==0 and app.bot!=null,"Replay restores the same room and bot mode")
	app.complete_room()
	tap(outcome.CLEAR_HITS.next)
	check(app.screen=="play" and app.level==1 and app.bot!=null,"Next room advances with the bot still playing")
	app.complete_room()
	tap(outcome.CLEAR_HITS.rooms)
	check(app.screen=="rooms","Rooms returns to the room list")
	app.progress.reduced_motion=true
	app.start_room(41)
	app.fail_room(0,"beetle")
	await frames(55)
	check(app.screen=="retry" and outcome.age(app)>outcome.RETRY_TIME,"Reduced motion shows the settled retry composition immediately")
	tap(app.Stars.RETRY_BUTTON)
	check(app.screen=="play" and app.level==41 and app.retry_reason=="","Retry refreshes the current room")
	app.fail_room(1,"fall")
	await frames(55)
	tap(app.Stars.LEAVE_BUTTON)
	check(app.screen=="rooms","Retry's Rooms button returns to the room list")
	app.coop.active=true
	app.coop.simulation_only=true
	app.coop.slot=0
	app.set_screen("coop_clear")
	check(app.hit(outcome.ONLINE_HITS.online_ready.get_center())=="online_ready" and app.hit(outcome.ONLINE_HITS.online_lobby.get_center())=="online_lobby" and app.hit(outcome.ONLINE_HITS.online_leave.get_center())=="online_leave","A private host has matching Ready, Choose a room and Leave buttons")
	app.coop.quick_match=true
	app.set_screen("coop_clear")
	check(app.hit(outcome.ONLINE_LEAVE.get_center())=="online_leave" and app.hit(Vector2(62,1670))=="","Quick Match shows just Ready and a centered Leave button")
	print("RESULT %d/%d"%[checks-failures,checks])
	quit(failures)
