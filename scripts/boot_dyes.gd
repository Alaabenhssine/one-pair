extends RefCounted
## Dyed boots: the classic yellow pair recoloured in HSV so the painted shading,
## highlights and outlines are kept. Built once per dye, on first use.

const DYES={
	"bubblegum":{"hue":0.94,"sat":0.62,"val":1.04},
	"ocean":{"hue":0.56,"sat":0.82,"val":0.92},
	"lavender":{"hue":0.76,"sat":0.48,"val":1.00},
	"cherry":{"hue":0.985,"sat":0.92,"val":0.86},
	"snow":{"hue":0.58,"sat":0.10,"val":1.16},
	"midnight":{"hue":0.67,"sat":0.70,"val":0.50},
}
const SCALE=0.5
static var cache={}
static var regions={}

static func has(id:String)->bool:return DYES.has(id)

static func texture(atlas:Texture2D,id:String)->Texture2D:
	if not DYES.has(id) or atlas==null:return null
	if cache.has(id):return cache[id]
	var source=atlas.get_image()
	if source.is_compressed():source.decompress()
	source.convert(Image.FORMAT_RGBA8)
	var parts=[]
	for leg in range(2):
		var r:Rect2=preload("res://scripts/friend.gd").BOOT_REGIONS[leg]
		var piece=source.get_region(Rect2i(r))
		piece.resize(int(r.size.x*SCALE),int(r.size.y*SCALE),Image.INTERPOLATE_LANCZOS)
		recolor(piece,DYES[id])
		parts.append(piece)
	var width=parts[0].get_width()+parts[1].get_width()+4
	var height=maxi(parts[0].get_height(),parts[1].get_height())
	var sheet=Image.create(width,height,false,Image.FORMAT_RGBA8)
	sheet.blit_rect(parts[0],Rect2i(Vector2i.ZERO,parts[0].get_size()),Vector2i.ZERO)
	sheet.blit_rect(parts[1],Rect2i(Vector2i.ZERO,parts[1].get_size()),Vector2i(parts[0].get_width()+4,0))
	regions[id]=[Rect2(Vector2.ZERO,parts[0].get_size()),Rect2(Vector2(parts[0].get_width()+4,0),parts[1].get_size())]
	var result=ImageTexture.create_from_image(sheet)
	cache[id]=result
	return result

static func region(id:String,leg:int)->Rect2:
	return regions[id][leg] if regions.has(id) else Rect2()

static func recolor(image:Image,dye:Dictionary):
	for y in range(image.get_height()):
		for x in range(image.get_width()):
			var c=image.get_pixel(x,y)
			if c.a<0.02:continue
			# Only the warm yellow rubber changes; neutral highlights stay bright.
			if c.s<0.18:
				if dye.val<0.7:c=Color(c.r*0.8,c.g*0.8,c.b*0.9,c.a)
				image.set_pixel(x,y,c);continue
			var h=dye.hue
			var s=clampf(c.s*dye.sat*(1.25 if dye.sat<0.5 else 1.0),0,1)
			var v=clampf(c.v*dye.val,0,1)
			image.set_pixel(x,y,Color.from_hsv(h,s,v,c.a))
