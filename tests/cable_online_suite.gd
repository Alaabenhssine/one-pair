extends "res://tests/online_suite.gd"
func run():
 for i in range(2):
  var viewport=SubViewport.new();viewport.size=Vector2i(863,1823);viewport.world_2d=World2D.new();root.add_child(viewport)
  var app=load("res://main.tscn").instantiate();viewport.add_child(app);app.test_mode=true;app.set_process_input(false);app.progress.completed=range(app.Rooms.COUNT);app.coop.test_transport=true;apps.append(app)
 await frames(3)
 var host=apps[0];var guest=apps[1]
 host.coop.connect_room()
 if not await until(func():return not host.coop.code.is_empty(),120):check(false,"Host connects");finish();return
 guest.coop.connect_room(host.coop.code)
 if not await until(func():return guest.coop.slot==1 and host.coop.players[1]!=null,20):check(false,"Guest joins");finish();return
 host.coop.choose(0);guest.coop.choose(1);await until(func():return host.coop.local_character==0 and guest.coop.local_character==1)
 host.coop.select_level(11);await until(func():return guest.coop.level==11)
 host.coop.ready_up();guest.coop.ready_up();await until(func():return host.coop.both_ready() and guest.coop.both_ready());host.coop.send({"t":"start"})
 check(await until(func():return host.screen=="play" and guest.screen=="play"),"Updated campaign peers start the cable-car puzzle")
 for index in [11,35,51]:
  if index!=11 and not await start_room(index):finish();return
  var f=host.room.ferry
  place(host,0,Vector2(100,1399));place(guest,1,Vector2(f.rect.get_center().x,f.rect.position.y-1));await frames(80)
  check(absf(host.world.ferry_body.position.x-f.rect.position.x)<2,"Room %d waits for the other player's wheel"%(index+1))
  place(host,0,f.pads[0].get_center()-Vector2(0,1))
  check(await until(func():return absf(guest.world.ferry_body.position.x-f.end_x)<3,8),"Room %d partner pulls the same carriage across both views"%(index+1))
  check(absf(guest.actors[1].position.y-f.rect.position.y)<4 and guest.actors[1].position.x>f.end_x,"Room %d guest stays on the moving carriage"%(index+1))
  place(host,0,Vector2(100,1399))
  check(await until(func():return absf(guest.world.ferry_body.position.x-f.rect.position.x)<3,8),"Room %d release brings the carriage back over the internet"%(index+1))
  place(host,0,f.pads[0].get_center()-Vector2(0,1))
  await until(func():return absf(guest.world.ferry_body.position.x-f.end_x)<3,8)
  var goal=host.room.links[0].goal
  place(guest,1,Vector2(goal.get_center().x,goal.end.y-11))
  check(await until(func():return host.world.link_states[0]==3 and guest.world.link_states[0]==3),"Room %d delivery bell requires and records both players"%(index+1))
 finish()
