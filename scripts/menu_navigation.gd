extends RefCounted
## The same sculpted navigation in all four main menus.
const Style=preload("res://scripts/mint_style.gd")
const PAGES=["home","rooms","wardrobe","leaderboard"]
const LABELS=["Home","Rooms","Shop","Ranks"]
const ICONS=["house","map","bags","trophy"]
const TOP=1668.0
static func rect(index:int)->Rect2:return Rect2(index*863.0/4,TOP,863.0/4,155)
static func configure(app):
	for i in range(PAGES.size()):app.add_hit(PAGES[i],rect(i))
static func draw(app):
	var dock=Rect2(20,TOP+12,823,126)
	Style.clay_surface(app,dock,0,39)
	for i in range(PAGES.size()):
		var active=app.screen==PAGES[i] or (app.screen=="offer" and PAGES[i]=="home") or (PAGES[i]=="wardrobe" and app.screen in ["item","store_packs","subscription"])
		var target=rect(i)
		var press:float=app.clay_press_at(target)
		var center=Vector2(target.get_center().x,TOP+59+6*press)
		if active or press>0:
			Style.clay_surface(app,Rect2(center+Vector2(-82,-37),Vector2(164,104)),1,29,1.0-press)
		Style.garden_icon(app,ICONS[i],center,65)
		app.label(LABELS[i],Rect2(center.x-82,center.y+29,164,35),25,Style.INK,active,true,true)
