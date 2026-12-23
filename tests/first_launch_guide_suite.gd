extends SceneTree

var save_path: String
var failed := 0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, description: String) -> void:
	print("PASS: " if ok else "FAIL: ",description)
	if not ok:failed+=1

func launch():
	var app=load("res://main.tscn").instantiate()
	app.test_mode=true
	root.add_child(app)
	app.save_path=save_path
	app.load_progress()
	app.screen_age=1.2
	await process_frame
	await process_frame
	return app

func tap(app, at: Vector2) -> void:
	for pressed in [true,false]:
		var event=InputEventScreenTouch.new()
		event.position=at+app.position
		event.pressed=pressed
		app._input(event)

func run() -> void:
	save_path="user://first-launch-guide-%d.json"%OS.get_process_id()
	var fresh=await launch()
	check(fresh.screen=="tutorial" and not fresh.progress.tutorial,"A fresh launch opens How to Play before Home")
	check(not FileAccess.file_exists(save_path),"Opening the guide alone does not mark it complete")
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--guide-screenshot="):
			await RenderingServer.frame_post_draw
			check(root.get_texture().get_image().save_png(arg.trim_prefix("--guide-screenshot="))==OK,"Rendered the first-launch guide")
	fresh.test_mode=false
	tap(fresh,fresh.SecondaryMenus.BEGIN.get_center())
	fresh.test_mode=true
	check(fresh.screen=="coop_home" and fresh.coop.level==0,"Play Together opens the first room's mode picker")
	var saved=JSON.parse_string(FileAccess.get_file_as_string(save_path))
	check(saved is Dictionary and saved.get("tutorial",false),"Continuing saves the guide acknowledgment locally")
	fresh.queue_free()
	await process_frame
	var returning=await launch()
	check(returning.screen=="home","A second launch goes directly to Home")
	returning.action("settings")
	returning.action("help")
	check(returning.screen=="help" and returning.hit(returning.SecondaryMenus.HELP_BACK.get_center())=="back","Settings can still open the original help page")
	tap(returning,returning.SecondaryMenus.HELP_BACK.get_center())
	check(returning.screen=="settings","The help page returns to Settings")
	returning.queue_free()
	await process_frame
	var legacy=FileAccess.open(save_path,FileAccess.WRITE)
	legacy.store_string(JSON.stringify({"rules_version":9,"completed":[0],"tutorial":false}))
	legacy.close()
	var previous_player=await launch()
	check(previous_player.screen=="home" and previous_player.latest_room()==1,"Existing saves with completed rooms skip onboarding and keep their progress")
	previous_player.queue_free()
	DirAccess.remove_absolute(save_path)
	print("First-launch guide failures: ",failed)
	quit(failed)
