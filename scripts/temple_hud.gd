extends Node2D
## Sculpted controls float over the world. Visible gaps are also inactive gaps.
const PLAY_HEIGHT=1465
const CONTROLS={"left":Rect2(20,1657,148,148),"right":Rect2(195,1657,148,148),"drop":Rect2(112,1538,116,116),"jump":Rect2(635,1608,208,200),"pass":Rect2(380,1624,190,178)}
const ONLINE_CONTROLS=CONTROLS
const RIDE_CONTROL=Rect2(424,1536,170,74)
const SWITCH_CONTROL=Rect2(20,1468,258,66)
const ATLAS=preload("res://assets/game/controls-v28.png")
const REGIONS=[Rect2(79,61,474,490),Rect2(671,54,504,506),Rect2(67,679,474,510),Rect2(624,745,580,410)]
const Art=preload("res://scripts/garden_sculpted.gd")
var app
var press_weights={}
var refresh_left=0.0
func _process(delta):
 if not is_visible_in_tree():return
 var changed=false
 refresh_left-=delta
 for id in ["left","right","drop","jump","pass","ride"]:
  var held=app.pointer_ids.values().has(id)
  if app.screen=="play":
   if id=="left":held=held or Input.is_physical_key_pressed(KEY_LEFT) or Input.is_physical_key_pressed(KEY_A)
   elif id=="right":held=held or Input.is_physical_key_pressed(KEY_RIGHT) or Input.is_physical_key_pressed(KEY_D)
   elif id=="jump":held=held or Input.is_physical_key_pressed(KEY_UP) or Input.is_physical_key_pressed(KEY_W)
   elif id=="drop":held=held or Input.is_physical_key_pressed(KEY_DOWN) or Input.is_physical_key_pressed(KEY_S)
   elif id=="pass":held=held or Input.is_physical_key_pressed(KEY_SPACE)
   elif id=="ride":held=held or Input.is_physical_key_pressed(KEY_E)
  var target=1.0 if held else 0.0
  var previous=press_weights.get(id,0.0)
  var next=target if app.progress.reduced_motion else lerpf(previous,target,1.0-exp(-delta*28))
  if absf(next-target)<0.001:next=target
  press_weights[id]=next
  if not is_equal_approx(previous,next):changed=true
 if changed or refresh_left<=0:queue_redraw();refresh_left=0.1
func panel(rect:Rect2,color:Color,radius:int=25):
 var style=StyleBoxFlat.new();style.bg_color=color;style.set_corner_radius_all(radius)
 style.shadow_color=Color(0.20,0.25,0.18,0.10);style.shadow_size=4;style.shadow_offset=Vector2(0,3);draw_style_box(style,rect)
func label(value:String,rect:Rect2,size:int,color:Color,heading:bool=false,centered:bool=false,middle:bool=false,outlined:bool=false):
 var font=app.heading if heading else app.body_bold
 var actual=size+(3 if app.progress.large_labels else 0)
 for line in value.split("\n"):
  while actual>16 and font.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,actual).x>rect.size.x:actual-=1
 var baseline=actual
 if middle:baseline=(rect.size.y-font.get_height(actual)-(value.split("\n").size()-1)*actual*1.10)/2.0+font.get_ascent(actual)
 var row=0
 for line in value.split("\n"):
  var width=font.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,actual).x
  var at=rect.position+Vector2((rect.size.x-width)/2 if centered else 0,baseline+row*actual*1.10)
  if outlined or app.progress.high_contrast:draw_string_outline(font,at,line,HORIZONTAL_ALIGNMENT_LEFT,rect.size.x,actual,5 if app.progress.high_contrast else 3,app.INK if color.get_luminance()>0.6 else Color(0.98,0.96,0.86,0.85))
  draw_string(font,at,line,HORIZONTAL_ALIGNMENT_LEFT,rect.size.x,actual,color);row+=1
func button(rect:Rect2,tile:int,id:String,enabled:bool=true)->Rect2:
 return sculpted_button(self,rect,tile,press_weights.get(id,0.0),enabled)
static func sculpted_button(canvas:CanvasItem,rect:Rect2,tile:int,down:float,enabled:bool=true)->Rect2:
 var face=Rect2(rect.get_center()-rect.size*(1.0-0.045*down)/2+Vector2(0,3*down),rect.size*(1.0-0.045*down))
 canvas.draw_texture_rect_region(ATLAS,Rect2(face.position+Vector2(0,5-down*3),face.size),REGIONS[tile],Color(0.12,0.18,0.10,0.14))
 var tint=Color.WHITE if enabled else Color(0.78,0.80,0.75)
 canvas.draw_texture_rect_region(ATLAS,face,REGIONS[tile],tint.darkened(down*0.06))
 return face
