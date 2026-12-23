extends SceneTree
## Renders the pilot obstacle rooms: `-- --test --rooms=2,3 --out=/path --frames=60`.
var app
func _initialize():call_deferred("run")
func frames(n):
	for i in range(n):await physics_frame
func run():
	var out="user://hazard-review";var selected=[1,2,3,4,5,6];var wait=60
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):out=arg.trim_prefix("--out=")
		if arg.begins_with("--frames="):wait=int(arg.trim_prefix("--frames="))
		if arg.begins_with("--rooms="):
			selected=[]
			for n in arg.trim_prefix("--rooms=").split(","):selected.append(int(n)-1)
	DirAccess.make_dir_recursive_absolute(out)
	app=load("res://main.tscn").instantiate();root.add_child(app);app.test_mode=true;app.set_process_input(false)
	await frames(3)
	for i in selected:
		app.start_room(i);await frames(wait)
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(out+"/room-%02d.png"%(i+1))
		print("RENDERED ",i+1)
	if "--extras" in OS.get_cmdline_user_args():
		# Gust in full blow and a falling acorn in room 4.
		app.start_room(3);await frames(20)
		var g=app.world.hazards.gusts[0];app.run_seconds=g.period-g.phase+0.4;await frames(30)
		await shot(out+"/room-04-gust.png")
		app.start_room(4);await frames(10);var a=app.world.hazards.acorns[0]
		app.run_seconds=a.period-a.phase+0.6;await frames(2);await shot(out+"/room-05-acorn-warning.png")
		app.retry_reason="splash";app.retry_actor=1;app.set_screen("retry");await frames(5);await shot(out+"/retry-splash.png")
		app.start_room(1);await frames(5)
		for n in range(app.room.leaves.size()):app.collected_leaves[n]=true
		for n in range(app.world.hazards.fireflies.size()):app.world.hazards.collected_flies[n]=true
		app.run_seconds=28.4;app.passes=4;app.last_stars=3;app.set_screen("clear");await frames(240);await shot(out+"/clear-three-stars.png")
		app.progress.completed=[0,1,2,3,4,5];app.progress.stars={"0":2,"1":3,"2":1,"3":2,"4":3,"5":1}
		app.room_page=0;app.set_screen("rooms");await frames(5);await shot(out+"/rooms-stars.png")
	quit()
func shot(path):
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(path)
