extends SceneTree
var app
var folder="res://../../work/expert-design/rooms"
func _initialize():call_deferred("run")
func run():
 DirAccess.make_dir_recursive_absolute(folder)
 app=load("res://main.tscn").instantiate();root.add_child(app);app.test_mode=true;app.set_process_input(false)
 for i in range(3):await physics_frame
 var selected=[]
 for arg in OS.get_cmdline_user_args():
  if arg.begins_with("--rooms="):
   for n in arg.trim_prefix("--rooms=").split(","):selected.append(int(n)-1)
 if selected.is_empty():selected=range(10,120)
 for index in selected:
  app.start_room(index)
  for i in range(7):await physics_frame
  await RenderingServer.frame_post_draw
  var image=root.get_texture().get_image()
  image.save_png(folder+"/room-%03d.png"%(index+1))
  for child in app.world.get_children():
   if child.get_script() and child.get_script().resource_path.ends_with("temple_hud.gd"):child.hide()
  await RenderingServer.frame_post_draw
  image=root.get_texture().get_image()
  var crop=image.get_region(Rect2i(0,0,image.get_width(),int(image.get_height()*1465.0/1823.0)))
  crop.resize(432,734,Image.INTERPOLATE_LANCZOS)
  crop.save_png("res://assets/game/temple-preview-%02d.png"%(index+1))
  print("RENDERED ",index+1)
 quit()
