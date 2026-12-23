extends SceneTree
var app
var checks=0
var failures=[]
func _initialize():call_deferred("run")
func check(ok:bool,message:String):
 checks+=1
 if not ok:failures.append(message)
 print("PASS: " if ok else "FAIL: ",message)
func tap(at:Vector2):
 for pressed in [true,false]:
  var event=InputEventScreenTouch.new();event.index=0;event.position=at+app.position;event.pressed=pressed;app._input(event)
func run():
 var save="user://one-pair-v1.json"
 var before=FileAccess.get_file_as_bytes(save) if FileAccess.file_exists(save) else PackedByteArray()
 app=load("res://main.tscn").instantiate();app.test_mode=true;root.add_child(app);app.set_process_input(false)
 await process_frame;await process_frame
 var board=app.boutique.leaderboard
 app.set_screen("leaderboard")
 check(board.view.points()==0 and board.earned_rooms().is_empty(),"Fresh podium has no invented points or completed rooms")
 tap(board.view.CLIMB.get_center())
 check(not board.overview and app.hit(board.row_rect(0).get_center())=="board_room_0","Climb card opens the first playable room record")
 tap(board.view.RECORDS_BACK.get_center())
 check(board.overview and app.hit(board.view.CLIMB.get_center())=="board_records","Back returns to the podium with its working record link")
 app.progress.completed=[0,1];app.progress.bests={"0":3,"1":1}
 app.progress.collection.leaf_bests[app.Collection.story(0).code]=3
 app.progress.collection.leaf_bests[app.Collection.story(1).code]=2
 check(board.view.points()==205,"Personal podium and climb use 100 points per earned room plus leaves")
 var progress=app.progress.duplicate(true)
 tap(Vector2(620,378));check(board.tab=="world" and not board.sample_visible,"World opens the honest disconnected state")
 tap(Vector2(431,1225));check(board.sample_visible and board.tab=="world","Podium preview opens with an explicit tap")
 check(board.view.points()==205 and app.progress==progress,"Example world standings cannot change personal points or inventory")
 tap(board.view.CLIMB.get_center());check(board.tab=="journey" and not board.overview,"World climb links to actual personal records")
 tap(board.row_rect(0).get_center());check(app.screen=="coop_home" and app.coop.level==0,"Sorted podium records open online play for the corresponding room")
 app.progress.completed=range(8);app.set_screen("rooms")
 tap(app.room_card(2).get_center());check(app.screen=="coop_home" and app.coop.level==2,"Selecting room three preserves the selected room")
 check(app.hit(app.coop_ui.QUICK_MATCH.get_center())=="online_match","Selected room offers Quick Match")
 app.set_screen("home");app.action("continue")
 check(app.screen=="coop_home" and app.coop.level==8,"Home Continue offers online play for the next unfinished room")
 app.set_screen("wardrobe")
 for i in range(app.boutique.TABS.size()):
  tap(app.boutique.tab_center(i));check(app.boutique.tab==app.boutique.TABS[i],"Sculpted category tab opens "+app.boutique.TABS[i])
 tap(app.boutique.tab_center(0))
 var product:Rect2=app.boutique.card(0)
 var other:Rect2=app.boutique.card(1)
 check(app.hit(Vector2((product.end.x+other.position.x)/2,product.get_center().y))=="","Space between shop cards is not tappable")
 check(app.boutique.live_preview(),"Category changes animate the product cards")
 app.progress.reduced_motion=true
 check(not app.boutique.live_preview(),"Reduced motion shows the finished layout immediately")
 app.progress.reduced_motion=false
 tap(app.boutique.tab_center(0));tap(app.boutique.card(1).get_center())
 check(app.screen=="item" and app.boutique.selected=="raincloud","Product card opens its corresponding item")
 tap(Vector2(80,80));check(app.screen=="wardrobe","Item back returns to the redesigned shop")
 tap(Vector2(431,1588));check(app.screen=="subscription","No-ads banner opens the subscription details")
 tap(Vector2(80,80));check(app.screen=="wardrobe","Subscription back returns to the shop")
 for screen in app.Navigation.PAGES:
  app.set_screen(screen)
  for destination in app.Navigation.PAGES:
   var i=app.Navigation.PAGES.find(destination)
   tap(app.Navigation.rect(i).get_center())
   check(app.screen==destination,"Shared dock from "+screen+" reaches "+destination)
   app.set_screen(screen)
 var after=FileAccess.get_file_as_bytes(save) if FileAccess.file_exists(save) else PackedByteArray()
 check(before==after,"UI review never changes the real player's save")
 var report_path="user://one-pair-mint-ui-test-report.json"
 for arg in OS.get_cmdline_user_args():
  if arg.begins_with("--report="):report_path=arg.trim_prefix("--report=")
 var f=FileAccess.open(report_path,FileAccess.WRITE)
 f.store_string(JSON.stringify({"checks":checks,"passed":checks-failures.size(),"failures":failures},"  "));f.close()
 print("RESULT ",checks-failures.size(),"/",checks)
 app.queue_free();await process_frame;quit(0 if failures.is_empty() else 1)
