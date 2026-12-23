extends SceneTree
var app
func _initialize():call_deferred("run")
func frames(n: int):
	for i in range(n): await physics_frame
func solve():
	for tick in range(2200):
		if app.screen!="play": break
		preload("res://tests/play_driver.gd").move(app,tick,0)
		await physics_frame
func run():
	app=load("res://main.tscn").instantiate();root.add_child(app)
	app.test_mode=false;app.demo_mode=true;app.music.play()
	app.action("wardrobe");app.action("tab_theme");await frames(170)
	app.action("item_sea-glass");await frames(170)
	app.action("theme_moonlight");app.action("preview_next");await frames(150)
	app.action("buy_item");await frames(150)
	app.start_room(5);await frames(100);await solve();await frames(160)
	app.Collection.buy(app.progress.collection,"meadow")
	app.start_room(2);await frames(80);app.key_direction=-1
	for tick in range(700):
		await physics_frame
		if app.actors[0].position.x<85: break
	app.key_direction=0;await frames(80);app.key_direction=1
	for tick in range(500):
		await physics_frame
		if app.actors[0].position.x>190: break
	await solve();await frames(120)
	app.start_room(7);await frames(100);await solve();await frames(150)
	app.action("access");app.action("preview");await frames(80)
	app.key_direction=1;await frames(100);app.key_direction=0;app.pass_requested=true;await frames(120)
	root.remove_child(app);app.queue_free();await frames(2);quit()
