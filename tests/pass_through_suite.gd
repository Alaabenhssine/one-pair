extends SceneTree
var app
var checks=0
var failures=[]
var capture=false
var folder="user://pass-through-v18-review"
func _initialize():call_deferred("run")
func frames(n: int):
	for i in range(n):await physics_frame
func check(ok: bool,message: String):
	checks+=1
	if not ok:failures.append(message)
	print("PASS: " if ok else "FAIL: ",message)
func place(actor,at: Vector2):
	actor.position=at;actor.velocity=Vector2.ZERO;actor.feet_ready=false;actor.reset_physics_interpolation()
func shot(name: String):
	if not capture:return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(folder+"/"+name+".png")
func start():
	app.start_room(8);await frames(30)
	place(app.actors[0],Vector2(180,1398));place(app.actors[1],Vector2(390,1398));await frames(30)
func crossing(actor,other,direction: int,label: String):
	place(actor,Vector2(180 if direction>0 else 600,1398));place(other,Vector2(390,1398));await frames(30)
	var waiting=other.position
	var stationary=true;var collision_free=true;var overlapping=false
	app.key_direction=direction
	for tick in range(220):
		await physics_frame
		stationary=stationary and other.position.distance_to(waiting)<0.2 and absf(other.velocity.x)<0.1
		for contact in range(actor.get_slide_collision_count()):
			collision_free=collision_free and actor.get_slide_collision(contact).get_collider()!=other
		if absf(actor.position.x-other.position.x)<5:
			if not overlapping:await shot(label)
			overlapping=true
	app.key_direction=0
	check(overlapping and stationary and collision_free and direction*(actor.position.x-other.position.x)>70,label+": crosses fully without moving or colliding with the waiting friend")
func run():
	capture="--capture-pass-through" in OS.get_cmdline_user_args()
	DirAccess.make_dir_recursive_absolute(folder)
	app=load("res://main.tscn").instantiate();root.add_child(app);app.test_mode=true;app.set_process_input(false);await frames(3)
	for owner in range(2):
		await start()
		if owner!=app.boots_owner:app.try_pass();await frames(45)
		app.solo_controlled=owner
		for direction in [-1,1]:
			await crossing(app.actors[owner],app.actors[1-owner],direction,("Mint" if owner==0 else "Coral")+("-left" if direction<0 else "-right"))
	# A vertical crossing must land on terrain, never on the friend's head.
	for falling in range(2):
		await start()
		var actor=app.actors[falling];var other=app.actors[1-falling]
		place(other,Vector2(500,1398));await frames(20)
		var waiting=other.position
		place(actor,Vector2(500,1140));await frames(140)
		check(actor.is_on_floor() and absf(actor.position.y-1400)<2 and actor.position.distance_to(other.position)<2 and other.position.distance_to(waiting)<0.2,"Falling "+str(falling)+" passes through its friend and lands on the real floor")
	await start()
	# Use a clear floor column, away from the counterweight room's spring pad.
	place(app.actors[0],Vector2(60,1398));place(app.actors[1],Vector2(60,1398));await frames(30)
	var mint=app.actors[0];var coral=app.actors[1];var waiting=mint.position
	check(app.try_pass(),"PASS works while both friends overlap")
	app.solo_controlled=1
	app.jump_requested=true;await frames(20)
	check(coral.position.y<1310 and mint.position.distance_to(waiting)<0.2,"Coral jumps through Mint without lifting or bumping it")
	await frames(140)
	check(coral.is_on_floor() and absf(coral.position.y-mint.position.y)<2,"Coral lands through Mint without stacking")
	app.key_direction=1;await frames(220);app.key_direction=0
	check(coral.position.x<863-coral.half_width+1 and coral.is_on_floor(),"Terrain bounds still block a character after friend collision is removed")
	# Both friends may stand in home, but each matching seed is still required.
	app.start_room(0);await frames(30);app.gate_open=true;app.gate.collision_layer=0
	place(app.actors[0],Vector2(770,1398));place(app.actors[1],Vector2(770,1398));await frames(60)
	check(app.screen=="play" and app.home_count==2,"Overlapping at home counts both friends but cannot skip the colored seeds")
	app.collected_keys={0:0,1:1};await frames(190)
	check(app.screen=="clear","Both overlapping friends complete the room once the gate and seeds are ready")
	app.start_room(0);await frames(30)
	place(app.actors[0],app.room.switches[0].get_center()-Vector2(0,1));place(app.actors[1],app.room.switches[0].get_center()-Vector2(0,1));await frames(60)
	check(not app.gate_open,"Two friends overlapping on one button cannot replace holding both buttons")
	place(app.actors[1],app.room.switches[1].get_center()-Vector2(0,1));await frames(60)
	check(app.gate_open,"Two different friends still unlock the gate by holding separate buttons together")
	app.action("pause");app.action("settings");app.action("access");app.action("preview");await frames(30)
	var practice=app.control_preview
	for owner in range(2):
		if owner!=practice.boots_owner:app.pass_requested=true;await frames(45)
		var actor=practice.actors[owner];var other=practice.actors[1-owner]
		place(actor,Vector2(180,1123));place(other,Vector2(390,1123));await frames(30)
		waiting=other.position;app.key_direction=1;await frames(165);app.key_direction=0
		check(actor.position.x>other.position.x+70 and other.position.distance_to(waiting)<0.2,"Practice friend "+str(owner)+" also passes through without pushing")
	var report={"checks":checks,"passed":checks-failures.size(),"failures":failures}
	var f=FileAccess.open(folder+"/report.json",FileAccess.WRITE);f.store_string(JSON.stringify(report,"  "));f.close()
	print("RESULT: ",checks-failures.size(),"/",checks);quit(failures.size())
