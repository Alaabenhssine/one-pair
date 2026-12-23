extends "res://tests/online_suite.gd"
const Hud=preload("res://scripts/temple_hud.gd")
func touch(app,id:String,index:int,down:bool):
 var rect=Hud.CONTROLS.get(id,Hud.RIDE_CONTROL)
 var event=InputEventScreenTouch.new();event.index=index;event.position=rect.get_center()+app.position;event.pressed=down;app._input(event)
func tap(app,id:String):touch(app,id,9,true);touch(app,id,9,false)
func run():
 for i in range(2):
  var view=SubViewport.new();view.size=Vector2i(863,1823);view.world_2d=World2D.new();root.add_child(view)
  var app=load("res://main.tscn").instantiate();view.add_child(app);app.test_mode=true;app.set_process_input(false);app.progress.completed=range(60);app.coop.test_transport=true;apps.append(app)
 await frames(3)
 var host=apps[0];var guest=apps[1]
 host.coop.connect_room()
 if not await until(func():return not host.coop.code.is_empty(),120):setup_failed("host connects");finish();return
 guest.coop.connect_room(host.coop.code)
 if not await until(func():return guest.coop.slot==1 and host.coop.players[1]!=null,20):setup_failed("guest joins");finish();return
 host.coop.choose(0);guest.coop.choose(1)
 if not await until(func():return apps.all(func(a):return a.coop.players.size()==2 and a.coop.players[0]!=null and a.coop.players[1]!=null and a.coop.players[0].character==0 and a.coop.players[1].character==1),20):setup_failed("both character choices");finish();return
 host.coop.ready_up();guest.coop.ready_up()
 if not await until(func():return host.coop.both_ready() and guest.coop.both_ready(),20):setup_failed("both ready");finish();return
 host.coop.send({"t":"start"})
 if not await until(func():return host.screen=="play" and guest.screen=="play"):setup_failed("shared start");finish();return
 place(host,0,Vector2(350,1399));place(guest,1,Vector2(650,1399));await frames(30)
 var hx=host.actors[0].position.x;var gx=guest.actors[1].position.x
 touch(host,"right",1,true);tap(host,"jump");touch(guest,"left",2,true);tap(guest,"jump");await frames(20)
 check(host.actors[0].position.x>hx+15 and host.actors[0].position.y<1350,"The host's movement and jump touches work together")
 check(guest.actors[1].position.x<gx-15 and guest.actors[1].position.y>1394,"The barefoot guest rolls with touch and cannot jump")
 check(await until(func():return guest.actors[0].position.y<1350,1.2),"The other player sees the touched jump")
 touch(host,"right",1,false);touch(guest,"left",2,false);await frames(150)
 tap(guest,"pass")
 check(await until(func():return host.boots_owner==1 and guest.boots_owner==1),"The guest's new PASS BOOTS button transfers the pair on both views")
 check(host.coop.local_character==0 and guest.coop.local_character==1,"Passing boots preserves each online character")
 await frames(35);tap(guest,"jump");await frames(20)
 check(guest.actors[1].position.y<1340,"The new JUMP button works after the guest receives boots")
 check(await until(func():return host.actors[1].position.y<1340,1.2),"The host sees the guest's touched jump")
 await frames(150)
 touch(guest,"left",3,true)
 var drag=InputEventScreenDrag.new();drag.index=3;drag.position=Hud.CONTROLS.pass.get_center()+guest.position;guest._input(drag);await frames(20)
 check(host.boots_owner==1 and guest.boots_owner==1 and guest.pointer_ids[3]=="","Sliding over PASS cannot send an accidental online transfer")
 touch(guest,"left",3,false)
 var ledge=guest.room.surfaces[0];place(guest,1,Vector2(ledge.get_center().x,ledge.position.y-1));await frames(25)
 tap(guest,"drop");await frames(20)
 check(guest.actors[1].position.y>ledge.position.y+20,"The guest's DROP button leaves a one-way ledge")
 if not await start_room(12):finish();return
 var flower=host.room.flowers[0]
 place(host,0,flower.a-Vector2(0,1));place(guest,1,flower.pads[0].get_center()-Vector2(0,1));await frames(45)
 check(host.hit(Hud.RIDE_CONTROL.get_center())=="ride" and guest.hit(Hud.RIDE_CONTROL.get_center())=="ride","Both peers expose the separated RIDE control in flower rooms")
 tap(host,"ride");await frames(15)
 check(host.actors[0].windborne,"Touching RIDE explicitly starts the powered online flight")
 check(await until(func():return guest.actors[0].position.distance_to(flower.a)>80,1.2),"The partner sees the touched flower ride")
 finish()
