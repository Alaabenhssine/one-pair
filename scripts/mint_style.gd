extends RefCounted
## Reference-matched cream/mint surfaces and a single rounded outline icon set.
const Paint=preload("res://scripts/ui_paint.gd")
const Garden=preload("res://scripts/garden_textures.gd")
const INK=Color("123d31")
const MUTED=Color("7c8679")
const MINT=Color("a6d5c5")
const CREAM=Color("fff9ed")
const PAPER=Color("fcf8ef")
const WHITE=Color("fffcf5")
const SOFT_MINT=Color("dcece0")
const SOFT_GOLD=Color("f4c957")
const IVORY_INK=Color("fff7e3")
const LINE=Color("e6dfd0")
const TEXT_MUTED=Color("4e6a5c")
const CLAY=preload("res://assets/game/soft-clay-ui.png")
const CLAY_GRAIN=preload("res://assets/game/soft-clay-grain.png")
const MENU_ICONS=preload("res://assets/game/garden-menu-icons.png")
const MENU_ICON_NAMES=["house","map","bags","trophy","boots","friend","trail","theme","packs"]
const PAGE=Rect2(0,0,863,1823)
const MENU_BACK=Rect2(20,20,120,115)
const ARRIVAL_TIME=0.46
const TILE=192
const TILE_PADDING=32.0
const CORNER=77.0
static var gradients={}
static var boxes={}
static var scenes={}

static func soft_box(canvas:CanvasItem,rect:Rect2,fill:Color=PAPER,radius:int=28,edge:Color=LINE,raised:bool=false):
 var key=[fill,radius,edge,raised]
 if not boxes.has(key):
  var box=StyleBoxFlat.new()
  box.bg_color=fill;box.set_corner_radius_all(radius)
  box.border_color=edge;box.set_border_width_all(2)
  if raised:
   box.shadow_color=Color(0.23,0.24,0.15,0.13);box.shadow_size=5;box.shadow_offset=Vector2(0,4)
  boxes[key]=box
 canvas.draw_style_box(boxes[key],rect)

## Use the same baked bevel and warm cast shadow around any size of control.
## Only the straight edges and quiet center stretch, keeping the clay corners round.
static func lifted(canvas:CanvasItem,rect:Rect2,fill:Color=PAPER,radius:int=28,button:bool=false):
 var tile=0
 if fill==SOFT_GOLD:tile=2
 elif fill.r>fill.g+0.06 and fill.g>0.56:tile=3
 elif fill.g>fill.r+0.13:tile=4
 elif fill.g>fill.r+0.025:tile=1
 var curve=minf(float(radius)*(1.18 if button else 1.0),minf(rect.size.x,rect.size.y)*0.47)
 clay_surface(canvas,rect,tile,curve)

static func clay_surface(canvas:CanvasItem,rect:Rect2,tile:int,curve:float,lift:float=1.0,opacity:float=1.0):
 if not rect.has_area():return
 var scale=maxf(0.12,curve/44.0)
 var pad=TILE_PADDING*scale
 var near=CORNER*scale
 rect.position.y+=3.0*(1.0-lift)
 var target=rect.grow(pad)
 var xs=[target.position.x,target.position.x+near,target.end.x-near,target.end.x]
 var ys=[target.position.y,target.position.y+near,target.end.y-near,target.end.y]
 var stops=[0.0,CORNER,TILE-CORNER,float(TILE)]
 var color=Color.WHITE.lerp(Color(0.91,0.89,0.83),0.44*(1.0-lift))
 color.a=opacity
 for y in range(3):
  for x in range(3):
   var size=Vector2(xs[x+1]-xs[x],ys[y+1]-ys[y])
   if size.x<=0 or size.y<=0:continue
   var uv=Rect2(Vector2(tile*TILE+stops[x],stops[y]),Vector2(stops[x+1]-stops[x],stops[y+1]-stops[y]))
   canvas.draw_texture_rect_region(CLAY,Rect2(Vector2(xs[x],ys[y]),size),uv,color)
 var face=rect.grow(-2.0)
 if face.has_area():
  var points=Paint.rounded(face,maxf(0.0,curve-2.0),8)
  var uvs=PackedVector2Array()
  var span=face.size.clamp(Vector2.ONE,Vector2(896,896))/896.0
  for point in points:uvs.append((point-face.position)/face.size*span)
  canvas.draw_polygon(points,PackedColorArray([Color(1,1,1,opacity)]),uvs,CLAY_GRAIN)

