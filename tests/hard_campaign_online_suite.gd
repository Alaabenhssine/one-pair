extends "res://tests/online_suite.gd"
func start_room(index:int)->bool:
 # Fixture changes rooms much faster than real play. Respect the relay's
 # per-second action limit rather than weakening the shipping protection.
 await create_timer(1.1).timeout
 return await super.start_room(index)
func run():
 folder="res://../../work/hard-online";DirAccess.make_dir_recursive_absolute(folder)
 for i in range(2):
  var viewport=SubViewport.new();viewport.size=Vector2i(863,1823);viewport.world_2d=World2D.new();root.add_child(viewport)
  var app=load("res://main.tscn").instantiate();app.test_mode=true;viewport.add_child(app);app.set_process_input(false)
  app.progress.completed=range(120);app.coop.test_transport=true;apps.append(app)
 await frames(4)
 var host=apps[0];var guest=apps[1]
 host.coop.connect_room()
 if not await until(func():return host.coop.code!="",10):check(false,"Host connects");finish();return
 guest.coop.connect_room(host.coop.code)
 if not await until(func():return guest.coop.slot==1 and host.coop.players[1]!=null):check(false,"Guest connects");finish();return
 host.coop.choose(0);guest.coop.choose(1)
 await until(func():return host.coop.local_character==0 and guest.coop.local_character==1)
 host.coop.select_level(90);await until(func():return guest.coop.level==90)
 host.coop.ready_up();guest.coop.ready_up();await until(func():return host.coop.both_ready() and guest.coop.both_ready())
 host.coop.send({"t":"start"})
 check(await until(func():return host.screen=="play" and guest.screen=="play"),"Two protocol-15 players load the rebuilt bell room")
 place(host,0,Vector2(50,1399));place(guest,1,Vector2(328,1399));await frames(80)
 check(host.world.toys.bloom_state==0 and guest.world.toys.bloom_state==0,"Both players keep the path unchanged when standing on a bell")
 guest.ride_requested=true
 check(await until(func():return host.world.toys.bloom_state==1 and guest.world.toys.bloom_state==1),"A guest Ring input changes the authoritative path on both phones")
 await frames(150)
 check(host.world.toys.bloom_state==1 and guest.world.toys.bloom_state==1,"The selected colour survives subsequent world packets")
 if not await start_room(71):finish();return
 var dock=host.world.toys.docks[0];var crate=host.world.toys.crates[int(dock.crate)]
 crate.pos=Vector2(dock.x,dock.y);crate.vy=0
 check(await until(func():return guest.world.toys.crates[int(dock.crate)].pos.distance_to(Vector2(dock.x,dock.y))<1),"The guest receives the crate at its locked socket")
 if not await start_room(63):finish();return
 dock=host.world.toys.docks[0];crate=host.world.toys.crates[int(dock.crate)]
 crate.pos=Vector2(dock.x,dock.y);crate.vy=0
 check(await until(func():return (int(guest.world.playful.flower_power[0])&4)!=0),"A crate powering a flower reaches the other phone with its source identity intact")
 if not await start_room(60):finish();return
 var bed=guest.world.hazards.thorn_beds[0]
 place(guest,1,Vector2(bed.get_center().x,1399))
 check(await until(func():return host.screen=="retry" and guest.screen=="retry"),"A guest bramble collision takes both players through the loss animation to Retry")
 check(host.retry_reason=="thorns" and guest.retry_reason=="thorns","The same trap and character are reported on both phones")
 host.action("restart");guest.action("restart")
 check(await until(func():return host.screen=="play" and guest.screen=="play"),"Both ready actions restart the room after an online loss")
 check(host.collected_keys.is_empty() and guest.collected_keys.is_empty() and host.passes==0 and guest.passes==0,"Online retry clears the previous puzzle state")
 if not await start_room(24):finish();return
 check(host.room.challenge_rules and guest.room.challenge_rules and host.room.revision==62 and guest.room.revision==62,"Both phones load the revised early-story challenge rules")
 var bell=host.world.toys.bells[0].at
 place(guest,1,bell-Vector2(0,1));await frames(60)
 check(host.world.toys.bloom_state==0 and guest.world.toys.bloom_state==0,"The rebuilt early-story bell also waits for a deliberate Ring tap")
 guest.ride_requested=true
 check(await until(func():return host.world.toys.bloom_state==1 and guest.world.toys.bloom_state==1),"A guest Ring tap synchronizes the early-story lift route")
 if not await start_room(31):finish();return
 var flower=host.room.flowers[0]
 place(host,0,flower.pads[0].get_center()-Vector2(0,1));await frames(80)
 check(await until(func():return int(host.world.playful.flower_power[0])!=0 and int(guest.world.playful.flower_power[0])!=0),"The partner's switch powers the same rescue flower on both phones")
 place(host,0,Vector2(50,1399));await frames(80)
 check(await until(func():return int(host.world.playful.flower_power[0])==0 and int(guest.world.playful.flower_power[0])==0),"The mutual rescue flower turns off on both phones when its operator leaves")
 finish()
