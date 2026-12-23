extends SceneTree
const Navigator=preload("res://scripts/campaign_navigator.gd")
var app
var pilot
var air_task={}
var checks=0
var failures=0
func _initialize():call_deferred("run")
func check(ok:bool,text:String):
	checks+=1
	if not ok:failures+=1
	print("PASS " if ok else "FAIL ",text)
func input_frame(task:Dictionary):
	app.key_direction=0;pilot.begin_frame()
	if not task.is_empty():
		pilot.drive(app.actors[1],task);app.key_direction=pilot.direction_input
	pilot.finish_frame();app.jump_requested=pilot.jump_requested;app.drop_requested=pilot.drop_requested;app.ride_requested=pilot.ride_requested
func planned_frame():
	var task=app.bot.current_step();app.key_direction=0;pilot.begin_frame()
	if not task.is_empty():
		var desired=app.bot.boots_needed(task)
		if not app.actors[1].grounded() and not air_task.is_empty():
			pilot.drive(app.actors[1],air_task);app.key_direction=pilot.direction_input
		elif app.boots_owner==1 and desired==0 and app.actors[1].grounded() and app.actors[0].grounded():app.pass_requested=true
		elif int(task.owner)==1 and desired==app.boots_owner and not pilot.should_wait(app.actors[1],task):
			air_task=task;pilot.drive(app.actors[1],task);app.key_direction=pilot.direction_input
	pilot.finish_frame();app.jump_requested=pilot.jump_requested;app.drop_requested=pilot.drop_requested;app.ride_requested=pilot.ride_requested
func reach(point:Vector2,limit=1500)->bool:
	var task={"owner":1,"key":-1,"kind":"walk","boots":1,"point":[point.x,point.y]}
	for frame in range(limit):
		if app.screen!="play":return false
		if app.actors[1].grounded() and app.actors[1].position.distance_to(point)<12:return true
		input_frame(task);await physics_frame
	return false
func run():
	if DisplayServer.get_name()=="headless":Engine.physics_ticks_per_second=960;Engine.time_scale=8;Engine.max_physics_steps_per_frame=16
	app=load("res://main.tscn").instantiate();app.test_mode=true;root.add_child(app);app.set_process_input(false);app.progress.completed=range(app.Rooms.COUNT)
	app.start_bot_room(10);pilot=Navigator.new(app)
	for frame in range(3000):
		if app.collected_keys.has(1):break
		planned_frame();await physics_frame
	check(app.collected_keys.has(1),"Ordinary inputs complete Coral's first seed job")
	var outbound=await reach(Vector2(535,950))
	if outbound:outbound=await reach(Vector2(700,800))
	check(outbound and app.boots_owner==1,"The player can explore two landings ahead with the boots")
	for frame in range(90):input_frame({});await physics_frame
	check(app.bot.phase>=4 and app.bot.assist_hint.contains("boots"),"Mint recognises the completed seed and clearly asks for the physical handoff")
	app.pass_requested=true;await physics_frame;await physics_frame
	check(app.boots_owner==1,"A distant request never teleports the pair")
	var returned=await reach(Vector2(535,950))
	if returned:returned=await reach(Vector2(310,1100))
	check(returned and app.pass_in_range(),"The player returns normally to a reachable handoff landing")
	app.pass_requested=true;await physics_frame
	check(app.boots_owner==0,"PASS is accepted outside the former scripted turn restriction")
	for frame in range(2400):
		if app.collected_keys.has(2) or app.screen!="play":break
		input_frame({});await physics_frame
	check(app.collected_keys.has(2),"Mint climbs and collects the next pod while Coral holds its leaf")
	for frame in range(10000):
		if app.screen!="play":break
		planned_frame();await physics_frame
	check(app.screen in ["reunion","clear"] and app.collected_keys.size()==6,"The recovered attempt finishes all six pods and reaches home without a restart")
	print("RESULT ",checks-failures,"/",checks," input-only detour recovery; seeds=",app.collected_keys.keys()," phase=",app.bot.phase," screen=",app.screen)
	quit(0 if failures==0 else 1)
