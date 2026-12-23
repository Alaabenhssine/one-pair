extends SceneTree
var app
var folder: String
func _initialize():call_deferred("run")
func frames(n: int):
	for i in range(n):await physics_frame
func capture(name: String):
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(folder+"/"+name+".png")
func run():
	folder=ProjectSettings.globalize_path("res://../../work/review-v02")
	DirAccess.make_dir_recursive_absolute(folder)
	app=load("res://main.tscn").instantiate();root.add_child(app);app.test_mode=true
	await frames(10)
	app.start_room(6);await frames(40);await capture("room07-start")
	app.key_direction=-1
	for tick in range(600):
		if app.actors[0].position.y>840 and app.actors[0].is_on_floor():break
		await physics_frame
	app.key_direction=0;await frames(12);await capture("scenic-entry")
	app.try_pass();await frames(10);await capture("transfer-blend")
	app.key_direction=-1
	for tick in range(600):
		if app.actors[1].position.y>840 and app.actors[1].is_on_floor():break
		await physics_frame
	app.key_direction=0;await capture("scenic-both")
	for tick in range(600):
		if app.actors[0].position.x>500 and app.standing_fits(app.actors[0]):break
		await physics_frame
	app.try_pass()
	for tick in range(1600):
		if app.screen!="play":break
		app.key_direction=1 if app.actors[app.boots_owner].position.x<810 else 0
		await physics_frame
	await capture("scenic-clear")
	for item in [["16-9",Vector2i(360,640),Rect2(0,24,360,592)],["18-9",Vector2i(432,864),Rect2(0,0,432,864)],["19-5-notch",Vector2i(432,936),Rect2(0,36,432,864)],["20-9",Vector2i(432,960),Rect2(0,38,432,884)],["small",Vector2i(320,568),Rect2(0,24,320,520)]]:
		root.size=item[1];app.safe_area_override=item[2]
		await frames(3);app.fit_layout();await frames(3)
		app.start_room(2);await frames(30)
		await capture("phone-"+item[0])
		print("LAYOUT ",item[0]," physical=",root.size," viewport=",root.get_visible_rect().size," origin=",app.position)
	root.size=Vector2i(432,912);app.safe_area_override=Rect2();app.fit_layout()
	await frames(3);quit()
