extends RefCounted
## Drives the same input path as a player, without changing positions or velocity.
static func move(app, tick: int, initial: int, variant: int=-1) -> void:
	var walker=app.actors[app.boots_owner]
	var roller=app.actors[1-app.boots_owner]
	app.key_direction=1
	if app.level in [3,5]:
		if not app.gate_open:
			var target=(245.0 if app.level==3 else 165.0) if app.passes==0 else (755.0 if app.level==3 else 700.0)
			app.key_direction=signf(target-walker.position.x) if absf(target-walker.position.x)>12 else 0
			if app.passes==0 and absf(target-walker.position.x)<15 and absf(walker.velocity.x)<5: app.pass_requested=true
		elif app.passes==1: app.key_direction=0;app.pass_requested=true
		return
	if app.level==6 and variant!=22:
		if app.passes==0:
			if not app.collected_keys.has(0) or not app.collected_leaves.has(1):app.key_direction=1
			else:
				app.key_direction=-1
				if walker.position.y>840 and walker.is_on_floor():
					app.key_direction=0
					if app.standing_fits(roller):app.pass_requested=true
		elif walker.position.x>app.room.home.end.x-walker.half_width-12:app.key_direction=0
		return
	if app.level==7:
		if app.passes==0: app.key_direction=0;app.pass_requested=true
		elif not app.gate_open:
			app.key_direction=signf(735-walker.position.x) if absf(735-walker.position.x)>10 else 0
		elif app.passes==1: app.key_direction=0;app.pass_requested=true
		return
	if app.level in [1,2,4] or variant==22:
		var clear_x=330 if variant==22 else app.room.ceilings[0].end.x+roller.radius+5
		if app.passes==0 and app.standing_fits(roller) and roller.position.x>clear_x: app.pass_requested=true
		if app.boots_owner!=initial and walker.position.x>app.room.home.end.x-walker.half_width-12: app.key_direction=0
		if variant==22 and app.passes==1 and tick>600 and absf(roller.velocity.x)<4 and app.standing_fits(roller): app.pass_requested=true
