extends "res://tests/online_suite.gd"
func pair_at(link):
 place(apps[0],0,link.pad.get_center()-Vector2(0,1))
 place(apps[1],1,Vector2(link.goal.get_center().x,link.goal.end.y-11))
 await frames(55)
func run():
 for i in range(2):
  var view=SubViewport.new();view.size=Vector2i(863,1823);view.world_2d=World2D.new();root.add_child(view)
  var app=load("res://main.tscn").instantiate();view.add_child(app);app.test_mode=true;app.set_process_input(false);app.progress.completed=range(60);app.coop.test_transport=true;apps.append(app)
 await frames(3)
 var host=apps[0];var guest=apps[1]
 host.coop.level=7;host.coop.connect_room()
 if not await until(func():return not host.coop.code.is_empty(),120):setup_failed("host connects");finish();return
 guest.coop.connect_room(host.coop.code)
 if not await until(func():return guest.coop.slot==1 and host.coop.players[1]!=null,20):setup_failed("guest joins");finish();return
 host.coop.choose(0);guest.coop.choose(1)
 if not await until(func():return apps.all(func(a):return a.coop.players.size()==2 and a.coop.players[0]!=null and a.coop.players[1]!=null and a.coop.players[0].character==0 and a.coop.players[1].character==1 and a.coop.level==7),20):setup_failed("choices and level");finish();return
 host.coop.ready_up();guest.coop.ready_up()
 if not await until(func():return host.coop.both_ready() and guest.coop.both_ready(),20):setup_failed("both ready");finish();return
 host.coop.send({"t":"start"})
 if not await until(func():return host.screen=="play" and guest.screen=="play",20):setup_failed("shared start");finish();return
 for room_index in [7,33,59]:
  if room_index!=7 and not await start_room(room_index):finish();return
  var links=host.room.links
  check(host.level==guest.level and host.room.name==guest.room.name,"Room %d uses the same redesigned geometry on both peers"%(room_index+1))
  await pair_at(links[1])
  check(host.world.link_states[1]==0 and guest.world.link_states[1]==0,"Room %d cannot complete a locked later bell online"%(room_index+1))
  for i in range(links.size()):
   await pair_at(links[i])
   check(await until(func():return host.world.link_states[i]==3 and guest.world.link_states[i]==3),"Room %d bell %d unlocks and synchronizes"%[room_index+1,i+1])
  place(host,0,Vector2(110,1399));place(guest,1,Vector2(745,1399));await frames(25)
  check(host.world.links_ready() and guest.world.links_ready(),"Room %d keeps solved relay progress after the partners leave"%(room_index+1))
  var owner=host.boots_owner
  for down in [true,false]:
   var event=InputEventScreenTouch.new();event.index=9;event.pressed=down
   event.position=preload("res://scripts/temple_hud.gd").CONTROLS.pass.get_center()+guest.position;guest._input(event)
  check(await until(func():return host.boots_owner==1-owner and guest.boots_owner==1-owner),"Room %d still shares one pair of boots after its relay"%(room_index+1))
  check(host.coop.local_character==0 and guest.coop.local_character==1,"Room %d preserves online character ownership"%(room_index+1))
 if not await start_room(1):finish();return
 place(guest,1,Vector2(60,1399));await frames(45)
 check(guest.actors[1].grounded() and guest.actors[1].position.y>1396,"The guest can stand barefoot on the purple cap")
 guest.jump_requested=true
 check(await until(func():return guest.actors[1].position.y<1280 and host.actors[1].position.y<1300,2),"An explicit guest bounce launches and synchronizes")
 var bridge=host.room.links[0]
 place(host,0,bridge.pad.get_center()-Vector2(0,1))
 place(guest,1,Vector2(225,1239));await frames(75)
 check(not host.world.hazards.mission_open() and not guest.world.hazards.mission_open(),"The firefly mission stays closed while the bridge is held but unlatched")
 place(guest,1,Vector2(430,1239));await frames(35)
 place(guest,1,Vector2(680,1239))
 check(await until(func():return host.world.hazards.mission_open() and guest.world.hazards.mission_open()),"A valid online crossing releases the firefly mission on both screens")
 for x in [606,754,804]:
  place(guest,1,Vector2(x,1239));await frames(65)
 check(await until(func():return host.Stars.mission_complete(host) and guest.Stars.mission_complete(guest)),"Guest firefly pickups and mission completion match the host")
 finish()
