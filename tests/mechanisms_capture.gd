extends SceneTree
var app
var folder="res://../../work/mechanisms-v15-review"
func _initialize():call_deferred("run")
func frames(n: int):
 for i in range(n):await physics_frame
func shot(name: String):
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png(folder+"/"+name+".png")
func run():
 DirAccess.make_dir_recursive_absolute(folder)
 app=load("res://main.tscn").instantiate();root.add_child(app);app.test_mode=true;app.set_process_input(false);await frames(3)
 app.start_room(12);await frames(20)
 app.actors[0].position=Vector2(225,1398);app.actors[0].velocity=Vector2.ZERO;await frames(15)
 await shot("spring-ready");app.jump_requested=true;await frames(8);await shot("spring-release")
 app.start_room(15);await frames(25);await shot("spring-balconies")
 app.start_room(11);await frames(300);await shot("automatic-lift")
 app.start_room(3);await frames(180);await shot("partner-lift")
 quit()
