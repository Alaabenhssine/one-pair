extends RefCounted
## Converts a room waypoint into normal movement, jump, drop and ride input.
var app
var direction_input=0.0
var jump_requested=false
var drop_requested=false
var ride_requested=false
var jump_cooldown=0
var delayed_jump=0
var age=0
var imperfect=false
var transports

func _init(owner):
 app=owner
 transports=preload("res://scripts/companion_transports.gd").new(owner,self)

func begin_frame():
 direction_input=0
 jump_requested=false
 drop_requested=false
 ride_requested=false
 jump_cooldown=maxi(0,jump_cooldown-1)

func finish_frame():
 if delayed_jump>0:
  delayed_jump-=1
  if delayed_jump==0:jump_requested=true

func should_wait(actor,step)->bool:
 if wait_for_seed(actor,step):return true
 if step.kind in ["walk","roll","home","hold","land","cross","board"] and thorn_between(actor,Vector2(step.point[0],step.point[1])):return true
 # Do not jump for a crumbling stone that is shaking or still regrowing.
 if actor.grounded():
  var aim=Vector2(step.point[0],step.point[1])
  for c in app.world.hazards.crumbles:
   if (int(c.state)==2 or (int(c.state)==1 and c.t<1.1)) and c.rect.grow(12).has_point(aim+Vector2(0,6)) and not c.rect.grow(20).has_point(actor.position+Vector2(0,6)):return true
 return step.kind in ["walk","roll","drop","cross","board"] and actor.grounded() and app.world.hazards.unsafe_ahead(actor,Vector2(step.point[0],step.point[1]))

func thorn_between(actor,target:Vector2)->bool:
 if not actor.grounded() or absf(actor.position.y-target.y)>25:return false
 var direction=signf(target.x-actor.position.x)
 for i in range(app.world.hazards.thorn_beds.size()):
  if i>=app.world.hazards.static_bed_count and not app.world.hazards.thorns_awake():continue
  var bed=app.world.hazards.thorn_beds[i]
  if absf(bed.end.y-actor.position.y)>20:continue
  var edge=bed.position.x if direction>0 else bed.end.x
  if direction*(edge-actor.position.x)>0 and direction*(target.x-edge)>0:return true
 return false

func stand_surface(actor)->Rect2:
 var best=Rect2()
 for r in app.room.surfaces+app.world.route_rects():
  if actor.shows_boots and app.world.toys.planks.any(func(p):return p.rect==r):continue
  if absf(actor.position.y-r.position.y)<24 and actor.position.x>r.position.x-actor.half_width-4 and actor.position.x<r.end.x+actor.half_width+4:
   if best==Rect2() or r.size.x>best.size.x:best=r
 if best==Rect2() and app.world.lift_body and absf(actor.position.y-app.world.lift_position)<15:
  var r=Rect2(app.world.lift_body.position,app.room.lift.rect.size)
  if actor.position.x>r.position.x and actor.position.x<r.end.x:best=r
 if best==Rect2() and app.world.ferry_body and absf(actor.position.y-app.world.ferry_body.position.y)<15:
  var r=Rect2(app.world.ferry_body.position,app.room.ferry.rect.size)
  if actor.position.x>r.position.x and actor.position.x<r.end.x:best=r
 if best==Rect2() and actor.position.y>1390:best=Rect2(0,1400,863,65)
 return best
func target_surface(point: Vector2)->Rect2:
 for r in app.room.surfaces+app.world.route_rects():
  if absf(r.position.y-point.y)<8 and point.x>=r.position.x and point.x<=r.end.x:return r
 return Rect2(point-Vector2(35,0),Vector2(70,25))
func move_x(actor,x):
 if imperfect:x+=sin(float(age)*0.07)*3.0
 var distance=x-actor.position.x
 direction_input=clampf(distance/22.0,-1,1)*(0.96 if imperfect else 1.0) if absf(distance)>3 else 0.0
