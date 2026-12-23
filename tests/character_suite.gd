extends SceneTree
var app
var checks=0
var failures=[]
func _initialize():call_deferred("run")
func check(ok: bool, message: String):
	checks+=1
	if not ok: failures.append(message)
	print("PASS: " if ok else "FAIL: ",message)
func frames(n: int):
	for i in range(n):await physics_frame
func run():
	app=load("res://main.tscn").instantiate();root.add_child(app);app.test_mode=true
	await frames(3);app.start_room(2);await frames(30)
	var mint=app.actors[0]
	check(mint.foot_has_ground[0] and mint.foot_has_ground[1] and mint.foot_angle[0]>0.2 and mint.foot_angle[1]>0.2,"Both boots find and align with the actual slope")
	var soles_fit=true
	for leg in range(2):
		var contact=mint.ground_at(mint.foot_local[leg].x)
		soles_fit=soles_fit and not contact.is_empty() and absf(contact.position.y-(mint.global_position+mint.foot_local[leg]).y)<0.5
	check(soles_fit,"Idle soles rest on the terrain without floating or sinking")
	app.start_room(0);await frames(30);mint=app.actors[0];app.key_direction=1
	var samples=0;var no_slide=true;var lifted=false
	for tick in range(100):
		var anchors=mint.foot_anchor.duplicate();var phases=mint.foot_phase.duplicate();var planted=mint.foot_planted.duplicate()
		await physics_frame
		for leg in range(2):
			if planted[leg] and mint.foot_planted[leg] and mint.foot_phase[leg]>=phases[leg]:
				samples+=1;no_slide=no_slide and mint.foot_anchor[leg].distance_to(anchors[leg])<0.01
			if not mint.foot_planted[leg] and mint.foot_local[leg].y<-4*mint.unit:lifted=true
	check(samples>10 and no_slide,"Planted boots keep a fixed world contact during walking")
	check(lifted,"The swinging boot lifts clear of the ground")
	app.key_direction=-1
	var planted_turn_stable=true;var smooth_turn=true;var turn_samples=0
	for tick in range(125):
		var headings=mint.foot_heading.duplicate();var planted=mint.foot_planted.duplicate()
		await physics_frame
		for leg in range(2):
			var change=absf(angle_difference(headings[leg],mint.foot_heading[leg]))
			if planted[leg] and mint.foot_planted[leg]:
				turn_samples+=1;planted_turn_stable=planted_turn_stable and change<0.001
			smooth_turn=smooth_turn and change<0.36
	check(turn_samples>20 and planted_turn_stable,"Reversing never flips a planted boot")
	check(smooth_turn and cos(mint.foot_heading[0])<0 and cos(mint.foot_heading[1])<0,"Both lifted boots finish a gradual turn to the new direction")
	app.key_direction=0;await frames(100)
	var settled=true
	for leg in range(2):
		settled=settled and mint.foot_planted[leg] and absf(mint.foot_local[leg].x-(-30 if leg==0 else 30)*mint.unit)<=10.1*mint.unit
	check(settled,"After braking, recovery steps return both boots beneath the body")
	app.start_room(2);await frames(30)
	app.make_solid(Rect2(600,790,250,90)) # 200 units of standing room over Coral.
	await frames(2)
	check(app.standing_fits(app.actors[1]) and app.try_pass(),"Coral's shorter reference proportions fit a 200-unit ceiling")
	check(absf(app.actors[1].collider.shape.height-180)<0.01,"Coral's standing collider matches the corrected body height")
	await frames(8)
	check(app.actors[1].relief_weight<0.5,"The immediate pass pose keeps Coral alert with open eyes")
	await frames(24)
	check(app.actors[1].relief_weight>0.5,"Receiving the boots triggers the relief expression")
	await frames(70)
	check(app.actors[1].at_home and app.actors[1].relief_weight<0.1,"Relief finishes even when Coral is waiting at home")
	# Sample the rendered contour against the actual supporting surface while
	# each friend rolls. The sprite support should touch without penetration.
	var contour_clear=true;var contacts=0
	for identity in range(2):
		app.start_room(2);await frames(30)
		if identity==0:app.try_pass()
		else:app.actors[1].velocity.x=90
		var roller=app.actors[identity]
		for tick in range(160):
			await physics_frame
			if not roller.is_on_floor():continue
			var normal=roller.get_floor_normal()
			var contact=roller.global_position+Vector2(0,-roller.radius)-normal*roller.radius
			var center=roller.global_position+roller.rolling_center(roller.roll_angle,Vector2.ONE*roller.unit)
			var gap=INF
			for point in roller.ROLL_OUTLINES[identity]:
				gap=minf(gap,(center+(point*roller.unit).rotated(roller.roll_angle)-contact).dot(normal))
			contour_clear=contour_clear and absf(gap)<0.1;contacts+=1
	check(contacts>100 and contour_clear,"Rolling silhouettes touch the support plane without sinking as they rotate")
	var edges_clear=true;var edge_samples=0;var first_edge_error=[]
	for identity in range(2):
		for direction in [-1,1]:
			app.start_room(0);await frames(30)
			if identity==1:app.try_pass();await frames(30)
			var walker=app.actors[identity];var other=app.actors[1-identity]
			# Isolate the boundary fixture from pushing and room completion.
			other.running=false;other.collision_layer=0;other.position=Vector2(400,200)
			app.key_direction=direction
			for tick in range(420):
				await physics_frame
				for leg in range(2):
					var width=84.0 if identity==0 else 72.0
					var height=width*walker.BOOT_REGIONS[leg].size.y/walker.BOOT_REGIONS[leg].size.x if identity==0 else 52.0
					for corner in [Vector2(-width/2,-height),Vector2(width/2,-height),Vector2(-width/2,0),Vector2(width/2,0)]:
						var x=(walker.global_position+walker.foot_local[leg]+(corner*walker.unit).rotated(walker.foot_angle[leg])).x-walker.get_parent().global_position.x
						if (x< -0.1 or x>863.1) and first_edge_error.is_empty():first_edge_error=[identity,direction,tick,leg,x,walker.is_on_floor(),walker.foot_local[leg],walker.position]
						edges_clear=edges_clear and x>=-0.1 and x<=863.1
				var target=walker.BODY_TARGETS[identity]
				var center=walker.global_position+walker.bounded_body_center(Vector2.ZERO,walker.body_lean,Vector2.ONE*walker.unit,target)
				for corner in [target.position,target.end,target.position+Vector2(target.size.x,0),target.position+Vector2(0,target.size.y)]:
					var x=(center+(corner*walker.unit).rotated(walker.body_lean)).x-walker.get_parent().global_position.x
					edges_clear=edges_clear and x>=-0.1 and x<=863.1
				edge_samples+=1
	check(edge_samples==1680 and edges_clear,"Both characters and their stepping boots remain inside both screen edges")
	if not edges_clear:print("EDGE DETAIL ",first_edge_error)
	app.start_room(2);await frames(30);mint=app.actors[0]
	var initial=mint.position;var saw_closed=false;var saw_open_after=false
	for tick in range(650):
		await physics_frame
		if mint.blink_weight>0.95:saw_closed=true
		if saw_closed and mint.blink_weight==0:saw_open_after=true
	check(saw_closed and saw_open_after and mint.position.distance_to(initial)<0.1,"A natural blink closes and reopens without moving the body")
	app.set_screen("pause")
	var before=[mint.blink_clock,mint.relief_weight,mint.foot_local.duplicate(),mint.body_lean]
	await frames(60)
	check(before==[mint.blink_clock,mint.relief_weight,mint.foot_local,mint.body_lean],"Pause freezes facial expressions, feet and body lean")
	var positions=[]
	for reduced in [false,true]:
		app.progress.reduced_motion=reduced;app.start_room(0);await frames(30);app.key_direction=1;await frames(100)
		positions.append([app.actors[0].position,app.actors[1].position])
	check(positions[0]==positions[1],"Reduced-motion presentation leaves movement and collision results unchanged")
	var report={"checks":checks,"passed":checks-failures.size(),"failures":failures}
	var file=FileAccess.open("res://../../work/character-report.json",FileAccess.WRITE);file.store_string(JSON.stringify(report,"  "));file.close()
	print("RESULT: ",checks-failures.size(),"/",checks," passed");quit(0 if failures.is_empty() else 1)
