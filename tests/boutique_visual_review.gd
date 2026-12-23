extends "res://tests/campaign_visual_review.gd"
func run():
 folder="res://../../outputs/One-Pair-v30-review";DirAccess.make_dir_recursive_absolute(folder)
 app=load("res://main.tscn").instantiate();app.test_mode=true;root.add_child(app);app.set_process_input(false);await frames(3)
 for page in ["home","wardrobe","store_packs","subscription","leaderboard"]:
  app.set_screen(page);await frames(3);await shot(page)
 for tab in ["boots","friend","theme"]:
  app.set_screen("wardrobe");app.action("shop_tab_"+tab)
  if tab=="boots":app.boutique.set_scroll(app.boutique.GRID_STEP*2)
  await frames(3);await shot("shop-"+tab)
 for id in ["honeybee","strawberry","moonflower","sky-scarf","peach-glow","forest-dusk"]:
  app.action("shop_item_"+id);await frames(3);await shot("item-"+id)
  if app.Collection.ITEMS[id].type!="theme":
   app.action("shop_try");await frames(20);await shot("practice-"+id)
 for i in range(8):
  app.start_room(i);await frames(25);await shot("room-%02d"%(i+1))
  if i<6:
   for child in app.world.get_children():
    if child.get_script()==load("res://scripts/temple_hud.gd"):child.hide()
   await RenderingServer.frame_post_draw
   var rendered=root.get_texture().get_image();var thumb=rendered.get_region(Rect2i(0,0,rendered.get_width(),int(rendered.get_height()*1465.0/1823.0)))
   thumb.resize(432,734,Image.INTERPOLATE_LANCZOS);thumb.save_png("res://assets/game/temple-preview-%02d.png"%(i+1))
 app.progress.large_labels=true;app.set_screen("subscription");await frames(3);await shot("large-subscription")
 quit()
