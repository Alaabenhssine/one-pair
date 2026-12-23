extends SceneTree
## Renders the shop pages: `-- --test --out=/path`.
var app
func _initialize():call_deferred("run")
func frames(n):
	for i in range(n):await physics_frame
func shot(path):
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(path)
func run():
	var out="user://shop-review"
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):out=arg.trim_prefix("--out=")
	DirAccess.make_dir_recursive_absolute(out)
	app=load("res://main.tscn").instantiate();root.add_child(app);app.test_mode=true;app.set_process_input(false)
	await frames(5)
	app.set_screen("wardrobe");await frames(5);await shot(out+"/shop-boots.png")
	for tab in app.boutique.TABS.slice(1):
		app.boutique.action("shop_tab_"+tab);await frames(5);await shot(out+"/shop-"+tab+".png")
	app.boutique.tab="boots";app.boutique.selected="honeybee";app.set_screen("item");await frames(5);await shot(out+"/item.png")
	app.boutique.selected="rainbow";app.set_screen("item");await frames(20);await shot(out+"/item-trail.png")
	app.boutique.selected="candy";app.set_screen("item");await frames(5);await shot(out+"/item-theme.png")
	app.set_screen("store_packs");await frames(5);await shot(out+"/packs.png")
	app.set_screen("subscription");await frames(5);await shot(out+"/subscription.png")
	app.progress.completed=[0,1,2,3,4,5,6];app.progress.bests={"0":3,"1":4,"2":5,"3":6,"4":4,"5":7,"6":5};app.progress.stars={"0":3,"1":2,"2":3,"3":1,"4":2,"5":1,"6":3}
	app.set_screen("leaderboard");await frames(5);await shot(out+"/leaderboard.png")
	app.boutique.leaderboard.action("board_world");app.boutique.leaderboard.action("board_samples");await frames(5);await shot(out+"/leaderboard-world.png")
	if "coop" in OS.get_cmdline_user_args() or true:
		app.set_screen("coop_home");await frames(5);await shot(out+"/coop-home.png")
	app.collection_ui.action("code");app.collection_ui.code_input="4170";await frames(5);await shot(out+"/code-entry.png")
	quit()
