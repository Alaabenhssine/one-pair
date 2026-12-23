extends "res://tests/online_suite.gd"
func run():
 folder="res://../../work/expert-design/online";DirAccess.make_dir_recursive_absolute(folder)
 for i in range(2):
  var viewport=SubViewport.new();viewport.size=Vector2i(863,1823);viewport.world_2d=World2D.new();root.add_child(viewport)
  var app=load("res://main.tscn").instantiate();app.test_mode=true;viewport.add_child(app);app.set_process_input(false)
  app.progress.completed=range(120);app.coop.test_transport=true;apps.append(app)
 await frames(5)
 var host=apps[0];var guest=apps[1]
 host.coop.connect_room()
 if not await until(func():return host.coop.code!="",10):check(false,"Host connects");finish();return
 guest.coop.connect_room(host.coop.code)
 if not await until(func():return guest.coop.slot==1 and host.coop.players[1]!=null):check(false,"Guest connects");finish();return
 host.coop.choose(0);guest.coop.choose(1)
 await until(func():return host.coop.local_character==0 and guest.coop.local_character==1)
 host.coop.select_level(10);await until(func():return guest.coop.level==10)
 host.coop.ready_up();guest.coop.ready_up();await until(func():return host.coop.both_ready() and guest.coop.both_ready())
 host.coop.send({"t":"start"})
 check(await until(func():return host.screen=="play" and guest.screen=="play"),"Two protocol-16 players start the same six-seed circuit")
 check(host.room.keys.size()==6 and guest.room.keys.size()==6,"Both peers load six owner-coloured seeds")
 place(host,0,Vector2(205,1249));place(guest,1,Vector2(790,1399));await frames(50)
 check(host.collected_keys.is_empty() and guest.collected_keys.is_empty(),"A remote partner cannot be omitted from a seed job")
 place(guest,1,Vector2(290,1399))
 check(await until(func():return host.collected_keys.has(0) and guest.collected_keys.has(0)),"The real guest holding the plate powers the host's pod")
 place(guest,1,Vector2(215,1249));await frames(8)
 check(await until(func():return absf(host.world.hazards.floor_wake_at-guest.world.hazards.floor_wake_at)<.001 and guest.world.hazards.floor_wake_at>=0),"Both peers share the floor warning deadline within one millisecond")
 check(await until(func():return guest.world.hazards.trigger_times.has(0) and absf(host.world.hazards.trigger_times[0]-guest.world.hazards.trigger_times[0])<.001),"Activated hazard clocks agree within one millisecond on both peers")
 guest.fail_room(1,"landing")
 check(await until(func():return host.screen=="retry" and guest.screen=="retry"),"A missed guest landing animates a loss and reaches Retry for both")
 check(host.retry_reason=="landing" and guest.retry_reason=="landing","Both peers explain the same missed landing")
 guest.action("restart")
 check(await until(func():return host.screen=="play" and guest.screen=="play"),"The guest can restart the same expert room")
 check(host.collected_keys.is_empty() and guest.collected_keys.is_empty() and host.world.hazards.floor_wake_at<0 and guest.world.hazards.floor_wake_at<0,"Retry clears the circuit and both warning clocks")
 for i in range(6):host.collected_keys[i]=true
 place(host,0,Vector2(300,499));place(guest,1,Vector2(315,499))
 check(await until(func():return host.screen=="coop_clear" and guest.screen=="coop_clear",10),"All six seeds and both friends at home complete the same room online")
 host.coop.ready_up();guest.coop.ready_up()
 check(await until(func():return host.level==11 and guest.level==11 and host.screen=="play" and guest.screen=="play"),"Both ready players advance to the next distinct expert circuit")
 finish()
