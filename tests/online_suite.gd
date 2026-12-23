extends SceneTree
var apps=[]
var checks=0
var failures=[]
var capture=false
var folder="user://online-v19-review"
func _initialize():call_deferred("run")
func frames(n: int):
	for i in range(n):await physics_frame
func check(ok: bool,message: String):
	checks+=1
	if not ok:failures.append(message)
	print("PASS: " if ok else "FAIL: ",message)
func until(predicate: Callable,seconds: float=6)->bool:
	var end=Time.get_ticks_msec()+int(seconds*1000)
	while Time.get_ticks_msec()<end:
		if predicate.call():return true
		await process_frame
	return false
func place(app,identity: int,at: Vector2):
	var actor=app.actors[identity]
	actor.position=at;actor.velocity=Vector2.ZERO;actor.feet_ready=false;actor.reset_physics_interpolation()
func shot(app,name: String):
	if not capture:return
	await RenderingServer.frame_post_draw
	app.get_viewport().get_texture().get_image().save_png(folder+"/"+name+".png")
func start_room(index: int)->bool:
	var host=apps[0];var guest=apps[1]
	host.coop.request_pause()
	if not await until(func():return host.coop.phase=="paused" and guest.coop.phase=="paused"):return setup_failed("pause before room selection")
	host.coop.send({"t":"lobby"})
	if not await until(func():return host.screen=="coop_lobby" and guest.screen=="coop_lobby"):return setup_failed("return to lobby")
	# A same-level command also clears readiness. Never treat the already-equal
	# level value as its acknowledgement, then race the guest's ready command.
	if host.coop.level!=index:host.coop.select_level(index)
	if not await until(func():return host.coop.level==index and guest.coop.level==index):return setup_failed("room selection")
	host.coop.ready_up();guest.coop.ready_up()
	if not await until(func():return host.coop.both_ready() and guest.coop.both_ready()):return setup_failed("both ready")
	host.coop.send({"t":"start"})
	if not await until(func():return host.screen=="play" and guest.screen=="play" and host.level==index and guest.level==index):return setup_failed("start confirmed")
	await frames(30)
	return true
func setup_failed(step: String)->bool:
	check(false,"Network fixture could not confirm "+step)
	for app in apps:print("SETUP DEBUG ",app.coop.slot," phase ",app.coop.phase," status ",app.coop.status," players ",app.coop.players)
	return false