func arrow(at:Vector2,direction:Vector2,size:float=20):
 direction_arrow(self,at,direction,size,app.INK)
static func direction_arrow(canvas:CanvasItem,at:Vector2,direction:Vector2,size:float,ink:Color):
 var side=direction.orthogonal()
 var points=PackedVector2Array([at-direction*size+side*size*0.22,at+side*size*0.22,at+side*size*0.72,at+direction*size,at-side*size*0.72,at-side*size*0.22,at-direction*size-side*size*0.22])
 canvas.draw_colored_polygon(points,ink)
func can_drop(actor)->bool:
 if not actor.grounded() or actor.drop_left>0:return false
 for body in app.world.get_children():
  if not body is PhysicsBody2D or body is CharacterBody2D:continue
  for shape in body.get_children():
   if not shape is CollisionShape2D or not shape.one_way_collision or not shape.shape is RectangleShape2D:continue
   var box=Rect2(shape.global_position-shape.shape.size/2,shape.shape.size)
   if absf(actor.global_position.y-box.position.y)<22 and actor.global_position.x>box.position.x-actor.half_width-8 and actor.global_position.x<box.end.x+actor.half_width+8:return true
 return false
func draw_flower_control(actor):
 var bell=app.world.toys.bell_at(actor)
 if app.room.get("flowers",[]).is_empty() and not app.world.toys.manual_bells:return
 if bell>=0 or (app.world.toys.manual_bells and app.room.get("flowers",[]).is_empty()):
  var face=button(RIDE_CONTROL,3,"ride",bell>=0)
  Art.TextureArt.prop(self,4,Rect2(face.position+Vector2(18,8),Vector2(34,55)))
  label("RING",Rect2(face.position+Vector2(63,10),Vector2(92,52)),26,app.INK,true,true,true)
  return
 var entry=app.world.playful.flower_at(actor)
 var ready=not entry.is_empty() and app.world.playful.can_ride(actor,entry)
 var face=button(RIDE_CONTROL,3,"ride",ready)
 Art.TextureArt.prop(self,2,Rect2(face.position+Vector2(18,19),Vector2(44,34)))
 label("RIDE" if ready else "WAIT" if not entry.is_empty() else "RIDE",Rect2(face.position+Vector2(66,10),Vector2(89,52)),25,app.INK,true,true,true)
