extends SceneTree
## Manual visual debugger: no navigation or plan-following human agent.
## Keys advance a small amount of real game physics, then freeze for inspection.
class ManualControls extends Node:
	var app
	var ticks=0
	var artifact_dir=""
	func snapshot():
		if artifact_dir.is_empty():return
		await RenderingServer.frame_post_draw
		var frame=get_viewport().get_texture().get_image()
		frame.resize(431,911,Image.INTERPOLATE_LANCZOS)
		frame.save_png(artifact_dir+"/room12-manual-latest.png")
		if app.screen in ["clear","reunion"]:frame.save_png(artifact_dir+"/room12-manual-result.png")
	func _input(event):
		if not event is InputEventKey or not event.pressed or event.echo:return
		if event.keycode==KEY_LEFT:app.key_direction=-1
		elif event.keycode==KEY_RIGHT:app.key_direction=1
		elif event.keycode==KEY_C:app.key_direction=0
		elif event.keycode!=KEY_PERIOD:app._input(event)
		ticks=240 if event.keycode==KEY_PERIOD else 30
		app.set_physics_process(true)
		print("MANUAL_KEY ",event.as_text()," phase ",app.bot.phase," boots ",app.boots_owner," positions ",app.actors[0].position," ",app.actors[1].position," seeds ",app.collected_keys.keys())
	func _physics_process(_delta):
		if ticks>0:
			ticks-=1
			if ticks==0:
				app.set_physics_process(false)
				print("MANUAL_STATE ",app.screen," phase ",app.bot.phase," boots ",app.boots_owner," positions ",app.actors[0].position," ",app.actors[1].position)
				call_deferred("snapshot")
func _initialize():call_deferred("run")
func run():
	var app=load("res://main.tscn").instantiate();app.test_mode=true;root.add_child(app);app.set_process_input(false);app.progress.completed=range(120)
	app.start_bot_room(11);app.set_physics_process(false)
	if "--recorded-room12" in OS.get_cmdline_user_args():
		app.collected_keys={0:1,1:1,2:0,3:0,4:1,5:0};app.bot.phase=24;app.set_boots_owner(1,false);app.transfer_left=0
		app.actors[0].position=Vector2(632.7623,610);app.actors[1].position=Vector2(741.9675,610)
		for actor in app.actors:actor.velocity=Vector2.ZERO;actor.reset_physics_interpolation()
		for frame in range(4):
			for actor in app.actors:actor.velocity.y=30;actor.step(1.0/120.0)
			await physics_frame
	var controls=ManualControls.new();controls.app=app;root.add_child(controls)
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--artifacts="):controls.artifact_dir=arg.trim_prefix("--artifacts=")
	controls.snapshot()
	DisplayServer.window_set_title("ONE PAIR · Manual Room 12 · arrows / jump / pass / . / C stop")