func jump():
 if jump_cooldown==0:
  if imperfect:delayed_jump=9
  else:jump_requested=true
  jump_cooldown=36
func nearest_spring(actor)->Vector2:
 var nearest=Vector2.INF
 for spring in app.room.springs:
  var point=Vector2(spring.get_center().x,spring.end.y)
  if absf(point.y-actor.position.y)<18 and point.distance_to(actor.position)<nearest.distance_to(actor.position):
   nearest=point
 return nearest

func ferry_recovery(actor,target:Vector2)->Dictionary:
 var recovery={}
 var distance=INF
 for flower in app.room.flowers:
  if absf(flower.b.y-target.y)<20 and flower.a.y>target.y+100 and flower.pads.is_empty() and absf(actor.position.x-flower.a.x)<distance:
   recovery=flower
   distance=absf(actor.position.x-flower.a.x)
 return recovery

func walk(actor,target:Vector2):
 if actor.grounded() and app.world.lift_body and absf(actor.position.y-app.world.lift_position)<18 and absf(actor.position.y-target.y)<200:
  var lift=app.world.lift_body
  if actor.position.x>lift.position.x and actor.position.x<lift.position.x+app.room.lift.rect.size.x and absf(actor.position.x-target.x)>60:
   if challenge():
    for bank in app.room.surfaces:
     if absf(bank.position.y-lift.position.y)>18:continue
     if target.x<bank.position.x or target.x>bank.end.x:continue
     if absf(bank.position.x-lift.position.x-app.room.lift.rect.size.x)<18 or absf(bank.end.x-lift.position.x)<18:
      move_x(actor,target.x);return
   jump();move_x(actor,target.x);return
 if actor.grounded() and target.y>actor.position.y+35:
  if actor.is_on_wall():drop_requested=true;move_x(actor,target.x);return
  # Booted: leap off the edge toward a distant lower target (clears lakes).
  if actor.shows_boots and absf(target.x-actor.position.x)>90:
   var under=stand_surface(actor);var dir=signf(target.x-actor.position.x)
   move_x(actor,target.x)
   if under!=Rect2() and under.size.x<850:
    var edge=under.end.x if dir>0 else under.position.x
    if absf(edge-actor.position.x)<26:jump()
   return
  drop(actor,target);return
 if not actor.grounded():
  move_x(actor,target.x)
  return
 var rise=actor.position.y-target.y
 var support=stand_surface(actor);var landing=target_surface(target)
 # Climbing a crate: hop on from beside it instead of shoving it away.
 if rise>35:
  for c in app.world.toys.crates:
   var top=app.world.toys.crate_top(c)
   if top.grow(6).has_point(Vector2(target.x,target.y+2)) and (actor.position.x<top.position.x-2 or actor.position.x>top.end.x+2):
    var side=-1.0 if actor.position.x<top.get_center().x else 1.0
    var beside=top.get_center().x+side*(top.size.x/2+actor.half_width+10)
    # A crate standing in a lake we cannot wade: jump from the dry bank.
    beside=dry_approach(actor,beside)
    move_x(actor,beside)
    if absf(actor.position.x-beside)<10:jump();move_x(actor,target.x)
    return
 # An open bridge joins its two banks into one walkable surface.
 if support!=Rect2():
  for i in range(app.room.links.size()):
   var link=app.room.links[i]
   if link.kind!="bridge" or (int(app.world.link_states[i])&1)==0:continue
   var deck:Rect2=link.rect
   if absf(deck.position.y-support.position.y)>14 or absf(deck.position.y-target.y)>14:continue
   if deck.grow(10).intersects(support):
    support=support.merge(deck)
    if deck.grow(10).intersects(landing):support=support.merge(landing)
 # Touching surfaces at one height (a docked ferry and its bank, a twig or a
 # blossom walkway between two ledges) are one walk.
 if support!=Rect2() and absf(landing.position.y-support.position.y)<24:
  # Twigs only carry a barefoot friend.
  var chain=app.room.surfaces+app.world.hazards.solid_rects()+app.world.toys.solid_rects(not actor.shows_boots)
  var grew=true
  while grew:
   grew=false
   for r in chain:
    if absf(r.position.y-support.position.y)<24 and r.position.x-support.end.x<16 and support.position.x-r.end.x<16 and not support.encloses(r):
     support=support.merge(r);grew=true
  if landing.position.x-support.end.x<16 and support.position.x-landing.end.x<16:support=support.merge(landing)
 var approach=target.x
 if support!=Rect2():approach=clampf(target.x,maxf(40,support.position.x+24),minf(823,support.end.x-24))
 if absf(target.y-actor.position.y)<18 and support.has_point(target+Vector2(0,2)):approach=clampf(target.x,40,823)
 approach=dry_approach(actor,approach)
 var horizontal_gap=maxf(landing.position.x-approach,approach-landing.end.x)
 if rise>205 or horizontal_gap>180:
  var nearest=nearest_spring(actor)
  if nearest!=Vector2.INF:
   move_x(actor,nearest.x)
   if absf(actor.position.x-nearest.x)<8:jump();move_x(actor,target.x)
   return
 if absf(rise)<25 and horizontal_gap>200:
  # Walk/jump through intermediate ledges instead of trying to skip a bank.
  var direction=signf(target.x-actor.position.x)
  var candidates=app.room.surfaces.duplicate()
  for i in range(app.room.links.size()):
   if app.room.links[i].kind=="bridge" and (app.world.link_states[i]&1)>0:candidates.append(app.room.links[i].rect)
  for rect in candidates:
   var center=rect.get_center().x
   if absf(rect.position.y-target.y)<10 and (center-actor.position.x)*direction>40 and (target.x-center)*direction>40 and rect!=support:
    if direction>0 and rect.position.x<landing.position.x or direction<0 and rect.end.x>landing.end.x:
     target.x=center;landing=rect
  approach=clampf(target.x,maxf(40,support.position.x+24),minf(823,support.end.x-24)) if support!=Rect2() else target.x
 move_x(actor,approach)
 # Booted: hop over a crate that stands in the way (do not shove it).
 if actor.shows_boots and actor.grounded() and direction_input!=0:
  for c in app.world.toys.crates:
   if c.vy!=0 or absf(c.pos.y-actor.position.y)>14:continue
   var ahead=(c.pos.x-actor.position.x)*signf(direction_input)
   if ahead>0 and ahead<app.world.toys.CRATE_SIZE.x/2+actor.half_width+26 and (approach-c.pos.x)*signf(direction_input)>0:jump()
 # Booted and blocked by a wall (a low roof's side): hop up onto it.
 if actor.shows_boots and actor.grounded() and rise>35 and absf(actor.position.x-approach)>=10 and actor.is_on_wall() and age>20 and direction_input!=0:jump()
 # Booted: hop a patrolling beetle that is about to meet us.
 if actor.shows_boots and actor.grounded():
  for b in app.world.hazards.beetles:
   if not app.world.hazards.enabled(b):continue
   if absf(b.y-actor.position.y)>20:continue
   var ahead=(b.x-actor.position.x)*signf(direction_input if direction_input!=0 else b.dir)
   var closing=signf(b.x-actor.position.x)!=signf(b.dir) or absf(b.x-actor.position.x)<60
   if ahead>40 and ahead<(155 if challenge() else 120) and (closing or challenge()):jump()
 if rise>35 and absf(actor.position.x-approach)<10:
  jump();move_x(actor,target.x)
 elif rise>=-35 and support!=Rect2() and not support.grow(12).has_point(target+Vector2(0,8)) and absf(actor.position.x-approach)<10:
  if minf(absf(landing.position.x-actor.position.x),absf(landing.end.x-actor.position.x))<240:jump();move_x(actor,target.x)
