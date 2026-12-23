extends SceneTree
var app
func _initialize():call_deferred("run")
func frames(n: int):
	for i in range(n):await physics_frame
func run():
	app=load("res://main.tscn").instantiate();root.add_child(app)
	app.test_mode=false;app.demo_mode=true;app.music.play()
	app.set_screen("daily");await frames(150)
	app.set_screen("archive");await frames(150)
	app.action("wardrobe");await frames(150)
	app.action("item_raincloud");await frames(100);app.action("buy_item");await frames(80)
	app.action("wardrobe");await frames(150)
	app.start_room(2);await frames(75)
	app.key_direction=1;await frames(70);app.key_direction=0;await frames(100)
	app.key_direction=-1;await frames(70);app.key_direction=0;await frames(100);app.try_pass()
	for tick in range(1100):
		if app.screen!="play":break
		app.key_direction=1 if app.actors[1].position.x<775 else 0
		await physics_frame
	await frames(90)
	app.start_room(0);await frames(60);app.key_direction=1
	for tick in range(1800):
		if app.screen!="play":break
		await physics_frame
	await frames(90)
	app.start_room(6);await frames(60);app.key_direction=-1
	for tick in range(600):
		if app.actors[0].position.y>840 and app.actors[0].is_on_floor():break
		await physics_frame
	app.key_direction=0;await frames(20);app.try_pass();await frames(30);app.key_direction=-1
	for tick in range(600):
		if app.actors[1].position.y>840 and app.actors[1].is_on_floor():break
		await physics_frame
	app.key_direction=0
	for tick in range(600):
		if app.actors[0].position.x>500 and app.standing_fits(app.actors[0]):break
		await physics_frame
	app.try_pass()
	for tick in range(1600):
		if app.screen!="play":break
		app.key_direction=1 if app.actors[app.boots_owner].position.x<810 else 0
		await physics_frame
	await frames(150)
	root.remove_child(app);app.queue_free();await frames(2);quit()
