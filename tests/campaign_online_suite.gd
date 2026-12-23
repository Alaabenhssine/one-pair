extends "res://tests/online_suite.gd"
func run():
 folder="res://../../work/v23-online-review";DirAccess.make_dir_recursive_absolute(folder)
 capture="--capture-online" in OS.get_cmdline_user_args()
 for i in range(2):
  var viewport=SubViewport.new();viewport.size=Vector2i(863,1823);viewport.world_2d=World2D.new();viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS;root.add_child(viewport)
  var app=load("res://main.tscn").instantiate();viewport.add_child(app);app.test_mode=true;app.set_process_input(false);app.progress.completed=range(app.Rooms.COUNT);app.coop.test_transport=true
  apps.append(app)
 await frames(3)
 var host=apps[0];var guest=apps[1]
 host.coop.connect_room()
 if not await until(func():return host.coop.code!="",120):check(false,"Host connects");finish();return
 guest.coop.connect_room(host.coop.code)
 if not await until(func():return guest.coop.slot==1 and host.coop.players[1]!=null,20):check(false,"Guest joins");finish();return
 host.coop.choose(0);guest.coop.choose(1)
 await until(func():return host.coop.local_character==0 and guest.coop.local_character==1)
 host.coop.select_level(6);await until(func():return guest.coop.level==6)
 host.coop.ready_up();guest.coop.ready_up();await until(func():return host.coop.both_ready() and guest.coop.both_ready())
 host.coop.send({"t":"start"})
 check(await until(func():return host.screen=="play" and guest.screen=="play"),"Protocol 7 peers start the new campaign together")
 var link=host.room.links[0]
 place(host,0,link.pad.get_center()-Vector2(0,1));await frames(40)
 check(await until(func():return host.world.link_states==[1] and guest.world.link_states==[1]),"A held numbered switch opens the same vine on both peers")
 check(guest.world.link_bodies[0].collision_layer==0 and not host.gate_open,"The open path is traversable; an unfinished objective does not unlock home")
 place(host,0,link.pad.get_center()+Vector2(100,-1));await frames(35)
 check(await until(func():return host.world.link_states==[0] and guest.world.link_states==[0]),"Leaving an unfinished switch closes both views")
 place(host,0,link.pad.get_center()-Vector2(0,1));place(guest,1,Vector2(link.goal.get_center().x,link.goal.end.y-11))
 check(await until(func():return host.world.link_states==[3] and guest.world.link_states==[3]),"A different player completing the crossing latches both views")
 await shot(guest,"linked-path-open")
 guest.coop.socket.close(-1)
 check(await until(func():return host.screen=="coop_pause" and guest.screen=="coop_pause"),"Connection loss pauses the linked puzzle")
 check(await until(func():return guest.coop.socket!=null and guest.coop.socket.get_ready_state()==WebSocketPeer.STATE_OPEN and host.coop.players[1].connected and guest.world.link_states==[3],12),"Reconnecting preserves the solved path")
 host.coop.ready_up();guest.coop.ready_up();await until(func():return host.screen=="play" and guest.screen=="play")
 place(guest,1,Vector2(570,1159));await frames(30)
 place(host,0,host.room.switches[0].get_center()-Vector2(0,1));await frames(45)
 check(not host.gate_open and host.collected_keys.has(0),"One home switch stays locked even after the linked path is solved")
 guest.pass_requested=true;await until(func():return guest.boots_owner==1 and host.boots_owner==1)
 place(guest,1,guest.room.switches[1].get_center()-Vector2(0,1))
 check(await until(func():return host.gate_open and guest.gate_open and guest.collected_keys.size()==2),"Both matching seeds and distinct simultaneous home switches synchronize in a new campaign room")
 place(host,0,Vector2(760,1399));place(guest,1,Vector2(785,1399))
 check(await until(func():return host.screen=="coop_clear" and guest.screen=="coop_clear",8),"Both peers complete a new linked-path room together")
 var previous=host.room.surfaces.duplicate();host.coop.ready_up();guest.coop.ready_up()
 check(await until(func():return host.level==7 and guest.level==7 and host.screen=="play" and guest.screen=="play" and host.room.surfaces!=previous),"Both ready players advance to the next distinct campaign layout")
 if not await start_room(4):finish();return
 var spring=guest.room.springs[1];var y=spring.end.y
 place(guest,1,Vector2(spring.position.x-28,y-1));await frames(20);guest.key_direction=1;await frames(95);guest.key_direction=0
 check(guest.actors[1].position.y>y-4,"The barefoot remote player rolls across a pad without auto-launch")
 place(guest,1,Vector2(spring.get_center().x,y-1));await frames(25)
 guest.pass_requested=true
 check(await until(func():return guest.boots_owner==1 and host.boots_owner==1),"The online boot handoff still works with the new puzzles")
 await frames(45)
 check(guest.actors[1].position.y>y-4,"Online boot reception on a spring does not launch automatically")
 guest.jump_requested=true;await frames(25)
 check(guest.actors[1].position.y<y-150 and guest.actors[1].velocity.y<0,"The guest's explicit JUMP launches immediately")
 var launch_seen_at=Time.get_ticks_msec()
 check(await until(func():return host.actors[1].position.y<y-130,1.2),"The host sees the guest's requested launch within the network delivery bound")
 print("LAUNCH DELIVERY after local response ms=",Time.get_ticks_msec()-launch_seen_at," host ping=",host.coop.ping_ms," guest ping=",guest.coop.ping_ms)
 if not await start_room(3):finish();return
 place(host,0,host.room.lift.pads[0].get_center()-Vector2(0,1))
 place(guest,1,guest.world.lift_body.position+Vector2(85,-1))
 guest.pass_requested=true;await until(func():return guest.boots_owner==1 and host.boots_owner==1);await frames(40)
 var worst=0.0;var contact=0.0;var remote_feet=0.0
 for i in range(600):
  await physics_frame
  for foot in guest.actors[1].foot_local:worst=maxf(worst,absf(foot.y))
  for foot in host.actors[1].foot_local:remote_feet=maxf(remote_feet,absf(foot.y))
  contact=maxf(contact,absf(guest.actors[1].position.y-guest.world.lift_position))
 check(worst<6 and remote_feet<6,"Coral's boots stay attached on both network views through a complete lift ride")
 check(contact<4 and guest.actors[1].position.y<500,"The guest reaches the lift's top without losing deck contact")
 await shot(guest,"network-coral-lift")
 guest.drop_requested=true;await frames(40)
 check(guest.actors[1].position.y>guest.world.lift_position+25,"The guest can explicitly DROP off the lift")
 if not await start_room(7):finish();return
 # This room finishes at the rooftop house, not at the recovery floor.
 for i in range(2):
  var peer=host if i==0 else guest
  if host.boots_owner!=i:host.pass_requested=true;await until(func():return host.boots_owner==i)
  place(peer,i,peer.room.switches[i].get_center()-Vector2(0,1));await frames(35)
 check(await until(func():return host.gate_open and guest.gate_open and host.collected_keys.size()==2),"Both players unlock the rooftop house through distinct simultaneous switches")
 var home=host.room.home;var home_y=host.room.home_y
 place(host,0,Vector2(home.get_center().x-25,home_y-1));place(guest,1,Vector2(745,1399));await frames(55)
 check(host.screen=="play" and guest.screen=="play" and host.home_count==1,"One player at the elevated house still waits for their partner")
 place(guest,1,Vector2(home.get_center().x+25,home_y-1))
 check(await until(func():return host.screen=="coop_clear" and guest.screen=="coop_clear",8),"Both peers complete together at the elevated house")
 finish()

