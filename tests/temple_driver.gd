extends RefCounted
## Test player: targets are reached through walk, jump and pass inputs only.
static func goal(owner: int,x: float,y: float,key: int=-1,kind: String="walk")->Dictionary:
 return {"owner":owner,"point":Vector2(x,y),"key":key,"kind":kind}
static func plan(index: int)->Array:
 match index:
  0:return [goal(0,440,360,0),goal(0,80,360),goal(1,790,700),goal(1,790,700,-1,"gate"),goal(0,740,700),goal(0,130,1050),goal(0,790,1400),goal(1,130,1050),goal(1,500,1050,1),goal(1,735,1400)]
  1:return [goal(0,430,650),goal(0,640,530,0),goal(0,275,650),goal(1,785,650),goal(1,785,650,-1,"gate"),goal(0,130,1010),goal(0,790,1400),goal(1,640,530),goal(1,130,1010),goal(1,735,1400)]
  2:return [goal(0,470,350,0),goal(0,790,350),goal(1,70,700,1),goal(1,70,700,-1,"gate"),goal(0,130,700),goal(0,735,1040),goal(0,130,1400),goal(0,790,1400),goal(1,735,1040),goal(1,130,1400),goal(1,735,1400)]
  3:return [goal(0,180,390,-1,"ride"),goal(0,520,390,0),goal(0,355,390),goal(1,180,1390,-1,"board"),goal(1,180,390,-1,"ride"),goal(1,740,730),goal(1,690,730,1),goal(1,365,1070),goal(1,790,1400),goal(0,730,730),goal(0,365,1070),goal(0,735,1400)]
  4:return [goal(0,220,1400),goal(0,430,1080,-1,"boost"),goal(0,520,1080),goal(0,750,760,0,"boost"),goal(0,590,1080),goal(0,790,1400),goal(1,220,1400),goal(1,430,1080,1,"boost"),goal(1,735,1400)]
  5:return [goal(0,450,310,0),goal(0,740,620),goal(0,580,620),goal(1,740,620),goal(1,400,620,-1,"hop"),goal(1,130,960,1),goal(1,130,960,-1,"gate"),goal(0,40,960),goal(0,790,1400),goal(1,735,1400)]
  6:return [goal(0,683,350,-1,"ride"),goal(0,330,350,0),goal(0,508,350),goal(1,683,1390,-1,"board"),goal(1,683,350,-1,"ride"),goal(1,130,710),goal(1,170,710,1),goal(1,505,1070),goal(1,140,1400),goal(1,790,1400),goal(0,130,710),goal(0,505,1070),goal(0,140,1400),goal(0,735,1400)]
  7:return [goal(0,643,1400),goal(0,430,1080,-1,"boost"),goal(0,343,1080),goal(0,118,760,0,"boost"),goal(0,120,760),goal(1,643,1400),goal(1,430,1080,1,"boost"),goal(1,430,1080,-1,"gate"),goal(1,80,1400),goal(0,330,1080),goal(0,160,1400)]
  8:return [goal(0,170,1260),goal(0,330,1120),goal(0,510,980),goal(0,700,840),goal(0,520,700),goal(0,730,560,0),goal(1,170,1260),goal(1,330,1120),goal(1,520,980,1),goal(1,520,980,-1,"gate"),goal(0,350,1120),goal(0,790,1400),goal(1,735,1400)]
  9:return [goal(0,80,900),goal(1,790,900),goal(1,790,900,-1,"gate"),goal(1,100,900,1,"ferry"),goal(1,350,1400),goal(1,790,1400),goal(0,750,900,0,"ferry"),goal(0,470,1400),goal(0,735,1400)]
  10:return [goal(0,700,1260),goal(0,520,1120),goal(0,330,980),goal(0,150,840),goal(0,330,700),goal(0,150,560,0),goal(1,700,1260),goal(1,520,1120),goal(1,330,980,1),goal(1,330,980,-1,"gate"),goal(0,510,1120),goal(0,80,1400),goal(1,160,1400)]
  11:return [goal(0,430,390,-1,"ride"),goal(0,730,390,0),goal(1,430,1390,-1,"board"),goal(1,430,390,-1,"ride"),goal(1,120,730,1),goal(1,520,1400),goal(1,790,1400),goal(0,520,1400),goal(0,735,1400)]
  12:return [goal(0,225,1400),goal(0,120,980,0,"launch"),goal(1,535,1400),goal(1,710,980,1,"launch"),goal(1,710,980,-1,"gate"),goal(0,430,1400),goal(0,790,1400),goal(1,430,1400),goal(1,735,1400)]
  13:return [goal(0,750,500,0,"ferry"),goal(0,760,500),goal(0,760,500,-1,"gate"),goal(1,790,1400),goal(0,550,800),goal(0,130,1050),goal(0,735,1400)]
  14:return [goal(0,120,360,-1,"gate"),goal(0,430,520),goal(0,730,360,0),goal(1,430,520),goal(1,120,360,1),goal(0,430,520),goal(0,600,950),goal(0,790,1400),goal(1,430,520),goal(1,270,950),goal(1,735,1400)]
  15:return [goal(0,185,1400),goal(0,190,1040,-1,"launch"),goal(0,365,650,0,"launch"),goal(0,430,650),goal(0,80,1040),goal(1,535,1400),goal(1,680,1040,-1,"launch"),goal(1,500,650,1,"launch"),goal(1,790,1040),goal(1,790,1040,-1,"gate"),goal(0,430,1400),goal(0,790,1400),goal(1,430,1400),goal(1,735,1400)]
 return preload("res://tests/extra_room_routes.gd").plan(index)
static func move(app,initial: int=0):
 var index=int(app.world.get_meta("test_stage",0));var steps=plan(app.level)
 if app.level==1 and initial==1:
  # Mint clears the entrance above the low roof before Coral rolls underneath.
  steps=[goal(1,430,650),goal(1,640,530,0),goal(1,275,650),goal(0,785,650,1),goal(0,785,650,-1,"gate"),goal(0,130,1010),goal(0,735,1400),goal(1,130,1010),goal(1,790,1400)]
 app.key_direction=0
 if index>=steps.size():return
 var action=steps[index];var owner=initial if action.owner==0 else 1-initial;var actor=app.actors[owner]
 if action.kind=="gate":
  if app.gate_open:app.world.set_meta("test_stage",index+1)
  return
 var point: Vector2=action.point
 if action.kind=="boost":
  var phase=int(app.world.get_meta("boost_phase",0))
  if phase==0:
   if app.boots_owner==owner:app.pass_requested=true
   else:app.world.set_meta("boost_phase",1)
   return
  if phase==1:
   if app.boots_owner!=owner:
    if actor.position.y<point.y+80 and actor.velocity.y<0 and app.transfer_left<=0:app.pass_requested=true
    return
   app.world.set_meta("boost_phase",2)
 else:
  if app.boots_owner!=owner:
   app.pass_requested=true;return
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
