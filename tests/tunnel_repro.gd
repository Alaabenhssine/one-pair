extends "res://tests/legacy-0.33/campaign_mechanics_suite.gd"
func run():
 app=load("res://main.tscn").instantiate();root.add_child(app);app.set_process_input(false);await frames(3)
 app.start_room(10);await frames(8)
 app.set_boots_owner(1,false);app.solo_controlled=1
 var coral=app.actors[1]
 place(coral,Vector2(790,1209));place(app.actors[0],Vector2(435,1039));await frames(25)
 app.key_direction=-1;await frames(120);app.key_direction=0
 print("TUNNEL BEFORE ",JSON.stringify({"boots":coral.shows_boots,"x":coral.position.x,"target":app.room.switches[1].get_center().x,"pad":app.world.on_pad(coral,app.room.switches[1])}))
 app.try_pass();await frames(45)
 print("AFTER PASS controlled=",app.solo_controlled," coral_rolling=",coral.rolling)
 app.solo_controlled=1;app.key_direction=-1;await frames(90);app.key_direction=0;await frames(30)
 print("ROLL RECOVERY ",coral.position," seeds=",app.collected_keys)
 quit()
