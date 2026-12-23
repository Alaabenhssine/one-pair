extends SceneTree
## Regenerates assets/game/temple-preview-NN.png (room-list thumbnails) from
## the live rooms, without HUD: --out=/path (writes 432x734 PNGs).
var app
func _initialize():call_deferred("run")
func frames(n):
	for i in range(n):await process_frame
func run():
	app=load("res://main.tscn").instantiate();root.add_child(app);app.test_mode=true;app.set_process_input(false)
	await frames(3)
	var out="/tmp/previews"
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):out=arg.trim_prefix("--out=")
	DirAccess.make_dir_recursive_absolute(out)
	for index in range(app.Rooms.COUNT):
		app.start_room(index)
		await frames(20)
		for child in app.world.get_children():
			if child.get_script()!=null and str(child.get_script().resource_path).ends_with("temple_hud.gd"):child.visible=false
		app.world.hazards.app.room.hint=""
		await frames(4)
		var image=root.get_viewport().get_texture().get_image()
		image=image.get_region(Rect2i(0,0,863,1467))
		image.resize(432,734,Image.INTERPOLATE_LANCZOS)
		image.save_png("%s/temple-preview-%02d.png"%[out,index+1])
	quit(0)
