extends SceneTree
## Renders the opening frame of campaign rooms: --rooms=1,2 --out=/path
var app
func _initialize():call_deferred("run")
func frames(n):
	for i in range(n):await process_frame
func run():
	app=load("res://main.tscn").instantiate();root.add_child(app);app.test_mode=true;app.set_process_input(false)
	await frames(3)
	var out="/tmp/rooms";var selected=[]
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):out=arg.trim_prefix("--out=")
		if arg.begins_with("--rooms="):
			for v in arg.trim_prefix("--rooms=").split(","):selected.append(int(v)-1)
	DirAccess.make_dir_recursive_absolute(out)
	for index in selected:
		app.start_room(index)
		await frames(40)
		var image=root.get_viewport().get_texture().get_image()
		image.save_png("%s/room-%02d.png"%[out,index+1])
	quit(0)
