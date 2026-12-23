extends SceneTree
## Focused checks for the pilot obstacles and toys (rooms 2-7).
## Fixtures place friends directly; full input-only routes live in campaign_playthrough.gd.
var app
var passed=0
var failed=0
func _initialize():call_deferred("run")
func frames(n):
	for i in range(n):await physics_frame
func check(ok:bool,name:String):
	if ok:passed+=1
	else:failed+=1;print("FAIL ",name)
func place(actor,at:Vector2):
	actor.position=at;actor.velocity=Vector2.ZERO;actor.reset_physics_interpolation()
func fresh(index:int,owner:int=0):
	app.start_room(index);await frames(4)
	if app.boots_owner!=owner:app.set_boots_owner(owner,false)
	app.solo_controlled=owner
	await frames(2)
func seconds(s:float):await frames(int(s*120))
func hz():return app.world.hazards

func run():
	if DisplayServer.get_name()=="headless":Engine.physics_ticks_per_second=960;Engine.time_scale=8;Engine.max_physics_steps_per_frame=16
	app=load("res://main.tscn").instantiate();root.add_child(app);app.test_mode=true;app.set_process_input(false)
	await frames(3)

	# Beetle: walking into one restarts the room with its own message.
	await fresh(2)
	var b=hz().beetles[0];place(app.actors[0],Vector2(b.x,990-1))
	await seconds(1.2)
	check(app.screen=="retry" and app.retry_reason=="beetle" and app.retry_actor==0,"beetle restarts the room")

	# Lakes: own colour is safe, the other colour splashes.
	await fresh(6,0)
	place(app.actors[0],Vector2(540,1399));await seconds(1.5)
	check(app.screen=="play","Mint may wade through Mint's lake")
	place(app.actors[1],Vector2(540,1399));await seconds(1.2)
	check(app.screen=="retry" and app.retry_reason=="splash" and app.retry_actor==1,"Coral splashes in Mint's lake")
	await fresh(6,1)
	place(app.actors[1],Vector2(255,1399));await seconds(1.5)
	check(app.screen=="play","Coral may wade through Coral's lake")
	place(app.actors[0],Vector2(255,1399));await seconds(1.2)
	check(app.screen=="retry" and app.retry_actor==0,"Mint splashes in Coral's lake")

	# Acorn: standing on the shadow for a full cycle is a hit; the warning comes first.
	await fresh(4,0)
	var acorn=hz().acorns[0]
	check(acorn.land==1220.0,"acorn lands on the post office floor")
	check(hz().ACORN_WARN>hz().ACORN_FALL,"acorn warning lasts longer than its fall")
	place(app.actors[0],Vector2(acorn.x,1219));await seconds(acorn.period+0.2)
	check(app.screen=="retry" and app.retry_reason=="acorn","acorn hits a friend who waits underneath")

	# Crumbling branch shakes, drops its rider, then grows back.
	await fresh(7,0)
	var branch=hz().crumbles[0]
	place(app.actors[0],Vector2(branch.rect.get_center().x,branch.rect.position.y-1));await seconds(0.3)
	check(int(branch.state)==1,"branch starts shaking under a friend")
	await seconds(0.6)
	check(int(branch.state)==2 and app.actors[0].position.y>branch.rect.position.y+20,"branch gives way")
	await seconds(hz().CRUMBLE_REGROW+0.4)
	check(int(branch.state)==0 and branch.body.collision_layer==1,"branch grows back when nobody is underneath")

	# Bounce cap launches even a barefoot friend.
	await fresh(1,0)
	var roller=app.actors[1];place(roller,Vector2(60,1399));app.solo_controlled=1
	await seconds(0.4)
	check(roller.grounded() and absf(roller.position.y-1400)<4,"standing on the purple cap does not auto-bounce")
	app.jump_requested=true
	var lowest=1400.0
	for i in range(80):
		await physics_frame;lowest=minf(lowest,roller.position.y)
	check(lowest<1260,"purple cap bounces barefoot Coral up to the first ledge height")
	check(app.screen=="play","bouncing is never a hazard")

	# Gust shoves a parked friend; calm periods do not.
	await fresh(3,0)
	var gust=hz().gusts[0]
	app.run_seconds=gust.period-gust.phase+0.05 # just after the gust starts
	place(app.actors[0],Vector2(600,839));var start_x=600.0;await seconds(0.6)
	check(app.actors[0].position.x<start_x-50,"gust pushes Mint across the top floor")
	await fresh(3,0)
	app.run_seconds=gust.period-gust.phase+gust.on+0.2
	place(app.actors[0],Vector2(600,839));await seconds(0.5)
	check(absf(app.actors[0].position.x-600)<6,"calm air leaves Mint in place")

	# Fireflies are drawn toward a nearby friend and collected.
	await fresh(0,0)
	place(app.actors[0],Vector2(190,1259));await seconds(0.6)
	check(hz().collected_flies.has(0),"an ordinary firefly on the first ledge is collectable")

	await fresh(1,0)
	place(app.actors[1],Vector2(606,1239));await seconds(0.6)
	check(not hz().mission_open() and hz().collected_flies.is_empty(),"bridge fireflies stay hidden until a crossing is latched")
	app.world.apply_links([3]);await seconds(0.6)
	check(hz().mission_open() and hz().collected_flies.has(0),"latching the crossing releases the bridge fireflies")
	for at in [754,804]:
		place(app.actors[1],Vector2(at,1239));await seconds(0.6)
	check(app.Stars.mission_complete(app),"rescuing the whole trail completes the bonus mission")
	var claim="firefly-mission:"+app.Stars.key(app,app.level)
	check(not app.progress.collection.claims.has(claim),"the bonus is banked only when the room clears")
	app.Stars.record(app)
	check(app.progress.collection.claims.has(claim) and app.Stars.record(app)==0,"a completed mission pays its one-time reward exactly once")

	# Remote friends never trigger local hazards (online peers judge their own body).
	await fresh(2,0)
	app.actors[0].network_remote=true;b=hz().beetles[0]
	place(app.actors[0],Vector2(b.x,989));await seconds(0.5)
	check(app.screen=="play" and not hz().frozen(),"remote friend is not judged locally")
	app.actors[0].network_remote=false

	# Stars: finishing, gathering everything, and beating the par.
	await fresh(1,0)
	app.collected_leaves.clear();app.run_seconds=999
	check(app.Stars.earned(app)==1,"one star for reaching home")
	for i in range(app.room.leaves.size()):app.collected_leaves[i]=true
	for i in range(hz().fireflies.size()):hz().collected_flies[i]=true
	check(app.Stars.earned(app)==2,"second star needs every leaf and firefly")
	app.run_seconds=app.room.par-1
	check(app.Stars.earned(app)==3,"third star for beating the par time")

	# Every firefly in every room is geometrically reachable, and every room has a par.
	for index in range(60):
		var room=preload("res://scripts/temple_rooms.gd").get_room(index)
		for f in room.hazards.get("fireflies",[]):
			check(reachable(room,Vector2(f[0],f[1])),"room %d firefly %s reachable"%[index+1,str(f)])
		check(room.par>0,"room %d has a par time"%(index+1))

	# Retry and clear screens render with the new text and stars.
	await fresh(2,0);app.retry_reason="splash";app.retry_actor=1;app.set_screen("retry");await frames(3)
	check(app.screen=="retry","retry screen opens")
	print("HAZARDS ",passed," passed, ",failed," failed")
	quit(failed)