## Stop at the bank of a lake this friend cannot wade, and jump from there.
func dry_approach(actor,approach:float)->float:
 for pool in app.world.hazards.pools:
  if pool.owner==actor.identity or absf(actor.position.y-pool.y)>16:continue
  var left=pool.rect.position.x;var right=pool.rect.end.x
  if actor.position.x<=left+14 and approach>left-30:approach=minf(approach,left-8)
  elif actor.position.x>=right-14 and approach<right+30:approach=maxf(approach,right+8)
 return approach
func drop(actor,target:Vector2):
 # Fall through only when the target is roughly below; otherwise roll off the edge.
 if actor.grounded() and actor.position.y<target.y-25 and absf(target.x-actor.position.x)<70:drop_requested=true
 move_x(actor,target.x)
func drive(actor,step):
 var target=Vector2(step.point[0],step.point[1]);var kind=step.kind
 if kind=="lift_route":return transports.drive(actor,step)
 if actor.windborne and app.room.get("flight_skill",false):
  direction_input=app.world.playful.steer_input(actor);return false
 if challenge() and int(step.key)>=0 and app.collected_keys.has(int(step.key)) and actor.grounded() and absf(actor.position.y-target.y)<18 and (not app.room.get("expert",false) or absf(actor.position.x-target.x)<11):return true
 if kind=="pass":return app.boots_owner==step.owner
 if kind=="stomp":return stomp(actor,step,target)
 if kind=="push":return push_crate(actor,step,target)
 if kind=="ring":return ring(actor,step,target)
 if kind=="gate":return app.gate_open
 if kind=="hop":
  var takeoff=Vector2(step.via[0],step.via[1])
  if actor.grounded():
   var on_destination=Rect2(step.landing[0],step.landing[1],step.landing[2],step.landing[3]).grow(3).has_point(actor.position+Vector2(0,2)) if step.has("landing") else absf(actor.position.x-target.x)<10 or (absf(takeoff.y-target.y)<18 and absf(actor.position.x-takeoff.x)>70)
   if absf(actor.position.y-target.y)<18 and on_destination:
    move_x(actor,target.x)
    return absf(actor.position.x-target.x)<10
   if absf(actor.position.y-takeoff.y)>20:walk(actor,target)
   else:
    move_x(actor,takeoff.x)
    if absf(actor.position.x-takeoff.x)<7 and (not step.get("settle",false) or absf(actor.velocity.x)<40):jump()
  else:move_x(actor,target.x)
  return false
 if kind=="cross":
  if absf(actor.position.y-target.y)>18:return false
  # Wait until the deck has fully grown before rolling onto it.
  for i in range(app.room.links.size()):
   var link=app.room.links[i]
   if link.kind=="bridge" and absf(link.rect.position.y-target.y)<14 and app.world.link_bodies[i].collision_layer==0:
    var near=actor.position.x>link.rect.position.x-60 and actor.position.x<link.rect.end.x+60
    if near and (int(app.world.link_states[i])&2)==0:
     direction_input=0;return false
  if step.has("link") and (int(app.world.link_states[int(step.link)])&2)==0:
   var link=app.room.links[int(step.link)]
   var right=link.goal.get_center().x>link.rect.get_center().x
   var wrong_bank=actor.position.x>link.rect.end.x+20 if right else actor.position.x<link.rect.position.x-20
   if wrong_bank and not app.world.bridge_crossers[int(step.link)].has(actor.identity):
    move_x(actor,link.rect.position.x-30 if right else link.rect.end.x+30);return false
  move_x(actor,target.x)
  return absf(actor.position.x-target.x)<11 and actor.grounded() and (not step.has("link") or (int(app.world.link_states[int(step.link)])&2)>0)
 if kind.begins_with("balance"):
  var deck=app.world.lift_body if target.x<431 else app.world.ferry_body
  var width=app.room.lift.rect.size.x
  var onboard=actor.grounded() and absf(actor.position.y-deck.position.y)<15 and actor.position.x>deck.position.x+8 and actor.position.x<deck.position.x+width-8
  if onboard:
   move_x(actor,deck.position.x+width/2)
   return (kind=="balance_board" or absf(actor.position.y-target.y)<18) and (int(step.key)<0 or app.collected_keys.has(int(step.key)))
  if absf(deck.position.y-target.y)>35 and actor.grounded() and absf(actor.position.y-target.y)<25:
   direction_input=0;return false
  walk(actor,Vector2(deck.position.x+width/2,deck.position.y));return false
 if not kind in ["board","board_ferry"] and actor.grounded() and absf(actor.position.x-target.x)<10 and absf(actor.position.y-target.y)<18:
  if step.key<0 or app.collected_keys.has(step.key):return true
  jump();return false
 if kind=="wind":
  if actor.windborne:return false
  var bank=target_surface(target)
  if actor.grounded() and absf(actor.position.y-target.y)<18 and actor.position.x>=bank.position.x and actor.position.x<=bank.end.x:
   walk(actor,target);return false
  var entry=app.world.playful.flower_at(actor)
  if not entry.is_empty() and entry.to.distance_to(target)<30:
   ride_requested=true;return false
  for flower in app.room.flowers:
   if flower.b.distance_to(target)<30:walk(actor,flower.a);return false
   # A return trip starts at the far bloom.
   if flower.a.distance_to(target)<30:walk(actor,flower.b);return false
  return false
 if kind=="board" or kind=="ride":
  var lift=app.world.lift_body;var center=lift.position.x+app.room.lift.rect.size.x/2
  var onboard=actor.grounded() and absf(actor.position.y-lift.position.y)<4 and absf(actor.position.x-center)<app.room.lift.rect.size.x/2-8
  if onboard:
   move_x(actor,center)
   if kind=="board" or absf(actor.position.y-target.y)<15:return true
  elif challenge() and kind=="board" and target.y<1380 and actor.grounded() and absf(actor.position.y-target.y)<20:
   var side=lift.position.x-26 if actor.position.x<center else lift.position.x+app.room.lift.rect.size.x+26
   move_x(actor,center if absf(lift.position.y-actor.position.y)<20 else side)
  elif actor.position.y<app.room.lift.rect.position.y-20:drop(actor,Vector2(center,app.room.lift.rect.position.y))
  else:
   # Wait beside the shaft; walk aboard (a small step up) when the deck is down.
   var side=lift.position.x-36 if actor.position.x<center else lift.position.x+app.room.lift.rect.size.x+36
   if app.room.lift.get("mode","")=="automatic" and lift.position.y<app.room.lift.rect.position.y-28:move_x(actor,side)
   else:move_x(actor,center)
   if actor.grounded() and lift.position.y>app.room.lift.rect.position.y-50 and lift.position.y<actor.position.y-15:jump()
  return false
 if kind in ["ferry","board_ferry"]:
  if actor.position.y>target.y+100:
   # Exercise an authored recovery flower after missing the moving deck.
   var recovery=ferry_recovery(actor,target)
   if not recovery.is_empty():
    if actor.windborne:return false
    var entry=app.world.playful.flower_at(actor)
    if not entry.is_empty() and not entry.reverse:ride_requested=true
    else:walk(actor,recovery.a)
    return false
  if (actor.grounded() or not challenge()) and actor.position.y<target.y-25:drop(actor,target);return false
  var deck=Rect2(app.world.ferry_body.position,app.room.ferry.rect.size)
  var landing=target_surface(target);var sign_dir=signf(target.x-actor.position.x)
  var aboard=actor.grounded() and absf(actor.position.y-deck.position.y)<12 and actor.position.x>deck.position.x+10 and actor.position.x<deck.end.x-10
  if kind=="board_ferry" and aboard:
   move_x(actor,deck.get_center().x)
   return true
  if aboard:
   var tolerance=6 if app.room.get("expert",false) else 28
   if (sign_dir>0 and deck.end.x>landing.position.x-tolerance) or (sign_dir<0 and deck.position.x<landing.end.x+tolerance):
    walk(actor,target)
   else:
    # Wait at the leading edge so the step ashore is short.
    move_x(actor,deck.end.x-30 if sign_dir>0 else deck.position.x+30)
  elif actor.grounded() and absf(actor.position.y-landing.position.y)<14 and landing.grow(36).has_point(Vector2(actor.position.x,landing.position.y+2)):
   walk(actor,target) # already stepping ashore on the far bank
  elif actor.grounded():
   var support=stand_surface(actor)
   var edge=clampf(target.x,support.position.x+25,support.end.x-25)
   var incoming=not challenge() or app.room.ferry.get("mode", "automatic")!="automatic" or (deck.get_center().x-actor.position.x)*app.world.ferry_direction<0
   var joined=absf(deck.position.y-actor.position.y)<12 and (absf(deck.position.x-support.end.x)<14 or absf(deck.end.x-support.position.x)<14)
   if joined or deck.grow(22).has_point(Vector2(actor.position.x,deck.position.y)):move_x(actor,deck.get_center().x)
   elif absf(actor.position.x-edge)<12 and incoming and minf(absf(deck.position.x-actor.position.x),absf(deck.end.x-actor.position.x))<55:move_x(actor,deck.get_center().x);jump()
   else:move_x(actor,edge)
  else:
   var close_to_bank=absf(deck.end.x-landing.position.x)<70 if sign_dir>0 else absf(deck.position.x-landing.end.x)<70
   move_x(actor,target.x if close_to_bank or not challenge() else deck.get_center().x)
  return false
 if kind=="bounce":
  # Barefoot launch: stand on the purple cap, tap JUMP, steer to the ledge.
  var via=Vector2(step.via[0],step.via[1])
  if actor.grounded():
   if absf(actor.position.y-via.y)<20:
    move_x(actor,via.x)
    if absf(actor.position.x-via.x)<7 and absf(actor.velocity.x)<40:jump()
   elif actor.position.y<target.y-25:drop(actor,target)
   else:walk(actor,via)
  elif actor.velocity.y>-200 or absf(actor.position.x-target.x)>30:move_x(actor,target.x)
  return false
 if kind=="drop":drop(actor,target)
 else:walk(actor,target)
 return false
