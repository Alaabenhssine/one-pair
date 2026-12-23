extends RefCounted
const Style=preload("res://scripts/mint_style.gd")
const Paint=preload("res://scripts/ui_paint.gd")
const Navigation=preload("res://scripts/menu_navigation.gd")
const PODIUM_ART=preload("res://assets/game/leaderboard-podiums-v35.png")
const CLIMB=Rect2(24,1254,815,214)
const RECORDS_BACK=Rect2(40,458,320,80)
var board_ref:WeakRef
var board:
 get:return board_ref.get_ref()
var app
func _init(owner):board_ref=weakref(owner);app=owner.app
func entry_age()->float:
 return minf(app.screen_age,app.elapsed-board.changed_at) if board.changed_at>=0.0 else app.screen_age
func points()->int:
 var total=0
 for index in board.earned_rooms():total+=100+board.leaves_for(index)
 return total
func number(value:int)->String:
 var text=str(value);var result=""
 while text.length()>3:result=","+text.right(3)+result;text=text.left(text.length()-3)
 return text+result
func draw():
 Style.garden_page(app,1);header()
 if board.tab=="journey":
  if board.overview:podium(false);climb();garden_rank()
  else:records()
 elif board.sample_visible:podium(true);climb();garden_rank()
 else:unavailable()
 Navigation.draw(app)
func header():
 Style.back(app)
 var trophy=Vector2(431,138-Style.arrival(app,23))
 Style.ground_shadow(app,Vector2(431,209),132,0.20)
 Style.garden_icon(app,"trophy",trophy,175)
 Style.garden_title(app,"Leaderboard",Rect2(153,213,557,103),62)
 Style.clay_surface(app,Rect2(45,328,773,101),0,38)
 for side in range(2):
  var r:Rect2=board.JOURNEY if side==0 else board.WORLD
  var active=(board.tab=="journey")==(side==0)
  var press:float=app.clay_press_at(r)
  if active or press>0:r=Style.pressed_clay(app,r,2 if active else 1,28)
  Style.garden_icon(app,"map" if side==0 else "trophy",r.position+Vector2(61,r.size.y/2),59)
  app.label("My Journey" if side==0 else "World",Rect2(r.position+Vector2(95,0),Vector2(r.size.x-129,r.size.y)),31,Style.INK,true,true,true)
func portrait(identity:int,center:Vector2,radius:float,rank:int=-1):
 var metal=[Color("d7ba61"),Color("adb7b8"),Color("c59b7e")][rank] if rank>=0 else Color("c4d8ca")
 app.draw_circle(center+Vector2(0,6),radius+5,Color(0.3,0.24,0.15,0.10))
 app.draw_circle(center,radius+5,metal)
 app.draw_arc(center,radius+5,0,TAU,128,Color(metal,0.85),2,true)
 app.draw_circle(center+Vector2(-1,-1),radius+2,Color("fffdf4"))
 app.draw_circle(center,radius-3,Color("f4e9d7"))
 app.draw_arc(center,radius-1,0,TAU,80,metal.lightened(0.2),2,true)
 var box=Rect2(center-Vector2(radius*0.86,radius*0.90),Vector2(radius*1.72,radius*1.82))
 if identity==2:
  var region=Rect2(615,635,285,366)
  app.skin(PODIUM_ART,region,board.fit(region.size,box))
 else:
  var region=app.Friend.BODY_REGIONS[0 if identity==0 else 3]
  app.skin(app.atlas,region,board.fit(region.size,box))
func podium(samples:bool):
 var card=Rect2(24,462,815,772)
 Style.clay_surface(app,card,0,51)
 var inset=Rect2(48,537,767,637)
 Style.recess(app,inset,35)
 Style.garden_scene(app,0,inset.grow(-4),31)
 Style.wash(app,inset.grow(-4),Color("fff4dacf"),Color("fff4db9e"),Color("fff0cdc9"),31)
 if samples:
  var note=Rect2(181,477,501,46)
  Style.clay_surface(app,note,2,17)
  app.label("SAMPLE SCORES",note,25,Style.INK,true,true,true)
 else:
  app.label("Your top room records",Rect2(130,477,603,49),32,Style.INK,true,true,true)
 var entries=board.room_entries().filter(func(entry):return entry.earned)
 var columns=[431.5,193.0,670.0]
 for rank in [1,2,0]:
  var rise=-Style.arrival(app,25,0.032*rank,entry_age())
  var center=Vector2(columns[rank],(644 if rank==0 else 721)+rise)
  if samples:portrait(rank,center,81,rank)
  elif entries.size()>rank:
   var thumbnail=app.collection_ui.thumbnail(entries[rank].index)
   var frame=Rect2(center-Vector2(79,74),Vector2(158,148))
   Style.clay_surface(app,frame.grow(7),[2,1,3][rank],37)
   Paint.image(app,thumbnail,Rect2(Vector2.ZERO,Vector2(thumbnail.get_size())),frame,29)
  else:
   var well=Rect2(center-Vector2(69,69),Vector2(138,138))
   Style.clay_surface(app,well,0,59)
   Style.garden_detail(app,6,center,62)
  if not samples and entries.size()<=rank:continue
  var name=["Mint","Coral","Sprout"][rank] if samples else "Room %02d"%(entries[rank].index+1)
  var score=number(board.SAMPLE_TEAMS[rank].score) if samples else str(100+entries[rank].leaves)
  app.label(name,Rect2(center+Vector2(-117,83),Vector2(234,49)),36,Style.INK,true,true,true)
  app.label(score,Rect2(center+Vector2(-117,128),Vector2(234,54)),41,Style.INK,true,true,true)
 # All three podiums come from a single naturally proportioned cutout.
 app.draw_set_transform(Vector2(431,1149),0,Vector2(1,0.08))
 for r in [388,376,363]:app.draw_circle(Vector2.ZERO,r,Color(0.60,0.47,0.30,0.045))
 app.draw_set_transform(Vector2.ZERO,0,Vector2.ONE)
 var region=Rect2(55,70,1405,540)
 app.skin(PODIUM_ART,region,board.fit(region.size,Rect2(40,855,783,310)))
 Style.garden_detail(app,8,Vector2(749,1155),111)
 var caption="Example world rankings" if samples else "Finish a room to start your podium." if entries.is_empty() else "100 points per room + 1 per leaf"
 app.label(caption,Rect2(60,1186,743,40),25,Style.TEXT_MUTED,false,true,true)
