extends SceneTree
var app
var folder="res://../../work/v24-review"
func _initialize():call_deferred("run")
func frames(n):
 for i in range(n):await physics_frame
func shot(name):
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png(folder+"/"+name+".png")
func run():
 app=load("res://main.tscn").instantiate();root.add_child(app);app.test_mode=true;app.set_process_input(false);await frames(3)
 app.start_room(8);await frames(20)
 app.key_direction=1;await frames(23);app.key_direction=0;await frames(20)
 app.jump_requested=true;await frames(50);await shot("windflower-in-flight")
 await frames(200);await shot("windflower-landed")
 app.start_room(24);await frames(470);await shot("timed-hedge-wait")
 app.start_room(59);await frames(470);await shot("finale-hedges")
 # Art-state review; completion logic is covered by input-only playthroughs.
 app.gate_open=true;app.collected_keys={0:0,1:1};await frames(150);await shot("exit-in-bloom")
 app.progress.large_labels=true;app.start_room(56);await frames(30);await shot("late-relay-large-labels")
 quit()
