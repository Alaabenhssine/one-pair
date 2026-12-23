extends SceneTree

var failures=0
var checks=0
var capture_dir=""

func _initialize():
	call_deferred("run")

func check(ok: bool, message: String):
	checks+=1
	if not ok:failures+=1
	print("PASS: " if ok else "FAIL: ",message)

func wait_for(predicate: Callable, seconds: float=6.0)->bool:
	var end=Time.get_ticks_msec()+int(seconds*1000)
	while Time.get_ticks_msec()<end:
		if predicate.call():return true
		await process_frame
	return false

func player():
	var viewport=SubViewport.new()
	viewport.size=Vector2i(863,1823)
	viewport.world_2d=World2D.new()
	viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)
	var app=load("res://main.tscn").instantiate()
	app.test_mode=true
	viewport.add_child(app)
	app.set_process_input(false)
	app.open_online_room(0)
	return app

func tap(app, rect: Rect2):
	for pressed in [true,false]:
		var event=InputEventScreenTouch.new()
		event.index=0
		event.position=rect.get_center()+app.position
		event.pressed=pressed
		app._input(event)

func shot(app, name: String):
	if capture_dir.is_empty():return
	await RenderingServer.frame_post_draw
	app.get_viewport().get_texture().get_image().save_png(capture_dir.path_join(name+".png"))

func run():
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):capture_dir=arg.trim_prefix("--out=")
	if not capture_dir.is_empty():DirAccess.make_dir_recursive_absolute(capture_dir)
	var first=player()
	var second=player()
	first.progress.completed=range(8)
	first.open_online_room(6)
	await process_frame
	await shot(first,"play-together")
	tap(first,first.coop_ui.QUICK_MATCH)
	check(await wait_for(func():return first.coop.status=="Waiting for another player…" and first.screen=="coop_match"),"Quick Match enters the server queue through the touch button")
	check(not first.coop.active and first.coop.deadline==0,"A healthy search stays open until a player joins or cancels")
	await shot(first,"finding-a-partner")
	tap(first,first.coop_ui.CANCEL_MATCH)
	check(first.screen=="coop_home" and first.coop.socket==null,"Cancel Search leaves the queue and returns to the online menu")
	tap(second,second.coop_ui.QUICK_MATCH)
	check(await wait_for(func():return second.coop.status=="Waiting for another player…"),"Another player stays queued after the first player cancels")
	second.back()
	check(second.screen=="coop_home" and second.coop.socket==null,"System Back cancels a search")
	tap(first,first.coop_ui.QUICK_MATCH)
	check(await wait_for(func():return first.coop.status=="Waiting for another player…"),"A canceled player can start another search")
	tap(second,second.coop_ui.QUICK_MATCH)
	var paired=await wait_for(func():return first.screen=="play" and second.screen=="play")
	check(paired,"Two game clients automatically start without a code or a ready screen")
	if not paired:
		finish()
		return
	check(first.coop.quick_match and second.coop.quick_match and first.coop.code==second.coop.code,"Both clients are in the same Quick Match session")
	check(first.level==0 and second.level==0,"The shared starting room is unlocked for both players")
	check(first.coop.local_character in [0,1] and second.coop.local_character==1-first.coop.local_character,"Each player is assigned a different character")
	for app in [first,second]:
		check(app.actors[app.coop.local_character].locally_controlled and not app.actors[1-app.coop.local_character].locally_controlled,"Each client controls just its assigned character")
	await shot(first,"matched-room")
	first.coop.socket.close(-1)
	check(await wait_for(func():return second.screen=="coop_pause"),"A dropped match connection pauses the partner's game")
	var restored=await wait_for(func():return first.coop.players.size()==2 and second.coop.players.all(func(p):return p.connected) and first.screen=="coop_pause")
	check(restored,"A disconnected player rejoins the same match")
	if restored:
		first.action("online_ready")
		second.action("online_ready")
		check(await wait_for(func():return first.screen=="play" and second.screen=="play"),"Both players can resume the Quick Match")
	var failed_epoch=first.coop.epoch
	second.fail_room(second.coop.local_character,"acorn")
	check(await wait_for(func():return first.screen=="retry" and second.screen=="retry"),"A guest hazard plays the knockout and opens Retry on both clients")
	check(first.retry_actor==second.retry_actor and first.retry_reason=="acorn","Both players see the same failure")
	second.coop.socket.close(1000,"test disconnect")
	check(not second.coop.can_retry(),"Retry is unavailable while this client's connection closes")
	check(await wait_for(func():return first.coop.can_retry() and second.coop.can_retry()),"Reconnection restores the retry screen")
	tap(second,second.Stars.RETRY_BUTTON)
	check(await wait_for(func():return first.screen=="play" and second.screen=="play" and first.coop.epoch==failed_epoch+1),"The guest can restart both players in a new attempt")
	check(first.collected_keys.is_empty() and second.collected_keys.is_empty() and first.coop.local_character!=second.coop.local_character,"The new attempt clears room state and keeps character assignments")
	# A recovering phone can receive the current snapshot without having seen
	# the start packet that advanced the room while it was offline.
	second.coop.epoch=failed_epoch
	second.collected_keys={0:0}
	second.coop.receive({"t":"room","phase":"playing","epoch":first.coop.epoch,"level":first.level,"players":second.coop.players})
	check(second.coop.epoch==first.coop.epoch and second.collected_keys.is_empty(),"A snapshot repairs a missed restart packet")
	first.coop.request_pause()
	first.action("online_leave")
	check(await wait_for(func():return second.screen=="coop_home" and not second.coop.active),"Leaving returns the partner to the online menu")
	finish()

func finish():
	print("RESULT ",checks-failures,"/",checks)
	quit(0 if failures==0 else 1)
