extends RefCounted
## Shared painting kit for the shop and leaderboard: rounded gradients, glossy
## shines, sunbursts, sparkles, ribbons and a small set of hand-drawn icons.
## Everything is drawn with canvas primitives so it stays crisp at any size.

static func rounded(rect:Rect2,radius:float,steps:int=6)->PackedVector2Array:
	var r=minf(radius,minf(rect.size.x,rect.size.y)*0.5-0.5)
	if r<=0.5:return PackedVector2Array([rect.position,Vector2(rect.end.x,rect.position.y),rect.end,Vector2(rect.position.x,rect.end.y)])
	var points=PackedVector2Array()
	var corners=[[rect.position+Vector2(r,r),PI],[Vector2(rect.end.x-r,rect.position.y+r),PI*1.5],[rect.end-Vector2(r,r),0.0],[Vector2(rect.position.x+r,rect.end.y-r),PI*0.5]]
	for c in corners:
		for n in range(steps+1):points.append(c[0]+Vector2.from_angle(c[1]+n*PI*0.5/steps)*r)
	return points

## Rounded rectangle filled with a vertical gradient (top colour to bottom colour).
static func gradient(canvas:CanvasItem,rect:Rect2,top:Color,bottom:Color,radius:float=30):
	var points=rounded(rect,radius)
	var colors=PackedColorArray()
	for p in points:colors.append(top.lerp(bottom,clampf((p.y-rect.position.y)/rect.size.y,0,1)))
	canvas.draw_polygon(points,colors)

static func shadow(canvas:CanvasItem,rect:Rect2,radius:float=30,depth:float=8,alpha:float=0.12):
	for n in range(3):
		canvas.draw_colored_polygon(rounded(Rect2(rect.position+Vector2(0,depth*(n+1)/3.0),rect.size).grow(n*1.5),radius),Color(0.18,0.12,0.05,alpha/3.0))

static func outline(canvas:CanvasItem,rect:Rect2,radius:float,color:Color,width:float=3):
	var points=rounded(rect,radius);points.append(points[0])
	canvas.draw_polyline(points,color,width,true)

## Card: soft shadow, gradient body, white top gloss and an optional border.
static func card(canvas:CanvasItem,rect:Rect2,top:Color,bottom:Color,radius:float=30,border:Color=Color(1,1,1,0.0)):
	shadow(canvas,rect,radius)
	gradient(canvas,rect,top,bottom,radius)
	gradient(canvas,Rect2(rect.position+Vector2(6,5),Vector2(rect.size.x-12,rect.size.y*0.42)),Color(1,1,1,0.38),Color(1,1,1,0.0),radius-4)
	if border.a>0:outline(canvas,rect,radius,border,3)

## A diagonal glossy band that sweeps across a card every few seconds.
static func shine(canvas:CanvasItem,rect:Rect2,clock:float,period:float=3.2,alpha:float=0.35):
	var k=fposmod(clock,period)/period*1.8-0.4
	if k<-0.2 or k>1.2:return
	var x=rect.position.x+rect.size.x*k
	var band=PackedVector2Array([Vector2(x,rect.position.y+6),Vector2(x+34,rect.position.y+6),Vector2(x+34-rect.size.y*0.35,rect.end.y-6),Vector2(x-rect.size.y*0.35,rect.end.y-6)])
	var clipped=Geometry2D.intersect_polygons(band,rounded(rect.grow(-4),26))
	for poly in clipped:canvas.draw_colored_polygon(poly,Color(1,1,1,alpha))

static func sunburst(canvas:CanvasItem,center:Vector2,radius:float,rays:int,color:Color,spin:float=0.0,width:float=0.13):
	for n in range(rays):
		var a=spin+n*TAU/rays
		canvas.draw_colored_polygon(PackedVector2Array([center,center+Vector2.from_angle(a-width)*radius,center+Vector2.from_angle(a+width)*radius]),color)

static func sparkle(canvas:CanvasItem,at:Vector2,size:float,color:Color,spin:float=0.0):
	var points=PackedVector2Array()
	for n in range(8):points.append(at+Vector2.from_angle(spin+n*PI/4)*(size if n%2==0 else size*0.28))
	canvas.draw_colored_polygon(points,color)