## Seesaw: stand on our end and land hard (booted: hop in place; barefoot:
## fall onto it from the ledge above). Done once the partner is flung.
func flyer_wait_point(step)->Vector2:
 for seesaw in app.world.toys.seesaws:
  var point=Vector2(step.point[0],step.point[1])
  if absf(point.y-seesaw.rect.position.y)>15 or point.x<seesaw.rect.position.x or point.x>seesaw.rect.end.x:continue
  return Vector2(seesaw.pivot.x-signf(point.x-seesaw.pivot.x)*seesaw.rect.size.x*.34,seesaw.rect.position.y)
 return Vector2.INF
func seesaw_ready(actor,step)->bool:
 var flyer=app.actors[int(step.flyer)]
 for seesaw in app.world.toys.seesaws:
  var side=app.world.toys.end_of(seesaw,actor)
  if side!=0 and app.world.toys.end_of(seesaw,flyer)==-side:return true
 return false
func flung(step)->bool:
 var flyer=app.actors[int(step.flyer)]
 var to=Vector2(step.to[0],step.to[1])
 return flyer.windborne or (flyer.grounded() and flyer.position.distance_to(to)<45)
func stomp(actor,step,target:Vector2)->bool:
 if flung(step):direction_input=0;return true
 if not actor.grounded():move_x(actor,target.x);return false
 if absf(actor.position.y-target.y)<14 and absf(actor.position.x-target.x)<24:
  direction_input=0
  if seesaw_ready(actor,step) and actor.shows_boots and absf(actor.velocity.x)<40:jump()
  return false
 walk(actor,target)
 return false
