extends Node
## Two-player sessions. Each peer owns one character, and the host coordinates
## gates, collectibles and completion.
const PROTOCOL=16
const LEGACY_PROTOCOL=11
const ORIGINAL_CAMPAIGN_SIZE=5
const INITIAL_CONNECT_TIMEOUT=120.0
const BOT_FALLBACK_SECONDS=20.0
var search_deadline=INF
var chat_supported=false
var app
var socket: WebSocketPeer
var closing_sockets=[]
var endpoint=""
var status=""
var code=""
var token=""
var slot=-1
var local_character=-1
var players=[]
var phase=""
var epoch=0
var level=0
var active=false
var quick_match=false
var connecting=false
var pending={}
var deadline=0.0
var connect_started=0.0
var reconnect_at=0.0
var last_heard=0.0
var last_ping=0.0
var ping_ms=0
var seq=0
var send_clock=0.0
var world_clock=0.0
var finish_requested=false
var pose_samples=[]
var world_samples=[]
var latest_world={}
var last_pose_seq=-1
var pause_reason=""
var test_transport=false
var simulation_only=false
var desired_level=0
var session_protocol=PROTOCOL
var support_deck: Node2D
var support_width=0.0
var support_motion=Vector2.ZERO

func now()->float:return Time.get_ticks_msec()/1000.0
func is_host()->bool:return slot==0
func room_limit()->int:return app.Rooms.COUNT if session_protocol>=PROTOCOL else ORIGINAL_CAMPAIGN_SIZE
func _ready():
	var config=ConfigFile.new()
	if config.load("res://online.cfg")==OK:endpoint=str(config.get_value("service","url",""))
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--relay="):endpoint=arg.trim_prefix("--relay=")
		if arg=="--online-test":test_transport=true
func send(message: Dictionary):
	if socket and socket.get_ready_state()==WebSocketPeer.STATE_OPEN:
		if socket.get_current_outbound_buffered_amount()>100000:return
		socket.send_text(JSON.stringify(message))
func connect_room(join_code: String=""):
	var request={"t":"create"} if join_code.is_empty() else {"t":"join","code":join_code.to_upper()}
	connect_request(request)

func find_partner():
	if connect_request({"t":"match","level":clampi(level,0,app.unlocked_room())}):
		search_deadline=now()+BOT_FALLBACK_SECONDS
		app.set_screen("coop_match")

func search_remaining()->float:
	return maxf(0,search_deadline-now()) if is_finite(search_deadline) else BOT_FALLBACK_SECONDS

func try_bot_fallback()->bool:
	if not is_finite(search_deadline) or not token.is_empty() or active or app.screen!="coop_match" or search_remaining()>0:return false
	var target=level
	# Close and dequeue before creating the local room. A late welcome cannot
	# replace an ongoing AI game; a welcome already read in this tick wins.
	app.start_bot_room(target,true)
	return true

func connect_request(request: Dictionary)->bool:
	# Repeated taps must not restart a sleeping service's connection attempt.
	if deadline>now() and token.is_empty():return false
	if not endpoint.begins_with("wss://") and not (test_transport and endpoint.begins_with("ws://127.0.0.1:")):
		status="Online rooms are not connected yet.";return false
	desired_level=level;leave(false)
	pending=request
	pending.protocol=PROTOCOL
	var equipped=app.progress.collection.equipped
	pending.profile={"boots":equipped.boots,"scarf":equipped.friend!="bare","friend":equipped.friend,"theme":equipped.theme,"trail":equipped.get("trail","no-trail")}
	connect_started=now();deadline=connect_started+INITIAL_CONNECT_TIMEOUT;status="Connecting…";open_socket()
	return true
func open_socket():
	socket=WebSocketPeer.new();socket.inbound_buffer_size=131072;socket.outbound_buffer_size=131072
	socket.max_queued_packets=128;socket.heartbeat_interval=5.0
	connecting=true;last_heard=now();reconnect_at=0
	if socket.connect_to_url(endpoint)!=OK:
		connecting=false;reconnect_at=now()+2