static func star(canvas:CanvasItem,at:Vector2,size:float,color:Color,spin:float=-PI/2):
	var points=PackedVector2Array()
	for n in range(10):points.append(at+Vector2.from_angle(spin+n*PI/5)*(size if n%2==0 else size*0.46))
	canvas.draw_colored_polygon(points,color)

static func heart(canvas:CanvasItem,at:Vector2,size:float,color:Color):
	var points=PackedVector2Array()
	for n in range(28):
		var t=n/28.0*TAU
		points.append(at+Vector2(16*pow(sin(t),3),-(13*cos(t)-5*cos(2*t)-2*cos(3*t)-cos(4*t)))*size/17.0)
	canvas.draw_colored_polygon(points,color)

## Ribbon banner with folded tails, centred on `center`.
static func banner(canvas:CanvasItem,app,center:Vector2,width:float,height:float,color:Color,text:String,size:int,ink:Color=Color.WHITE):
	var half=width/2;var tail=height*0.55
	for side in [-1,1]:
		var x=center.x+side*(half-8)
		canvas.draw_colored_polygon(PackedVector2Array([Vector2(x,center.y-height*0.3),Vector2(x+side*tail*1.4,center.y-height*0.3),Vector2(x+side*tail*0.9,center.y+height*0.2),Vector2(x+side*tail*1.4,center.y+height*0.7),Vector2(x,center.y+height*0.7)]),color.darkened(0.25))
	gradient(canvas,Rect2(center.x-half,center.y-height/2,width,height),color.lightened(0.15),color,12)
	app.label(text,Rect2(center.x-half+8,center.y-height/2,width-16,height),size,ink,true,true,true)

## Big outlined title text: a dark offset copy behind a coloured face.
static func title(app,text:String,rect:Rect2,size:int,face:Color,edge:Color):
	for o in [Vector2(-3,0),Vector2(3,0),Vector2(0,-3),Vector2(0,5),Vector2(3,4),Vector2(-3,4)]:
		app.label(text,Rect2(rect.position+o,rect.size),size,edge,true,true,true)
	app.label(text,rect,size,face,true,true,true)

