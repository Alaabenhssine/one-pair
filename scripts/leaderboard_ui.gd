extends RefCounted
## Personal records are real save data. Sample world standings are display-only.
const Art=preload("res://scripts/garden_textures.gd")
const Navigation=preload("res://scripts/menu_navigation.gd")
const Style=preload("res://scripts/mint_style.gd")
const JOURNEY=Rect2(58,338,363,80)
const WORLD=Rect2(442,338,363,80)
const SAMPLE_TEAMS=[
 {"name":"Clover & Co.","score":6147,"rooms":60,"leaves":147},
 {"name":"The Acorn Duo","score":5932,"rooms":58,"leaves":132},
 {"name":"Mossy Mates","score":5728,"rooms":56,"leaves":128},
 {"name":"Little Sunbeams","score":5521,"rooms":54,"leaves":121},
 {"name":"Fern Friends","score":5318,"rooms":52,"leaves":118},
 {"name":"The Wobblers","score":5109,"rooms":50,"leaves":109},
 {"name":"Petal Partners","score":4904,"rooms":48,"leaves":104}]
const PAGE_SIZE=5
const Paint=preload("res://scripts/ui_paint.gd")
const RANKS=[[0,"Seedling","seedling"],[500,"Sprout","herb"],[1500,"Bloom","tulip"],[3000,"Blossom","blossom"],[4500,"Garden star","glowstar"],[6000,"Grand gardener","crown"]]
const MEDAL_ICONS=["gold","silver","bronze"]
const MEDALS=[Color("f5b528"),Color("b8c4cf"),Color("d98b4e")]
var app
var tab="journey"
var page=0
var sample_visible=false
var initialized=false
var overview=true
var changed_at=-1.0
var view
func _init(owner):
 app=owner;view=preload("res://scripts/leaderboard_mint_view.gd").new(self)
func row_rect(index:int)->Rect2:return Rect2(30,812+index*124,803,112)
func configure():
 if not initialized:
  initialized=true
  if app.preview_room>=0:tab="world";sample_visible=true
 app.add_hit("home",Style.MENU_BACK)
 app.add_hit("board_journey",JOURNEY);app.add_hit("board_world",WORLD)
 if tab=="journey" and not overview:
  app.add_hit("board_overview",view.RECORDS_BACK)
  page=clampi(page,0,page_count()-1)
  var entries=room_entries()
  for i in range(mini(PAGE_SIZE,entries.size()-page*PAGE_SIZE)):
   var entry=entries[page*PAGE_SIZE+i]
   app.add_hit("board_room_"+str(entry.index),row_rect(i))
  if page>0:app.add_hit("board_previous",Rect2(40,1440,120,80))
  if page<page_count()-1:app.add_hit("board_next",Rect2(703,1440,120,80))
 elif tab=="journey" or sample_visible:app.add_hit("board_records",view.CLIMB)
 else:
  app.add_hit("board_samples",Rect2(100,1170,663,110))
  if app.services.games!=null:app.add_hit("shop_rankings",Rect2(100,1030,663,110))
 Navigation.configure(app)
func action(id:String)->bool:
 if id.begins_with("board_room_"):
  var index=int(id.trim_prefix("board_room_"))
  # Only rows offered by this page can launch a room; never unlock via standings.
  for entry in room_entries():
   if entry.index==index:app.open_online_room(index);return true
  return true
 match id:
  "board_journey":tab="journey";page=0;overview=true
  "board_records":tab="journey";overview=false;page=0
  "board_overview":overview=true
  "board_world":tab="world"
  "board_previous":page=maxi(page-1,0)
  "board_next":page=mini(page+1,page_count()-1)
  "board_samples":sample_visible=true
  "board_sample_done":sample_visible=false;tab="journey";overview=false
  _:return false
 changed_at=app.elapsed
 app.configure_buttons();return true
func earned_rooms()->Array:
 var result=[]
 # The unlocked review build marks rooms complete for navigation only. A run
 # counts here only when this preview session actually has a recorded best.
 for i in range(app.Rooms.COUNT):
  if app.preview_room>=0:
   if app.progress.bests.has(str(i)) or app.progress.coop_bests.has(str(i)):result.append(i)
  elif i in app.progress.completed:result.append(i)
 return result
func leaves_for(index:int)->int:return clampi(int(app.progress.collection.leaf_bests.get(app.Collection.story(index).code,0)),0,3)
func room_entries()->Array:
 var entries=[]
 for index in earned_rooms():
  var best=app.progress.bests.get(str(index),-1)
  entries.append({"index":index,"leaves":leaves_for(index),"passes":int(best),"seconds":float(app.progress.coop_bests.get(str(index),-1)),"earned":true})
 entries.sort_custom(func(a,b):
  if a.leaves!=b.leaves:return a.leaves>b.leaves
  if a.passes>=0 and b.passes>=0 and a.passes!=b.passes:return a.passes<b.passes
  return a.index<b.index)
 # A fresh player sees a real, playable first step, not fabricated scores.
 if entries.is_empty():entries.append({"index":0,"leaves":0,"passes":-1,"seconds":-1.0,"earned":false})
 return entries
func page_count()->int:return maxi(1,ceili(room_entries().size()/float(PAGE_SIZE)))
func clock()->float:return 0.0
func draw():view.draw()
func detail(index:int,box:Rect2,tint:Color=Color.WHITE):
 Art.detail(app,index,fit(Art.DETAIL_REGIONS[index].size,box),tint)
static func fit(source:Vector2,box:Rect2)->Rect2:
 var size=source*minf(box.size.x/source.x,box.size.y/source.y)
 return Rect2(box.get_center()-size/2,size)
func pair(center:Vector2,width:float):
 var body_regions=app.Friend.BODY_REGIONS
 for i in range(2):
  var region=body_regions[0 if i==0 else 3]
  var box=Rect2(center+Vector2(-width/2+i*width*0.42,-width*0.34),Vector2(width*0.60,width*0.67))
  app.skin(app.relief_atlas,region,fit(region.size,box))
func rank_for(points:int)->Array:
 var current=RANKS[0];var next=null
 for i in range(RANKS.size()):
  if points>=RANKS[i][0]:current=RANKS[i];next=RANKS[i+1] if i+1<RANKS.size() else null
 return [current,next]
func star_total()->int:
 var total=0
 for value in app.progress.get("stars",{}).values():total+=int(value)
 return total
func room_stars(index:int)->int:return int(app.progress.get("stars",{}).get(app.Stars.key(app,index),0))
func format_time(seconds:float)->String:return "%d:%02d"%[int(seconds)/60,int(seconds)%60]
