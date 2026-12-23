extends SceneTree
const Driver=preload("res://tests/temple_driver.gd")
var app
func _initialize():call_deferred("run")
func frames(n: int):
 for i in range(n):await physics_frame
func capture(name: String):
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png("res://../../work/v11-review/"+name+".png")
func run():
 DirAccess.make_dir_recursive_absolute("res://../../work/v11-review")
 app=load("res://main.tscn").instantiate();root.add_child(app)
 app.test_mode=false;app.demo_mode=true;app.set_process_input(false);app.music.play()
 app.start_room(8);app.action("pause");app.action("settings");app.action("access");app.action("preview");await frames(60)
 app.pass_requested=true;await frames(60);await capture("coral-active")
 app.key_direction=1;await frames(65);await capture("coral-right");await frames(30)
 app.key_direction=-1;await frames(105);await capture("coral-left");await frames(55)
 app.key_direction=0;await frames(110);await capture("coral-rest")
 app.jump_requested=true;app.key_direction=1;await frames(50);await capture("coral-bounce");app.key_direction=0;await frames(150)
 app.pass_requested=true;await frames(60);app.pass_requested=true;await frames(60)
 app.start_room(8);await frames(60)
 for tick in range(15000):
  if app.screen!="play":break
  Driver.move(app);await physics_frame
  if tick==1300:await capture("coral-level")
 print("RECORDED room ",app.level+1," ",app.screen," keys ",app.collected_keys.size()," passes ",app.passes)
 await frames(200);root.remove_child(app);app.queue_free();await frames(2);quit()