func leave(notify_peer: bool=true):
	if notify_peer:send({"t":"leave"})
	if socket:
		socket.poll();socket.close(1000,"left" if notify_peer else "reset");closing_sockets.append({"socket":socket,"until":now()+2});socket=null
	active=false;quick_match=false;connecting=false;code="";token="";slot=-1;local_character=-1
	session_protocol=PROTOCOL
	players=[];phase="";pending={};deadline=0;connect_started=0;reconnect_at=0;status=""
	pose_samples.clear();world_samples.clear();latest_world={}
	search_deadline=INF;chat_supported=false
	if app.team_chat:app.team_chat.reset()
func request_pass():send({"t":"pass","epoch":epoch,"passes":app.passes})
func choose(character: int):send({"t":"choose","character":character})
func my_ready()->bool:
	return slot>=0 and slot<players.size() and players[slot]!=null and bool(players[slot].ready)
func ready_up():
	if slot>=0 and players.size()==2 and players[slot]!=null:
		send({"t":"ready","ready":not players[slot].ready})
func select_level(value:int):
	if value>=room_limit():
		status="Rooms 61–120 need an updated online service. You can play them with Mint offline."
		return
	send({"t":"level","level":clampi(value,0,app.unlocked_room())})
func request_pause():
	if active:
		send({"t":"pause"});show_pause("player")
func show_pause(reason: String):
	pause_reason=reason;app.key_direction=0;app.jump_requested=false;app.pointer_ids.clear()
	if active:app.set_screen("coop_pause")
func request_finish():
	if finish_requested:return
	finish_requested=true
	send_world()
	send({"t":"finish","epoch":epoch})
func report_failure(character: int,reason: String):
	send({"t":"failed","epoch":epoch,"character":character,"reason":reason})
func can_retry()->bool:
	return phase=="retry" and socket!=null and socket.get_ready_state()==WebSocketPeer.STATE_OPEN and players.size()==2 and players.all(func(player):return player!=null and player.connected)
func retry_failed_room():
	if can_retry():send({"t":"retry","epoch":epoch})
	else:status="Waiting for both players to reconnect."
func both_ready()->bool:
	return players.size()==2 and players.all(func(p):return p!=null and p.connected and p.character>=0 and p.ready)
func tick(delta: float):
	for i in range(closing_sockets.size()-1,-1,-1):
		var closing=closing_sockets[i];closing.socket.poll()
		if closing.socket.get_ready_state()==WebSocketPeer.STATE_CLOSED or now()>closing.until:closing_sockets.remove_at(i)
	if simulation_only:return
	if socket:
		socket.poll()
		var state=socket.get_ready_state()
		if state==WebSocketPeer.STATE_OPEN:
			if connecting:
				connecting=false;socket.set_no_delay(true);send(pending);last_heard=now()
			while socket and socket.get_available_packet_count()>0:
				var raw=socket.get_packet()
				if raw.size()>16384:continue
				var message=JSON.parse_string(raw.get_string_from_utf8())
				if message is Dictionary:receive(message);last_heard=now()
			if socket==null:return
			if now()-last_ping>1:
				last_ping=now();send({"t":"ping","stamp":Time.get_ticks_msec()})
			if now()-last_heard>5:socket.close(-1)
		elif state==WebSocketPeer.STATE_CLOSED:
			socket=null;connecting=false
			if not token.is_empty():
				if deadline==0:deadline=now()+40
				pending={"t":"resume","protocol":session_protocol,"code":code,"token":token}
				status="Reconnecting to your friend…"
				if phase!="retry":show_pause("connection")
				reconnect_at=now()+1
			elif app.screen=="coop_match" and deadline==0:
				connect_started=now();deadline=connect_started+INITIAL_CONNECT_TIMEOUT
				status="Reconnecting to Quick Match…";reconnect_at=now()+1
			elif deadline>now():reconnect_at=now()+2
			elif deadline==0:status="Could not connect. Please try again."
	if reconnect_at>0 and now()>=reconnect_at and deadline>now():open_socket()
	if try_bot_fallback():return
	if deadline>now() and token.is_empty() and now()-connect_started>6:
		status="Waking online rooms… Please wait."
	if deadline>0 and now()>deadline:
		leave(false);status="Connection timed out. Please try again.";app.set_screen("coop_home")
	if active and app.actors.size()==2 and not pose_samples.is_empty() and app.screen in ["play","reunion"]:
		var pose=sample_pose()
		var remote=app.actors[1-local_character];remote.apply_network_pose(pose)
		# Describe riders relative to their deck so internet delay never makes
		# a friend float below the lift or falsely stop a partner-powered ride.
		var deck=app.world.lift_body if remote.network_support==1 else app.world.ferry_body if remote.network_support==2 else null
		if deck and remote.network_floor:remote.position=deck.position+Vector2(remote.network_support_x,0)
	app.queue_redraw()
