extends SceneTree
var passed=0
var failed=0
var output=""
func _initialize():call_deferred("run")
func check(ok:bool,text:String):
	if ok:passed+=1
	else:failed+=1
	print("PASS " if ok else "FAIL ",text)
func wait_for(predicate:Callable,seconds:float=8)->bool:
	var end=Time.get_ticks_msec()+int(seconds*1000)
	while Time.get_ticks_msec()<end:
		if predicate.call():return true
		await process_frame
	return false
func player():
	var viewport=SubViewport.new();viewport.size=Vector2i(863,1823);viewport.world_2d=World2D.new();viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS;root.add_child(viewport)
	var app=load("res://main.tscn").instantiate();app.test_mode=true;viewport.add_child(app);app.set_process_input(false);app.offer_checked=true;app.open_online_room(0);return app
func shot(app,name:String):
	if output.is_empty():return
	await RenderingServer.frame_post_draw
	app.get_viewport().get_texture().get_image().save_png(output.path_join(name+".png"))
func gui_tap(app,at:Vector2):
	for down in [true,false]:
		var event=InputEventMouseButton.new();event.position=at+app.position;event.button_index=MOUSE_BUTTON_LEFT;event.pressed=down;app.get_viewport().push_input(event)
		await process_frame
func run():
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):output=arg.trim_prefix("--out=");DirAccess.make_dir_recursive_absolute(output)
	var first=player();var second=player()
	var private_check="--private-chat-test" in OS.get_cmdline_user_args()
	if private_check:
		first.coop.connect_room()
		if not await wait_for(func():return not first.coop.code.is_empty(),120):check(false,"Private host connects: "+first.coop.status);finish();return
		second.coop.connect_room(first.coop.code)
		if not await wait_for(func():return first.coop.players.size()==2 and first.coop.players[1]!=null,20):check(false,"Private partner joins");finish();return
		first.coop.choose(0);second.coop.choose(1)
		await wait_for(func():return first.coop.local_character==0 and second.coop.local_character==1)
		first.coop.ready_up();second.coop.ready_up()
		await wait_for(func():return first.coop.both_ready());first.coop.send({"t":"start"})
	else:first.coop.find_partner();second.coop.find_partner()
	var matched=await wait_for(func():return first.screen=="play" and second.screen=="play")
	check(matched,"Two real clients match before the AI fallback")
	if not matched:finish();return
	check(first.coop.chat_supported and second.coop.chat_supported,"Both clients negotiate room chat support")
	first.actors[first.coop.local_character].position=Vector2(735,1400)
	second.actors[second.coop.local_character].position=Vector2(795,1400)
	check(await wait_for(func():return first.pass_in_range() and second.pass_in_range()),"Both online characters meet within physical handoff range")
	first.pass_requested=true
	check(await wait_for(func():return first.boots_owner==1 and second.boots_owner==1),"The first player can request a boot exchange before either task is finished")
	await wait_for(func():return first.transfer_left<=0 and second.transfer_left<=0)
	second.pass_requested=true
	check(await wait_for(func():return first.boots_owner==0 and second.boots_owner==0),"The other player can request the pair back independently")
	await process_frame
	await gui_tap(first,first.team_chat.OPEN_RECT.get_center())
	check(first.team_chat.opened,"The actual chat button accepts a native GUI tap")
	var room_time=first.run_seconds
	check(await wait_for(func():return first.run_seconds>room_time+0.08),"Opening live chat does not freeze the shared room")
	first.team_chat.field.text="Wait by the leaf 🌱"
	first.team_chat.send_text()
	check(await wait_for(func():return second.team_chat.messages.size()==1 and first.team_chat.messages.size()==1),"Typed Unicode text is echoed and delivered exactly once")
	check(second.team_chat.messages[0].value=="Wait by the leaf 🌱" and not second.team_chat.messages[0].ai,"The partner sees the actual player's message")
	second.team_chat.set_open(true);second.team_chat.send_message("emoji","hearts")
	check(await wait_for(func():return first.team_chat.messages.size()==2),"A sculpted emoji reaches the other player")
	await shot(first,"online-team-chat")
	first.team_chat.keyboard_override=roundf(first.get_window().size.y*0.39);first.team_chat.layout(1);await process_frame
	check(first.team_chat.field.get_global_rect().end.y<=first.team_chat.tray.get_global_rect().end.y,"The input stays inside the raised keyboard tray")
	await shot(first,"chat-keyboard-layout")
	first.team_chat.keyboard_override=0;first.team_chat.layout(1)
	first.team_chat.toggle_mute();var before=first.team_chat.messages.size();second.team_chat.sent_at=-100;second.team_chat.send_message("quick","go")
	await wait_for(func():return second.team_chat.messages.size()==3)
	check(first.team_chat.messages.size()==before,"Mute hides the partner without disrupting the connection")
	first.team_chat.toggle_mute();first.team_chat.set_open(false);second.team_chat.set_open(false)
	first.coop.request_pause()
	check(await wait_for(func():return second.screen=="coop_pause"),"Chat does not interfere with shared pause")
	var kept=first.team_chat.messages.size()
	first.coop.socket.close(-1)
	check(await wait_for(func():return first.coop.players.size()==2 and first.coop.players.all(func(p):return p!=null and p.connected) and first.coop.socket!=null and first.coop.socket.get_ready_state()==WebSocketPeer.STATE_OPEN),"A dropped connection rejoins the same room")
	check(first.team_chat.messages.size()==kept,"Reconnecting preserves the local room conversation")
	first.team_chat.sent_at=-100;first.team_chat.send_message("quick","hello")
	check(await wait_for(func():return second.team_chat.messages.back().value=="hello"),"Room chat works again after reconnecting")
	first.action("online_leave")
	check(await wait_for(func():return second.screen=="coop_home"),"Leaving still closes the partner's session")
	check(first.team_chat.messages.is_empty() and second.team_chat.messages.is_empty(),"Both phones discard the conversation on leaving")
	if private_check:finish();return # Keep public-service message tests inside our private room.
	first.coop.find_partner()
	check(await wait_for(func():return first.coop.status=="Waiting for another player…"),"An empty Quick Match reaches the real server queue")
	first.coop.search_deadline=first.coop.now()-1
	check(await wait_for(func():return first.screen=="play" and first.bot!=null),"The expired search safely falls back to the playable Mint companion")
	first.team_chat.set_open(true);await shot(first,"ai-partner-chat")
	second.coop.find_partner()
	check(await wait_for(func():return second.coop.status=="Waiting for another player…"),"A later player cannot match the canceled fallback search")
	check(first.bot!=null and not first.coop.active,"Late arrivals cannot replace the AI game")
	second.coop.leave();first.team_chat.set_open(false)
	finish()
func finish():
	print("RESULT ",passed,"/",passed+failed," live chat and matchmaking checks")
	quit(0 if failed==0 else 1)
