extends SceneTree
var app
var checks=0
var failures=[]
func _initialize():call_deferred("run")
func frames(n: int):
	for i in range(n):await physics_frame
func check(ok: bool,message: String):
	checks+=1
	if not ok:failures.append(message)
	print("PASS: " if ok else "FAIL: ",message)
func snapshot(lift: float,ferry: float=0):
	var data={"lift":lift,"lift_dir":-1,"lift_phase":0,"ferry":ferry,"ferry_dir":1}
	# A stalled stream delivers a far-ahead sample in one frame.
	app.coop.world_samples=[{"at":app.coop.now()-1,"data":data}]
func ride(frames_count: int)->Dictionary:
	var error=0.0;var largest_step=0.0;var before=app.world.lift_position
	for i in range(frames_count):
		await physics_frame
		error=maxf(error,absf(app.actors[0].position.y-app.world.lift_position))
		largest_step=maxf(largest_step,absf(app.world.lift_position-before));before=app.world.lift_position
	return {"error":error,"step":largest_step}
func run():
	app=load("res://main.tscn").instantiate();root.add_child(app);app.test_mode=true;app.set_process_input(false);await frames(3)
	app.coop.active=true;app.coop.slot=1;app.coop.local_character=0;app.coop.simulation_only=true
	app.start_room(11)
	var actor=app.actors[0];var deck=app.world.lift_body
	actor.position=deck.position+Vector2(80,-1);actor.velocity=Vector2.ZERO
	snapshot(app.world.lift_position);await frames(30)
	check(actor.grounded() and absf(actor.position.y-deck.position.y)<4,"Guest boards the actual deck")
	var base=app.world.lift_position
	snapshot(base-180)
	var up=await ride(100)
	check(up.error<4 and absf(app.world.lift_position-(base-180))<1,"A delayed upward update keeps feet on the lift")
	check(up.step<=3.1,"A delayed packet cannot teleport the lift in a single tick")
	snapshot(base)
	var down=await ride(100)
	check(down.error<4 and absf(app.world.lift_position-base)<1,"A delayed downward update keeps the player aboard")
	app.jump_requested=true;snapshot(base-150);await frames(12)
	check(actor.velocity.y<0 and not actor.grounded() and actor.position.y<deck.position.y-20,"Jumping leaves the deck without being snapped back")
	app.start_room(9);actor=app.actors[0];deck=app.world.ferry_body
	actor.position=deck.position+Vector2(80,-1);actor.velocity=Vector2.ZERO
	snapshot(0,deck.position.x);await frames(30)
	var target=deck.position.x+140;snapshot(0,target);var offset_error=0.0
	for i in range(100):
		await physics_frame
		offset_error=maxf(offset_error,absf(actor.position.x-deck.position.x-80))
	check(offset_error<4 and actor.grounded() and absf(deck.position.x-target)<1,"A delayed ferry update carries its rider smoothly")
	print("CONTACT DEBUG upward ",up," downward ",down," ferry offset ",offset_error)
	print("RESULT: ",checks-failures.size(),"/",checks);quit(failures.size())