func receive(m: Dictionary):
	match str(m.get("t","")):
		"searching":
			if app.screen=="coop_match" and token.is_empty():
				deadline=0;status="Waiting for another player…"
		"welcome":
			slot=int(m.slot);token=str(m.token);code=str(m.code);deadline=0;status=""
			search_deadline=INF;chat_supported=bool(m.get("chat",false))
			session_protocol=int(m.get("protocol",PROTOCOL))
			quick_match=m.get("mode")=="match"
			if not quick_match:
				if slot==0 and not active:select_level(desired_level)
				if not active:app.set_screen("coop_lobby")
				elif phase!="retry":app.set_screen("coop_pause")
		"room":
			status=""
			players=m.players;level=int(m.level)
			if session_protocol<PROTOCOL and level>=ORIGINAL_CAMPAIGN_SIZE:
				leave();status="This room needs the updated game on both phones.";return
			if slot>=0 and players.size()==2 and players[slot]!=null:local_character=int(players[slot].character)
			# A reconnect can deliver the room snapshot before the original start packet reached us.
			var room_phase=str(m.phase)
			var room_epoch=int(m.epoch)
			if room_phase!="lobby" and room_epoch>0 and (room_epoch!=epoch or (quick_match and not active)):
				start_session(level,room_epoch)
			phase=room_phase
			if phase=="lobby":
				if not (quick_match and app.screen=="coop_match" and int(m.epoch)==0):
					active=false;app.set_screen("coop_lobby")
			elif phase=="paused" and active:show_pause(pause_reason)
			elif phase=="clear" and active:app.set_screen("coop_clear")
			elif phase=="retry" and active and m.get("failure") is Dictionary:
				app.begin_retry(int(m.failure.character),str(m.failure.reason))
			app.configure_buttons()
		"start":
			start_session(int(m.level),int(m.epoch))
		"chat":
			if not token.is_empty() and app.team_chat:app.team_chat.receive(m)
		"motion":
			if not active or int(m.get("epoch",-1))!=epoch or int(m.get("character",-1))==local_character:return
			if not m.get("data") is Array or m.data.size()!=34 or int(m.seq)<=last_pose_seq:return
			var previous_vy=float(pose_samples.back().data[3]) if not pose_samples.is_empty() else 0.0
			if is_host() and previous_vy>=0 and float(m.data[3])< -900:
				var spring=app.world.on_mushroom(app.actors[1-local_character])
				if spring>=0:app.world.spring_pulses[spring]=0.35;app.play_sound("bounce")
			last_pose_seq=int(m.seq);pose_samples.append({"at":now(),"data":m.data})
			while pose_samples.size()>5:pose_samples.pop_front()
		"pass":
			if active and is_host() and int(m.get("epoch",-1))==epoch and int(m.get("passes",-1))==app.passes:
				if not app.try_pass():send({"t":"pass_denied","epoch":epoch})
		"bell":
			if active and is_host() and app.screen=="play" and int(m.get("epoch",-1))==epoch:
				var identity=int(m.get("character",-1))
				if identity in [0,1] and identity!=local_character:
					if app.world.toys.request_bell(app.actors[identity],int(m.get("index",-1))):send_world()
		"pass_denied":
			if active and int(m.get("epoch",-1))==epoch:app.toast("Move out from under the ceiling, then pass.")
		"world":
			if not active or (is_host() and phase!="clear") or int(m.get("epoch",-1))!=epoch:return
			latest_world=m.data;world_samples.append({"at":now(),"data":m.data})
			while world_samples.size()>5:world_samples.pop_front()
			apply_shared(latest_world)
			if phase=="clear":app.complete_room()
		"paused":show_pause(str(m.get("reason","player")))
		"continue":
			if active and int(m.get("epoch",-1))==epoch:
				phase="playing";pause_reason="";finish_requested=false;pose_samples.clear();world_samples.clear()
				for actor in app.actors:actor.celebrating=false
				app.set_screen("play")
		"finish":
			if active and int(m.get("epoch",-1))==epoch:
				apply_shared(m.data);app.complete_room()
		"ended":
			var message="Your partner left the room." if m.get("reason")=="left" else "This room has ended. Choose a mode to play again."
			leave(false);status=message
			app.set_screen("coop_home")
		"pong":ping_ms=clampi(Time.get_ticks_msec()-int(m.get("stamp",Time.get_ticks_msec())),0,9999)
		"error":
			if str(m.get("code","")) in ["chat_slow","chat_invalid"]:
				if app.team_chat:app.team_chat.show_error(str(m.code))
				return
			var messages={"missing":"Room not found. Check the six-digit code.","full":"This room already has two players or has started.","taken":"Your friend has chosen that character.","version":"Both players need the latest game version.","busy":"Online rooms are busy. Please try again shortly.","expired":"Your room reservation expired. Create a new room.","slow_down":"Please wait a moment and try again."}
			var reason=str(m.get("code",""))
			var message=messages.get(reason,"Could not complete that action. Please try again.")
			if reason=="version" and token.is_empty() and int(pending.get("protocol",0))==PROTOCOL:
				# Deployed relays understand the original campaign. Preserve rooms
				# and private codes there while the expanded relay rolls out.
				if desired_level<ORIGINAL_CAMPAIGN_SIZE or pending.get("t")=="join":
					pending.protocol=LEGACY_PROTOCOL
					send(pending)
					return
				leave(false)
				app.set_screen("coop_home")
				status="Rooms 61–120 need an updated online service. You can play them with Mint offline."
				return
			if app.screen=="coop_match" and reason in ["version","not_joined"]:
				message="Quick Match is temporarily unavailable. Try again later."
			if code.is_empty() or reason=="expired" or (pending.get("t")=="resume" and reason=="missing"):
				leave(false)
				if app.screen!="coop_home":app.set_screen("coop_home")
			status=message

