extends RefCounted
## Recovery routes use the real platform, boarding station and exit bank.
var app
var nav_ref
var rides_started=0
var rides_finished=0
func _init(owner,navigator):app=owner;nav_ref=weakref(navigator)
func deck()->Rect2:return Rect2(app.world.lift_body.position,app.room.lift.rect.size)
func aboard(actor)->bool:
	if not app.world.lift_body:return false
	var rect=deck()
	return actor.grounded() and absf(actor.position.y-rect.position.y)<16 and actor.position.x>rect.position.x+8 and actor.position.x<rect.end.x-8
func exit_point(dest:Rect2,body:Rect2)->Vector2:
	if dest.position.x<body.position.x-32:return Vector2(clampf(body.position.x-34,dest.position.x+20,dest.end.x-20),dest.position.y)
	if dest.end.x>body.end.x+32:return Vector2(clampf(body.end.x+34,dest.position.x+20,dest.end.x-20),dest.position.y)
	return Vector2(dest.get_center().x,dest.position.y)
func edge(actor,source:Rect2,dest:Rect2)->Dictionary:
	if not app.world.lift_body or app.room.lift.get("mode","")=="balance":return {}
	var spec=app.room.lift;var body=deck();var stations=[float(spec.rect.position.y),float(spec.top)]
	stations.append_array(spec.get("stops",[]))
	var from_deck=source==body and aboard(actor)
	var source_station=stations.any(func(y):return absf(source.position.y-float(y))<18)
	var dest_station=stations.any(func(y):return absf(dest.position.y-float(y))<18)
	if not dest_station or (not source_station and not from_deck) or absf(source.position.y-dest.position.y)<30:return {}
	if spec.get("mode","")=="partner" and dest.position.y>source.position.y:return {}
	var gap_from=maxf(spec.rect.position.x-source.end.x,source.position.x-spec.rect.end.x)
	var gap_to=maxf(spec.rect.position.x-dest.end.x,dest.position.x-spec.rect.end.x)
	if gap_from>(100 if actor.shows_boots else 14) or gap_to>(100 if actor.shows_boots else 14):return {}
	var target=exit_point(dest,spec.rect)
	var jump_exit=target.x>=spec.rect.position.x+8 and target.x<=spec.rect.end.x-8
	if jump_exit and not actor.shows_boots:return {}
	return {"owner":0,"key":-1,"kind":"lift_route","point":[target.x,target.y],"boarding":[clampf(spec.rect.get_center().x,source.position.x+22,source.end.x-22),source.position.y],"landing":[dest.position.x,dest.position.y,dest.size.x,dest.size.y],"source":[source.position.x,source.position.y,source.size.x,source.size.y],"jump_exit":jump_exit}
func arrived(actor,step:Dictionary)->bool:
	var rect=Rect2(step.landing[0],step.landing[1],step.landing[2],step.landing[3])
	return actor.grounded() and absf(actor.position.y-rect.position.y)<18 and rect.grow(3).has_point(actor.position+Vector2(0,2)) and not aboard(actor)
func aim(actor,step:Dictionary)->Vector2:
	if step.get("_ride_phase","")=="exit":return Vector2(step.point[0],step.point[1])
	return Vector2(deck().get_center().x,deck().position.y)
func drive(actor,step:Dictionary)->bool:
	var nav=nav_ref.get_ref();var body=deck();var target=Vector2(step.point[0],step.point[1]);var boarding=Vector2(step.boarding[0],step.boarding[1])
	if arrived(actor,step):rides_finished+=1;nav.walk(actor,target);return true
	if not actor.grounded():nav.move_x(actor,aim(actor,step).x);return false
	# Keep the exit committed while crossing the lip of the deck. The centre
	# leaves the passenger zone before the rounded collider reaches the bank.
	if step.get("_ride_phase","")=="exit" and absf(actor.position.y-target.y)<24:
		nav.move_x(actor,target.x);return false
	if aboard(actor):
		if not step.get("_ride_registered",false):rides_started+=1;step._ride_registered=true
		step._ride_phase="riding"
		if absf(body.position.y-target.y)<16:
			step._ride_phase="exit";nav.move_x(actor,target.x)
			var bank=Rect2(step.landing[0],step.landing[1],step.landing[2],step.landing[3])
			var gap=maxf(body.position.x-bank.end.x,bank.position.x-body.end.x)
			if actor.shows_boots and (step.jump_exit or gap>16):nav.jump()
		else:nav.move_x(actor,body.get_center().x)
		return false
	step._ride_phase="boarding"
	if absf(actor.position.y-boarding.y)>24:
		nav.walk(actor,boarding);return false
	if absf(body.position.y-boarding.y)<18:
		nav.move_x(actor,body.get_center().x)
		var source=Rect2(step.source[0],step.source[1],step.source[2],step.source[3])
		var gap=maxf(body.position.x-source.end.x,source.position.x-body.end.x)
		if actor.shows_boots and gap>16:nav.jump()
	else:nav.walk(actor,boarding)
	return false
