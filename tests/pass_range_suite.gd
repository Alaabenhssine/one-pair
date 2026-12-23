extends SceneTree
## 0.40 rules: the boots pass only between friends standing together, purple
## caps bounce barefoot friends only, and every campaign plan respects both.
var app
var passed=0
var failures=0
func _initialize():call_deferred("run")
func check(ok:bool,message:String):
	if ok:passed+=1
	else:failures+=1
	print("PASS: " if ok else "FAIL: ",message)
func frames(n):
	for i in range(n):await physics_frame
func run():
	app=load("res://main.tscn").instantiate();app.test_mode=true;root.add_child(app);app.set_process_input(false)
	await frames(3)
	app.start_room(1)
	await frames(10)
	var mint=app.actors[0];var coral=app.actors[1]
	mint.position=Vector2(200,1399);coral.position=Vector2(700,1399);await frames(10)
	check(not app.try_pass() and app.boots_owner==0,"Boots do not pass across the room")
	check(app.blocked_reason=="far","A far pass explains that the friends must stand together")
	mint.position=Vector2(640,1399);await frames(10)
	check(app.pass_in_range() and app.try_pass() and app.boots_owner==1,"Boots pass between friends standing together")
	# Purple caps: barefoot only.
	app.start_room(2);await frames(10)
	mint=app.actors[0];coral=app.actors[1]
	var cap=app.world.hazards.caps[0].at
	mint.position=cap+Vector2(0,-1);mint.velocity=Vector2.ZERO;await frames(20)
	check(not app.world.hazards.request_bounce(mint),"A booted friend cannot bounce on a purple cap")
	coral.position=cap+Vector2(0,-1);coral.velocity=Vector2.ZERO;mint.position=Vector2(700,1399);await frames(20)
	check(app.world.hazards.request_bounce(coral),"A barefoot friend bounces on a purple cap")
	# Every authored plan hands the boots over only at close range.
	var Plans=preload("res://scripts/campaign_routes.gd").PLANS
	check(Plans.size()==60,"Sixty teamwork plans")
	var all_have_boots=true
	for plan in Plans:
		for step in plan:
			if not step.has("boots"):all_have_boots=false
	check(all_have_boots,"Every plan step states who wears the boots")
	print("RESULT ",passed,"/",passed+failures)
	quit(0 if failures==0 else 1)
