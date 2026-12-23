extends SceneTree
var app
var checks=0
var failures=[]
var capture=false
var folder="user://facing-v17-review"
func _initialize():call_deferred("run")
func frames(n: int):
	for i in range(n):await physics_frame
func check(ok: bool,message: String):
	checks+=1
	if not ok:failures.append(message)
	print("PASS: " if ok else "FAIL: ",message)
func shot(name: String):
	if not capture:return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(folder+"/"+name+".png")
func run():
	capture="--capture-facing" in OS.get_cmdline_user_args()
	DirAccess.make_dir_recursive_absolute(folder)
	app=load("res://main.tscn").instantiate();root.add_child(app);app.test_mode=true;app.set_process_input(false)
	await frames(3)
	app.start_room(0);await frames(3)
	app.action("pause");app.action("settings");app.action("access");app.action("preview");await frames(30)
	var mint=app.control_preview.actors[0]
	var coral=app.control_preview.actors[1]
	var shape=mint.collider.shape
	mint.boot_style="raincloud"
	app.key_direction=1;await frames(80)
	check(mint.body_turn_scale(1).x>0.99 and cos(mint.foot_heading[0])>0.99 and cos(mint.foot_heading[1])>0.99,"Right input faces the complete body and both boots right")
	await shot("01-right")
	app.key_direction=-1
	var contact_stable=true;var gradual=true;var compressed=false;var contacts=0
	for tick in range(120):
		var heading=mint.body_heading
		var headings=mint.foot_heading.duplicate();var anchors=mint.foot_anchor.duplicate();var planted=mint.foot_planted.duplicate()
		await physics_frame
		gradual=gradual and absf(mint.body_heading-heading)<0.18 and absf(mint.body_turn_scale(1).x)>=0.839
		compressed=compressed or absf(mint.body_turn_scale(1).x)<0.92
		for leg in range(2):
			if planted[leg] and mint.foot_planted[leg]:
				contacts+=1
				contact_stable=contact_stable and absf(angle_difference(headings[leg],mint.foot_heading[leg]))<0.001 and anchors[leg].distance_to(mint.foot_anchor[leg])<0.01
		if tick==7:await shot("02-turn")
	check(gradual and compressed,"Reversal eases over several frames without flattening or losing the body")
	check(contacts>20 and contact_stable,"Turning preserves planted boot positions and headings until each foot lifts")
	check(mint.body_turn_scale(1).x< -0.99 and cos(mint.foot_heading[0])< -0.99 and cos(mint.foot_heading[1])< -0.99,"Left input faces the complete body and both boots left")
	await shot("03-left")
	app.key_direction=0;await frames(110)
	check(mint.body_turn_scale(1).x< -0.99 and absf(mint.velocity.x)<0.1,"Stopping keeps the last facing direction")
	await shot("04-idle-left")
	app.pass_requested=true;await frames(45)
	check(not mint.wearer and mint.rolling and mint.body_turn_scale(1).x< -0.99 and mint.collider.shape is CircleShape2D and coral.shows_boots,"PASS retains the last heading while giving Coral the boots")
	app.pass_requested=true;await frames(45)
	shape=mint.collider.shape
	app.jump_requested=true;await frames(8);app.key_direction=1;await frames(25)
	check(not mint.is_on_floor() and mint.body_turn_scale(1).x>0.99 and cos(mint.foot_heading[0])>0.99 and cos(mint.foot_heading[1])>0.99,"Changing direction during a jump turns the body and airborne boots together")
	await shot("05-air-right")
	app.key_direction=0;await frames(160)
	app.key_direction=-1;await frames(5);mint.running=false
	var paused_heading=mint.body_heading
	await frames(30)
	check(mint.body_heading==paused_heading,"Pausing freezes an unfinished turn")
	mint.running=true;app.progress.reduced_motion=true;await frames(1)
	check(mint.body_turn_scale(1).x== -1 and mint.collider.shape==shape,"Reduced motion changes facing without extra body compression or collision changes")
	app.progress.reduced_motion=false;app.key_direction=0;await frames(90)
	for style in ["classic","raincloud","confetti","garden"]:
		mint.boot_style=style
		await shot("06-left-"+style)
	# Press into the wall: a blocked input must also finish turning the boots.
	app.key_direction=-1;await frames(160)
	check(mint.body_turn_scale(1).x<0 and mint.foot_planted[0] and mint.foot_planted[1] and cos(mint.foot_heading[0])<0 and cos(mint.foot_heading[1])<0,"A held direction at the wall settles both boots with the body")
	var visual_scale=Vector2(mint.unit,mint.unit)*mint.body_turn_scale(1)
	var target=mint.BODY_TARGETS[0]
	var center=mint.bounded_body_center(Vector2(0,-52*mint.unit),mint.body_lean,visual_scale,target)
	var inside=true
	for corner in [target.position,target.end,target.position+Vector2(target.size.x,0),target.position+Vector2(0,target.size.y)]:
		var x=mint.position.x+center.x+(corner*visual_scale).rotated(mint.body_lean).x
		inside=inside and x>=1.9 and x<=861.1
	check(inside,"The mirrored body stays inside the stage at the left wall")
	await shot("07-left-wall")
	var report={"checks":checks,"passed":checks-failures.size(),"failures":failures}
	var f=FileAccess.open(folder+"/report.json",FileAccess.WRITE);f.store_string(JSON.stringify(report,"  "));f.close()
	print("RESULT: ",checks-failures.size(),"/",checks);quit(failures.size())