static func pressed_clay(app,rect:Rect2,tile:int,curve:float,rise:float=0.0)->Rect2:
 var press:float=app.clay_press_at(rect)
 var face=Rect2(rect.position+Vector2(0,rise+7*press),rect.size-Vector2(0,6*press))
 clay_surface(app,face,tile,minf(curve,face.size.y*0.46),1.0-press)
 return face

static func action(app,rect:Rect2,title:String,kind:String="cream",icon:String="",subtitle:String="",arrow:bool=true):
 var tile=2 if kind=="gold" else 5 if kind=="pine" else 1 if kind=="mint" else 0
 var ink=IVORY_INK if kind=="pine" else INK
 rect=pressed_clay(app,rect,tile,47)
 var inset=26.0
 if not icon.is_empty():
  outline_icon(app,icon,Vector2(rect.position.x+40,rect.get_center().y-2),35,ink)
  inset=68
 if arrow:chevron(app,Vector2(rect.end.x-34,rect.get_center().y-2),11,1.0,ink)
 var label_rect=Rect2(rect.position+Vector2(inset,0),Vector2(rect.size.x-inset-(70 if arrow else 26),rect.size.y))
 if subtitle.is_empty():app.label(title,label_rect,31,ink,true,not arrow,true)
 else:
  app.label(title,Rect2(label_rect.position+Vector2(0,rect.size.y*0.18),Vector2(label_rect.size.x,rect.size.y*0.39)),31,ink,true,false,true)
  app.label(subtitle,Rect2(label_rect.position+Vector2(0,rect.size.y*0.56),Vector2(label_rect.size.x,rect.size.y*0.28)),23,ink if kind=="pine" else TEXT_MUTED,false,false,true)

static func chevron(canvas:CanvasItem,at:Vector2,size:float,direction:float=1.0,ink:Color=INK):
 line(canvas,[at+Vector2(-size*0.4*direction,-size),at+Vector2(size*0.5*direction,0),at+Vector2(-size*0.4*direction,size)],ink,4)

static func garden_scene(canvas:CanvasItem,place:int,rect:Rect2,radius:float):
 if not scenes.has(place):scenes[place]=Garden.backdrop(place,true)
 var texture:AtlasTexture=scenes[place]
 Paint.image(canvas,texture.atlas,texture.region,rect,radius)

static func garden_detail(canvas:CanvasItem,index:int,at:Vector2,width:float):
 var source:Rect2=Garden.DETAIL_REGIONS[index]
 var size=Vector2(width,width*source.size.y/source.size.x)
 Garden.detail(canvas,index,Rect2(at-size/2,size))

static func garden_page(canvas:CanvasItem,place:int):
 garden_scene(canvas,place,PAGE,0)
 wash(canvas,Rect2(0,480,863,1343),Color("fff7e600"),Color("fff3dee0"),Color("f6eddc93"),0)

static func garden_title(app,text:String,rect:Rect2,size:int=60):
 clay_surface(app,rect,0,45)
 app.label(text,rect.grow(-24),size,INK,true,true,true)
 garden_detail(app,8,rect.end+Vector2(-3,-6),82)

static func back(app,rect:Rect2=MENU_BACK):
 var face=pressed_clay(app,rect,0,50)
 chevron(app,face.get_center(),19,-1.0)

static func garden_icon(canvas:CanvasItem,name:String,at:Vector2,size:float):
 var index=MENU_ICON_NAMES.find(name)
 if index<0:
  outline_icon(canvas,name,at,size,INK)
  return
 var source=Rect2((index%3)*160,floori(index/3.0)*160,160,160)
 canvas.draw_texture_rect_region(MENU_ICONS,Rect2(at-Vector2.ONE*size/2,Vector2.ONE*size),source)

static func garden_action(app,target:Rect2,title:String,icon:String,tile:int=0):
 var rect=pressed_clay(app,target,tile,42)
 var center=rect.get_center()
 var inset=minf(93,rect.size.y*0.85)
 var ink=IVORY_INK if tile==5 else INK
 garden_icon(app,icon,Vector2(rect.position.x+inset*0.60,center.y),inset*0.86)
 app.label(title,Rect2(rect.position.x+inset+9,rect.position.y,rect.size.x-inset-54,rect.size.y),35,ink,true,false,true)
 chevron(app,Vector2(rect.end.x-29,center.y),11,1.0,ink)

