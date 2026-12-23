extends SceneTree
const Driver=preload("res://tests/play_driver.gd")
var app
func _initialize():call_deferred("run")
func frames(n: int):
	for i in range(n):await physics_frame
func capture(name: String):
	app.toast_left=0
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://../../work/v08-review/"+name+".png")
func run():
	DirAccess.make_dir_recursive_absolute("res://../../work/v08-review")
	app=load("res://main.tscn").instantiate();root.add_child(app);app.test_mode=true
	app.set_process_input(false)
	await frames(3)
	for idx in range(8):
		app.start_room(idx);await frames(30);await capture("room-%02d"%(idx+1))
	app.start_room(3);await frames(30)
	var flight=false;var unlock=false
	for tick in range(2200):
		if app.screen!="play":break
		Driver.move(app,tick,0);await physics_frame
		if app.transfer_left>0.15 and app.transfer_left<0.19 and not flight:await capture("boot-flight");flight=true
		if app.gate_open and not unlock:await capture("cradle-unlocked");unlock=true
	await frames(18);await capture("reunion")
	await frames(150);await capture("next-room")
	app.start_room(6);await frames(30)
	for tick in range(2000):
		Driver.move(app,tick,0);await physics_frame
		if app.passes==1 and app.actors[0].position.x>250:break
	await capture("two-routes")
	app.start_room(0);await frames(30);app.key_direction=1;await frames(105);await capture("push-weight")
	app.set_screen("journey_complete");await capture("journey")
	quit()
