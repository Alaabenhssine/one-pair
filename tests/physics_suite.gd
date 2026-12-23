extends SceneTree
var app
var failures: Array = []
var checks: int = 0

func _initialize() -> void:
	call_deferred("run")

func check(condition: bool, message: String) -> void:
	checks+=1
	if not condition: failures.append(message); print("FAIL: ",message)
	else: print("PASS: ",message)

func frames(count: int) -> void:
	for i in range(count): await physics_frame

func snapshot() -> Array:
	return [app.boots_owner,app.passes,app.actors[0].position,app.actors[1].position,app.actors[0].wearer,app.actors[1].wearer]

func run() -> void:
	app=load("res://main.tscn").instantiate(); root.add_child(app)
	app.test_mode=true
	await frames(2)
	if "--cosmetics" in OS.get_cmdline_user_args():
		app.progress.collection.equipped={"boots":"raincloud","friend":"scarf","theme":"sea-glass"}
	app.start_room(2); await frames(45)
	check(app.actors[0].is_on_floor() and app.actors[1].is_on_floor(),"Both friends start supported")
	var before=snapshot()
	check(app.try_pass(),"Clear receiver accepts pass")
	check(app.boots_owner==1 and app.passes==1 and not app.actors[0].wearer and app.actors[1].wearer,"Exactly one owner; count increments once")
	check(app.actors[0].position==before[2] and app.actors[1].position==before[3],"Pass preserves both feet anchors")
	await frames(100)
	check(app.actors[0].position.x>before[2].x+20,"Outgoing roller moves down slope under gravity")
	app.start_room(1); await frames(30)
	app.actors[1].position=Vector2(450,1103.8); app.actors[1].velocity=Vector2.ZERO
	await frames(10)
	before=snapshot()
	check(not app.try_pass(),"Low arch rejects standing body")
	check(snapshot()==before,"Rejected pass changes no owner, positions or count")
	app.start_room(0); await frames(20)
	app.key_direction=1; await frames(70)
	var moving=app.actors[0].position.x
	check(moving>175,"Held input moves wearer")
	app.key_direction=0; await frames(45)
	check(absf(app.actors[0].velocity.x)<1,"Release brakes wearer")
	app.set_screen("pause"); before=snapshot(); await frames(40)
	check(snapshot()==before,"Pause freezes both characters")
	app.start_room(2); await frames(30); app.try_pass(); app.start_room(2); await frames(2)
	check(app.passes==0 and app.boots_owner==0 and app.actors[0].wearer,"Retry resets count and ownership")
	app.start_room(5); await frames(30)
	check(not app.gate_open,"Gate starts closed with both pads empty")
	app.actors[0].position.x=165; await frames(40)
	check(not app.gate_open,"Left pad alone cannot unlock gate")
	app.actors[0].position.x=255;app.actors[1].position.x=700; await frames(40)
	check(not app.gate_open,"Right pad alone cannot unlock gate")
	app.actors[0].position.x=165;await frames(10)
	check(not app.gate_open,"Both pads require a brief simultaneous hold")
	await frames(40)
	check(app.gate_open and app.pad_owners==[0,1],"Two friends on separate pads unlock together")
	app.actors[0].position.x=335;app.actors[1].position.x=535;await frames(40)
	check(app.gate_open and app.gate.collision_layer==0,"Unlocked gate stays safely open for crossing")
	app.start_room(5);await frames(40)
	check(not app.gate_open and app.gate_charge==0,"Retry resets the gate and its charge")
	# End-to-end playability: use only move/pass after each room's initial setup.
	for room_index in range(8):
		app.start_room(room_index); await frames(30)
		for tick in range(2400):
			if app.screen!="play":
				if app.screen=="reunion":await frames(150)
				break
			preload("res://tests/play_driver.gd").move(app,tick,0)
			await physics_frame
		check(app.screen=="clear","Room %02d is completable using movement/pass"%(room_index+1))
		if app.screen!="clear": print("STATE: room=",room_index+1," owner=",app.boots_owner," pos=",app.actors[0].position," / ",app.actors[1].position," velocities=",app.actors[0].velocity," / ",app.actors[1].velocity," home=",app.home_count)
	print("RESULT: ",checks-failures.size(),"/",checks," passed")
	var report={"checks":checks,"passed":checks-failures.size(),"failures":failures}
	var f=FileAccess.open("res://../../work/physics-report.json",FileAccess.WRITE); f.store_string(JSON.stringify(report,"  "));f.close()
	quit(0 if failures.is_empty() else 1)
