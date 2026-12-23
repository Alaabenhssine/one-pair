extends SceneTree
var app
func _initialize(): call_deferred("run")
func capture(name: String):
	app.toast_left=0
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://../../work/collection-review/"+name+".png")
func run():
	DirAccess.make_dir_recursive_absolute("res://../../work/collection-review")
	app=load("res://main.tscn").instantiate();root.add_child(app);app.test_mode=true
	await process_frame
	app.start_room(2)
	for page in ["daily","archive","code","invalid_code","wardrobe"]:
		app.set_screen(page);await capture(page)
	app.collection_ui.preview=app.Collection.daily(app.Collection.today())
	app.set_screen("challenge");await capture("challenge")
	app.progress.collection.tokens=999
	for id in ["raincloud","scarf","sea-glass"]:
		app.collection_ui.selected=id;app.set_screen("item");await capture("item-"+id)
		app.action("buy_item")
		await capture("purchased-"+id)
	app.set_screen("wardrobe");app.collection_ui.wardrobe_tab="friend";app.configure_buttons();await capture("friends")
	app.collection_ui.wardrobe_tab="theme";app.configure_buttons();await capture("themes")
	for page in ["bundle","ad_offer","ad_unavailable","store_unavailable","share","privacy","credits"]:
		app.set_screen(page);await capture(page)
	app.action("buy_bundle");await capture("purchased-bundle")
	app.action("access");app.action("preview")
	for i in range(30): await physics_frame
	await capture("controls-preview")
	app.action("preview_back")
	app.start_room(2)
	for i in range(45): await physics_frame
	await capture("equipped-game")
	app.set_screen("share")
	await app.collection_ui.share_card()
	print("REVIEW: all screens rendered; share card saved")
	quit()

