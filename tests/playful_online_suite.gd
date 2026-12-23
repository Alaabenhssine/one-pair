extends "res://tests/online_suite.gd"
func run():
 folder="res://../../work/v24-online-review";DirAccess.make_dir_recursive_absolute(folder)
 capture="--capture-online" in OS.get_cmdline_user_args()
 for i in range(2):
  var viewport=SubViewport.new();viewport.size=Vector2i(863,1823);viewport.world_2d=World2D.new();viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS;root.add_child(viewport)
  var app=load("res://main.tscn").instantiate();viewport.add_child(app);app.test_mode=true;app.set_process_input(false);app.progress.completed=range(60);app.coop.test_transport=true;apps.append(app)
 await frames(3)
 var host=apps[0];var guest=apps[1]
 host.coop.connect_room()
 if not await until(func():return host.coop.code!="",120):check(false,"Host connects");finish();return
 guest.coop.connect_room(host.coop.code)
 if not await until(func():return guest.coop.slot==1 and host.coop.players[1]!=null,20):check(false,"Guest joins");finish();return
 host.coop.choose(0);guest.coop.choose(1)
 await until(func():return host.coop.local_character==0 and guest.coop.local_character==1)
 host.coop.select_level(12);await until(func():return guest.coop.level==12)
 host.coop.ready_up();guest.coop.ready_up();await until(func():return host.coop.both_ready() and guest.coop.both_ready())
 host.coop.send({"t":"start"})
 if not await until(func():return host.screen=="play" and guest.screen=="play"):check(false,"Both worlds start");finish();return
 var flower=host.room.flowers[0]
 place(guest,1,flower.a-Vector2(0,1));place(host,0,Vector2(420,1399));await frames(40)
 guest.ride_requested=true;await frames(25)
 check(not guest.actors[1].windborne and guest.actors[1].position.y>1395,"The guest cannot power its own flower")
 place(host,0,flower.pads[0].get_center()-Vector2(0,1))
 check(await until(func():return guest.world.playful.flower_power[0]==1),"The host's hold powers the same flower on the other phone")
 check(not guest.actors[1].windborne,"Receiving online flower power does not auto-launch")
 guest.ride_requested=true;await frames(30)
 check(guest.actors[1].windborne and guest.boots_owner==0,"The barefoot guest takes an explicitly requested flower ride")
 check(await until(func():return host.actors[1].position.y<1250),"The host sees the guest travel on the curved route")
 host.coop.request_pause();await until(func():return guest.screen=="coop_pause")
 var paused_at=guest.actors[1].position;await frames(35)
 check(guest.actors[1].position.distance_to(paused_at)<1,"Pausing mid-flight holds the traveler safely")
 host.coop.ready_up();guest.coop.ready_up();await until(func():return guest.screen=="play")
 check(await until(func():return guest.actors[1].grounded() and guest.actors[1].position.distance_to(flower.b)<4),"Resuming finishes the ride on the real destination ledge")
 check(await until(func():return host.actors[1].position.distance_to(guest.actors[1].position)<5),"Both views agree on the final landing")
 await shot(guest,"online-windflower-landing")
 place(host,0,Vector2(420,1399));await frames(40);guest.ride_requested=true
 check(await until(func():return guest.actors[1].grounded() and guest.actors[1].position.distance_to(flower.a)<4),"The guest can return even when the holder leaves")
 if not await start_room(16):finish();return
 var different=0;var current_delay=0.0;var longest_delay=0.0;var mismatched_packet=false
 for i in range(720):
  await physics_frame
  if host.world.playful.thorn_states!=guest.world.playful.thorn_states:
   different+=1;current_delay+=1.0/120.0;longest_delay=maxf(longest_delay,current_delay)
  else:current_delay=0.0
  # JSON numbers arrive as floats; compare their integer state values.
  if guest.coop.latest_world.has("thorns") and guest.world.playful.thorn_states!=guest.coop.latest_world.thorns.map(func(v):return int(v)):
   mismatched_packet=true
 var budget=clampf((host.coop.ping_ms+guest.coop.ping_ms)/2000.0+0.25,0.35,1.2)
 print("HEDGE TIMING ",JSON.stringify({"host_ping_ms":host.coop.ping_ms,"guest_ping_ms":guest.coop.ping_ms,"longest_transition_delay_seconds":longest_delay,"budget_seconds":budget,"different_frames":different}))
 check(not mismatched_packet and longest_delay<budget,"Hedges apply received state exactly and converge within the measured network-delay budget")
 var thorn=guest.room.brambles[0]
 place(guest,1,Vector2(thorn.rect.get_center().x,thorn.rect.end.y-1));await frames(40)
 check(guest.world.playful.thorn_bodies[0].collision_layer==0,"A late hedge packet cannot close through the local player")
 if not await start_room(59):finish();return
 check(host.level==59 and guest.level==59 and guest.room.flowers.size()==3 and guest.room.brambles.size()==2,"Both phones can select and load the distinct 60th room")
 guest.coop.socket.close(-1)
 check(await until(func():return host.screen=="coop_pause" and guest.screen=="coop_pause"),"Disconnect pauses the new mechanisms")
 check(await until(func():return host.coop.players[1].connected and guest.coop.socket!=null and guest.coop.socket.get_ready_state()==WebSocketPeer.STATE_OPEN,15),"Protocol 5 reconnects to the same room")
 check(host.coop.local_character==0 and guest.coop.local_character==1,"Reconnect preserves each player's character choice")
 finish()

