extends SceneTree
const Driver=preload("res://tests/play_driver.gd")
var app
func _initialize():call_deferred("run")
func frames(n: int):
	for i in range(n):await physics_frame
func solve():
	for tick in range(3000):
		if app.screen!="play":break
		Driver.move(app,tick,0);await physics_frame
	print("RECORDED room ",app.level+1," result ",app.screen," passes ",app.passes," seeds ",app.collected_keys.size())
	await frames(220)
func run():
	app=load("res://main.tscn").instantiate();root.add_child(app)
	app.test_mode=false;app.demo_mode=true;app.set_process_input(false);app.music.play()
	app.start_room(3);await frames(90);await solve()
	app.start_room(6);await frames(90);await solve()
	app.start_room(4);await frames(90);await solve()
	app.set_screen("journey_complete");await frames(180)
	root.remove_child(app);app.queue_free();await frames(2);quit()