func start_session(room_level: int, room_epoch: int):
	epoch=room_epoch;level=room_level;active=true;phase="playing";seq=0;last_pose_seq=-1
	finish_requested=false;pose_samples.clear();world_samples.clear();latest_world={};send_clock=0;world_clock=0
	app.start_room(level)
func sample_pose()->Array:
	var target=now()-0.065
	while pose_samples.size()>2 and pose_samples[1].at<target:pose_samples.pop_front()
	var a=pose_samples[0];var b=pose_samples[mini(1,pose_samples.size()-1)]
	var blend=clampf((target-a.at)/maxf(b.at-a.at,0.001),0,1)
	var data=a.data.duplicate()
	for i in range(data.size()):
		data[i]=b.data[i] if i in [7,8,26,30,31,32] else lerpf(float(a.data[i]),float(b.data[i]),blend)
	if pose_samples.size()==1:return b.data.duplicate()
	# A rendered pose between different floors must not hold a switch or ring a bell.
	if blend<=0.0:
		data[8]=a.data[8]
		data[32]=a.data[32]
	elif blend<1.0:
		var same_deck=int(a.data[32])>0 and a.data[32]==b.data[32]
		var same_floor=a.data[32]==b.data[32] and absf(float(a.data[1])-float(b.data[1]))<12.0
		data[8]=int(a.data[8]>0.5 and b.data[8]>0.5 and (same_deck or same_floor))
	return data