func _draw():
 var r=app.room;var online=app.coop and app.coop.active
 var id=app.coop.local_character if online else app.solo_controlled
 var actor=app.actors[id];var booted=app.boots_owner==id
 panel(Rect2(108,16,647,66),Color(0.98,0.97,0.92,0.94),28)
 label("%02d / %d  ·  %s"%[app.level+1,app.Rooms.COUNT,r.name],Rect2(125,27,613,45),30,app.INK,true,true,true)
 if app.screen=="knockout":
  panel(Rect2(176,1500,511,84),Color(0.98,0.97,0.92,0.94),28)
  label("Let's try that again",Rect2(190,1511,483,62),36,app.INK,true,true,true)
  return
 for x in [53,810]:
  draw_circle(Vector2(x,55),38,Color(0.1,0.2,0.15,0.12));draw_circle(Vector2(x,52),37,app.CREAM)
 draw_arc(Vector2(53,52),18,-PI*0.7,PI*0.8,30,app.INK,5,true)
 draw_colored_polygon(PackedVector2Array([Vector2(34,30),Vector2(52,32),Vector2(36,47)]),app.INK)
 for x in [800,819]:draw_line(Vector2(x,37),Vector2(x,67),app.INK,7,true)
 # True alpha character art; no cream footer or portrait card underneath.
 var portrait=Rect2(31,1470,58,62) if id==0 else Rect2(26,1480,68,52)
 draw_texture_rect_region(app.atlas,portrait,app.Friend.BODY_REGIONS[id])
 label("MINT" if id==0 else "CORAL",Rect2(105,1471,170,37),31,app.INK,true,false,false,true)
 label("YOU  ·  MINT BOT" if app.bot else "YOU" if online else "SWITCH",Rect2(108,1507,220,24),18,app.INK,true,false,false,true)
 label("SEEDS  %d / %d"%[app.collected_keys.size(),r.keys.size()],Rect2(335,1482,240,38),29,app.INK,true,true,false,true)
 label("LEAVES  %d / 3"%app.collected_leaves.size(),Rect2(605,1482,240,38),29,app.INK,true,true,false,true)
 var hz=app.world.hazards;var par=float(r.get("par",0))
 var can_bounce=hz.cap_at(actor)>=0
 if app.toast_left<=0 and not hz.mission.is_empty() and app.screen=="play":
  var mission_rect=Rect2(147,180,569,46)
  var complete=hz.all_fireflies()
  panel(mission_rect,Color("fff2bf") if complete else Color(0.98,0.97,0.92,0.94),24)
  var at=Vector2(177,201)
  hz.star(self,at,12,Color("e8ae3d") if hz.mission_open() else Color("8e9b7d"))
  label(hz.mission_status(),Rect2(195,179,499,42),25,app.INK,true,true,true)
 elif app.toast_left<=0 and (hz.active() or par>0 or app.world.toys.active()):
  var parts=[]
  if not hz.fireflies.is_empty():parts.append("FIREFLIES %d/%d"%[hz.collected_flies.size(),hz.fireflies.size()])
  var Stars=preload("res://scripts/room_stars.gd")
  if par>0:parts.append(Stars.clock(app.run_seconds)+" / "+Stars.clock(par))
  if not parts.is_empty():
   var late=par>0 and app.run_seconds>par
   panel(Rect2(256,180,351,42),Color(0.98,0.97,0.92,0.92),21)
   label("   ·   ".join(parts),Rect2(266,183,331,36),22,Color("b35a45") if late else app.INK,true,true,true)
 draw_flower_control(actor)
 for key in ["left","right","drop","jump","pass"]:
  var rect=CONTROLS[key]
  var enabled=booted or can_bounce if key=="jump" else not app.pass_blocked if key=="pass" else can_drop(actor) if key=="drop" else true
  if key=="pass" and app.bot:enabled=app.bot.player_pass_ready()
  var face=button(rect,1 if key=="jump" else 2 if key=="pass" else 0,key,enabled)
  if key in ["left","right"]:
   var at=face.get_center();var direction=-1 if key=="left" else 1
   draw_polyline(PackedVector2Array([at+Vector2(-13*direction,-25),at+Vector2(13*direction,0),at+Vector2(-13*direction,25)]),app.INK,15,true)
  elif key=="drop":
   arrow(face.get_center()-Vector2(0,21),Vector2.DOWN,18)
   label("DROP",Rect2(face.position+Vector2(7,65),Vector2(face.size.x-14,36)),24,app.INK,true,true,true)
  elif key=="jump" and (booted or can_bounce):
   arrow(face.get_center()-Vector2(0,29),Vector2.UP,29)
   label("BOUNCE" if can_bounce else "JUMP",Rect2(face.position+Vector2(21,119),Vector2(face.size.x-42,48)),33,app.INK,true,true,true)
  elif key=="jump":label("NEED\nBOOTS",Rect2(face.position+Vector2(30,54),face.size-Vector2(60,83)),30,app.INK,true,true,true)
  else:
   var caption="PASS\nBOOTS"
   if app.bot and not app.pass_in_range():caption="CALL\nBOOTS" if app.boots_owner==0 else "CALL\nMINT"
   label(caption,Rect2(face.position+Vector2(19,91),Vector2(face.size.x-38,72)),29,app.INK,true,true,true)
 var hint=r.hint
 if app.collected_keys.size()==r.keys.size():hint=app.world.exit_reason()
 if app.gate_open and app.collected_keys.size()==r.keys.size():hint="The flower door is open. Meet there together."
 if app.world.on_mushroom(actor)>=0:hint="Gold spring: press JUMP for a high bounce." if booted else "Ask for the boots to use this gold spring."
 var flower_hint=app.world.playful.hint(actor)
 if not flower_hint.is_empty():hint=flower_hint
 if actor.at_home:hint=app.world.exit_reason()
 if app.transfer_left>0:hint="One pair. Your turn."
 var contextual=context_hint(actor,online)
 if not contextual.is_empty():hint=contextual
 if app.bot and app.bot.route_guidance_enabled() and not app.bot.instruction.is_empty() and (app.level<60 or app.bot.step_clock>=12 or app.bot.boots_needed(app.bot.current_step())!=app.boots_owner):hint=app.bot.instruction
 if app.bot and not app.bot.assist_hint.is_empty():hint=app.bot.assist_hint
 for i in r.get("seed_traps",{}):
  if not app.collected_keys.has(i) and r.key_owners[i]==actor.identity and actor.position.distance_to(r.keys[i])<158:
   hint="Seedpod closing. Give it room." if app.world.hazards.seed_warning(i) else "Seedpod open. Grab your seed." if app.world.hazards.seed_available(i) else "Wait beside the seedpod for its petals to open."
   break
 if can_bounce:hint="Tap BOUNCE on the purple cap. Either friend can ride it."
 if r.get("expert",false):
  for i in range(r.keys.size()):
   if not app.collected_keys.has(i) and r.key_owners[i]==actor.identity and actor.position.distance_to(r.keys[i])<155 and not app.world.seals.available(i):
    hint=app.world.seals.explanation(i);break
 var warning=hz.crossing_warning(actor)
 if r.get("flight_skill",false) and actor.windborne:hint="Steer with the arrows. Aim for the glowing landing."
 if not warning.is_empty():hint=warning
 # Keep the room guidance, away from thumbs and with no footer panel.
 # A soft dark card keeps the hint readable over any garden and clear of the timer.
 if app.toast_left<=0 and not hint.is_empty():
  panel(Rect2(36,94,791,76),Color(0.08,0.19,0.15,0.58),26)
  label(wrap_hint(hint),Rect2(52,98,759,68),23,Color("fff7dc"),false,true,true,true)
 if app.screen=="reunion":
  panel(Rect2(215,180,433,90),app.CREAM,35);label("BOTH. HOME.",Rect2(225,193,413,65),48,app.INK,true,true,true)
 if app.toast_left>0:
  panel(Rect2(36,94,791,90),app.INK,26);label(app.toast_text,Rect2(56,104,751,70),24,app.CREAM,false,true,true)