func climb():
 var rect=Style.pressed_clay(app,CLIMB,1,48,Style.arrival(app,24,0.04,entry_age()))
 portrait(0,rect.position+Vector2(107,rect.size.y/2),64)
 app.label("Your climb",Rect2(rect.position+Vector2(199,32),Vector2(350,50)),38,Style.INK,true,false,true)
 app.label(number(points())+" pts",Rect2(rect.position+Vector2(199,88),Vector2(335,77)),55,Style.INK,true,false,true)
 app.label("Room records",Rect2(rect.end+Vector2(-272,-103),Vector2(199,60)),26,Style.INK,true,true,true)
 Style.chevron(app,rect.end+Vector2(-43,-73),14)
 if app.preview_room>=0:
  app.label("Preview runs",Rect2(rect.position+Vector2(199,167),Vector2(335,30)),20,Style.TEXT_MUTED,true,false,true)
func garden_rank():
 var rect=Rect2(24,1490,815,158);var rank=board.rank_for(points())
 Style.clay_surface(app,rect,0,40)
 Style.garden_detail(app,6,Vector2(91,1542),65)
 app.label("Garden rank",Rect2(146,1502,610,34),24,Style.TEXT_MUTED,false,false,true)
 app.label(rank[0][1],Rect2(146,1537,610,48),37,Style.INK,true,false,true)
 var track=Rect2(62,1592,739,17)
 Style.recess(app,track,8)
 var percent=1.0 if rank[1]==null else clampf(float(points()-rank[0][0])/float(rank[1][0]-rank[0][0]),0,1)
 if percent>0:Style.clay_surface(app,Rect2(track.position,Vector2(maxf(17,track.size.x*percent),17)),4,7)
 app.label("Garden complete" if rank[1]==null else "%d to %s"%[rank[1][0]-points(),rank[1][1]],Rect2(62,1613,739,30),23,Style.TEXT_MUTED)
func records():
 Style.action(app,RECORDS_BACK,"Back to podium","cream","","",false)
 Style.clay_surface(app,Rect2(40,556,783,160),1,38)
 app.label(number(points())+" POINTS",Rect2(65,573,733,65),47,Style.INK,true,true,true)
 app.label("%d rooms home  ·  %d stars"%[board.earned_rooms().size(),board.star_total()],Rect2(65,650,733,43),28,Style.MUTED,true,true,true)
 Style.garden_title(app,"Room records",Rect2(41,735,387,65),35)
 var entries=board.room_entries()
 for i in range(mini(board.PAGE_SIZE,entries.size()-board.page*board.PAGE_SIZE)):
  var entry=entries[board.page*board.PAGE_SIZE+i]
  var rect=Style.pressed_clay(app,board.row_rect(i),0,29,Style.arrival(app,18,0.018*i,entry_age()))
  app.collection_ui.thumb(entry.index,Rect2(rect.position+Vector2(14,10),Vector2(91,90)))
  app.label("%02d · %s"%[entry.index+1,app.Rooms.NAMES[entry.index]],Rect2(rect.position+Vector2(125,11),Vector2(540,44)),28,Style.INK,true)
  var text="Start your first adventure" if not entry.earned else "%d / 3 leaves"%entry.leaves
  if entry.passes>=0:text+="  ·  %d passes"%entry.passes
  if entry.seconds>=0:text+="  ·  "+board.format_time(entry.seconds)+" co-op"
  app.label(text,Rect2(rect.position+Vector2(125,65),Vector2(570,32)),23,Style.MUTED)
  Style.chevron(app,rect.position+Vector2(749,57),13)
 if board.page_count()>1:
  app.boutique.page_arrow(Rect2(40,1440,120,80),-1,board.page>0)
  app.boutique.page_arrow(Rect2(703,1440,120,80),1,board.page<board.page_count()-1)
  app.label("%d / %d"%[board.page+1,board.page_count()],Rect2(210,1455,443,50),30,Style.INK,true,true)
 app.label("Your own runs, ordered by leaves and fewest passes.",Rect2(40,1550,783,45),25,Style.MUTED,false,true,true)
func unavailable():
 Style.clay_surface(app,Rect2(24,462,815,970),0,51)
 var inset=Rect2(51,492,761,299)
 Style.garden_scene(app,0,inset,34)
 Style.garden_icon(app,"trophy",Vector2(431,626+Style.arrival(app,34,0.04,entry_age())),235)
 Style.garden_detail(app,8,Vector2(771,770),117)
 app.label("World rankings",Rect2(60,823,743,74),52,Style.INK,true,true,true)
 app.label("Global rankings aren't connected yet.",Rect2(60,909,743,82),32,Style.TEXT_MUTED,false,true,true)
 if app.services.games!=null:
  Style.action(app,Rect2(100,1030,663,110),"Open Google Play rankings","mint")
 Style.action(app,Rect2(100,1170,663,110),"Preview the podium","gold")
 app.label("Sample scores",Rect2(70,1307,723,60),26,Style.TEXT_MUTED,false,true,true)
