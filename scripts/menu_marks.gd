extends RefCounted
## Small clay tiles replace flat status dots; dark marks stay readable on phones.
static func tile(app,center: Vector2,side: float,state: String="done",number: String=""):
 var rect=Rect2(center-Vector2.ONE*side/2,Vector2.ONE*side)
 var done=state=="done";var current=state=="current"
 var edge=Color("92b3a0") if done else Color("d9b54d") if current else Color("d8d9c9")
 var fill=Color("d9e8cd") if done else Color("fff0ba") if current else Color("eeede2")
 var ink=app.INK if done or current else Color("919b8b")
 var style=StyleBoxFlat.new();style.bg_color=fill;style.border_color=edge
 style.set_border_width_all(2);style.set_corner_radius_all(roundi(side*0.29))
 style.shadow_color=Color(0.19,0.30,0.21,0.12);style.shadow_size=2;style.shadow_offset=Vector2(0,2)
 app.draw_style_box(style,rect)
 app.draw_line(rect.position+Vector2(side*0.28,4),rect.position+Vector2(side*0.72,4),Color(1,1,0.94,0.7),1.5,true)
 if number!="":
  var size=roundi(side*0.53)+(3 if app.progress.large_labels else 0);var font=app.body_bold
  while size>12 and font.get_string_size(number,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x>side-6:size-=1
  var width=font.get_string_size(number,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
  var baseline=center.y+(font.get_ascent(size)-font.get_descent(size))/2.0
  app.draw_string(font,Vector2(center.x-width/2,baseline),number,HORIZONTAL_ALIGNMENT_LEFT,-1,size,ink)
 elif done:
  var s=side/50.0
  app.draw_polyline(PackedVector2Array([center+Vector2(-11,0)*s,center+Vector2(-3,8)*s,center+Vector2(12,-9)*s]),app.INK,5*s,true)
  # A tiny honey-colored leaf echoes the game's earned-leaf rewards.
  var p=center+Vector2(14,13)*s
  app.draw_set_transform(p,-0.55,Vector2(1,0.48));app.draw_circle(Vector2.ZERO,4*s,Color("d2ae49"));app.draw_set_transform(Vector2.ZERO,0,Vector2.ONE)
 elif current:
  var s=side/50.0
  app.draw_polyline(PackedVector2Array([center+Vector2(-4,-8)*s,center+Vector2(5,0)*s,center+Vector2(-4,8)*s]),app.INK,4*s,true)
 elif state=="locked":
  var s=side/50.0
  app.draw_arc(center+Vector2(0,-2)*s,7*s,PI,TAU,20,ink,3*s,true)
  app.panel(Rect2(center+Vector2(-10,-2)*s,Vector2(20,16)*s),ink,roundi(3*s))
static func progress_path(app,first: int,count: int,current: int,at: Vector2,spacing: float=54.0,side: float=42.0):
 if count>1:app.draw_line(at,at+Vector2((count-1)*spacing,0),Color("d9dfce"),3,true)
 for i in range(count):
  var room=first+i
  tile(app,at+Vector2(i*spacing,0),side,"done" if room in app.progress.completed else "current" if room==current else "waiting",str(room+1))