func context_hint(actor,online:bool)->String:
 if app.room.lift.get("mode","")=="balance":
  if actor.identity in app.world.lift_riders or actor.identity in app.world.ferry_riders:
   return "One friend in each basket. Boots weigh down your side; your partner rises."
  return "Board opposite baskets, then pass the boots to trade heights. Empty baskets return."
 for roof in app.room.ceilings:
  var floor_y=roof.end.y+90
  # Read the nearby floor instead of guessing the height of a low arch.
  for support in app.room.surfaces:
   if support.position.y>roof.end.y and support.position.y-roof.end.y<150 and support.position.x<=roof.position.x and support.end.x>=roof.end.x:floor_y=support.position.y
  if absf(actor.position.y-floor_y)<24 and actor.position.x>roof.position.x-115 and actor.position.x<roof.end.x+115:
   if actor.shows_boots:return "Low arch: PASS BOOTS, then roll through. You keep control."
   return "Roll through the arch. Move into open space before taking boots."
 if app.pass_blocked:
  return "The boots need more headroom. Move the receiving friend into the open."
 var links=app.room.get("links",[])
 for i in range(links.size()):
  var link=links[i]
  if (app.world.link_states[i]&2)>0:continue
  if app.world.on_pad(actor,link.pad):
   if not app.world.link_available(i):return "Ring the earlier bell before this switch works."
   return "Stay on the leaf while your friend reaches the bell."
  if link.kind=="bridge" and absf(actor.position.y-link.rect.position.y)<30 and absf(actor.position.x-link.rect.get_center().x)<link.rect.size.x*0.5+125:
   if app.world.link_bodies[i].collision_layer==0:return "Wait on the bank until your friend grows the whole bridge."
   return "Cross on the wooden deck while your friend holds the leaf."
 if not app.room.ferry.is_empty() and app.room.ferry.get("mode","")=="partner":
  for pad in app.room.ferry.pads:
   if app.world.on_pad(actor,pad):return "Hold the wheel while your friend rides. Release to send the car back."
  if actor.identity in app.world.ferry_riders:return "Your friend holds the far-bank wheel to pull this cable car."
 if not online and not app.bot and not actor.shows_boots and app.transfer_left>0:return "Still controlling %s. Roll now, or tap the portrait to switch."%("Mint" if actor.identity==0 else "Coral")
 return ""

func wrap_hint(value:String)->String:
 var lines=[""]
 for word in value.split(" "):
  var candidate=lines[-1]+(" " if not lines[-1].is_empty() else "")+word
  if app.body_bold.get_string_size(candidate,HORIZONTAL_ALIGNMENT_LEFT,-1,27 if app.progress.large_labels else 24).x>730 and lines.size()<2:lines.append(word)
  else:lines[-1]=candidate
 return "\n".join(lines)
