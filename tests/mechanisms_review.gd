extends SceneTree
var app
func _initialize():call_deferred("run")
func frames(n: int):
	for i in range(n):await physics_frame
func run():
	DirAccess.make_dir_recursive_absolute("res://../../work/v15-review")
	app=load("res://main.tscn").instantiate();root.add_child(app);app.test_mode=true;app.set_process_input(false)
	await frames(3)
	for i in ([] if "--menus" in OS.get_cmdline_user_args() else range(app.Rooms.COUNT)):
		app.start_room(i);await frames(35)
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://../../work/v15-review/room-%02d.png"%(i+1))
		app.world.get_child(app.world.get_child_count()-1).hide()
		await RenderingServer.frame_post_draw
		var shot=root.get_texture().get_image()
		var region=Rect2i(0,0,shot.get_width(),int(shot.get_height()*1465.0/1823.0))
		shot.get_region(region).save_png("res://assets/game/temple-preview-%02d.png"%(i+1))
		print("RENDERED ",i+1," ",app.actors[0].position," ",app.actors[1].position)
	app.progress.completed=range(40);app.room_page=5;app.set_screen("rooms")
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://../../work/v15-review/chapter-six.png")
	app.records_page=5;app.progress.bests={"40":3,"45":3};app.set_screen("records")
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://../../work/v15-review/chapter-records.png")
	app.collection_ui.selected="moonlight";app.collection_ui.preview_room=45;app.set_screen("item")
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://../../work/v15-review/wardrobe-new-room.png")
	app.progress.completed=range(46);app.set_screen("journey_complete")
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://../../work/v15-review/journey-complete.png")
	quit()

