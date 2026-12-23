extends RefCounted

const Style=preload("res://scripts/mint_style.gd")
const ART=preload("res://assets/game/shop-pack-boxes.png")
const TILE=256
const LOOKS={
	"onepair_starter_pack":[0,"e9f6ef","c5ded4","8ab9ad"],
	"onepair_candy_shop":[1,"fff0e1","f4c7bc","db9b95"],
	"onepair_four_seasons":[2,"f4f2d9","d8e3b2","a7bc83"],
	"onepair_rainbow_trails":[3,"f6eff8","ded6ed","aaa6ce"],
	"onepair_orchard_collection":[4,"fff1d3","eed5a8","cda675"],
	"onepair_night_garden":[5,"eff0ff","c9d2ed","949dc9"],
}

static func display(canvas:CanvasItem,id:String,rect:Rect2):
	var look:Array=LOOKS[id]
	var radius=minf(rect.size.x,rect.size.y)*0.16
	Style.recess(canvas,rect,int(radius))
	var inner=rect.grow(-4)
	Style.wash(canvas,inner,Color(look[1]),Color(look[2]),Color(look[3]),radius-4)
	var size=minf(inner.size.x*0.95,inner.size.y*0.96)
	var center=inner.get_center()+Vector2(0,inner.size.y*0.02)
	Style.ground_shadow(canvas,center+Vector2(0,size*0.42),size*0.76,0.23)
	var index:int=look[0]
	var source=Rect2((index%3)*TILE,floori(index/3.0)*TILE,TILE,TILE)
	canvas.draw_texture_rect_region(ART,Rect2(center-Vector2.ONE*size/2,Vector2.ONE*size),source)