func reachable(room:Dictionary,f:Vector2)->bool:
	## A friend's body centre can meet the firefly: standing, jumping, bouncing or wading.
	var floors=room.surfaces.duplicate()
	for c in room.hazards.get("crumble",[]):floors.append(Rect2(c[0],c[1],c[2],46))
	for link in room.links:
		if link.kind=="bridge":floors.append(link.rect)
	floors.append(Rect2(0,1400,863,65))
	if not room.lift.is_empty():
		var lift=room.lift.rect
		if f.x>=lift.position.x and f.x<=lift.end.x and f.y>=room.lift.top-90 and f.y<=lift.position.y-20:return true
	if not room.ferry.is_empty():floors.append(Rect2(room.ferry.rect.position.x,room.ferry.rect.position.y,room.ferry.end_x-room.ferry.rect.position.x+room.ferry.rect.size.x,28))
	for s in floors:
		if f.x<s.position.x-90 or f.x>s.end.x+90:continue
		var top=s.position.y
		# Booted Mint's centre sits 67 above the feet and a jump rises 228.
		if f.y<=top-20 and f.y>=top-67-228-20:return true
	for c in room.hazards.get("caps",[]):
		if absf(f.x-c[0])<50 and f.y<c[1] and f.y>c[1]-c[2]*c[2]/2400.0-70:return true
	for p in room.hazards.get("pools",[]):
		if f.x>p.rect[0] and f.x<p.rect[0]+p.rect[2] and f.y>p.rect[1]-120:return true
	return false