# ------------------------------------------------------------------ icons
## Procedural icon names mapped to the soft 3D icon set. Any other name that
## exists in res://assets/icons is drawn directly as a 3D icon.
const EMOJI={"bag":"shopping","boots":"boot","check":"check","clock":"stopwatch","crown":"crown","friend":"scarf","gift":"gift","globe":"globe","heart":"sparkheart","leaf":"leaves","lock":"lock","noad":"noentry","pack":"gift","play":"play","shield":"shield","star":"glowstar","theme":"palette","trail":"sparkles","trophy":"trophy"}
static func icon(canvas:CanvasItem,kind:String,at:Vector2,size:float,color:Color=Color.WHITE):
	var name=EMOJI.get(kind,kind)
	if tex3d(name)!=null:
		# Greyed-out colours (unearned leaves, locked rows) fade the 3D icon.
		var faded=color!=Color.WHITE and color.s<0.15 and color.v>0.75
		emoji(canvas,name,at,size*1.3,false,0.0,Color(1,1,1,0.3) if faded else Color.WHITE)
		return
	var s=size/40.0
	match kind:
		"boots":
			for dx in [-9,9]:
				canvas.draw_colored_polygon(PackedVector2Array([at+Vector2(dx-8,-16)*s,at+Vector2(dx+4,-16)*s,at+Vector2(dx+4,6)*s,at+Vector2(dx+12,8)*s,at+Vector2(dx+12,16)*s,at+Vector2(dx-8,16)*s]),color)
		"friend":
			canvas.draw_circle(at+Vector2(0,2)*s,17*s,color)
			canvas.draw_circle(at+Vector2(-6,0)*s,3.4*s,color.darkened(0.7));canvas.draw_circle(at+Vector2(6,0)*s,3.4*s,color.darkened(0.7))
			canvas.draw_arc(at+Vector2(0,5)*s,6*s,0.3,PI-0.3,10,color.darkened(0.7),2.5*s,true)
		"trail":
			sparkle(canvas,at+Vector2(6,-6)*s,14*s,color,0.0)
			sparkle(canvas,at+Vector2(-11,9)*s,8*s,color,0.4)
			canvas.draw_circle(at+Vector2(-15,-10)*s,3*s,color)
		"theme":
			canvas.draw_colored_polygon(PackedVector2Array([at+Vector2(-18,-2)*s,at+Vector2(0,-18)*s,at+Vector2(18,-2)*s]),color)
			canvas.draw_rect(Rect2(at+Vector2(-13,-3)*s,Vector2(26,20)*s),color)
			canvas.draw_rect(Rect2(at+Vector2(-4,6)*s,Vector2(8,11)*s),color.darkened(0.6))
		"pack","gift":
			canvas.draw_rect(Rect2(at+Vector2(-16,-6)*s,Vector2(32,22)*s),color)
			canvas.draw_rect(Rect2(at+Vector2(-18,-12)*s,Vector2(36,8)*s),color)
			canvas.draw_rect(Rect2(at+Vector2(-3,-12)*s,Vector2(6,28)*s),color.darkened(0.35))
			canvas.draw_arc(at+Vector2(-6,-15)*s,6*s,0,TAU,12,color,3*s,true);canvas.draw_arc(at+Vector2(6,-15)*s,6*s,0,TAU,12,color,3*s,true)
		"crown":
			canvas.draw_colored_polygon(PackedVector2Array([at+Vector2(-18,12)*s,at+Vector2(-20,-10)*s,at+Vector2(-9,0)*s,at+Vector2(0,-16)*s,at+Vector2(9,0)*s,at+Vector2(20,-10)*s,at+Vector2(18,12)*s]),color)
			for p in [Vector2(-20,-12),Vector2(0,-18),Vector2(20,-12)]:canvas.draw_circle(at+p*s,3.5*s,color)
		"trophy":
			canvas.draw_colored_polygon(PackedVector2Array([at+Vector2(-14,-16)*s,at+Vector2(14,-16)*s,at+Vector2(10,2)*s,at+Vector2(3,6)*s,at+Vector2(3,11)*s,at+Vector2(10,14)*s,at+Vector2(10,18)*s,at+Vector2(-10,18)*s,at+Vector2(-10,14)*s,at+Vector2(-3,11)*s,at+Vector2(-3,6)*s,at+Vector2(-10,2)*s]),color)
			canvas.draw_arc(at+Vector2(-14,-8)*s,7*s,PI*0.5,PI*1.5,10,color,3*s,true);canvas.draw_arc(at+Vector2(14,-8)*s,7*s,-PI*0.5,PI*0.5,10,color,3*s,true)
		"bag":
			canvas.draw_colored_polygon(rounded(Rect2(at+Vector2(-15,-8)*s,Vector2(30,26)*s),5*s,3),color)
			canvas.draw_arc(at+Vector2(0,-8)*s,8*s,PI,TAU,12,color,3.5*s,true)
		"check":
			canvas.draw_polyline(PackedVector2Array([at+Vector2(-12,0)*s,at+Vector2(-3,9)*s,at+Vector2(13,-9)*s]),color,6*s,true)
		"noad":
			canvas.draw_arc(at,17*s,0,TAU,24,color,4.5*s,true)
			canvas.draw_line(at+Vector2(-12,12)*s,at+Vector2(12,-12)*s,color,4.5*s,true)
		"shield":
			canvas.draw_colored_polygon(PackedVector2Array([at+Vector2(0,-18)*s,at+Vector2(16,-11)*s,at+Vector2(13,8)*s,at+Vector2(0,18)*s,at+Vector2(-13,8)*s,at+Vector2(-16,-11)*s]),color)
		"leaf":
			canvas.draw_set_transform(at,-0.7,Vector2(0.55,1.0));canvas.draw_circle(Vector2.ZERO,17*s,color);canvas.draw_set_transform(Vector2.ZERO,0,Vector2.ONE)
			canvas.draw_line(at+Vector2(-8,10)*s,at+Vector2(8,-10)*s,color.darkened(0.35),2.5*s,true)
		"play":
			canvas.draw_colored_polygon(PackedVector2Array([at+Vector2(-8,-12)*s,at+Vector2(13,0)*s,at+Vector2(-8,12)*s]),color)
		"clock":
			canvas.draw_arc(at,15*s,0,TAU,24,color,3.5*s,true);canvas.draw_line(at,at+Vector2(0,-9)*s,color,3*s,true);canvas.draw_line(at,at+Vector2(7,3)*s,color,3*s,true)
		"star":star(canvas,at,17*s,color)
		"heart":heart(canvas,at,18*s,color)
		"globe":
			canvas.draw_arc(at,16*s,0,TAU,24,color,3*s,true)
			canvas.draw_set_transform(at,0,Vector2(0.45,1));canvas.draw_arc(Vector2.ZERO,16*s,0,TAU,24,color,3*s/0.45*0.45,true);canvas.draw_set_transform(Vector2.ZERO,0,Vector2.ONE)
			canvas.draw_line(at+Vector2(-16,0)*s,at+Vector2(16,0)*s,color,3*s,true)
		"lock":
			canvas.draw_rect(Rect2(at+Vector2(-12,-2)*s,Vector2(24,18)*s),color)
			canvas.draw_arc(at+Vector2(0,-4)*s,8*s,PI,TAU,12,color,4*s,true)

