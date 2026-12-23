extends SceneTree
var app
func _initialize():call_deferred("run")
func frames(n: int):
	for i in range(n): await physics_frame
func capture(name: String):
	app.toast_left=0
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://../../work/collection-review/"+name+".png")
func run():
	app=load("res://main.tscn").instantiate();root.add_child(app);app.test_mode=true
	await frames(3)
	for idx in range(8):
		app.start_room(idx);await frames(30);await capture("room-%02d"%(idx+1))
	app.progress.collection.equipped.theme="moonlight"
	app.start_room(5);await frames(30);await capture("gate-closed")
	for tick in range(1800):
		preload("res://tests/play_driver.gd").move(app,tick,0)
		await physics_frame
		if app.gate_open:break
	app.key_direction=0;await frames(28);await capture("gate-together")
	app.progress.collection.equipped.theme="meadow"
	app.start_room(2);await frames(30);app.key_direction=-1
	await frames(110);await capture("clamber")
	app.set_screen("rooms");await capture("rooms-trails")
	print("REVIEW: eight room scenes, both-button gate and clamber rendered")
	quit()
