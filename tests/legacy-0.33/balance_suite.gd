extends "res://tests/campaign_mechanics_suite.gd"
func run():
 Engine.physics_ticks_per_second=960;Engine.time_scale=8;Engine.max_physics_steps_per_frame=16
 app=load("res://main.tscn").instantiate();root.add_child(app);app.test_mode=true;app.set_process_input(false);await frames(3)
 for index in [8,30,44]:
  for left_identity in [0,1]:
   app.start_room(index);await frames(6)
   var left=app.actors[left_identity];var right=app.actors[1-left_identity];var w=app.world;var r=app.room.lift
   var mid=(r.top+r.rect.position.y)/2
   place(left,Vector2(200,mid-1));place(right,Vector2(430,1399));await frames(90)
   check(absf(w.lift_position-mid)<2,"Room %d: a single rider waits safely for a partner"%(index+1))
   place(right,Vector2(665,mid-1));app.set_boots_owner(left_identity,false);await frames(400)
   check(absf(w.lift_position-r.rect.position.y)<2 and absf(w.ferry_body.position.y-r.top)<2,"Room %d: boot weight raises the opposite basket"%(index+1))
   check(absf(left.position.y-w.lift_position)<4 and absf(right.position.y-w.ferry_body.position.y)<4,"Both identities stay planted throughout counterweight travel")
   check(app.try_pass(),"Passing boots on the baskets remains legal")
   await frames(760)
   check(absf(w.lift_position-r.top)<2 and absf(w.ferry_body.position.y-r.rect.position.y)<2,"A real boot pass reverses both baskets")
   var anchors_ok=true
   for actor in [left,right]:
    for leg in range(2):
     if actor.feet_ready and actor.foot_anchor[leg].distance_to(actor.global_position)>130:
      anchors_ok=false;print("FOOT DEBUG ",actor.identity," anchor ",actor.foot_anchor[leg]," body ",actor.global_position," local ",actor.foot_local[leg])
   check(anchors_ok,"Counterweight travel never stretches planted foot anchors")
   place(left,Vector2(430,1399));await frames(400)
   check(absf(w.lift_position-mid)<2 and absf(w.ferry_body.position.y-mid)<2,"A missed or abandoned ride returns both baskets to the boarding station")
   check(absf(right.position.y-mid)<4,"The remaining rider returns safely with the basket")
 print("RESULT ",checks-failures.size(),"/",checks);quit(failures.size())
