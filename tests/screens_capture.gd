extends SceneTree
## Renders the main menus for design review: `-- --test --out=/path [--only=a,b]`.
var app
func _initialize():call_deferred("run")
func frames(n):
	for i in range(n):await physics_frame
func shot(path):
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(path)
func run():
	var out="user://screens-review";var only=[]
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):out=arg.trim_prefix("--out=")
		if arg.begins_with("--only="):only=arg.trim_prefix("--only=").split(",")
	DirAccess.make_dir_recursive_absolute(out)
	app=load("res://main.tscn").instantiate();root.add_child(app);app.test_mode=true;app.set_process_input(false)
	await frames(5)
	app.progress.completed=[0,1,2,3];app.progress.bests={"0":4,"1":1,"2":2,"3":1};app.progress.stars={"0":1,"1":2,"2":2,"3":2}
	var screens=["home","rooms","daily","settings","access","help","records","privacy","credits","pause","retry","clear","share","offer"]
	for s in screens:
		if not only.is_empty() and not s in only:continue
		match s:
			"clear":
				app.start_room(0);await frames(5);app.passes=4;app.run_seconds=49
				for n in range(2):app.collected_leaves[n]=true
				app.last_stars=1;app.set_screen("clear");await frames(200)
			"offer":
				app.set_screen("offer");await frames(150)
			"retry":
				app.start_room(1);await frames(5);app.retry_reason="acorn";app.retry_actor=1;app.set_screen("retry");await frames(150)
			"share":
				app.start_room(3);await frames(5);app.passes=1;app.set_screen("clear");await frames(5);app.action("share");await frames(10)
			"daily":app.action("daily");await frames(10)
			"privacy","credits":app.set_screen("settings");await frames(2);app.collection_ui.action(s);await frames(5)
			_:app.set_screen(s);await frames(10)
		await shot(out+"/"+s+".png");print("SHOT ",s," ",app.screen)
	quit()