func after_step(delta: float):
	if not active or app.actors.size()!=2:return
	var actor=app.actors[local_character];actor.network_support=0;actor.network_support_x=0
	if actor.grounded():
		for kind in [1,2]:
			var deck=app.world.lift_body if kind==1 else app.world.ferry_body
			var width=app.room.lift.rect.size.x if kind==1 and deck else app.room.ferry.rect.size.x if deck else 0.0
			if deck and absf(actor.position.y-deck.position.y)<4 and actor.position.x>deck.position.x+8 and actor.position.x<deck.position.x+width-8:
				actor.network_support=kind;actor.network_support_x=actor.position.x-deck.position.x
	send_clock+=delta;world_clock+=delta
	if send_clock>=1.0/30:
		send_clock=fmod(send_clock,1.0/30);seq+=1
		send({"t":"motion","epoch":epoch,"seq":seq,"data":app.actors[local_character].network_pose()})
	if is_host() and world_clock>=1.0/20:
		world_clock=fmod(world_clock,1.0/20);send_world()
func send_world():
	var world=app.world
	var data={"thorns":world.playful.thorn_states.duplicate(),"flowers":world.playful.flower_power.duplicate(),"links":world.link_states.duplicate(),"boots":app.boots_owner,"passes":app.passes,"phase":app.screen if app.screen in ["play","reunion"] else "play","time":app.run_seconds,
		"gate":1 if app.gate_open else 0,"charge":app.gate_charge,"home":app.home_count,
		"pads":app.pad_owners.duplicate(),"lift_active":1 if world.lift_active else 0,
		"keys":app.collected_keys.keys(),"leaves":app.collected_leaves.keys(),
		"flies":world.hazards.collected_flies.keys(),
		"lift":world.lift_position,"lift_phase":world.lift_phase,"lift_dir":world.lift_direction,
		"ferry":world.ferry_body.position.x if world.ferry_body else 0,"ferry_dir":world.ferry_direction,"springs":world.spring_pulses.duplicate(),"toys":world.toys.shared_state(),"expert":world.seals.shared_state()}
	send({"t":"world","epoch":epoch,"data":data})
func apply_shared(data: Dictionary):
	if app.actors.size()!=2:return
	app.set_boots_owner(int(data.get("boots",app.boots_owner)))
	app.passes=int(data.get("passes",app.passes))
	app.world.apply_links(data.get("links",[]))
	app.world.playful.apply_shared(data.get("thorns",[]),data.get("flowers",[]))
	app.world.toys.apply_shared(data.get("toys",{}))
	app.world.seals.apply_shared(data.get("expert",{}))
	var opened=data.gate>0 and not app.gate_open
	app.run_seconds=float(data.time);app.gate_open=data.gate>0;app.gate_charge=float(data.charge);app.home_count=int(data.home)
	app.pad_owners=[int(data.pads[0]),int(data.pads[1])];app.world.lift_active=data.lift_active>0
	if opened:app.play_sound("pass");app.toast("Together! The gate is unlocked.")
	if app.gate and not app.room.get("campaign_door",false):app.gate.collision_layer=0 if app.gate_open or app.room.get("door_lock",false) else 1
	for key in data.keys:
		if not app.collected_keys.has(int(key)):
			app.collected_keys[int(key)]=app.room.key_owners[int(key)];app.play_sound("seed")
	for leaf in data.leaves:
		if not app.collected_leaves.has(int(leaf)):app.collected_leaves[int(leaf)]=true;app.play_sound("leaf")
	var flies=data.get("flies",[])
	if flies is Array and flies.size()<=app.world.hazards.fireflies.size():
		for fly in flies:
			if (fly is int or fly is float) and fly>=0 and fly<app.world.hazards.fireflies.size() and floorf(fly)==fly:
				app.world.hazards.catch_firefly(int(fly))
	for i in range(mini(data.springs.size(),app.world.spring_pulses.size())):app.world.spring_pulses[i]=maxf(app.world.spring_pulses[i],float(data.springs[i]))
	if data.phase=="reunion" and app.screen=="play":
		for actor in app.actors:actor.celebrating=true;actor.motor=0;actor.velocity=Vector2.ZERO
		app.reunion_left=1.15;app.set_screen("reunion");app.play_sound("win")
