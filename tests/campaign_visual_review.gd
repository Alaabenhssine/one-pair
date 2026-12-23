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
 DirAccess.make_dir_recursive_absolute(folder)
 app=load("res://main.tscn").instantiate();root.add_child(app);app.test_mode=true;app.set_process_input(false);await frames(3)
 var selected=range(app.Rooms.COUNT) if "--thumbnails" in OS.get_cmdline_user_args() else [8,12,16,28,40,44,48,52,56,59]
 for i in selected:
  app.start_room(i);await frames(35);await shot("room-%02d"%(i+1))
  if "--thumbnails" in OS.get_cmdline_user_args():
   app.world.get_child(app.world.get_child_count()-1).hide();await RenderingServer.frame_post_draw
   var image=root.get_texture().get_image();var region=Rect2i(0,0,image.get_width(),int(image.get_height()*1465.0/1823.0))
   var thumb=image.get_region(region);thumb.resize(432,734,Image.INTERPOLATE_LANCZOS)
   thumb.save_png("res://assets/game/temple-preview-%02d.png"%(i+1))
  print("RENDERED ",i+1)
 app.coop.active=true;app.coop.slot=1;app.coop.local_character=1;app.coop.simulation_only=true
 app.start_room(3);app.set_boots_owner(1,false)
 var actor=app.actors[1];actor.position=app.world.lift_body.position+Vector2(85,-1);actor.velocity=Vector2.ZERO
 for i in range(680):
  app.coop.world_samples=[{"at":app.coop.now()-0.1,"data":{"lift":1390-minf(maxf(i-40,0)*1.7,930),"lift_dir":-1,"lift_phase":0,"ferry":0,"ferry_dir":1}}]
  await physics_frame
 await shot("guest-coral-lift")
 app.start_room(4);app.set_boots_owner(1,false);await frames(20);await shot("online-controls")
 app.progress.large_labels=true;await shot("online-large-labels")
 quit()
