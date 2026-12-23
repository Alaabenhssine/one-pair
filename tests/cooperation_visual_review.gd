extends "res://tests/campaign_visual_review.gd"
func run():
 folder="res://../../outputs/One-Pair-v29-review";DirAccess.make_dir_recursive_absolute(folder)
 app=load("res://main.tscn").instantiate();root.add_child(app);app.test_mode=true;app.set_process_input(false);await frames(3)
 var selected=range(app.Rooms.COUNT) if "--thumbnails" in OS.get_cmdline_user_args() else [1,7,16,21,23,26,27,33,39,46,54,57,59]
 for arg in OS.get_cmdline_user_args():
  if arg.begins_with("--rooms="):selected=Array(arg.trim_prefix("--rooms=").split(",")).map(func(n):return int(n)-1)
 for i in selected:
  app.start_room(i);await frames(25);await shot("room-%02d"%(i+1))
  if "--thumbnails" in OS.get_cmdline_user_args():
   for child in app.world.get_children():
    if child.get_script()==load("res://scripts/temple_hud.gd"):child.hide()
   await RenderingServer.frame_post_draw
   var rendered=root.get_texture().get_image();var thumb=rendered.get_region(Rect2i(0,0,rendered.get_width(),int(rendered.get_height()*1465.0/1823.0)))
   thumb.resize(432,734,Image.INTERPOLATE_LANCZOS);thumb.save_png("res://assets/game/temple-preview-%02d.png"%(i+1))
  print("RENDERED ",i+1)
 app.start_room(33);await frames(8);app.world.apply_links([3,1,0]);await shot("relay-progress")
 app.progress.large_labels=true;await shot("large-labels")
 app.progress.reduced_motion=true;await shot("reduced-motion")
 quit()
