extends "res://tests/campaign_visual_review.gd"
func run():
 folder="res://../../outputs/One-Pair-v28-review";DirAccess.make_dir_recursive_absolute(folder)
 app=load("res://main.tscn").instantiate();root.add_child(app);app.test_mode=true;app.set_process_input(false);await frames(3)
 for index in [8,15,37,44]:
  app.start_room(index);await frames(30);await shot("room-%02d"%(index+1))
 app.start_room(12);await frames(20);await shot("flower-controls")
 var bloom=app.room.flowers[0]
 app.actors[0].position=bloom.a-Vector2(0,1);app.actors[0].reset_physics_interpolation()
 app.actors[1].position=bloom.pads[0].get_center()-Vector2(0,1);app.actors[1].reset_physics_interpolation()
 await frames(25);await shot("flower-ready")
 app.start_room(8);app.set_boots_owner(1,false);app.solo_controlled=0;await frames(20);await shot("barefoot-controls")
 app.progress.large_labels=true;app.progress.high_contrast=true;await frames(12);await shot("large-labels-contrast")
 app.progress.large_labels=false;app.progress.high_contrast=false
 app.coop.active=true;app.coop.slot=1;app.coop.local_character=1;app.coop.simulation_only=true
 app.start_room(8);app.set_boots_owner(1,false);await frames(20);await shot("online-coral")
 app.coop.active=false;app.start_room(8);await frames(12)
 app.pointer_ids[7]="pass";await frames(12);await shot("pressed-pass");app.pointer_ids.clear()
 root.size=Vector2i(360,800);app.fit_layout();await frames(20);await shot("phone-360x800")
 root.size=Vector2i(720,1280);app.fit_layout();await frames(20);await shot("phone-720x1280")
 quit()
