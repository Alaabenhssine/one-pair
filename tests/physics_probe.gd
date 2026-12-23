extends SceneTree
## Measures real movement limits in a campaign room (scale 0.6):
## booted jump reach/height, spring height, cap bounce height, walk speed.
var app
func _initialize():call_deferred("run")
func frames(n):
	for i in range(n):await physics_frame
func run():
	app=load("res://main.tscn").instantiate();root.add_child(app);app.test_mode=true;app.set_process_input(false)
	await frames(3)
	app.start_room(0)
	await frames(10)
	var mint=app.actors[0];var coral=app.actors[1]
	print("scale ",app.room.scale," half_width ",mint.half_width," body_height ",mint.body_height," coral_hw ",coral.half_width," coral_h ",coral.body_height)
	# Flat run + jump on the floor.
	for dir in [1]:
		mint.position=Vector2(60,1399);mint.velocity=Vector2.ZERO;coral.position=Vector2(800,1399)
		await frames(20)
		var take=0.0;var top=1400.0;var jumped=false;var t0=0
		for i in range(900):
			app.key_direction=1
			if mint.position.x>=250 and not jumped:
				app.jump_requested=true;jumped=true;take=mint.position.x;t0=i
			await physics_frame
			if jumped:top=minf(top,mint.position.y)
			if jumped and i>t0+10 and mint.grounded():
				print("JUMP same-height distance ",mint.position.x-take," apex ",1400-top," speed ",mint.velocity.x)
				break
		app.key_direction=0
	app.set_boots_owner(1,false);await frames(20)
	print("after pass: mint wearer=",mint.wearer," h=",mint.body_height," hw=",mint.half_width," | coral h=",coral.body_height," hw=",coral.half_width)
	# Roller speed on flat floor (Mint rolling).
	mint.position=Vector2(100,1399);mint.velocity=Vector2.ZERO;app.solo_controlled=0;await frames(10)
	var x0=mint.position.x
	for i in range(120):
		app.key_direction=1;await physics_frame
	print("roller speed px/s ",(mint.position.x-x0)/(120.0/Engine.physics_ticks_per_second))
	app.key_direction=0
	await frames(30)
	print("DONE")
	quit(0)
