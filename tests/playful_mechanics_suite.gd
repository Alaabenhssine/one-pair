extends "res://tests/legacy-0.33/campaign_mechanics_suite.gd"
func run():
 app=load("res://main.tscn").instantiate();root.add_child(app);app.test_mode=true;app.set_process_input(false);await frames(3)
 for identity in range(2):
  for booted in [false,true]:
   app.coop.active=true;app.coop.slot=0;app.coop.local_character=identity;app.coop.simulation_only=true
   app.start_room(12);app.set_boots_owner(identity if booted else 1-identity,false)
   for friend in app.actors:friend.network_remote=false;friend.locally_controlled=true
   var actor=app.actors[identity];var other=app.actors[1-identity];var flower=app.room.flowers[0]
   place(actor,flower.a-Vector2(0,1));place(other,Vector2(420,1399));await frames(30)
   tap("ride");await frames(30)
   check(not actor.windborne and actor.position.distance_to(flower.a)<3,"Flower needs the OTHER friend: identity %d, boots %s"%[identity,booted])
   place(other,flower.pads[0].get_center()-Vector2(0,1));await frames(30)
   check(not actor.windborne and absf(actor.position.y-flower.a.y)<3,"Holding power never starts an automatic ride")
   tap("ride");await frames(20)
   check(actor.windborne and actor.position.y<flower.a.y-20,"Explicit RIDE carries either body shape")
   var maximum=0.0
   for i in range(240):
    await physics_frame
    for foot in actor.foot_local:maximum=maxf(maximum,absf(foot.y))
   check(actor.grounded() and actor.position.distance_to(flower.b)<3 and actor.collision_mask==1,"The flower restores collisions and lands on its real ledge")
   check(maximum<20,"Flight keeps boots attached instead of stretching planted legs")
   place(other,Vector2(420,1399));await frames(60);tap("ride");await frames(260)
   check(actor.grounded() and actor.position.distance_to(flower.a)<3,"A return ride works without a holder, preventing a stranded friend")
 app.coop.active=false;app.start_room(16);await frames(30)
 var garden=app.world.playful;var thorn=app.room.brambles[0];var actor=app.actors[0]
 app.run_seconds=thorn.opening+0.1;garden.update(0,true)
 check(garden.thorn_states==[0] and garden.thorn_bodies[0].collision_layer==1,"WAIT is a real closed obstacle")
 place(actor,Vector2(thorn.rect.get_center().x,thorn.rect.end.y-1));await frames(1)
 garden.update(0,true)
 check(garden.thorn_states==[1] and garden.thorn_bodies[0].collision_layer==0,"A closing hedge waits for a character to leave its space")
 place(actor,Vector2(100,1399));await frames(1);app.run_seconds=thorn.opening+0.2;garden.update(0,true)
 check(garden.thorn_states==[0],"The hedge closes once the path is clear")
 app.run_seconds=0.5;garden.update(0,true)
 check(garden.thorn_states==[1] and garden.thorn_bodies[0].collision_layer==0,"GO removes the actual collision wall")
 app.start_room(59);await frames(20)
 check(app.room.flowers.size()==3 and app.room.brambles.size()==2 and app.world.playful.flights.is_empty(),"The finale builds its distinct combination and starts with no stale flights")
 var codes={};var Campaign=load("res://scripts/campaign_v24.gd")
 for i in range(app.Rooms.COUNT):
  var context=app.Collection.story(i);codes[context.code]=true
  check(app.Collection.decode(context.code).index==i,"Room %d code opens the correct authored room"%(i+1))
 check(codes.size()==60,"All 60 room codes are unique")
 var original_path=app.save_path;app.save_path="user://playful-v24-migration-fixture.json"
 var old=app.progress.duplicate(true);old.rules_version=4;old.completed=[0,8,45];old.bests={"8":3};old.coop_bests={"45":90.0}
 old.collection.tokens=487;old.collection.claims={"room:8":true};old.collection.saved_codes=[app.Collection.encode(9)]
 old.collection.leaf_bests={app.Collection.encode(9):3};old.collection.code_bests={app.Collection.encode(9):3}
 var save=FileAccess.open(app.save_path,FileAccess.WRITE);save.store_string(JSON.stringify(old));save.close();app.load_progress()
 check(app.progress.completed==[0,Campaign.PREVIOUS_INDICES[8],Campaign.PREVIOUS_INDICES[45]],"Updating maps completed rooms to the same authored stages")
 check(app.progress.bests.get(str(Campaign.PREVIOUS_INDICES[8]))==3 and app.progress.coop_bests.get(str(Campaign.PREVIOUS_INDICES[45]))==90,"Existing pass and co-op records follow their original rooms")
 check(app.progress.collection.tokens==487 and app.progress.collection.claims.has("room:8"),"Updating preserves the wallet and already-claimed rewards")
 check(app.Collection.decode(app.progress.collection.saved_codes[0]).index==Campaign.PREVIOUS_INDICES[8] and app.progress.collection.leaf_bests[app.Collection.encode(9)]==3,"Old shared codes and leaf records retain their room identity")
 check(app.unlocked_room()==59,"Inserting introductory rooms does not relock previously reached stages")
 app.save_path=original_path
 var f=FileAccess.open("res://../../work/playful-v24-mechanics.json",FileAccess.WRITE)
 f.store_string(JSON.stringify({"checks":checks,"passed":checks-failures.size(),"failures":failures},"  "));f.close()
 print("RESULT ",checks-failures.size(),"/",checks);quit(failures.size())