## Crate: get behind it, then lean in until it reaches the target (or falls).
func push_crate(actor,step,target:Vector2)->bool:
 var toys=app.world.toys
 var c=toys.crates[int(step.crate)]
 if c.vy!=0:direction_input=0;return false
 if absf(c.pos.x-target.x)<7 and absf(c.pos.y-target.y)<8:direction_input=0;return true
 if not challenge() and actor.grounded() and c.pos.y>actor.position.y+40 and absf(c.pos.y-target.y)<8:direction_input=0;return true
 var dir=signf(target.x-c.pos.x)
 var behind=c.pos.x-dir*(toys.CRATE_SIZE.x/2+actor.half_width+3)
 var level=absf(actor.position.y-c.pos.y)<14
 if level and actor.grounded() and (actor.position.x-c.pos.x)*dir<0 and absf(actor.position.x-behind)<30:
  direction_input=dir*(0.6 if absf(c.pos.x-target.x)<24 else 1.0)
  return false
 if not actor.grounded():move_x(actor,behind);return false
 walk(actor,Vector2(behind,c.pos.y))
 return false
## Bloom bell: step on it until the blossoms show the wanted colour.
var ring_retreat=false
func ring(actor,step,target:Vector2)->bool:
 if app.world.toys.bloom_state==int(step.state):ring_retreat=false;return true
 if app.world.toys.manual_bells:
  if app.world.toys.bell_at(actor)>=0 and absf(actor.position.x-target.x)<10:
   direction_input=0;ride_requested=true
  else:walk(actor,target)
  return false
 var near=absf(actor.position.y-target.y)<14 and absf(actor.position.x-target.x)<app.world.toys.BELL_HALF+16
 if actor.grounded() and near:
  # Already pressing it with the wrong colour showing: step clear, then back.
  if absf(actor.position.x-target.x)<app.world.toys.BELL_HALF+2:ring_retreat=true
  if ring_retreat:
   move_x(actor,target.x+(90 if target.x<430 else -90));return false
 elif not near:ring_retreat=false
 if not actor.grounded():move_x(actor,target.x);return false
 walk(actor,target)
 return false
