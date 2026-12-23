extends SceneTree
var checks=0
var failures=[]
func _initialize():call_deferred("run")
func check(ok: bool,message: String):
	checks+=1
	if not ok:failures.append(message)
	print("PASS: " if ok else "FAIL: ",message)
func until(predicate: Callable,seconds: float)->bool:
	var end=Time.get_ticks_msec()+int(seconds*1000)
	while Time.get_ticks_msec()<end:
		if predicate.call():return true
		await process_frame
	return false
func run():
	var app=load("res://main.tscn").instantiate();root.add_child(app);app.test_mode=true;app.set_process_input(false)
	await process_frame
	app.set_screen("coop_home")
	var net=app.coop
	net.endpoint="ws://127.0.0.1:8790/play";net.test_transport=true
	net.connect_room()
	app.coop_ui.action("online_back")
	check(net.deadline==0 and net.reconnect_at==0 and net.socket==null and app.screen=="home","Back cancels a waiting connection cleanly")
	app.set_screen("coop_home");net.connect_room()
	var started=net.now();var original_deadline=net.deadline
	await create_timer(3).timeout
	net.connect_room()
	check(net.deadline==original_deadline,"Repeated create taps preserve the original attempt")
	check(await until(func():return net.status.begins_with("Waking online rooms"),6),"A slow connection shows a clear wake-up message")
	if "--capture-online" in OS.get_cmdline_user_args():
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("user://online-v20-waking.png")
	await until(func():return net.now()-started>36,40)
	check(net.code.is_empty() and net.deadline>net.now() and app.screen=="coop_home","A server waking for more than 35 seconds does not time out")
	check(await until(func():return not net.code.is_empty() and app.screen=="coop_lobby",30),"The room opens automatically when the delayed service becomes available")
	check(net.deadline==0 and net.status.is_empty(),"Successful connection clears the waiting state")
	net.leave();await create_timer(0.2).timeout
	print("RESULT: %d/%d"%[checks-failures.size(),checks])
	app.queue_free();await process_frame;quit(0 if failures.is_empty() else 1)