static func ground_shadow(canvas:CanvasItem,at:Vector2,width:float,opacity:float=0.17):
 canvas.draw_set_transform(at,0,Vector2(1,0.18))
 canvas.draw_circle(Vector2.ZERO,width*0.56,Color(0.16,0.23,0.12,opacity*0.55),true)
 canvas.draw_circle(Vector2.ZERO,width*0.43,Color(0.16,0.23,0.12,opacity),true)
 canvas.draw_set_transform(Vector2.ZERO)

static func arrival(app,travel:float,delay:float=0.0,age:float=-1.0)->float:
 if app.progress.reduced_motion:return 0.0
 if age<0.0:age=app.screen_age
 var t=clampf((age-delay)/(ARRIVAL_TIME-delay),0.0,1.0)
 return travel*pow(1.0-t,3)

static func icon_coin(canvas:CanvasItem,icon:String,at:Vector2,diameter:float,tile:int):
 clay_surface(canvas,Rect2(at-Vector2.ONE*diameter/2,Vector2.ONE*diameter),tile,diameter*0.46)
 outline_icon(canvas,icon,at,diameter*0.57,IVORY_INK if tile==5 else INK)

static func text_action(app,rect:Rect2,title:String):
 app.label(title,rect,28,INK,true,true,true)

static func recess(canvas:CanvasItem,rect:Rect2,radius:int):
 wash(canvas,rect,Color("c6b797"),Color("e7dcc5"),Color("fff9e9"),radius)
 wash(canvas,rect.grow(-3),Color("d8c9ae"),Color("eee5d3"),Color("f4ead8"),maxi(1,radius-3))
static func wash(canvas:CanvasItem,rect:Rect2,top:Color,middle:Color,bottom:Color,radius:float=30):
 var key=str(top)+str(middle)+str(bottom)
 if not gradients.has(key):
  var gradient=Gradient.new();gradient.offsets=PackedFloat32Array([0,0.52,1]);gradient.colors=PackedColorArray([top,middle,bottom])
  var texture=GradientTexture2D.new();texture.gradient=gradient;texture.width=8;texture.height=128;texture.fill_from=Vector2(0.5,0);texture.fill_to=Vector2(0.5,1)
  gradients[key]=texture
 var points=Paint.rounded(rect,radius,12);var uvs=PackedVector2Array()
 for point in points:uvs.append((point-rect.position)/rect.size)
 canvas.draw_polygon(points,PackedColorArray([Color.WHITE]),uvs,gradients[key])
static func surface(canvas:CanvasItem,rect:Rect2,top:Color=CREAM,middle:Color=CREAM,bottom:Color=CREAM,radius:float=34,border:Color=Color(1,1,1,0.45)):
 var shadow=StyleBoxFlat.new();shadow.bg_color=Color(0.4,0.31,0.2,0.04);shadow.set_corner_radius_all(int(radius));shadow.shadow_color=Color(0.32,0.25,0.17,0.14);shadow.shadow_size=9;shadow.shadow_offset=Vector2(0,7)
 canvas.draw_style_box(shadow,rect)
 wash(canvas,rect,top,middle,bottom,radius)
 if border.a>0:Paint.outline(canvas,rect.grow(-1),radius,border,2)
static func background(canvas:CanvasItem):wash(canvas,Rect2(0,0,863,1823),Color("f6e9de"),Color("fff3df"),Color("f4e2d4"),0)
static func gold(canvas:CanvasItem,rect:Rect2):surface(canvas,rect,Color("ffe69c"),Color("ffd45b"),Color("f5bd3b"),rect.size.y/2)
static func mint(canvas:CanvasItem,rect:Rect2):surface(canvas,rect,Color("b6dfcf"),Color("a2d2c1"),Color("81b9a8"),rect.size.y/2)
static func line(canvas:CanvasItem,points:Array,ink:Color,width:float=2.2,closed:bool=false):
 var path=PackedVector2Array(points)
 if closed:path.append(path[0])
 canvas.draw_polyline(path,ink,width,true)
 for point in path:canvas.draw_circle(point,width/2,ink)
