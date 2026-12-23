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
func place(actor,at: Vector2):
	actor.position=at;actor.velocity=Vector2.ZERO;actor.feet_ready=false;actor.reset_physics_interpolation()
func tap(at: Vector2):
	for down in [true,false]:
		var event=InputEventScreenTouch.new();event.index=0;event.position=at+app.position;event.pressed=down;root.push_input(event,true)
func key(value: int,unicode: int=0,ctrl: bool=false):
	for down in [true,false]:
		var event=InputEventKey.new();event.keycode=value;event.unicode=unicode;event.pressed=down;event.ctrl_pressed=ctrl;root.push_input(event,true)
func shot(name: String):
	if DisplayServer.get_name()=="headless":return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://../../work/v22-review/"+name+".png")
func run():
	DirAccess.make_dir_recursive_absolute("res://../../work/v22-review")
	app=load("res://main.tscn").instantiate();root.add_child(app);app.test_mode=true
	await frames(3)
	app.start_room(8);await frames(30)
	var mint=app.actors[0];var coral=app.actors[1]
	place(mint,Vector2(180,1398));place(coral,Vector2(430,1398));await frames(30)
	check(mint.shows_boots and coral.rolling,"Mint starts in boots; Coral starts barefoot")
	var before=[mint.position,coral.position]
	check(app.try_pass(),"PASS transfers the shared pair to Coral")
	check(coral.shows_boots and not coral.rolling and mint.rolling and not mint.shows_boots,"Ownership changes both characters' artwork and movement role")
	check(mint.collider.shape is CircleShape2D and coral.collider.shape is CapsuleShape2D and before==[mint.position,coral.position],"Handoff resizes both collision bodies without moving their contact points")
	await frames(45);await shot("01-coral-boots")
	check(app.solo_controlled==0,"Passing boots preserves the selected rolling character")
	app.action("swap_control")
	app.jump_requested=true;await frames(20)
	print("JUMP positions ",coral.position,mint.position,coral.velocity)
	check(coral.position.y<1320 and mint.position.y>1398,"Coral can jump when wearing the boots")
	await frames(130)
	check(app.try_pass(),"The pair can be passed back to Mint")
	await frames(45)
	for actor in [mint,coral]:
		actor.locally_controlled=true
		actor.apply_role(false)
		place(actor,Vector2(260,1398));await frames(20)
		actor.motor=1;actor.jump_buffer=0.18
		# Direct stepping isolates both identities' input from solo's owner selection.
		app.set_physics_process(false)
		var start_x=actor.position.x;var start_y=actor.position.y;var angle=actor.roll_angle
		for i in range(30):actor.step(1.0/120.0);await physics_frame
		check(actor.position.x>start_x+20 and absf(actor.position.y-start_y)<2 and absf(actor.roll_angle-angle)>0.2,"Barefoot "+str(actor.identity)+" rolls from input and cannot jump")
		actor.motor=0;actor.locally_controlled=false;app.set_physics_process(true)
	mint.apply_role(true);coral.apply_role(false);app.boots_owner=0
	place(mint,Vector2(180,1398));place(coral,Vector2(430,1398));await frames(25)
	var ceiling=app.make_solid(Rect2(375,1400-coral.standing_height+5,110,12));await frames(2)
	var owner=app.boots_owner
	check(not app.try_pass() and app.boots_owner==owner and mint.shows_boots and coral.rolling,"Low solid ceilings reject a handoff atomically")
	ceiling.queue_free();await frames(3)
	check(app.try_pass(),"Clearing the ceiling permits the handoff")
	await frames(45)
	place(mint,Vector2(430,1398));await frames(20)
	check(app.try_pass(),"Overlapping friends do not block boot transfers")
	await frames(45);await shot("02-mint-boots")
	var all_started=true
	for level in range(app.Rooms.COUNT):
		app.start_room(level);await frames(3)
		all_started=all_started and app.actors.filter(func(a):return a.shows_boots).size()==1 and app.actors.all(func(a):return is_finite(a.position.x) and is_finite(a.position.y))
	check(all_started,"All campaign rooms start with exactly one pair of boots")
	app.set_screen("coop_home");await frames(2)
	tap(Vector2(430,1100));await frames(2)
	check(app.coop_ui.code_input.has_focus() and app.coop_ui.code_input.is_editing() and app.coop_ui.editing_code,"A real screen-touch event focuses the room-code editor")
	check(app.coop_ui.code_input.position.y==570 and app.hit(Vector2(430,775))=="online_join","Code field and Join move above the phone keyboard")
	for letter in "4a1b9270":key(KEY_A,letter.unicode_at(0));await process_frame
	check(app.coop_ui.code_input.text=="419270","Focused room code accepts digits only and ignores letters")
	key(KEY_BACKSPACE);await process_frame
	check(app.coop_ui.code_input.text=="41927","Backspace edits the room code")
	key(KEY_6,54);await process_frame;await shot("03-room-code-entry")
	key(KEY_ESCAPE);await frames(2)
	check(not app.coop_ui.editing_code and app.screen=="coop_home" and app.coop_ui.code_input.text=="419276","Back closes editing and preserves the entered code")
	await shot("04-online-menu")
	app.set_screen("code");app.collection_ui.code_input="";await frames(2)
	var input_key=app.hitboxes.filter(func(h):return h.id=="key_7")[0]
	tap(input_key.rect.get_center());await frames(1)
	check(app.collection_ui.code_input=="7","Daily-room number pad also accepts a phone touch")
	app.set_screen("coop_home");app.progress.large_labels=true;await shot("05-large-buttons")
	print("RESULT: ",checks-failures.size(),"/",checks," passed")
	var report=FileAccess.open("res://../../work/shared-boots-report.json",FileAccess.WRITE);report.store_string(JSON.stringify({"checks":checks,"failures":failures},"  "));report.close()
	quit(0 if failures.is_empty() else 1)