func run():
	capture="--capture-online" in OS.get_cmdline_user_args();DirAccess.make_dir_recursive_absolute(folder)
	for i in range(2):
		var viewport=SubViewport.new();viewport.size=Vector2i(863,1823);viewport.world_2d=World2D.new();viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS;root.add_child(viewport)
		var app=load("res://main.tscn").instantiate();viewport.add_child(app);app.test_mode=true;app.set_process_input(false);app.progress.completed=range(46)
		app.coop.test_transport=true
		if app.coop.endpoint.is_empty():app.coop.endpoint="ws://127.0.0.1:8787/play"
		apps.append(app)
	await frames(3)
	var host=apps[0];var guest=apps[1]
	var packaged_config=ConfigFile.new()
	check(packaged_config.load("res://online.cfg")==OK and str(packaged_config.get_value("service","url","")).begins_with("wss://"),"The game includes its secure internet service configuration")
	host.set_screen("coop_home");await shot(host,"01-online-home")
	host.progress.collection.equipped.boots="raincloud";guest.progress.collection.equipped.friend="scarf"
	host.coop.connect_room()
	if not await until(func():return host.coop.code!=""):
		check(false,"Host connects to relay");finish();return
	guest.coop.connect_room(host.coop.code)
	check(await until(func():return guest.coop.slot==1 and host.coop.players[1]!=null),"Two independent game worlds join the same private room")
	host.coop.choose(0);guest.coop.choose(1)
	await until(func():return host.coop.local_character==0 and guest.coop.local_character==1)
	host.coop.ready_up();guest.coop.ready_up()
	check(await until(func():return host.coop.both_ready()),"Each player chooses a different character and both ready states synchronize")
	await shot(host,"02-ready-lobby")
	host.coop.send({"t":"start"})
	check(await until(func():return host.screen=="play" and guest.screen=="play"),"Both players enter the same level")
	await frames(30)
	check(host.actors[0].boot_style=="raincloud" and guest.actors[0].boot_style=="raincloud" and host.actors[1].scarf and guest.actors[1].scarf,"Each player's chosen character cosmetics match on both phones")
	check([host,guest].all(func(a):return ["left","right","drop","jump","pass"].all(func(id):return a.hitboxes.any(func(h):return h.id==id)) and a.hitboxes.any(func(h):return h.id=="ride")==not a.room.get("flowers",[]).is_empty()),"Both online players have their core controls, with RIDE available in flower rooms")
	var h_before=host.actors[0].position;var g_before=guest.actors[1].position
	host.key_direction=1;guest.key_direction=-1;host.jump_requested=true;guest.jump_requested=true
	await frames(35)
	check(host.actors[0].position.x>h_before.x+20 and guest.actors[1].position.x<g_before.x-20 and host.actors[0].position.y<h_before.y-60 and guest.actors[1].position.y>=g_before.y-4,"Both players move immediately; only the boot wearer jumps")
	host.key_direction=0;guest.key_direction=0;await frames(160)
	check(await until(func():return host.actors[1].position.distance_to(guest.actors[1].position)<4 and guest.actors[0].position.distance_to(host.actors[0].position)<4),"Both views converge to the same character positions after movement")
	# Give each identity a clear floor before checking the shared ability change.
	place(host,0,Vector2(350,1398));place(guest,1,Vector2(480,1398));await frames(30)
	guest.pass_requested=true
	check(await until(func():return host.boots_owner==1 and guest.boots_owner==1),"Guest PASS transfers the boots on both views")
	check(host.coop.local_character==0 and guest.coop.local_character==1 and host.actors[0].rolling and guest.actors[1].shows_boots,"Passing keeps each player's chosen character and changes its ability")
	await frames(45);h_before=host.actors[0].position;g_before=guest.actors[1].position
	host.jump_requested=true;guest.jump_requested=true;await frames(20)
	check(absf(host.actors[0].position.y-h_before.y)<2 and guest.actors[1].position.y<g_before.y-70,"After transfer Coral jumps while barefoot Mint cannot")
	await frames(140);host.pass_requested=true;guest.pass_requested=true
	check(await until(func():return host.boots_owner==0 and guest.boots_owner==0 and host.passes==2 and guest.passes==2),"Simultaneous PASS taps commit one transfer, not two")
	await frames(45)
	check(host.passes==2 and guest.passes==2,"A delayed duplicate cannot take the boots back")
	await shot(host,"03-host-play");await shot(guest,"04-guest-play")
	guest.coop.request_pause()
	check(await until(func():return host.screen=="coop_pause" and guest.screen=="coop_pause"),"Either player can pause both games")
	var positions=[host.actors[0].position,guest.actors[1].position];await frames(45)
	check(positions==[host.actors[0].position,guest.actors[1].position],"Pause freezes both locally controlled characters")
	await shot(host,"05-paused")
	host.coop.ready_up();guest.coop.ready_up()
	check(await until(func():return host.screen=="play" and guest.screen=="play"),"Both players must be ready to resume")
	guest.coop.socket.close(-1)
	check(await until(func():return host.screen=="coop_pause" and guest.screen=="coop_pause"),"Losing a connection pauses the pair instead of leaving a character moving")
	var reconnected=await until(func():return guest.coop.socket!=null and guest.coop.socket.get_ready_state()==WebSocketPeer.STATE_OPEN and host.coop.players[1].connected,8)
	check(reconnected,"Reconnection restores the same character and private room")
	if not reconnected:
		print("RECONNECT DEBUG ",guest.coop.status," state ",guest.coop.socket.get_ready_state() if guest.coop.socket else -1," connecting ",guest.coop.connecting," pending ",guest.coop.pending.get("t","")," due ",guest.coop.reconnect_at," now ",guest.coop.now()," players ",host.coop.players)
		finish();return
	host.coop.ready_up();guest.coop.ready_up();await until(func():return host.screen=="play" and guest.screen=="play")
	if not await start_room(0):finish();return
	place(host,0,Vector2(80,358));place(guest,1,Vector2(80,358));await frames(70)
	check(not host.gate_open and not guest.gate_open,"Two online players on one button cannot unlock the door")
	place(guest,1,Vector2(790,698))
	check(await until(func():return host.gate_open and guest.gate_open),"Separate simultaneous buttons unlock the same gate on both phones")
	check(await until(func():return guest.pad_owners==host.pad_owners and guest.pad_owners==[0,1]),"Both phones light the same pressed buttons")
	if not host.gate_open or not guest.gate_open:
		for app in apps:
			print("GATE DEBUG ",app.coop.slot," room ",app.level," screen ",app.screen," status ",app.coop.status," pads ",app.pad_owners," charge ",app.gate_charge)
			for actor in app.actors:print(" ACTOR ",actor.identity," at ",actor.position," grounded ",actor.grounded()," velocity ",actor.velocity," support ",actor.network_support)
	# Completion fixture isolates synchronization; full routes are checked separately.
	host.collected_keys={0:0,1:1};place(host,0,Vector2(770,1398));place(guest,1,Vector2(770,1398))
	check(await until(func():return host.screen=="coop_clear" and guest.screen=="coop_clear",5),"Both players receive one shared level completion")
	check(host.progress.coop_bests.has("0") and guest.progress.coop_bests.has("0") and not host.progress.bests.has("0") and not guest.progress.bests.has("0"),"Co-op progress is saved for both without overwriting solo pass records")
	await shot(guest,"06-together-clear")
	guest.coop.socket.close(-1)
	await until(func():return not host.coop.players[1].connected)
	check(await until(func():return guest.coop.socket!=null and guest.coop.socket.get_ready_state()==WebSocketPeer.STATE_OPEN and host.coop.players[1].connected and guest.screen=="coop_clear" and guest.progress.coop_bests.has("0"),8),"Reconnecting after completion restores the result and earned progress")
	host.coop.ready_up();await frames(25)
	check(guest.screen=="coop_clear","One ready player cannot advance the other alone")
	guest.coop.ready_up()
	check(await until(func():return host.level==1 and guest.level==1 and host.screen=="play" and guest.screen=="play"),"Both ready players advance to the next distinct room together")
	if not await start_room(11):finish();return
	place(host,0,Vector2(host.world.lift_body.position.x+80,host.world.lift_position-1))
	place(guest,1,Vector2(guest.world.lift_body.position.x+80,guest.world.lift_position-1))
	await frames(240)
	for app in apps:print("LIFT DEBUG ",app.coop.slot," phase ",app.coop.phase," screen ",app.screen," status ",app.coop.status," positions ",app.actors[0].position," / ",app.actors[1].position," deck ",app.world.lift_position," cycle ",app.world.lift_phase," ping ",app.coop.ping_ms)
	check(absf(host.actors[0].position.y-host.world.lift_position)<4 and absf(guest.actors[1].position.y-guest.world.lift_position)<4 and host.actors[0].position.y<1300 and guest.actors[1].position.y<1300,"Each player rides the shared moving lift on their own phone")
	check(host.world.lift_active and guest.world.lift_active,"Both phones display the active lift indicator")
	await shot(guest,"07-shared-lift")
	host.coop.request_pause();await until(func():return guest.screen=="coop_pause")
	host.coop.send({"t":"lobby"});await until(func():return guest.screen=="coop_lobby")
	host.coop.choose(0);guest.coop.choose(1);await until(func():return host.coop.local_character==-1 and guest.coop.local_character==-1)
	host.coop.choose(1);guest.coop.choose(0);host.coop.select_level(3)
	check(await until(func():return host.coop.local_character==1 and guest.coop.local_character==0 and guest.coop.level==3),"Players can release their choices and swap characters in the lobby")
	for app in apps:print("LOBBY DEBUG ",app.coop.slot," phase ",app.coop.phase," screen ",app.screen," status ",app.coop.status," characters ",host.coop.local_character,"/",guest.coop.local_character," level ",app.coop.level)
	host.coop.ready_up();guest.coop.ready_up()
	if not await until(func():return host.coop.both_ready() and guest.coop.both_ready()):setup_failed("both ready after swapping");finish();return
	host.coop.send({"t":"start"})
	if not await until(func():return host.screen=="play" and guest.screen=="play" and guest.level==3):setup_failed("start after swapping");finish();return
	await frames(180)
	check(host.actors[1].locally_controlled and guest.actors[0].locally_controlled and guest.actors[0].position.y<1320 and absf(guest.actors[0].position.y-guest.world.lift_position)<4,"With the creator as Coral, its held switch still powers Mint's lift on the other phone")
	await shot(guest,"08-partner-lift")
	guest.coop.leave();await until(func():return host.screen=="coop_home")
	check(not host.coop.active and host.coop.code.is_empty(),"Leaving ends the room cleanly for the other player")
	finish()
func finish():
	for app in apps:app.coop.leave()
	var f=FileAccess.open(folder+"/report.json",FileAccess.WRITE);f.store_string(JSON.stringify({"checks":checks,"passed":checks-failures.size(),"failures":failures},"  "));f.close()
	print("RESULT: ",checks-failures.size(),"/",checks);quit(failures.size())
