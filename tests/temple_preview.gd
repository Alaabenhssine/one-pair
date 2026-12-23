extends SceneTree
const Driver=preload("res://tests/temple_driver.gd")
var app
func _initialize():call_deferred("run")
func frames(n: int):
 for i in range(n):await physics_frame
func run():
 app=load("res://main.tscn").instantiate();root.add_child(app)
 app.test_mode=false;app.demo_mode=true;app.set_process_input(false);app.music.play()
 for index in [8,9,15]:
  app.start_room(index);await frames(90)
  for tick in range(15000):
   if app.screen!="play":break
   Driver.move(app);await physics_frame
  print("RECORDED room ",index+1," ",app.screen," keys ",app.collected_keys.size()," passes ",app.passes)
  await frames(200)
 root.remove_child(app);app.queue_free();await frames(2);quit()
