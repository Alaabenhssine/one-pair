extends SceneTree
## Renders new cosmetics in a real room: dyed boots, trails and palettes.
var app
func _initialize():call_deferred("run")
func frames(n):
	for i in range(n):await physics_frame
func run():
	var out="user://cosmetics-review"
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):out=arg.trim_prefix("--out=")
	DirAccess.make_dir_recursive_absolute(out)
	app=load("res://main.tscn").instantiate();root.add_child(app);app.test_mode=true;app.set_process_input(false)
	await frames(3)
	var looks=[["midnight","rainbow","candy"],["bubblegum","hearts","cherry-blossom"],["ocean","bubbles","snowfall"],["cherry","leafy","autumn"],["lavender","sparkle","meadow"],["snow","petals","sea-glass"]]
	for look in looks:
		var c=app.progress.collection
		for id in look:if not id in c.owned:c.owned.append(id)
		c.equipped.boots=look[0];c.equipped.trail=look[1];c.equipped.theme=look[2]
		app.start_room(7);await frames(5)
		app.key_direction=1.0;await frames(70);app.jump_requested=true;await frames(25)
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(out+"/"+look[0]+".png");print("LOOK ",look)
	quit()