## Circular badge with an icon inside, used for tabs and list markers.
static func badge(canvas:CanvasItem,kind:String,at:Vector2,radius:float,fill:Color,ink:Color=Color.WHITE,ring:Color=Color(1,1,1,0.0)):
	canvas.draw_circle(at+Vector2(0,radius*0.1),radius,Color(0.15,0.1,0.05,0.15))
	canvas.draw_circle(at,radius,fill.darkened(0.12))
	canvas.draw_circle(at+Vector2(0,-radius*0.06),radius*0.92,fill)
	canvas.draw_circle(at+Vector2(-radius*0.32,-radius*0.38),radius*0.22,Color(1,1,1,0.35))
	if ring.a>0:canvas.draw_arc(at,radius+5,0,TAU,40,ring,5,true)
	icon(canvas,kind,at,radius*1.05,ink)


## Progress ring around a centre point (fraction 0..1).
static func ring(canvas:CanvasItem,at:Vector2,radius:float,fraction:float,color:Color,track:Color,width:float=14):
	canvas.draw_arc(at,radius,0,TAU,64,track,width,true)
	if fraction>0:canvas.draw_arc(at,radius,-PI/2,-PI/2+TAU*clampf(fraction,0,1),64,color,width,true)
	if fraction>0:canvas.draw_circle(at+Vector2.from_angle(-PI/2)*radius,width/2,color)

## A floating confetti field, deterministic per index so it doesn't jitter.
static func confetti(canvas:CanvasItem,rect:Rect2,count:int,clock:float,colors:Array,calm:bool):
	for n in range(count):
		var seed=float(n)*12.9898
		var x=rect.position.x+fposmod(sin(seed)*43758.5453,1.0)*rect.size.x
		var y=rect.position.y+fposmod(sin(seed*1.7)*24634.6345+(0.0 if calm else clock*0.05*(1+n%3)),1.0)*rect.size.y
		var color=colors[n%colors.size()]
		canvas.draw_set_transform(Vector2(x,y),seed+(0.0 if calm else clock*(1+n%4)),Vector2(1,0.45))
		canvas.draw_rect(Rect2(-6,-6,12,12),Color(color,0.75))
		canvas.draw_set_transform(Vector2.ZERO,0,Vector2.ONE)

# ------------------------------------------------------------------ 3D icons
## Soft 3D icons (Microsoft Fluent Emoji 3D, MIT licence) in res://assets/icons.
static var icon_cache={}
static func tex3d(name:String)->Texture2D:
	if not icon_cache.has(name):
		var path="res://assets/icons/%s.png"%name
		icon_cache[name]=load(path) if ResourceLoader.exists(path) else null
	return icon_cache[name]

