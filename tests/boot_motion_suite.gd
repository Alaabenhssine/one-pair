extends SceneTree

var app
var failures := 0
var checks := 0

func _initialize() -> void:
	call_deferred("run")

func frames(count: int) -> void:
	for index in range(count):await physics_frame

func check(passed: bool, description: String) -> void:
	checks+=1
	if not passed:failures+=1
	print("PASS " if passed else "FAIL ",description)

func place(actor, at: Vector2) -> void:
	actor.position=at
	actor.velocity=Vector2.ZERO
	actor.feet_ready=false
	actor.reset_physics_interpolation()

func run() -> void:
	app=load("res://main.tscn").instantiate()
	app.test_mode=true
	root.add_child(app)
	await frames(4)
	await check_deck(23,false,0)
	await check_deck(28,false,1)
	await check_deck(13,true,0)
	await check_jumps()
	check_bank_contact()
	await check_guest_lift()
	print("RESULT %d/%d" % [checks-failures,checks])
	quit(failures)

func check_deck(index: int, ferry: bool, wearer: int) -> void:
	app.start_room(index)
	app.set_boots_owner(wearer,false)
	app.solo_controlled=wearer
	var world=app.world
	var rider=app.actors[wearer]
	var deck=world.ferry_body if ferry else world.lift_body
	var width: float=app.room.ferry.rect.size.x if ferry else app.room.lift.rect.size.x
	if ferry:place(app.actors[1-wearer],Vector2(725,1249))
	place(rider,deck.position+Vector2(width/2,-1))
	await frames(20)
	var origin: Vector2=deck.position
	var displacement:=0.0
	var worst_gap:=0.0
	var worst_stance_drift:=0.0
	var changed_direction:=false
	var direction: int=world.ferry_direction if ferry else world.lift_direction
	var foot_zero: Vector2=rider.foot_anchor[0]-deck.global_position
	for tick in range(780):
		if ferry and tick==180:place(app.actors[1-wearer],Vector2(790,1249))
		await physics_frame
		displacement=maxf(displacement,origin.distance_to(deck.position))
		worst_gap=maxf(worst_gap,absf(rider.global_position.y-deck.global_position.y))
		changed_direction=changed_direction or (world.ferry_direction if ferry else world.lift_direction)!=direction
		if rider.foot_planted[0]:
			worst_stance_drift=maxf(worst_stance_drift,foot_zero.distance_to(rider.foot_anchor[0]-deck.global_position))
	print("ROOM %d travel=%.2f gap=%.2f planted_drift=%.2f" % [index+1,displacement,worst_gap,worst_stance_drift])
	check(displacement>110 and changed_direction and worst_gap<5 and worst_stance_drift<6,
		"Room %d keeps the planted boots with the moving deck through a reversal" % (index+1))
	app.key_direction=1
	var walked_on_deck:=false
	for tick in range(19):
		await physics_frame
		for leg in range(2):
			if rider.foot_swing[leg]<1.0 and rider.foot_local[leg].y<-4*rider.unit and absf(rider.position.y-deck.position.y)<5:
				walked_on_deck=true
	app.key_direction=0
	check(walked_on_deck,"Room %d leaves clearance for a swinging boot on the moving deck" % (index+1))

func check_jumps() -> void:
	app.start_room(1)
	var mint=app.actors[0]
	var coral=app.actors[1]
	place(mint,Vector2(340,1399))
	place(coral,Vector2(421,1399))
	await frames(16)
	check(app.try_pass(),"The pair hands the boots to Coral on the same floor")
	await frames(42)
	check(mint.rolling and not mint.shows_boots and coral.shows_boots,"Only the recipient wears the boots")
	app.solo_controlled=0
	app.jump_requested=true
	await frames(10)
	check(mint.grounded(),"Barefoot Mint stays on the floor on JUMP")
	app.solo_controlled=1
	app.jump_requested=true
	await frames(19)
	check(coral.velocity.y<0 and not coral.grounded() and minf(coral.foot_local[0].y,coral.foot_local[1].y)<-14*coral.unit,"Booted Coral tucks her feet while rising")
	var planted_before_landing:=false
	for tick in range(145):
		if coral.grounded() or coral.velocity.y>=500:break
		planted_before_landing=planted_before_landing or coral.foot_planted[0] or coral.foot_planted[1]
		await physics_frame
	check(not planted_before_landing and coral.velocity.y>420 and maxf(coral.foot_local[0].y,coral.foot_local[1].y)>-8*coral.unit,"The boots reach down near landing while airborne feet stay unplanted")
	await frames(30)
	check(coral.grounded() and coral.foot_planted.all(func(planted):return planted),"Both boots settle on the floor after landing")

func check_bank_contact() -> void:
	var actor=app.actors[1]
	var deck:=Rect2(390,1400,150,28)
	actor.feet_ready=true
	actor.foot_from[0]=Vector2(410,1400)
	actor.foot_to[0]=Vector2(560,1398)
	actor.foot_swing[0]=0.5
	actor.foot_lift[0]=20
	var motion:=Vector2(4,-3)
	actor.carry_foot_contacts(deck,motion)
	var moved:=Rect2(deck.position+motion,deck.size)
	actor.align_deck_feet(moved)
	check(actor.foot_from[0]==Vector2(414,1397) and actor.foot_to[0]==Vector2(560,1398),"The deck carries the launch point of a step while the bank keeps the target")
	check((actor.global_position+actor.foot_local[0]).y<1378,"Deck correction preserves the swing arc")

func check_guest_lift() -> void:
	app.coop.active=true
	app.coop.slot=1
	app.coop.local_character=0
	app.coop.simulation_only=true
	app.start_room(23)
	var actor=app.actors[0]
	var deck=app.world.lift_body
	var low: float=deck.position.y
	place(actor,deck.position+Vector2(85,-1))
	set_guest_lift_target(low)
	await frames(24)
	var ride: Vector2=actor.foot_anchor[0]-deck.global_position
	var worst_drift:=0.0
	for height in [low-180.0,low]:
		set_guest_lift_target(height)
		for tick in range(105):
			await physics_frame
			worst_drift=maxf(worst_drift,ride.distance_to(actor.foot_anchor[0]-deck.global_position))
	check(worst_drift<6 and absf(deck.position.y-low)<1 and actor.grounded(),"Delayed platform snapshots keep the visiting player's boots on the deck during catch-up")
	set_guest_lift_target(low-150)
	app.jump_requested=true
	await frames(15)
	check(not actor.grounded() and actor.velocity.y<0 and actor.position.y<deck.position.y-20,"The visiting player can jump away while the lift catches up")

func set_guest_lift_target(height: float) -> void:
	app.coop.world_samples=[{"at":app.coop.now()-1,"data":{"lift":height,"lift_dir":-1,"lift_phase":0}}]
