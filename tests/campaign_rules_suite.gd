extends SceneTree

var app
var checked=0
var failures=0

func _initialize():
	call_deferred("run")

func check(ok:bool,message:String):
	checked+=1
	if not ok:failures+=1
	print("PASS: " if ok else "FAIL: ",message)

func frames(count:int):
	for i in range(count):await physics_frame

func place(actor,at:Vector2):
	actor.position=at-Vector2(0,0.5)
	actor.velocity=Vector2.ZERO
	actor.ground_speed=0
	actor.feet_ready=false
	actor.reset_physics_interpolation()

func run():
	app=load("res://main.tscn").instantiate()
	app.test_mode=true
	root.add_child(app)
	app.set_process_input(false)
	await frames(4)
	# Garden gate (room 10) keeps door switches: both must be held, with both seeds.
	app.start_room(9)
	await frames(5)
	var door=Vector2(app.room.home.get_center().x,app.room.get("home_y",1400.0))
	place(app.actors[0],door-Vector2(20,0))
	place(app.actors[1],door+Vector2(20,0))
	await frames(90)
	check(app.screen=="play" and app.home_count==0,"Standing over the sealed entrance cannot finish the room")
	for i in range(2):place(app.actors[i],app.room.switches[i].get_center())
	await frames(85)
	check(not app.gate_open and app.gate_charge>=app.room.door_hold,"Two switches arm the door while missing seeds keep it sealed")
	place(app.actors[1],door+Vector2(20,0))
	app.collected_keys={0:0,1:1}
	await frames(22)
	check(not app.gate_open and app.gate_charge==0.0,"Leaving a charged switch resets it before the seeds arrive")
	place(app.actors[1],app.room.switches[1].get_center())
	for i in range(100):
		await physics_frame
		if app.gate_open:break
	check(app.gate_open and app.gate_visual<0.88,"The latch opens and the visible doorway starts its reveal")
	await frames(55)
	check(app.gate_visual==1.0,"The door completes its opening animation")
	place(app.actors[0],door-Vector2(20,0))
	place(app.actors[1],door+Vector2(20,0))
	await frames(45)
	check(app.screen=="reunion","Both players entering the opened doorway completes the room")

	# Most 0.50 rooms have no door switches: both seeds open the door.
	app.start_room(0)
	await frames(5)
	check(app.room.switches.is_empty(),"Room 1 has no door switches")
	app.collected_keys={0:0,1:1}
	for i in range(80):
		await physics_frame
		if app.gate_open:break
	check(app.gate_open,"Both seeds alone open a switchless door")

	app.start_room(10)
	await frames(4)
	var link=app.room.links[0]
	place(app.actors[0],link.pad.get_center())
	place(app.actors[1],Vector2(700,1100))
	await frames(8)
	check(app.world.link_bodies[0].collision_layer==0,"A forming bridge has no invisible floor")
	await frames(53)
	check(app.world.link_bodies[0].collision_layer==1 and not app.world.links_ready(),"The far bank alone does not solve the crossing")
	place(app.actors[1],Vector2(200,1100))
	await frames(5)
	place(app.actors[1],Vector2(link.rect.get_center().x,1100))
	await frames(5)
	place(app.actors[1],Vector2(700,1100))
	await frames(5)
	check(app.world.links_ready(),"Crossing the fully extended deck to the bell latches it")

	app.start_room(2)
	await frames(5)
	app.fail_room(1,"beetle")
	check(app.screen=="knockout" and app.world.visible and app.actors[1].knock_progress==0.0,"A death starts the character's knockout animation")
	await frames(27)
	check(app.actors[1].knock_progress>0.1 and app.screen=="knockout","The knockout advances without advancing gameplay")
	await frames(120)
	check(app.screen=="retry" and app.hit(app.Stars.RETRY_BUTTON.get_center())=="restart","The knockout ends on a usable Retry button")
	app.action("restart")
	check(app.screen=="play" and app.level==2 and app.retry_reason.is_empty(),"Retry creates a clean attempt in the same room")

	var fair_windows=true
	for i in range(app.Rooms.COUNT):
		var room=preload("res://scripts/temple_rooms.gd").get_room(i)
		if i<5:fair_windows=fair_windows and room.seed_traps.is_empty()
		for window in room.seed_traps.values():
			fair_windows=fair_windows and window.y>=1.1 and window.x>window.y and window.x-window.y<=2.8
	check(fair_windows,"Timed seeds leave generous open windows and always reopen; the first five rooms have none")

	# Seesaw: a hard landing on one end flings the friend on the other end.
	app.start_room(3)
	await frames(5)
	var saw=app.world.toys.seesaws[0]
	place(app.actors[1],Vector2(saw.pivot.x-82,saw.pivot.y))
	place(app.actors[0],Vector2(saw.pivot.x+82,saw.pivot.y-160))
	var flew=false
	for i in range(80):
		await physics_frame
		if app.actors[1].windborne:flew=true;break
	check(flew,"Mint landing on one end flings Coral off the other")
	await frames(260)
	check(app.actors[1].grounded() and absf(app.actors[1].position.y-saw.to[0].y)<6 and absf(app.actors[1].position.x-saw.to[0].x)<70,"The fling lands on its marked ledge")

	# Twig bridges hold a barefoot friend and snap under the boots.
	app.start_room(12)
	await frames(5)
	var twig=app.world.toys.planks[0]
	place(app.actors[1],Vector2(twig.rect.get_center().x,twig.rect.position.y))
	place(app.actors[0],Vector2(200,1400))
	await frames(90)
	check(twig.state==0 and app.actors[1].grounded() and absf(app.actors[1].position.y-twig.rect.position.y)<4,"A barefoot friend rests on a twig")
	place(app.actors[1],Vector2(120,1400))
	place(app.actors[0],Vector2(twig.rect.get_center().x,twig.rect.position.y))
	await frames(90)
	check(twig.state==2 and app.actors[0].position.y>twig.rect.position.y+60,"The twig snaps under the boots")

	# A crate parked on a door switch holds it like a friend.
	app.start_room(9)
	await frames(5)
	var crate=app.world.toys.crates[0]
	crate.pos=app.room.switches[0].get_center()
	place(app.actors[1],app.room.switches[1].get_center())
	place(app.actors[0],Vector2(400,1400))
	await frames(10)
	check(app.pad_owners[0]>=9 and app.pad_owners[1]==1,"A crate holds one door switch while a friend holds the other")

	# Taking the drop seed starts the flood; the water catches whoever stays low.
	app.start_room(33)
	await frames(5)
	check(not app.world.toys.flood_rising(),"The pond waits for its drop seed")
	place(app.actors[1],Vector2(700,1400))
	app.collected_keys={1:1}
	await frames(30)
	check(app.world.toys.flood_rising(),"Taking the drop seed starts the flood")
	for i in range(900):
		await physics_frame
		if app.screen!="play":break
	check(app.retry_reason=="flood" or app.screen in ["knockout","retry"],"Rising water catches a friend who stays on the floor")
	print("RESULT ",checked-failures,"/",checked)
	quit(0 if failures==0 else 1)
