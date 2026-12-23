extends "res://tests/campaign_visual_review.gd"
func run():
 folder="res://../../outputs/One-Pair-Leaderboard-review";DirAccess.make_dir_recursive_absolute(folder)
 app=load("res://main.tscn").instantiate();app.test_mode=true;root.add_child(app);app.set_process_input(false);await frames(3)
 for screen in ["home","rooms","wardrobe","leaderboard","store_packs","subscription"]:
  app.set_screen(screen);await frames(3);await shot(screen)
 app.set_screen("leaderboard");app.action("board_world");await frames(3);await shot("world-unavailable")
 app.action("board_samples");await frames(3);await shot("world-design-preview")
 app.progress.large_labels=true;await frames(2);app.queue_redraw();await shot("world-large-labels")
 root.size=Vector2i(360,800);await frames(4);app.safe_area_override=Rect2(0,24,360,752);app.fit_layout();await frames(4);await shot("world-phone-insets")
 app.progress.large_labels=false;root.size=Vector2i(432,912);app.safe_area_override=Rect2();await frames(4);app.fit_layout()
 app.progress.completed=[0,1,2,3,4,5,6];app.progress.bests={"0":2,"1":3,"2":1,"3":4,"4":3,"5":5,"6":3};app.progress.coop_bests={"2":93.5}
 for index in range(7):app.progress.collection.leaf_bests[app.Collection.story(index).code]=3 if index<3 else 1
 app.action("board_journey");await frames(3);await shot("journey-test-fixture")
 app.action("board_next");await frames(3);await shot("journey-page-two-test-fixture")
 quit()
