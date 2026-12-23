extends "res://tests/campaign_visual_review.gd"
func run():
 folder="res://../../outputs/One-Pair-v25-review";DirAccess.make_dir_recursive_absolute(folder)
 app=load("res://main.tscn").instantiate();root.add_child(app);app.test_mode=true;app.set_process_input(false);await frames(3)
 for i in [7,8,10,20,21,26,34,40,45,48,50,54,55]:
  app.start_room(i);await frames(30);await shot("room-%02d"%(i+1))
  for child in app.world.get_children():
   if child.get_script()==load("res://scripts/temple_hud.gd"):child.hide()
  await RenderingServer.frame_post_draw
  var image=root.get_texture().get_image();var region=Rect2i(0,0,image.get_width(),int(image.get_height()*1465.0/1823.0))
  var thumb=image.get_region(region);thumb.resize(432,734,Image.INTERPOLATE_LANCZOS)
  thumb.save_png("res://assets/game/temple-preview-%02d.png"%(i+1))
 app.start_room(8);await frames(20)
 app.actors[0].position=app.room.flowers[0].a-Vector2(0,1);await frames(20)
 await shot("flower-ready");app.ride_requested=true;await frames(50);await shot("flower-flight");await frames(200)
 app.progress.large_labels=true;await shot("large-labels")
 app.start_room(7);app.gate_open=true;app.collected_keys={0:0,1:1};await frames(30);await shot("rooftop-door")
 quit()
