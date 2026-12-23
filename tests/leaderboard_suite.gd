extends SceneTree
var app
var checks=0
var failures=[]
func _initialize():call_deferred("run")
func check(condition:bool,message:String):
 checks+=1
 if not condition:failures.append(message)
 print("PASS: " if condition else "FAIL: ",message)
func run():
 var save="user://one-pair-v1.json"
 var before=FileAccess.get_file_as_bytes(save) if FileAccess.file_exists(save) else PackedByteArray()
 app=load("res://main.tscn").instantiate();app.test_mode=true;root.add_child(app);app.set_process_input(false)
 await process_frame;await process_frame
 var board=app.boutique.leaderboard;var nav=app.Navigation
 for screen in nav.PAGES:
  app.set_screen(screen)
  for i in range(4):check(app.hit(nav.rect(i).get_center())==nav.PAGES[i],screen+": matching navigation touch target "+nav.PAGES[i])
  for target in app.hitboxes:
   if target.rect.position.y<nav.TOP:check(target.rect.end.y<=nav.TOP,screen+": content does not overlap navigation: "+target.id)
 app.set_screen("home")
 for destination in ["leaderboard","wardrobe","rooms","home"]:
  var index=nav.PAGES.find(destination);app.action(app.hit(nav.rect(index).get_center()))
  check(app.screen==destination,"Navigation opens "+destination)
 app.set_screen("leaderboard");app.progress.completed=[];app.progress.bests={};app.progress.coop_bests={};app.progress.collection.leaf_bests={}
 var entries=board.room_entries()
 check(entries.size()==1 and not entries[0].earned and entries[0].index==0,"Empty journey offers the first playable room, no invented results")
 app.action("board_records");app.configure_buttons();app.action(app.hit(board.row_rect(0).get_center()))
 check(app.screen=="coop_home" and app.coop.level==0,"First adventure opens online play for the first room")
 app.set_screen("leaderboard")
 app.progress.completed=[0,1,2,3,4,5,6];app.progress.bests={"0":4,"1":3,"2":1,"3":2,"4":5,"5":3,"6":4}
 app.progress.coop_bests={"2":93.5}
 for i in range(7):app.progress.collection.leaf_bests[app.Collection.story(i).code]=3 if i<3 else 1
 entries=board.room_entries()
 check(entries[0].index==2 and entries[1].index==1 and entries[2].index==0,"Earned rooms sort by leaves, then fewest passes")
 check(entries[0].seconds==93.5 and board.format_time(entries[0].seconds)=="1:33","Online personal best times appear alongside passes")
 check(board.page_count()==2,"Long record books paginate")
 app.action("board_next");check(board.page==1,"Next page reaches remaining real records")
 app.action("board_next");check(board.page==1,"Pagination stops at the last page")
 app.action("board_previous");check(board.page==0,"Previous page returns to the first records")
 app.configure_buttons();app.action(app.hit(board.row_rect(0).get_center()))
 check(app.screen=="coop_home" and app.coop.level==2,"Sorted record opens online play for its room")
 app.set_screen("leaderboard");var unchanged=app.progress.duplicate(true)
 app.action("board_world");check(not board.sample_visible and app.services.games==null,"Unavailable world rankings stay separate from actual records")
 app.action("board_samples");check(board.sample_visible and board.tab=="world","Sample standings require the explicit preview action outside an unlocked preview")
 app.action("board_sample_done");check(board.tab=="journey" and not board.sample_visible,"Sample preview returns to the actual personal records")
 check(app.progress==unchanged,"Preview standings never change earned scores, inventory or saves")
 for entry in board.SAMPLE_TEAMS:check(entry.score==entry.rooms*100+entry.leaves,"Illustrative sample follows the displayed scoring rule")
 app.preview_room=1;app.progress.completed=range(59);app.progress.bests={};app.progress.coop_bests={};app.progress.collection.leaf_bests={}
 check(board.earned_rooms().is_empty(),"Unlocked preview rooms are not treated as earned records")
 app.progress.bests["4"]=3;app.progress.collection.leaf_bests[app.Collection.story(4).code]=2
 check(board.earned_rooms()==[4] and board.room_entries()[0].leaves==2,"Actual preview runs populate their separate personal record book")
 check(app.services.journey_score()==0,"Preview runs are never submitted to the global service")
 app.start_room(0);app.passes=2;app.collected_leaves={0:true,1:true};app.complete_room()
 var completed_entry={}
 for entry in board.room_entries():
  if entry.index==0:completed_entry=entry
 check(not completed_entry.is_empty() and completed_entry.passes==2 and completed_entry.leaves==2,"Completing a real room flow immediately populates the preview record book")
 app.preview_room=-1;app.progress.completed=[];app.progress.bests={};app.progress.coop_bests={};app.progress.collection.leaf_bests={}
 app.start_room(0);app.passes=3;app.collected_leaves={0:true,1:true,2:true};app.complete_room()
 check(board.earned_rooms()==[0] and app.services.journey_score()==103,"Normal completion records the same 103 journey points shown on the page")
 for index in range(board.Art.DETAIL_REGIONS.size()):
  var source=board.Art.DETAIL_REGIONS[index].size;var box=Rect2(10,20,800,100);var fitted=board.fit(source,box)
  check(is_equal_approx(fitted.size.x/fitted.size.y,source.x/source.y) and box.encloses(fitted),"Garden detail %d preserves its aspect ratio"%index)
 var after=FileAccess.get_file_as_bytes(save) if FileAccess.file_exists(save) else PackedByteArray()
 check(before==after,"Leaderboard testing leaves the real player save byte-for-byte unchanged")
 var f=FileAccess.open("res://../../work/leaderboard-ui-report.json",FileAccess.WRITE);f.store_string(JSON.stringify({"checks":checks,"failures":failures},"  "));f.close()
 print("RESULT ",checks-failures.size(),"/",checks);quit(0 if failures.is_empty() else 1)