func follow_platforms(delta: float):
	support_deck=null;support_motion=Vector2.ZERO
	if world_samples.is_empty():return
	var target=now()-0.065
	while world_samples.size()>2 and world_samples[1].at<target:world_samples.pop_front()
	var a=world_samples[0];var b=world_samples[mini(1,world_samples.size()-1)]
	var blend=clampf((target-a.at)/maxf(b.at-a.at,0.001),0,1)
	var world=app.world
	if world.lift_body:
		var deck=Rect2(world.lift_body.position,app.room.lift.rect.size)
		var riders=world.platform_riders(deck)
		var target_y=lerpf(float(a.data.lift),float(b.data.lift),blend)
		var next=move_toward(world.lift_position,target_y,maxf(360,app.room.lift.get("speed",210)*1.5)*delta)
		var motion=Vector2(0,next-world.lift_position)
		world.lift_position=next;world.lift_body.position.y=next;world.lift_direction=int(b.data.lift_dir);world.lift_phase=float(b.data.lift_phase)
		for id in riders:world.carry(app.actors[id],motion,deck)
		world.lift_riders=riders
		if local_character in riders:support_deck=world.lift_body;support_width=app.room.lift.rect.size.x;support_motion=motion
	if world.ferry_body:
		var deck=Rect2(world.ferry_body.position,app.room.ferry.rect.size)
		var riders=world.platform_riders(deck)
		var target_x=lerpf(float(a.data.ferry),float(b.data.ferry),blend)
		var next=move_toward(world.ferry_body.position.x,target_x,maxf(240,app.room.ferry.speed*1.5)*delta)
		var motion=Vector2(next-world.ferry_body.position.x,0)
		if app.room.ferry.get("mode","")=="balance":motion=Vector2(0,app.room.lift.rect.position.y+app.room.lift.top-world.lift_position-world.ferry_body.position.y)
		world.ferry_body.position+=motion;world.ferry_direction=float(b.data.ferry_dir)
		for id in riders:world.carry(app.actors[id],motion,deck)
		if local_character in riders:support_deck=world.ferry_body;support_width=app.room.ferry.rect.size.x;support_motion=motion
func settle_local_support():
	if not is_instance_valid(support_deck):return
	var actor=app.actors[local_character]
	if not actor.grounded() or actor.velocity.y<0:return
	if actor.position.x<=support_deck.position.x+8 or actor.position.x>=support_deck.position.x+support_width-8:return
	var correction=Vector2(0,support_deck.position.y-actor.position.y)
	# Collision resolution can still report the deck's previous transform for
	# this tick. Correct that grounded contact after movement, including packet
	# catch-up steps, without snapping jumping or departing players back aboard.
	if absf(correction.y)<=absf(support_motion.y)+4 and app.world.carry_is_clear(actor,correction,[local_character]):
		# carry() already translated the planted world anchors with the deck.
		# Only repair the body's stale collision transform here; translating the
		# anchors again made the legs grow by the lift's entire travel distance.
		actor.position+=correction
