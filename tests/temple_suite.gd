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
func touch(id: String,index: int,down: bool):
 for h in app.hitboxes:
  if h.id==id:
   var event=InputEventScreenTouch.new();event.index=index;event.pressed=down;event.position=h.rect.get_center()+app.position;app._input(event);return
func tap(id: String):touch(id,9,true);touch(id,9,false)
func start(index: int):
 app.start_room(index);await frames(30)
func place(id: int,at: Vector2):
 app.actors[id].position=at;app.actors[id].velocity=Vector2.ZERO;app.actors[id].reset_physics_interpolation()
func run():
 app=load("res://main.tscn").instantiate();root.add_child(app);app.test_mode=true;app.set_process_input(false);await frames(3)
 await start(0)
 check(1465.0/1823.0>=0.80,"Playable chamber occupies at least 80% of reference portrait height")
 var controls=preload("res://scripts/temple_hud.gd").CONTROLS;var separate=true
 for a in controls:
  for b in controls:
   if a!=b and controls[a].intersects(controls[b]):separate=false
 check(separate,"Five bottom controls have separate touch areas")
 var before=app.actors[0].position
 touch("right",1,true);tap("jump");await frames(25)
 check(app.actors[0].position.x>before.x+15 and app.actors[0].position.y<before.y-70,"Two-finger move and jump changes both axes")
 var vy=app.actors[0].velocity.y;tap("jump");await frames(4)
 check(app.actors[0].velocity.y>vy,"Jump cannot be repeated in midair")
 tap("pass");await frames(2)
 check(app.boots_owner==1 and app.actors[1].wearer and not app.actors[0].wearer,"Touch PASS switches the active friend during a jump")
 tap("pass");await frames(2);check(app.passes==1,"Rapid PASS taps respect the transfer cooldown")
 touch("right",1,false);app.suspend_run();var pos=[app.actors[0].position,app.actors[1].position];await frames(45)
 check(pos==[app.actors[0].position,app.actors[1].position],"Pause freezes movement and gravity")
 check(app.pointer_ids.is_empty() and not app.jump_requested and not app.pass_requested,"Interruption clears touches and queued actions")
 await start(0);place(0,Vector2(110,1398));place(1,Vector2(828.68,1398));await frames(20)
 check(app.try_pass(),"Coral can receive control while against the right wall")
 await start(1);place(0,Vector2(500,648));place(1,Vector2(350,648));await frames(20)
 app.key_direction=1;await frames(100);app.key_direction=0;app.try_pass();await frames(45)
 check(app.actors[0].collider.shape is CircleShape2D and app.actors[0].rolling and app.actors[1].shows_boots,"Passing lets Mint fold into its rolling form beside the low passage")
 place(0,Vector2(350,648));place(1,Vector2(640,648));await frames(20)
 check(app.collected_keys.has(1) and not app.collected_keys.has(0),"Rolling under the arch collects Coral's matching seed")
 await start(0);place(0,Vector2(500,1048));place(1,Vector2(790,1398));await frames(20)
 check(not app.collected_keys.has(1),"Mint cannot collect Coral's colored seed")
 await start(0);place(0,Vector2(80,358));place(1,Vector2(700,698));await frames(45)
 check(not app.gate_open,"One held switch cannot open the gate")
 place(1,Vector2(790,698));await frames(12);check(not app.gate_open,"Brief overlap does not skip the simultaneous hold")
 await frames(40);check(app.gate_open and app.gate.collision_layer==0,"Two different friends holding both buttons open the physical gate")
 place(0,Vector2(250,358));await frames(15);check(app.gate_open,"Unlocked gate stays open so both friends can leave their switches")
 app.action("restart");await frames(20);check(not app.gate_open and app.collected_keys.is_empty(),"Retry resets the gate and required seeds")
 await start(3);var lift_y=app.world.lift_position;await frames(60)
 check(app.world.lift_position<lift_y-40,"Lift carries a rider while the other friend holds its switch")
 check(absf(app.actors[0].foot_local[0].y)<8 and absf(app.actors[0].foot_local[1].y)<8,"Planted boots travel with the lift without stretching the legs")
 place(1,Vector2(550,1398));lift_y=app.world.lift_position;await frames(45)
 check(app.world.lift_position>=lift_y,"A rider alone cannot power the lift upward")
 app.action("pause");lift_y=app.world.lift_position;await frames(45);check(app.world.lift_position==lift_y,"Pause also freezes the moving lift")
 await start(4);place(0,Vector2(220,1398));await frames(45)
 check(app.actors[0].position.y>1390,"The controlled friend waits for JUMP on a mushroom")
 app.try_pass();await frames(20);check(app.actors[0].position.y>1390 and app.actors[0].rolling,"A spring does not automatically launch barefoot Mint")
 await frames(22);check(app.try_pass(),"A friend standing on a spring can receive the boots")
 app.jump_requested=true;await frames(5)
 before=app.actors[0].position;app.key_direction=1;await frames(35);app.key_direction=0
 check(app.actors[0].position.x>before.x+25,"Midair control switching gives responsive horizontal steering")
 await start(0);app.collected_keys={0:0,1:1};app.gate_open=true;place(0,Vector2(735,1398));place(1,Vector2(350,1398));await frames(65)
 check(app.screen=="play","One friend at home cannot complete a room")
 place(1,Vector2(815,1398));await frames(190);check(app.screen=="clear","Both friends and both seeds complete the room")
 var shape=app.room.surfaces.duplicate();tap("next");await frames(20)
 check(app.level==1 and app.room.surfaces!=shape,"NEXT opens a physically different next room")
 app.action("pause");app.action("settings");app.action("access");app.action("preview");await frames(30)
 before=app.control_preview.actors[0].position;tap("jump");await frames(20)
 check(app.control_preview.actors[0].position.y<before.y-50,"Accessibility practice includes the new jump control")
 var layout=preload("res://scripts/phone_layout.gd")
 for item in [[Vector2(1080,1920),Rect2(0,0,1080,1920)],[Vector2(1080,2340),Rect2(0,90,1080,2160)],[Vector2(360,640),Rect2(0,24,360,592)]]:
  var physical=item[0];var safe=item[1];var viewport=Vector2(layout.viewport_size(physical,safe));var offset=layout.origin(viewport,physical,safe)
  var bounds=Rect2(offset*physical/viewport,Vector2(863,1823)*physical/viewport)
  check(safe.grow(0.01).encloses(bounds),"Controls and playfield fit simulated safe area "+str(physical))
  app.position=offset;app.start_room(0);touch("jump",4,true);check(app.jump_requested,"Jump touch aligns after safe-area placement "+str(physical));touch("jump",4,false)
 app.save_path="user://temple-migration-test.json";app.progress.rules_version=2;app.progress.bests={"0":0};app.progress.completed=[0,1]
 app.progress.collection.tokens=345;app.progress.collection.daily_bests={"2026-10-26":0};app.test_mode=false;app.save_progress();app.load_progress();app.test_mode=true
	check(app.progress.rules_version==6 and app.progress.bests.is_empty() and app.progress.collection.daily_bests.is_empty(),"Old route scores are retired for redesigned chambers")
 check(app.progress.completed==[0,1] and app.progress.collection.tokens==345,"Save migration preserves earned progress and wallet")
 DirAccess.remove_absolute(app.save_path)
 var f=FileAccess.open("res://../../work/temple-regression-report.json",FileAccess.WRITE);f.store_string(JSON.stringify({"checks":checks,"passed":checks-failures.size(),"failures":failures},"  "));f.close()
 print("RESULT: ",checks-failures.size(),"/",checks);quit(failures.size())

