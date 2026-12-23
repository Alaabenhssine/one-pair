extends "res://tests/campaign_visual_review.gd"
func run():
 folder="res://../../outputs/One-Pair-v27-review";DirAccess.make_dir_recursive_absolute(folder)
 app=load("res://main.tscn").instantiate();root.add_child(app);app.test_mode=true;app.set_process_input(false);await frames(3)
 var chosen=range(app.Rooms.COUNT) if "--thumbnails" in OS.get_cmdline_user_args() else [0,8,10,11,15,25,30,37,42,43,44,49,59]
 for i in chosen:
  app.start_room(i);await frames(30);await shot("room-%02d"%(i+1))
  if "--thumbnails" in OS.get_cmdline_user_args():
   for child in app.world.get_children():
    if child.get_script()==load("res://scripts/temple_hud.gd"):child.hide()
   await RenderingServer.frame_post_draw
   var rendered=root.get_texture().get_image();var thumb=rendered.get_region(Rect2i(0,0,rendered.get_width(),int(rendered.get_height()*1465.0/1823.0)))
   thumb.resize(432,734,Image.INTERPOLATE_LANCZOS);thumb.save_png("res://assets/game/temple-preview-%02d.png"%(i+1))
 app.start_room(8);await frames(10)
 var mid=app.world.lift_position
 app.actors[0].position=Vector2(200,mid-1);app.actors[1].position=Vector2(665,mid-1);await frames(150);await shot("counterweights-in-motion")
 app.progress.large_labels=true;await shot("large-labels")
 quit()
