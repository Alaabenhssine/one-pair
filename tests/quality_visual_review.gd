extends "res://tests/campaign_visual_review.gd"
func run():
 folder="res://../../outputs/One-Pair-v26-review";DirAccess.make_dir_recursive_absolute(folder)
 app=load("res://main.tscn").instantiate();root.add_child(app);app.test_mode=true;app.set_process_input(false);await frames(3)
 for i in [1,2,10,11,14,17,18,22,29,35,41,47,51]:
  app.start_room(i);await frames(30);await shot("room-%02d"%(i+1))
  for child in app.world.get_children():
   if child.get_script()==load("res://scripts/temple_hud.gd"):child.hide()
  await RenderingServer.frame_post_draw
  var image=root.get_texture().get_image();var thumb=image.get_region(Rect2i(0,0,image.get_width(),int(image.get_height()*1465.0/1823.0)))
  thumb.resize(432,734,Image.INTERPOLATE_LANCZOS);thumb.save_png("res://assets/game/temple-preview-%02d.png"%(i+1))
 app.start_room(10);await frames(10)
 app.set_boots_owner(1,false);app.solo_controlled=1
 app.actors[1].position=Vector2(790,1209);app.actors[0].position=Vector2(435,1039);await frames(30)
 app.key_direction=-1;await frames(65);app.key_direction=0;await frames(20);await shot("tunnel-switch-reachable")
 app.try_pass();await frames(40);app.key_direction=-1;await frames(55);app.key_direction=0;await frames(25);await shot("tunnel-rolling")
 app.start_room(11);await frames(10)
 app.actors[1].position=Vector2(320,1119);app.actors[0].position=Vector2(805,1119);await frames(60);await shot("cable-car-moving")
 app.start_room(47);await frames(10)
 app.world.apply_links([3,1,0]);app.actors[0].position=Vector2(140,879);app.actors[1].position=Vector2(710,879);await frames(30);await shot("three-bells")
 app.progress.large_labels=true;await shot("large-labels")
 quit()
