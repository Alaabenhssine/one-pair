extends SceneTree
var app
var checks=0
var failed=[]
func _initialize(): call_deferred("run")
func check(ok: bool, message: String):
	checks+=1
	if not ok: failed.append(message)
	print("PASS: " if ok else "FAIL: ",message)
func frames(n: int):
	for i in range(n): await physics_frame
func run():
	app=load("res://main.tscn").instantiate();root.add_child(app);app.test_mode=true
	await frames(3)
	for idx in [1,2,3,4]:
		app.start_room(idx);await frames(40)
		var actor=app.actors[app.boots_owner]
		var start=actor.position
		app.key_direction=-1;await frames(450)
		check(actor.position.x<105 and actor.position.y<start.y-10,"Room %02d: walk uphill to the left ledge without sticking"%(idx+1))
		print("UPHILL ",idx," ",actor.position)
		app.key_direction=0;await frames(40)
		var rest=actor.position;await frames(50)
		check(actor.position.distance_to(rest)<0.5,"Room %02d: releasing input holds the slope"%(idx+1))
		app.key_direction=1
		var airborne=0
		for tick in range(130):
			await physics_frame
			if not actor.is_on_floor(): airborne+=1
		check(actor.position.x>rest.x+80,"Room %02d: descend without getting caught on an edge"%(idx+1))
		if idx==2: app.key_direction=0;await frames(100)
		check(actor.is_on_floor() if idx==2 else airborne<30,"Room %02d: descend with floor contact, landing after the tall drop"%(idx+1))
	# A low ledge must be climbable; a full-height wall must remain solid.
	for height in [24,40,60,300]:
		app.start_room(0);await frames(3)
		app.actors[1].position=Vector2(770,1124)
		var ledge=app.make_solid(Rect2(300,1125-height,160,height))
		await frames(30);app.key_direction=1;await frames(220)
		check(app.actors[0].position.x>500 if height<100 else app.actors[0].position.x<214,"Step %d: %s"%[height,"smoothly climbed and descended" if height<100 else "tall wall stays solid"])
	# A single airborne friend over a pad is not a second grounded press.
	app.start_room(5);await frames(30)
	app.actors[0].position=Vector2(160,1089);app.actors[1].position=Vector2(700,700)
	await frames(8)
	check(not app.gate_open and app.pad_owners[1]==-1,"Airborne friend cannot press a floor button")
	var report={"checks":checks,"passed":checks-failed.size(),"failures":failed}
	var f=FileAccess.open("res://../../work/movement-report.json",FileAccess.WRITE);f.store_string(JSON.stringify(report,"  "));f.close()
	print("RESULT: ",checks-failed.size(),"/",checks," passed");quit(0 if failed.is_empty() else 1)
