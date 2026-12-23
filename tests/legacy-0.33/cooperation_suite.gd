extends "res://tests/campaign_mechanics_suite.gd"
func settle_pair(pad:Rect2,goal:Rect2):
 place(app.actors[0],pad.get_center()-Vector2(0,1))
 place(app.actors[1],Vector2(goal.get_center().x,goal.end.y-11))
 await frames(25)
func run():
 app=load("res://main.tscn").instantiate();root.add_child(app);app.test_mode=true;app.set_process_input(false);await frames(3)
 app.start_room(33);await frames(5)
 var links=app.room.links
 await settle_pair(links[1].pad,links[1].goal)
 check(app.world.link_states[1]==0,"A later bell cannot be solved before its prerequisite, even with two correctly placed friends")
 check(not app.world.link_available(1) and app.world.link_available(0),"Only the current relay bell is unlocked")
 place(app.actors[0],links[0].pad.get_center()-Vector2(0,1));place(app.actors[1],Vector2(200,1399));await frames(25) # clear of the 0.25 floor lake
 check(app.world.link_states[0]==1,"A holder alone powers a bell but cannot solve it")
 place(app.actors[0],Vector2(links[0].goal.get_center().x,links[0].goal.end.y-11));await frames(25)
 check(app.world.link_states[0]==0,"The same friend leaving the leaf to visit the bell cannot solve their own relay")
 for i in range(3):
  await settle_pair(links[i].pad,links[i].goal)
  check(app.world.link_states[i]==3,"Two different friends solve relay bell %d"%(i+1))
  place(app.actors[0],Vector2(100,1399));place(app.actors[1],Vector2(760,1399));await frames(15)
  check(app.world.link_states[i]==3,"Bell %d stays solved after both friends leave, preserving recovery routes"%(i+1))
 check(app.world.links_ready(),"All three ordered jobs unlock the relay requirement")
 app.start_room(33);await frames(5)
 check(app.world.link_states==[0,0,0],"Restart resets the relay and its locked bells")
 app.collected_keys={0:true,1:true};app.gate_open=true
 place(app.actors[0],Vector2(410,1059));place(app.actors[1],Vector2(450,1059));await frames(80)
 check(app.screen=="play" and not app.world.links_ready(),"Collecting seeds and visiting home cannot bypass the cooperative jobs")
 var dependencies=0;var relay_rooms=0
 for index in range(app.Rooms.COUNT):
  var room=preload("res://scripts/temple_rooms.gd").get_room(index)
  if room.get("relay",false):relay_rooms+=1
  for i in range(room.links.size()):
   for prerequisite in room.links[i].get("requires",[]):
    dependencies+=1
    check(prerequisite>=0 and prerequisite<i,"Room %d has a forward-only bell dependency"%(index+1))
 check(relay_rooms>=12 and dependencies>=18,"Campaign includes ordered cooperation beyond the introductory rooms")
 var file=FileAccess.open("res://../../work/v29-cooperation.json",FileAccess.WRITE)
 file.store_string(JSON.stringify({"checks":checks,"failures":failures,"relay_rooms":relay_rooms,"dependencies":dependencies},"  "));file.close()
 print("RESULT ",checks-failures.size(),"/",checks);quit(failures.size())