static func arc(canvas:CanvasItem,center:Vector2,radius:float,start:float,end:float,ink:Color,width:float=2.2):
 canvas.draw_arc(center,radius,start,end,32,ink,width,true)
 canvas.draw_circle(center+Vector2.from_angle(start)*radius,width/2,ink);canvas.draw_circle(center+Vector2.from_angle(end)*radius,width/2,ink)
static func outline_icon(canvas:CanvasItem,name:String,at:Vector2,size:float,ink:Color=INK):
 canvas.draw_set_transform(at,0,Vector2.ONE*size/48.0)
 match name:
  "house":
   line(canvas,[Vector2(-21,-2),Vector2(-2,-21),Vector2(3,-21),Vector2(22,-2),Vector2(17,3),Vector2(0,-13),Vector2(-17,3)],ink,2.3,true)
   line(canvas,[Vector2(-15,2),Vector2(-15,21),Vector2(-5,21),Vector2(-5,7),Vector2(5,7),Vector2(5,21),Vector2(15,21),Vector2(15,2)],ink)
   line(canvas,[Vector2(8,-16),Vector2(8,-23),Vector2(15,-23),Vector2(15,-9)],ink)
  "map":
   line(canvas,[Vector2(-21,-16),Vector2(-8,-22),Vector2(9,-16),Vector2(21,-22),Vector2(21,16),Vector2(8,22),Vector2(-8,16),Vector2(-21,22)],ink,2.1,true)
   line(canvas,[Vector2(-8,-22),Vector2(-8,16)],ink);line(canvas,[Vector2(8,5),Vector2(8,22)],ink)
   arc(canvas,Vector2(6,-8),8,PI,TAU,ink);line(canvas,[Vector2(-2,-8),Vector2(6,5),Vector2(14,-8)],ink)
   arc(canvas,Vector2(6,-8),2.5,0,TAU,ink,1.8)
  "bags":
   line(canvas,[Vector2(-16,-9),Vector2(13,-9),Vector2(19,22),Vector2(-20,22)],ink,2.2,true)
   arc(canvas,Vector2(-2,-9),8,PI,TAU,ink);line(canvas,[Vector2(-10,-9),Vector2(-10,-4)],ink);line(canvas,[Vector2(6,-9),Vector2(6,-4)],ink)
   line(canvas,[Vector2(14,6),Vector2(20,-7),Vector2(29,-11),Vector2(27,-1),Vector2(20,4),Vector2(14,6)],ink,2)
  "trophy":
   line(canvas,[Vector2(-13,-21),Vector2(13,-21),Vector2(11,-5),Vector2(7,2),Vector2(0,6),Vector2(-7,2),Vector2(-11,-5)],ink,2.3,true)
   line(canvas,[Vector2(-13,-16),Vector2(-21,-16),Vector2(-22,-9),Vector2(-19,-2),Vector2(-10,1)],ink)
   line(canvas,[Vector2(13,-16),Vector2(21,-16),Vector2(22,-9),Vector2(19,-2),Vector2(10,1)],ink)
   line(canvas,[Vector2(-3,6),Vector2(-3,15),Vector2(-10,18),Vector2(-13,22),Vector2(13,22),Vector2(10,18),Vector2(3,15),Vector2(3,6)],ink)
  "boots":
   line(canvas,[Vector2(-14,-20),Vector2(6,-21),Vector2(5,-4),Vector2(11,0),Vector2(22,3),Vector2(24,15),Vector2(21,20),Vector2(-18,20),Vector2(-20,15),Vector2(-17,1)],ink,2.4,true)
   line(canvas,[Vector2(-16,-14),Vector2(5,-15)],ink);line(canvas,[Vector2(-19,12),Vector2(-10,16),Vector2(23,14)],ink)
  "friend":
   arc(canvas,Vector2.ZERO,22,0,TAU,ink);canvas.draw_circle(Vector2(-8,-6),2.3,ink);canvas.draw_circle(Vector2(8,-6),2.3,ink)
   arc(canvas,Vector2(0,1),11,0.22,PI-0.22,ink)
  "trail":
   var points=[]
   for n in range(37):
    var y=-23+n*46.0/36;points.append(Vector2(sin((y+24)*0.18)*10,y))
   line(canvas,points,ink,2.5)
   var second=[]
   for n in range(29):
    var y=-12+n*35.0/28;second.append(Vector2(sin((y+24)*0.18)*10+9,y))
   line(canvas,second,ink,2)
  "theme":
   arc(canvas,Vector2(0,-3),19,PI,TAU,ink);line(canvas,[Vector2(-19,-3),Vector2(-19,22),Vector2(19,22),Vector2(19,-3)],ink)
   arc(canvas,Vector2(0,-3),13,PI,TAU,ink);line(canvas,[Vector2(-13,-3),Vector2(-13,22)],ink);line(canvas,[Vector2(13,-3),Vector2(13,22)],ink);canvas.draw_circle(Vector2(6,6),2,ink)
  "packs":
   line(canvas,[Vector2(-18,-3),Vector2(-18,22),Vector2(18,22),Vector2(18,-3)],ink)
   line(canvas,[Vector2(-22,-10),Vector2(22,-10),Vector2(22,-3),Vector2(-22,-3)],ink,2.2,true)
   line(canvas,[Vector2(-4,-10),Vector2(-4,22)],ink);line(canvas,[Vector2(4,-10),Vector2(4,22)],ink)
   line(canvas,[Vector2(0,-10),Vector2(-14,-12),Vector2(-18,-19),Vector2(-13,-24),Vector2(-7,-22),Vector2(0,-10),Vector2(7,-22),Vector2(13,-24),Vector2(18,-19),Vector2(14,-12),Vector2(0,-10)],ink)
  "crown":
   line(canvas,[Vector2(-21,-13),Vector2(-14,13),Vector2(14,13),Vector2(21,-13),Vector2(9,-2),Vector2(0,-20),Vector2(-9,-2),Vector2(-21,-13)],ink)
   for p in [Vector2(-21,-13),Vector2(0,-20),Vector2(21,-13)]:arc(canvas,p,3,0,TAU,ink,1.8)
   line(canvas,[Vector2(-14,19),Vector2(14,19)],ink)
  "play":
   line(canvas,[Vector2(-11,-15),Vector2(15,0),Vector2(-11,15)],ink,2.8,true)
  "stay":
   Paint.outline(canvas,Rect2(-16,-17,32,34),8,ink,2.5)
   for x in [-5,5]:line(canvas,[Vector2(x,-8),Vector2(x,8)],ink,4.0)
  "replay":
   arc(canvas,Vector2(0,2),15,-PI*0.72,PI*1.03,ink,3.3)
   line(canvas,[Vector2(-16,-12),Vector2(-15,2),Vector2(-2,1)],ink,3.3)
  "share":
   line(canvas,[Vector2(-17,1),Vector2(-17,13),Vector2(-13,17),Vector2(13,17),Vector2(17,13),Vector2(17,1)],ink,3.1)
   line(canvas,[Vector2(0,7),Vector2(0,-19)],ink,3.1)
   line(canvas,[Vector2(-8,-11),Vector2(0,-19),Vector2(8,-11)],ink,3.1)
  "exit":
   line(canvas,[Vector2(3,16),Vector2(-17,16),Vector2(-17,-16),Vector2(3,-16),Vector2(3,-10)],ink,3.1)
   line(canvas,[Vector2(-4,0),Vector2(18,0)],ink,3.1)
   line(canvas,[Vector2(10,-8),Vector2(18,0),Vector2(10,8)],ink,3.1)
  "copy":
   Paint.outline(canvas,Rect2(-8,-6,25,28),5,ink,3.0)
   line(canvas,[Vector2(-16,9),Vector2(-16,-17),Vector2(-12,-21),Vector2(6,-21),Vector2(10,-17),Vector2(10,-13)],ink,3.0)
  "passes":
   line(canvas,[Vector2(-16,-7),Vector2(15,-7),Vector2(8,-14)],ink,3.0)
   line(canvas,[Vector2(16,7),Vector2(-15,7),Vector2(-8,14)],ink,3.0)
  "clock":
   arc(canvas,Vector2(0,3),14,0,TAU,ink,3.0)
   line(canvas,[Vector2(0,-11),Vector2(0,-20)],ink,2.7)
   line(canvas,[Vector2(-5,-20),Vector2(5,-20)],ink,2.7)
   line(canvas,[Vector2(0,-4),Vector2(0,3),Vector2(7,3)],ink,2.8)
  "firefly":
   Paint.sparkle(canvas,Vector2(-4,2),15,ink)
   Paint.sparkle(canvas,Vector2(12,-11),7,ink)
  "key":
   arc(canvas,Vector2(8,-7),11,0,TAU,ink,2.8)
   line(canvas,[Vector2(0,2),Vector2(-19,20),Vector2(-10,20),Vector2(-10,13),Vector2(-3,13),Vector2(-3,6)],ink,2.8)
  "link":
   canvas.draw_set_transform(at,-PI/4,Vector2.ONE*size/48.0)
   Paint.outline(canvas,Rect2(-23,-8,25,16),7,ink,3.4)
   Paint.outline(canvas,Rect2(-2,-8,25,16),7,ink,3.4)
   line(canvas,[Vector2(-7,0),Vector2(7,0)],ink,3.4)
  "bot":
   Paint.outline(canvas,Rect2(-19,-7,38,27),9,ink,3.4)
   line(canvas,[Vector2(0,-7),Vector2(0,-16)],ink,3.0)
   arc(canvas,Vector2(0,-19),4,0,TAU,ink,3.0)
   for side in [-1,1]:
    canvas.draw_circle(Vector2(side*8,6),3.5,ink)
    line(canvas,[Vector2(side*20,3),Vector2(side*23,3),Vector2(side*23,12),Vector2(side*20,12)],ink,2.8)
  "people":
   for x in [-11,11]:
    arc(canvas,Vector2(x,-11),6,0,TAU,ink,2.8)
    arc(canvas,Vector2(x,16),9,PI,TAU,ink,2.8)
  "leaf":
   arc(canvas,Vector2(-1,0),17,PI*0.1,PI*1.18,ink,2.8)
   line(canvas,[Vector2(-16,-9),Vector2(-9,-17),Vector2(20,-19),Vector2(15,6)],ink,2.8)
   line(canvas,[Vector2(-18,20),Vector2(8,-6)],ink,2.8)
  "music":
   line(canvas,[Vector2(-5,13),Vector2(-5,-13),Vector2(15,-18),Vector2(15,7)],ink,2.8)
   for point in [Vector2(-11,14),Vector2(9,8)]:arc(canvas,point,6,0,TAU,ink,2.8)
  "speaker":
   line(canvas,[Vector2(-18,-6),Vector2(-10,-6),Vector2(2,-16),Vector2(2,16),Vector2(-10,6),Vector2(-18,6)],ink,2.8,true)
   for radius in [10,17]:arc(canvas,Vector2(3,0),radius,-PI*0.33,PI*0.33,ink,2.6)
  "vibrate":
   Paint.outline(canvas,Rect2(-9,-18,18,36),3,ink,2.6)
   for x in [-17,17]:line(canvas,[Vector2(x,-10),Vector2(x,10)],ink,2.8)
  "wheelchair":
   arc(canvas,Vector2(0,-16),4,0,TAU,ink,2.7)
   arc(canvas,Vector2(-6,7),11,PI*0.1,PI*1.5,ink,2.8)
   line(canvas,[Vector2(0,-9),Vector2(2,3),Vector2(13,3),Vector2(18,13)],ink,2.8)
  "book":
   line(canvas,[Vector2(0,-12),Vector2(-10,-17),Vector2(-20,-14),Vector2(-20,13),Vector2(-10,12),Vector2(0,17),Vector2(10,12),Vector2(20,13),Vector2(20,-14),Vector2(10,-17),Vector2(0,-12),Vector2(0,17)],ink,2.6)
  "shield":
   line(canvas,[Vector2(0,-18),Vector2(16,-12),Vector2(14,4),Vector2(7,13),Vector2(0,19),Vector2(-7,13),Vector2(-14,4),Vector2(-16,-12)],ink,2.8,true)
  "heart":
   arc(canvas,Vector2(-9,-5),9,PI,TAU,ink,2.8)
   arc(canvas,Vector2(9,-5),9,PI,TAU,ink,2.8)
   line(canvas,[Vector2(-18,-5),Vector2(-15,5),Vector2(0,19),Vector2(15,5),Vector2(18,-5)],ink,2.8)
  "check":line(canvas,[Vector2(-13,0),Vector2(-4,9),Vector2(14,-10)],ink,3.7)
  "up":line(canvas,[Vector2(-13,6),Vector2(0,-7),Vector2(13,6)],ink,3.3)
 canvas.draw_set_transform(Vector2.ZERO,0,Vector2.ONE)