## Draws a 3D icon centred on `at`, `size` pixels wide, with an optional soft shadow.
static func emoji(canvas:CanvasItem,name:String,at:Vector2,size:float,shade:bool=true,angle:float=0.0,tint:Color=Color.WHITE):
	var t=tex3d(name)
	if t==null:return
	if shade:
		canvas.draw_set_transform(at+Vector2(0,size*0.46),0,Vector2(1,0.22))
		canvas.draw_circle(Vector2.ZERO,size*0.36,Color(0.15,0.1,0.05,0.16))
		canvas.draw_set_transform(Vector2.ZERO,0,Vector2.ONE)
	if angle!=0.0:
		canvas.draw_set_transform(at,angle,Vector2.ONE)
		canvas.draw_texture_rect(t,Rect2(-Vector2(size,size)/2,Vector2(size,size)),false,tint)
		canvas.draw_set_transform(Vector2.ZERO,0,Vector2.ONE)
	else:
		canvas.draw_texture_rect(t,Rect2(at-Vector2(size,size)/2,Vector2(size,size)),false,tint)

## A round "bubble" holding a 3D icon (for tabs, lists and stat tiles).
static func bubble(canvas:CanvasItem,name:String,at:Vector2,radius:float,fill:Color,ring:Color=Color(1,1,1,0.0)):
	canvas.draw_circle(at+Vector2(0,radius*0.12),radius,Color(0.15,0.1,0.05,0.14))
	canvas.draw_circle(at,radius,fill.darkened(0.08))
	canvas.draw_circle(at+Vector2(0,-radius*0.05),radius*0.93,fill)
	canvas.draw_circle(at+Vector2(-radius*0.35,-radius*0.4),radius*0.2,Color(1,1,1,0.4))
	if ring.a>0:canvas.draw_arc(at,radius+5,0,TAU,40,ring,5,true)
	emoji(canvas,name,at,radius*1.35,false)

## Draws `source` of a texture into `target` with rounded corners, cropping the
## source to fill the target (like CSS object-fit: cover).
static func image(canvas:CanvasItem,texture:Texture2D,source:Rect2,target:Rect2,radius:float=30,tint:Color=Color.WHITE):
	if texture==null:return
	var want=target.size.x/target.size.y
	var src=source
	if source.size.x/source.size.y>want:
		var w=source.size.y*want;src=Rect2(source.position.x+(source.size.x-w)/2,source.position.y,w,source.size.y)
	else:
		var h=source.size.x/want;src=Rect2(source.position.x,source.position.y+(source.size.y-h)/2,source.size.x,h)
	var points=rounded(target,radius)
	var uvs=PackedVector2Array();var size=Vector2(texture.get_size())
	for p in points:uvs.append((src.position+(p-target.position)/target.size*src.size)/size)
	var colors=PackedColorArray();colors.resize(points.size());colors.fill(tint)
	canvas.draw_polygon(points,colors,uvs,texture)

## Splits text into lines that fit `width` at `size` (bold or regular body font).
static func wrap(app,text:String,width:float,size:int,bold:bool=false)->String:
	var font=app.body_bold if bold else app.regular
	var out=[]
	for paragraph in text.split("\n"):
		var line=""
		for word in paragraph.split(" "):
			var candidate=word if line=="" else line+" "+word
			if font.get_string_size(candidate,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x>width and line!="":
				out.append(line);line=word
			else:line=candidate
		out.append(line)
	return "\n".join(out)

## Light rays clipped to a rounded card. The clipped shapes are cached because
## polygon clipping is expensive and the rays never move.
static var ray_cache={}
static func rays(rect:Rect2,radius:float,center:Vector2,count:int,width:float)->Array:
	var key=[rect,radius,center,count,width]
	if ray_cache.has(key):return ray_cache[key]
	var clip=rounded(rect,radius);var shapes=[]
	for n in range(count):
		var a=n*TAU/count
		var ray=PackedVector2Array([center,center+Vector2.from_angle(a-width)*900,center+Vector2.from_angle(a+width)*900])
		shapes.append_array(Geometry2D.intersect_polygons(ray,clip))
	ray_cache[key]=shapes
	return shapes
