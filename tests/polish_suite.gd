extends SceneTree
var app
var checks=0
var failures=[]
func _initialize(): call_deferred("run")
func check(ok: bool, message: String):
	checks+=1
	if not ok: failures.append(message)
	print("PASS: " if ok else "FAIL: ",message)
func frames(n: int):
	for i in range(n): await physics_frame
func run():
	app=load("res://main.tscn").instantiate();root.add_child(app);app.test_mode=true
	await frames(3)
	app.start_room(6);await frames(60)
	check(app.blocked_reason=="friend","Blocked pass identifies another friend rather than blaming a ceiling")
	app.start_room(6);await frames(30)
	app.key_direction=1
	for tick in range(900):
		if app.collected_keys.has(0):break
		await physics_frame
	app.key_direction=-1
	for tick in range(600):
		if app.actors[0].position.y>840 and app.actors[0].is_on_floor(): break
		await physics_frame
	app.key_direction=0;await frames(12)
	check(app.actors[0].position.y>840,"Scenic entrance is reachable from the starting ledge")
	check(app.try_pass(),"First scenic pass leaves Mint rolling below the bridge")
	app.key_direction=-1
	for tick in range(600):
		if app.actors[1].position.y>840 and app.actors[1].is_on_floor(): break
		await physics_frame
	app.key_direction=0
	for tick in range(600):
		if app.actors[0].position.x>500 and app.standing_fits(app.actors[0]): break
		await physics_frame
	check(app.actors[1].position.y>840 and app.actors[0].position.x>500,"Both friends reach the lower route through movement and gravity")
	check(app.try_pass(),"Second scenic pass is accepted after clearing the bridge")
	for tick in range(1600):
		if app.screen!="play":
			if app.screen=="reunion":await frames(150)
			break
		app.key_direction=1 if app.actors[app.boots_owner].position.x<810 else 0
		await physics_frame
	check(app.screen=="clear" and app.passes==2,"Scenic route completes in the illustrated two-pass medal target")
	if app.screen!="clear": print("SCENIC STATE ",app.actors[0].position," ",app.actors[1].position," owner ",app.boots_owner)
	app.start_room(2);await frames(30);app.try_pass();await frames(50)
	var roller=app.actors[0];var angle=roller.roll_angle
	await physics_frame
	var actual=absf(roller.roll_angle-angle)*roller.radius
	check(absf(actual-roller.travelled.length())<0.1,"Rolling rotation matches actual distance on a slope")
	app.start_room(0);await frames(30);app.key_direction=-1;await frames(180)
	var walker=app.actors[0];var gait=walker.gait;await frames(60)
	check(absf(walker.gait-gait)<0.01,"Feet stop stepping when movement is blocked by a wall")
	app.start_room(2);await frames(30);app.try_pass();await process_frame
	app.set_screen("pause");var pulse=app.actors[0].role_pulse;var arc=app.pass_arc
	await frames(45)
	check(app.actors[0].role_pulse==pulse and app.pass_arc==arc,"Pause freezes character transition and transfer trail")
	app.set_screen("play");app.pass_requested=true;app.pointer_ids[3]="right";app.suspend_run()
	check(app.screen=="pause" and not app.pass_requested and app.pointer_ids.is_empty(),"App interruption clears held controls and queued pass")
	app.set_screen("play");await frames(3)
	check(app.passes==1,"Resuming cannot execute a stale pass")
	app.set_screen("pause")
	var down=InputEventScreenTouch.new();down.index=7;down.position=Vector2(430,990)+app.position;down.pressed=true;app._input(down)
	var cancel=InputEventScreenTouch.new();cancel.index=7;cancel.position=down.position;cancel.canceled=true;cancel.pressed=false;app._input(cancel)
	check(app.screen=="pause" and not app.pointer_ids.has(7),"Canceled touch does not activate Resume")
	var layout=load("res://scripts/phone_layout.gd")
	var cases=[
		["16:9",Vector2(1080,1920),Rect2(0,0,1080,1920)],
		["18:9",Vector2(1080,2160),Rect2(0,0,1080,2160)],
		["19.5:9 notch",Vector2(1080,2340),Rect2(0,90,1080,2160)],
		["20:9 gesture area",Vector2(1080,2400),Rect2(0,96,1080,2208)],
		["small phone",Vector2(360,640),Rect2(0,24,360,592)],
		["asymmetric cutout",Vector2(1080,1920),Rect2(60,72,1020,1776)]
	]
	for item in cases:
		var physical: Vector2=item[1];var safe: Rect2=item[2]
		var viewport=Vector2(layout.viewport_size(physical,safe));var offset=layout.origin(viewport,physical,safe)
		var bounds=Rect2(offset*physical/viewport,Vector2(863,1823)*physical/viewport)
		check(safe.grow(0.01).encloses(bounds),"Full canvas fits safe area: "+item[0])
		app.position=offset;app.start_room(0)
		var touch=InputEventScreenTouch.new();touch.index=8;touch.pressed=true
		touch.position=Vector2(320,1550)+offset;app._input(touch)
		check(app.pointer_ids.get(8)=="right","Touch aligns after safe-area placement: "+item[0])
	var report={"checks":checks,"passed":checks-failures.size(),"failures":failures}
	var f=FileAccess.open("res://../../work/polish-report.json",FileAccess.WRITE);f.store_string(JSON.stringify(report,"  "));f.close()
	print("RESULT: ",checks-failures.size(),"/",checks," passed");quit(0 if failures.is_empty() else 1)