func wait_for_seed(actor,step)->bool:
 if not actor.grounded():return false
 var hazards=app.world.hazards
 for i in app.room.get("seed_modes",{}):
  if app.room.key_owners[i]!=actor.identity or app.collected_keys.has(i):continue
  var window=hazards.seed_window(i)
  var at:Vector2=app.room.keys[i]
  var distance=absf(at.x-actor.position.x)
  if distance>155 or absf(at.y-actor.position.y)>165:continue
  var intentional=int(step.key)==i
  var target_x=float(step.point[0])
  var ground_approach=app.room.seed_modes[i]=="snap" and absf(float(step.point[1])-actor.position.y)<23 and absf(at.y-actor.position.y)<actor.body_height and absf(target_x-at.x)<65 and (target_x-actor.position.x)*(at.x-actor.position.x)>0
  if not intentional and not ground_approach:continue
  # Finish crossing an active hazard column before waiting for a seed cycle.
  # The numbered pod's safe waiting area lies beyond the falling acorn.
  var clear_wait=true
  for acorn in hazards.acorns:
   if hazards.acorn_phase(acorn,app.run_seconds)<0 or absf(actor.position.y-acorn.land)>20:continue
   if (at.x>acorn.x and actor.position.x<acorn.x+85) or (at.x<acorn.x and actor.position.x>acorn.x-85):clear_wait=false
  if not clear_wait:continue
  var remaining=window.y-hazards.seed_phase(i,app.run_seconds)
  if remaining<distance/200.0+0.36:return true
 return false

func challenge()->bool:
 return bool(app.room.get("challenge_rules",app.level>=60))
