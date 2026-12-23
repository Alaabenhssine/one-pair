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
	app=load("res://main.tscn").instantiate();root.add_child(app)
	# --test isolates loading before _ready; demo mode then permits audio while
	# retaining scripted input and preventing any writes to player progress.
	app.test_mode=false;app.demo_mode=true;app.music.play()
	app.set_screen("home");await frames(90)
	app.start_room(6);await frames(60);await capture("room07-final-start")
	app.key_direction=1
	for tick in range(2400):
		if app.screen!="play":break
		await physics_frame
	print("SHORT ROUTE ",app.screen," passes=",app.passes)
	await frames(120)
	app.start_room(6);await frames(60);app.key_direction=-1
	for tick in range(600):
		if app.actors[0].position.y>840 and app.actors[0].is_on_floor():break
		await physics_frame
	app.key_direction=0;await frames(20);await capture("scenic-final-entry")
	app.try_pass();await frames(30);app.key_direction=-1
	for tick in range(600):
		if app.actors[1].position.y>840 and app.actors[1].is_on_floor():break
		await physics_frame
	app.key_direction=0;await capture("scenic-final-both")
	for tick in range(600):
		if app.actors[0].position.x>500 and app.standing_fits(app.actors[0]):break
		await physics_frame
	app.try_pass()
	for tick in range(1600):
		if app.screen!="play":break
		app.key_direction=1 if app.actors[app.boots_owner].position.x<810 else 0
		await physics_frame
	print("SCENIC ROUTE ",app.screen," passes=",app.passes)
	await frames(180);quit()
