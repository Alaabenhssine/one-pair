extends RefCounted
## Independent player inputs. No control transfers, teleports or velocity edits.
const Base=preload("res://tests/temple_driver.gd")
static func plan(index: int)->Array:
 var steps=Base.plan(index).duplicate(true)
 for action in steps:
  if action.kind=="boost":action.kind="launch"
 if index==1:
  steps=[Base.goal(0,430,650),Base.goal(0,640,530,0),Base.goal(0,785,650),Base.goal(1,785,650,1),Base.goal(1,275,650),Base.goal(1,275,650,-1,"gate"),Base.goal(0,640,530),Base.goal(0,430,650),Base.goal(0,130,1010),Base.goal(0,790,1400),Base.goal(1,130,1010),Base.goal(1,735,1400)]
 return steps
static func move(app,initial: int=0):
 var index=int(app.world.get_meta("test_stage",0));var steps=plan(app.level)
 app.key_direction=0
 if index>=steps.size():return
 var action=steps[index];var owner=initial if action.owner==0 else 1-initial;var actor=app.actors[owner]
 if action.kind=="gate":
  if app.gate_open:app.world.set_meta("test_stage",index+1)
  return
 var point: Vector2=action.point
 app.coop.local_character=owner
 app.boots_owner=owner
 for friend in app.actors:friend.motor=0
 var dx=point.x-actor.position.x
 if action.kind=="ferry" and int(app.world.get_meta("ferry_phase",0))<2:
  var ferry=app.world.ferry_body
  var toward=1.0 if point.x>430 else -1.0
  var riding=actor.is_on_floor() and absf(actor.position.y-ferry.position.y)<6 and actor.position.x>ferry.position.x+8 and actor.position.x<ferry.position.x+152
  if riding:
   app.world.set_meta("ferry_phase",1)
   if toward>0 and ferry.position.x<440 or toward<0 and ferry.position.x>270:return
   app.world.set_meta("ferry_phase",2);app.jump_requested=true
  elif actor.is_on_floor():
   var board_x=190.0 if toward>0 else 670.0
   app.key_direction=signf(board_x-actor.position.x) if absf(board_x-actor.position.x)>8 else 0
   var close=ferry.position.x<235 if toward>0 else ferry.position.x>465
   if absf(board_x-actor.position.x)<12 and close:
    app.jump_requested=true;app.key_direction=toward
   return
  else:
   var center=ferry.position.x+80
   app.key_direction=signf(center-actor.position.x) if absf(center-actor.position.x)>8 else 0
   return
 app.key_direction=signf(dx) if absf(dx)>8 else 0
 var stuck=int(app.world.get_meta("test_stuck",0))+1 if absf(dx)>25 and absf(actor.velocity.x)<5 and actor.is_on_floor() else 0
 app.world.set_meta("test_stuck",stuck)
 var key_needed=action.key>=0 and not app.collected_keys.has(action.key)
 if actor.is_on_floor():
  if action.kind=="launch" and app.world.on_mushroom(actor)>=0:app.jump_requested=true
  if action.kind=="board" and absf(dx)<60 and app.world.lift_position>1300 and actor.position.y>app.world.lift_position+4:app.jump_requested=true
  if action.kind!="ride" and ((key_needed and absf(dx)<70) or (point.y<actor.position.y-35 and absf(dx)<185 and action.kind!="board")):
   app.jump_requested=true
  elif stuck>40 and action.kind!="board":app.jump_requested=true
 var done=absf(dx)<12 and absf(actor.position.y-point.y)<12 and actor.is_on_floor() and absf(actor.velocity.x)<7 and not key_needed
 if action.kind=="board":done=app.world.lift_riders.has(owner) and app.world.lift_position<1360
 if done:
  app.key_direction=0;app.world.set_meta("test_stage",index+1);app.world.set_meta("boost_phase",0);app.world.set_meta("test_stuck",0);app.world.set_meta("ferry_phase",0)
