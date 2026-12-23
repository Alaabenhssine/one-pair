extends RefCounted
## Alpha-preserving atlas regions, shared by every tangible garden mechanism.
const PROPS=preload("res://assets/game/garden-props-v27.png")
const DETAILS=preload("res://assets/game/garden-details-v27.png")
const WORLDS=preload("res://assets/game/garden-worlds-v27.png")
const REGIONS=[Rect2(48,147,326,195),Rect2(450,147,350,192),Rect2(858,126,356,203),Rect2(55,451,326,337),Rect2(482,432,249,367),Rect2(836,478,389,294),Rect2(13,931,381,246),Rect2(436,866,391,302),Rect2(928,883,219,297)]
const DETAIL_REGIONS=[Rect2(4,130,414,157),Rect2(430,155,396,123),Rect2(836,132,416,150),Rect2(28,435,380,378),Rect2(512,441,229,347),Rect2(923,442,228,349),Rect2(82,877,274,310),Rect2(438,895,377,273),Rect2(837,907,403,254)]
static func prop(canvas:CanvasItem,index:int,rect:Rect2,color:Color=Color.WHITE):canvas.draw_texture_rect_region(PROPS,rect,REGIONS[index],color)
static func detail(canvas:CanvasItem,index:int,rect:Rect2,color:Color=Color.WHITE):canvas.draw_texture_rect_region(DETAILS,rect,DETAIL_REGIONS[index],color)
static func backdrop(place:int,full_height:bool=false)->Texture2D:
 var atlas=AtlasTexture.new();atlas.atlas=WORLDS
 atlas.region=Rect2(1+(place%2)*396,1+int(place/2)*991,394,669.0*1823.0/1465.0 if full_height else 669.0)
 return atlas
static func platform(canvas:CanvasItem,rect:Rect2,material:int,color:Color=Color.WHITE):
 var source=DETAIL_REGIONS[material%3];var height=rect.size.y+15
 var top=rect.position.y-height*(0.13 if material%3==1 else 0.31)
 var edge=minf(58,rect.size.x/3);var cap=source.size.x*0.32
 canvas.draw_texture_rect_region(DETAILS,Rect2(rect.position.x,top,edge,height),Rect2(source.position,Vector2(cap,source.size.y)),color)
 var x=rect.position.x+edge
 while x<rect.end.x-edge-0.1:
  var width=minf(110,rect.end.x-edge-x)
  canvas.draw_texture_rect_region(DETAILS,Rect2(x,top,width,height),Rect2(source.position+Vector2(cap,0),Vector2(source.size.x-2*cap,source.size.y)),color);x+=width
 canvas.draw_texture_rect_region(DETAILS,Rect2(rect.end.x-edge,top,edge,height),Rect2(source.position+Vector2(source.size.x-cap,0),Vector2(cap,source.size.y)),color)
