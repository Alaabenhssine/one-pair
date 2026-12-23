extends SceneTree
const Rooms=preload("res://scripts/temple_rooms.gd")
var failures=[]
func _initialize():call_deferred("run")
func run():
 var seen={};var names={};var springs=0;var hold_points=0;var links=0;var auto_lifts=0
 for i in range(Rooms.COUNT):
  var room=Rooms.get_room(i)
  var signature=var_to_str([room.surfaces,room.ceilings,room.lift,room.ferry,room.springs,room.switches,room.links,room.flowers,room.brambles])
  if seen.has(signature):failures.append("Duplicate geometry: "+str(i+1))
  if names.has(room.name):failures.append("Duplicate title: "+str(i+1))
  seen[signature]=true;names[room.name]=true
  var supports=room.surfaces.duplicate();supports.append(Rect2(0,1400,863,65))
  for spring in room.springs:
   springs+=1
   if not supports.any(func(p):return absf(p.position.y-spring.end.y)<1 and spring.get_center().x>=p.position.x+20 and spring.get_center().x<=p.end.x-20):failures.append("Unsupported spring: "+str(i+1))
  for pad in room.switches:
   hold_points+=1
   if not supports.any(func(p):return absf(p.position.y-pad.get_center().y)<1 and pad.get_center().x>=p.position.x+20 and pad.get_center().x<=p.end.x-20):failures.append("Unsupported home switch: "+str(i+1))
  for flower in room.flowers:
   for at in [flower.a,flower.b]:
    if not supports.any(func(p):return absf(p.position.y-at.y)<1 and at.x>=p.position.x+35 and at.x<=p.end.x-35):failures.append("Unsupported windflower: "+str(i+1))
    for spring in room.springs:
     if absf(at.y-spring.end.y)<1 and absf(at.x-spring.get_center().x)<110:failures.append("Flower too close to a jump pad: "+str(i+1))
  for thorn in room.brambles:
   if not supports.any(func(p):return absf(p.position.y-thorn.rect.end.y)<1 and p.position.x<=thorn.rect.position.x and p.end.x>=thorn.rect.end.x):failures.append("Floating hedge: "+str(i+1))
  if not room.lift.is_empty():
   if room.lift.mode=="automatic":auto_lifts+=1
   var shaft=Rect2(room.lift.rect.position.x,room.lift.top,room.lift.rect.size.x,1390-room.lift.top)
   for surface in room.surfaces:
    if shaft.intersects(surface):failures.append("Obstructed lift shaft: "+str(i+1))
  links+=room.links.size()
 var report={"rooms":Rooms.COUNT,"unique_layouts":seen.size(),"unique_titles":names.size(),"anchored_spring_pads":springs,"supported_home_switches":hold_points,"linked_teamwork_paths":links,"cycling_lifts":auto_lifts,"failures":failures}
 var f=FileAccess.open("res://../../work/campaign-v23-catalog.json",FileAccess.WRITE);f.store_string(JSON.stringify(report,"  "));f.close()
 print(JSON.stringify(report));quit(failures.size())
