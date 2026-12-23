extends SceneTree
var app
var checks=0
var failures=[]
func _initialize():call_deferred("run")
func frames(n: int):
 for i in range(n):await physics_frame
func check(ok: bool,message: String):
 checks+=1
 if not ok:failures.append(message)
 print("PASS: " if ok else "FAIL: ",message)
func start(index: int):
 app.start_room(index);await frames(30)
func place(id: int,at: Vector2):
 app.actors[id].position=at;app.actors[id].velocity=Vector2.ZERO;app.actors[id].reset_physics_interpolation()
func home(ready: bool=true):
 app.gate_open=true;app.gate.collision_layer=0
 if ready:app.collected_keys={0:0,1:1}
 place(0,Vector2(685,1398));place(1,Vector2(815,1398))
func run():
 app=load("res://main.tscn").instantiate();root.add_child(app);app.test_mode=true;app.set_process_input(false);await frames(3)
 await start(0);home();await frames(190)
 check(app.screen=="clear","Standing near the home doorway edge reliably completes the room")
 check(app.clear_auto_left>0,"Story completion starts a visible next-room countdown")
 await frames(500)
 check(app.screen=="play" and app.level==1,"Countdown automatically loads the different next stage")
 await start(0);home();await frames(190);app.action("stay_result");await frames(510)
 check(app.screen=="clear" and app.clear_auto_left==0,"Stay on results cancels automatic advancement")
 await start(0);home(false);await frames(210)
 check(app.screen=="play" and app.home_count==2,"Arriving without required seeds cannot falsely win")
 check(app.world.exit_reason()=="Find Mint's colored seed first.","Home identifies the exact missing seed")
 app.collected_keys={0:0};check(app.world.exit_reason()=="Find Coral's colored seed first.","Home updates its instruction after collecting one seed")
 app.collected_keys={0:0,1:1};app.gate_open=false
 check(app.world.exit_reason()=="Hold both buttons together to unlock home.","Closed gate explains the simultaneous-button requirement")
 await start(8);place(0,Vector2(100,1398));await frames(10);app.jump_requested=true;await frames(125)
 check(app.actors[0].is_on_floor() and absf(app.actors[0].position.y-1260)<2,"Jump passes through a ledge underside and lands on its top")
 await start(12);place(0,Vector2(225,1398));await frames(12);app.jump_requested=true;await frames(40)
 check(app.actors[0].position.y<1150 and app.boots_owner==0,"JUMP activates a mushroom while wearing the boots")
 await start(4);place(0,Vector2(400,1280));app.actors[0].velocity.y=300
 for i in range(100):
  await physics_frame
  if app.actors[0].position.y>1375:break
 app.jump_requested=true;await frames(14)
 check(app.actors[0].velocity.y<0,"Jump pressed shortly before landing is buffered")
 await start(0);place(0,Vector2(648,358));await frames(5);app.key_direction=1
 for i in range(40):
  await physics_frame
  if not app.actors[0].is_on_floor():break
 await frames(3);app.jump_requested=true;await frames(3);app.key_direction=0
 check(app.actors[0].velocity.y<0,"A jump still works briefly after stepping off an edge")
 await start(9)
 place(0,app.world.ferry_body.position+Vector2(80,-1));await frames(12)
 var rider_x=app.actors[0].position.x;var ferry_x=app.world.ferry_body.position.x;await frames(60)
 check(absf((app.actors[0].position.x-rider_x)-(app.world.ferry_body.position.x-ferry_x))<3,"Moving crossing carries the rider without horizontal slipping")
 check(absf(app.actors[0].foot_local[0].y)<8 and absf(app.actors[0].foot_local[1].y)<8,"Boots stay planted on the moving crossing without stretched legs")
 app.action("pause");ferry_x=app.world.ferry_body.position.x;await frames(60)
 check(app.world.ferry_body.position.x==ferry_x,"Pause freezes the moving crossing")
 # Room 4 remains partner-powered; room 12 now has a continuous shuttle.
 await start(3);place(0,Vector2(355,388));place(1,Vector2(180,1398));await frames(160)
 check(app.actors[1].position.y<=1402,"A descending lift cannot push a waiting friend through the ground")
 app.try_pass();app.jump_requested=true;await frames(240)
 check(app.world.lift_position<1350 and app.actors[1].position.y<1350,"A waiting friend can jump onto the returning shared lift")
 check(app.Rooms.COUNT==46 and app.Rooms.NAMES.size()==46,"Campaign contains forty-six named rooms")
 var codes=true
 for i in range(app.Rooms.COUNT):
  var decoded=app.Collection.decode(app.Collection.story(i).code)
  if decoded.get("index",-1)!=i:codes=false
 check(codes,"All forty-six story room codes round-trip correctly")
 app.progress.completed=range(8)
 check(app.latest_room()==8,"An existing eight-room save continues into the new chapter")
 app.action("rooms")
 check(app.room_page==1 and app.hitboxes.any(func(h):return h.id=="room_15") and not app.hitboxes.any(func(h):return h.id=="room_0"),"Chapter two exposes rooms 9–16 with matching touch targets")
 app.action("chapter_previous")
 check(app.room_page==0 and app.hitboxes.any(func(h):return h.id=="room_0"),"Chapter navigation returns to the original rooms")
 app.set_screen("records");app.action("records_next")
 check(app.records_page==1,"Records can display the new chapter")
 app.save_path="user://expansion-save-test.json";app.progress.rules_version=3;app.progress.completed=range(16);app.progress.bests={"0":3,"15":3};app.progress.collection.tokens=427
 app.test_mode=false;app.save_progress();app.load_progress();app.test_mode=true
 check(app.progress.completed.size()==16 and app.progress.bests.get("15")==3 and app.progress.bests.get("0")==3,"Save round-trip preserves both chapters and existing v0.9 scores")
 check(app.progress.collection.tokens==427,"Campaign expansion preserves the wardrobe wallet")
 check(app.latest_room()==16,"An existing sixteen-room save continues directly into room 17")
 app.progress.completed=range(40);app.action("rooms")
 check(app.room_page==5 and app.hitboxes.any(func(h):return h.id=="room_45") and not app.hitboxes.any(func(h):return h.id=="room_46"),"Final chapter exposes only its six real rooms")
 app.action("chapter_next");check(app.room_page==0,"Room chapters wrap after all six pages")
 app.action("chapter_previous");check(app.room_page==5,"Previous chapter wraps to the six-room final page")
 app.records_page=5;app.set_screen("records");await frames(3);app.action("records_next")
 check(app.records_page==0,"Records wrap after six pages without invalid rows")
 app.progress.completed=range(app.Rooms.COUNT);app.progress.bests["45"]=3
 app.test_mode=false;app.save_progress();app.load_progress();app.test_mode=true
 check(app.progress.completed.size()==46 and app.progress.bests.get("45")==3,"All 46 room results survive saving and loading")
 var shapes={}
 for i in range(app.Rooms.COUNT):
  var room=preload("res://scripts/temple_rooms.gd").get_room(i)
  var signature=str([room.surfaces,room.keys,room.switches,room.lift,room.ferry])
  shapes[signature]=true
 check(shapes.size()==46,"All 46 rooms have distinct physical puzzle layouts")
 var navigation=true;var previews=true
 for page in range(app.Rooms.PAGE_COUNT):
  app.room_page=page;app.set_screen("rooms")
  for i in range(page*8,mini((page+1)*8,app.Rooms.COUNT)):
   if app.hit(app.room_card(i).get_center())!="room_"+str(i):navigation=false
   if not ResourceLoader.exists("res://assets/game/temple-preview-%02d.png"%(i+1)):previews=false
 check(navigation,"All 46 room cards have matching touch targets across six pages")
 check(previews,"All 46 rooms have actual gameplay thumbnails available to menus and wardrobe")
 await start(15);home();await frames(190);app.action("next")
 check(app.screen=="play" and app.level==16,"The previous finale now advances into the first of 30 new rooms")
 for room_index in [18,24,30,36,42]:
  for id in range(2):
   await start(room_index)
   if id==1:app.try_pass()
   place(id,Vector2(120,1398));place(1-id,Vector2(580,1398));await frames(20)
   var reached=false;var target=app.room.ferry.rect.position.y
   for tick in range(1400):
    var actor=app.actors[id]
    if actor.is_on_floor() and absf(actor.position.y-target)<3:
     reached=true;break
    if actor.is_on_floor():app.jump_requested=true
    await physics_frame
   check(reached,"Room %d: %s can return from the ground to the crossing using mushrooms"%[room_index+1,"Mint" if id==0 else "Coral"])
 DirAccess.remove_absolute(app.save_path)
 await start(app.Rooms.COUNT-1);home();await frames(190)
 check(app.screen=="clear" and app.clear_auto_left==0 and app.next_context().is_empty(),"Final room finishes without looping back into a repeated level")
 app.action("next");check(app.screen=="journey_complete","Final NEXT opens the completed-journey screen")
 var f=FileAccess.open("res://../../work/expansion-report.json",FileAccess.WRITE);f.store_string(JSON.stringify({"checks":checks,"passed":checks-failures.size(),"failures":failures},"  "));f.close()
 print("RESULT: ",checks-failures.size(),"/",checks);quit(failures.size())
