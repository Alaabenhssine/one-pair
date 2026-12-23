extends SceneTree
var app
var folder="res://../../work/menu-v16-review"
func _initialize():call_deferred("run")
func frames(n: int):
 for i in range(n):await physics_frame
func capture(name: String):
 await frames(3);await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png(folder+"/"+name+".png")
func tap_tab(index: int):
 var at=app.collection_ui.wardrobe_tab_rect(index).get_center()+app.position
 for down in [true,false]:
  var touch=InputEventScreenTouch.new();touch.index=0;touch.pressed=down;touch.position=at;app._input(touch)
func run():
 DirAccess.make_dir_recursive_absolute(folder)
 app=load("res://main.tscn").instantiate();root.add_child(app);app.test_mode=true;app.set_process_input(false);await frames(3)
 app.progress.completed=range(23);app.run_exists=false;app.set_screen("home");await capture("home-progress")
 app.room_page=2;app.set_screen("rooms");await capture("rooms-progress")
 for i in range(23):app.progress.bests[str(i)]=2
 app.records_page=2;app.set_screen("records");await capture("records-progress")
 app.set_screen("wardrobe");await capture("wardrobe-boots")
 tap_tab(1);await capture("wardrobe-friends");print("TAB: ",app.collection_ui.wardrobe_tab)
 tap_tab(2);await capture("wardrobe-rooms");print("TAB: ",app.collection_ui.wardrobe_tab)
 tap_tab(0);await capture("wardrobe-boots-return");print("TAB: ",app.collection_ui.wardrobe_tab)
 app.progress.large_labels=true;await capture("wardrobe-large-labels")
 app.set_screen("home");await capture("home-large-labels");app.progress.large_labels=false
 app.progress.collection.daily_bests[app.Collection.date(app.Collection.today())]=2
 app.set_screen("archive");await capture("archive-progress")
 app.progress.completed=range(46);app.set_screen("journey_complete");await capture("journey-complete")
 app.run_exists=false;app.set_screen("home");await capture("home-complete")
 app.progress.completed=[];app.set_screen("home");await capture("home-first-room")
 print("REVIEW: 13 menu states rendered; three tabs operated through touch input")
 quit()
