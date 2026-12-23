extends "res://tests/online_suite.gd"
func run():
 for i in range(2):
  var view=SubViewport.new();view.size=Vector2i(863,1823);view.world_2d=World2D.new();root.add_child(view)
  var app=load("res://main.tscn").instantiate();view.add_child(app);app.test_mode=true;app.set_process_input(false);app.progress.completed=range(60);app.coop.test_transport=true;apps.append(app)
 await frames(3)
 var host=apps[0];var guest=apps[1]
 host.coop.connect_room()
 if not await until(func():return not host.coop.code.is_empty(),120):setup_failed("counterweight host connects");finish();return
 guest.coop.connect_room(host.coop.code)
 if not await until(func():return guest.coop.slot==1 and host.coop.players[1]!=null,20):setup_failed("counterweight guest joins");finish();return
 host.coop.choose(0);guest.coop.choose(1);await until(func():return host.coop.local_character==0 and guest.coop.local_character==1)
 host.coop.select_level(8);await until(func():return guest.coop.level==8)
 host.coop.ready_up();guest.coop.ready_up();await until(func():return host.coop.both_ready() and guest.coop.both_ready());host.coop.send({"t":"start"})
 if not await until(func():return host.screen=="play" and guest.screen=="play"):setup_failed("counterweight game starts");finish();return
 for index in [8,30,44]:
  if index!=8 and not await start_room(index):finish();return
  var r=host.room.lift;var mid=(r.top+r.rect.position.y)/2
  place(host,0,Vector2(200,mid-1));place(guest,1,Vector2(665,mid-1));await frames(40)
  check(await until(func():return absf(guest.world.ferry_body.position.y-r.top)<3,9),"Room %d: the remote basket reaches the same upper stop"%(index+1))
  check(absf(guest.actors[1].position.y-guest.world.ferry_body.position.y)<4,"The guest stays attached to their opposite-moving basket")
  guest.coop.request_pass()
  check(await until(func():return host.boots_owner==1 and guest.boots_owner==1),"The guest can reverse the shared counterweight by asking for the boots")
  check(await until(func():return absf(guest.world.lift_position-r.top)<3,12),"Both network views reverse to the new stops")
  check(absf(host.actors[0].position.y-host.world.lift_position)<4 and absf(guest.actors[1].position.y-guest.world.ferry_body.position.y)<4,"Both bodies keep deck contact after the reversal")
  place(host,0,Vector2(430,1399))
  check(await until(func():return absf(guest.world.ferry_body.position.y-mid)<3,8),"An abandoned ride recovers across the connection")
 finish()
