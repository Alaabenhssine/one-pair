extends "res://tests/campaign_mechanics_suite.gd"
const Hud=preload("res://scripts/temple_hud.gd")
func touch_at(index:int,at:Vector2,down:bool):
 var event=InputEventScreenTouch.new();event.index=index;event.position=at+app.position;event.pressed=down;app._input(event)
func drag(index:int,at:Vector2):
 var event=InputEventScreenDrag.new();event.index=index;event.position=at+app.position;app._input(event)
func cancel(index:int):
 var event=InputEventScreenTouch.new();event.index=index;event.canceled=true;app._input(event)
func start(index:int=0):
 app.coop.active=false;app.start_room(index);await frames(25)
func run():
 app=load("res://main.tscn").instantiate();root.add_child(app);app.test_mode=true;app.set_process_input(false);await frames(3)
 await start()
 for id in Hud.CONTROLS:
  var rect=Hud.CONTROLS[id]
  check(app.hit(rect.get_center())==id,"The centre of %s targets only that control"%id)
  check(app.hit(rect.position+Vector2(1,1)).is_empty(),"The transparent corner of %s is inactive"%id)
  for other in Hud.CONTROLS:
   if id<other:check(not rect.intersects(Hud.CONTROLS[other]),"The %s and %s touch areas are separate"%[id,other])
 check(app.hit(Hud.RIDE_CONTROL.get_center()).is_empty(),"A room without flowers has no invisible RIDE target")
 var gap=Vector2(181,1730)
 check(app.hit(gap).is_empty(),"The gap between direction buttons is inactive")
 for id in ["drop","jump","pass"]:
  touch_at(1,Hud.CONTROLS.left.get_center(),true);drag(1,Hud.CONTROLS[id].get_center())
  check(app.pointer_ids[1]=="" and not app.jump_requested and not app.drop_requested and not app.pass_requested,"Sliding from movement onto %s cannot activate it"%id)
  drag(1,Hud.CONTROLS.right.get_center());check(app.pointer_ids[1]=="right","Movement resumes after crossing an inactive gap")
  cancel(1)
 touch_at(2,gap,true);drag(2,Hud.CONTROLS.pass.get_center())
 check(not app.pass_requested,"A touch starting in empty space cannot slide into PASS BOOTS");cancel(2)
 touch_at(3,Hud.CONTROLS.pass.get_center(),true);app.pass_requested=false;drag(3,Hud.CONTROLS.jump.get_center())
 check(not app.jump_requested and not app.pass_requested,"Dragging a held action does not repeat it or trigger another action");cancel(3)
 check(app.pointer_ids.is_empty() and app.pointer_origins.is_empty(),"Canceled fingers clear both their held actions and gesture origins")
 await start();place(app.actors[0],Vector2(360,1399));place(app.actors[1],Vector2(660,1399));await frames(15)
 var before=app.actors[0].position
 touch_at(1,Hud.CONTROLS.right.get_center(),true);touch_at(2,Hud.CONTROLS.jump.get_center(),true);await frames(12)
 check(app.actors[0].position.x>before.x+5 and app.actors[0].velocity.y<0,"Two fingers can move and jump together")
 touch_at(2,Hud.CONTROLS.jump.get_center(),false)
 check(app.pointer_ids.get(1)=="right","Releasing jump leaves the movement finger held")
 cancel(1)
 await start();place(app.actors[0],Vector2(400,1399));place(app.actors[1],Vector2(670,1399));await frames(15)
 touch_at(1,Hud.CONTROLS.right.get_center(),true);tap("pass");await frames(4)
 check(app.boots_owner==1 and app.solo_controlled==0 and app.pointer_ids.get(1)=="right","Moving and passing boots keeps the selected friend and movement finger")
 cancel(1);await frames(18)
 var y=app.actors[0].position.y;tap("jump");await frames(8)
 check(app.actors[0].position.y>=y-2 and app.actors[0].rolling,"Barefoot JUMP remains unavailable; the friend rolls")
 touch_at(5,Hud.CONTROLS.left.get_center(),true);app.action("pause")
 check(app.pointer_ids.is_empty() and app.pointer_origins.is_empty(),"Pausing clears held touches and gesture origins")
 app.action("resume");drag(5,Hud.CONTROLS.right.get_center())
 check(app.pointer_ids.is_empty(),"An old finger cannot resume movement after pause")
 await start()
 touch_at(1,Hud.SWITCH_CONTROL.get_center(),true);touch_at(1,Hud.SWITCH_CONTROL.get_center(),false)
 check(app.solo_controlled==1,"The compact portrait still switches the Solo friend")
 app.coop.active=true;app.coop.slot=1;app.coop.local_character=1;app.coop.simulation_only=true;app.start_room(0);await frames(8)
 check(app.hit(Hud.SWITCH_CONTROL.get_center()).is_empty(),"Online portrait cannot switch ownership")
 for id in Hud.CONTROLS:check(app.hit(Hud.CONTROLS[id].get_center())==id,"Online %s uses the same spaced layout"%id)
 await start(12)
 check(app.hit(Hud.RIDE_CONTROL.get_center())=="ride","Flower rooms expose a separate RIDE control")
 check(not Hud.RIDE_CONTROL.intersects(Hud.SWITCH_CONTROL),"RIDE cannot also switch character")
 for id in Hud.CONTROLS:check(not Hud.RIDE_CONTROL.intersects(Hud.CONTROLS[id]),"RIDE does not overlap "+id)
 var flower=app.room.flowers[0]
 place(app.actors[1],flower.pads[0].get_center()-Vector2(0,1));place(app.actors[0],flower.a-Vector2(0,1));await frames(25)
 var position_before=app.actors[0].position;await frames(15)
 check(not app.actors[0].windborne and app.actors[0].position.distance_to(position_before)<5,"Waiting on a flower never auto-rides")
 tap("ride");await frames(12);check(app.actors[0].windborne,"The separate sculpted RIDE button launches an explicit flower ride")
 await start(0)
 var ledge=app.room.surfaces[0];place(app.actors[0],Vector2(ledge.get_center().x,ledge.position.y-1));await frames(15)
 tap("drop");await frames(12);check(app.actors[0].position.y>ledge.position.y+12,"DROP descends through a one-way ledge")
 place(app.actors[0],Vector2(400,1399));await frames(25);tap("drop");await frames(12)
 check(app.actors[0].position.y<1402,"DROP cannot fall through the solid floor")
 # The reference canvas is fitted into each phone safe area. Verify all control
 # outlines stay inside it, and the inverse mapping still selects the same action.
 var design=app.PhoneLayout.DESIGN
 for physical in [Vector2(360,800),Vector2(432,912),Vector2(720,1600),Vector2(1080,2400),Vector2(720,1280)]:
  var safe=Rect2(0,24,physical.x,physical.y-48)
  var viewport=Vector2(app.PhoneLayout.viewport_size(physical,safe));var origin=app.PhoneLayout.origin(viewport,physical,safe)
  var ratio=physical/viewport;var inside=true;var mapped=true
  for id in Hud.CONTROLS:
   var rect=Hud.CONTROLS[id];var screen_rect=Rect2((rect.position+origin)*ratio,rect.size*ratio)
   inside=inside and safe.encloses(screen_rect)
   var sample=(rect.get_center()+origin)*ratio
   mapped=mapped and app.hit(sample/ratio-origin)==id
  check(inside and mapped,"Controls fit and map accurately on %dx%d with safe insets"%[physical.x,physical.y])
 check(float(Hud.PLAY_HEIGHT)/design.y>=0.80,"The playable field retains at least 80 percent of design height")
 var report={"checks":checks,"passed":checks-failures.size(),"failures":failures}
 var file=FileAccess.open("res://../../work/v28-controls.json",FileAccess.WRITE);file.store_string(JSON.stringify(report,"  "));file.close()
 print("RESULT ",checks-failures.size(),"/",checks);quit(failures.size())
