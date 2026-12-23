extends SceneTree
## Shop 0.26.0: new looks, coin packs (consumables), numeric room codes.
var app
var passed=0
var failed=0
func _initialize():call_deferred("run")
func frames(n):
	for i in range(n):await physics_frame
func check(ok:bool,name:String):
	if ok:passed+=1
	else:failed+=1;print("FAIL ",name)
func run():
	app=load("res://main.tscn").instantiate();root.add_child(app);app.test_mode=true;app.set_process_input(false)
	await frames(3)
	var Data=app.Collection;var Catalog=preload("res://scripts/commerce_catalog.gd")
	app.progress.collection=Data.defaults()
	var c=app.progress.collection

	# Looks are sold for real money only: the shop never spends coins.
	c.tokens=5000
	app.boutique.selected="midnight";app.set_screen("item");await frames(2)
	app.boutique.action("shop_tokens")
	check(not "midnight" in c.owned and int(c.tokens)==5000,"An unowned look is never bought with coins")
	check(not app.services.can_buy("onepair_midnight"),"Without Google Play the money purchase is unavailable")
	c.owned.append("rainbow");app.boutique.selected="rainbow";app.boutique.action("shop_tokens")
	check(c.equipped.trail=="rainbow" and int(c.tokens)==5000,"Owned looks equip for free")
	check(Data.rarity("midnight")=="epic" and Data.rarity("rainbow")=="legendary" and Data.rarity("classic")=="starter","Rarity follows price")
	check(not Catalog.products().values().any(func(p):return p.type=="consumable"),"There are no coin packs for sale")
	for id in Data.ITEMS:
		if Data.ITEMS[id].price>0:check(not Catalog.suggested(Catalog.product_for(id)).is_empty(),"%s has a suggested price"%id)
	for id in Catalog.BUNDLES:
		for item in Catalog.BUNDLES[id].items:check(Data.ITEMS.has(item),"Pack %s contains a real look %s"%[id,item])

	# Dyed boots and trails render from existing art and are purely visual.
	var dye=app.BootDyes.texture(app.atlas,"ocean")
	check(dye!=null and app.BootDyes.region("ocean",1).size.x>20,"Dyed boots are built from the classic pair")
	app.start_room(0);await frames(5)
	app.world.trails.set_styles(["sparkle","hearts"])
	app.actors[0].velocity=Vector2(120,0);app.world.trails.update(app.actors,0.1,false,1.0)
	check(app.world.trails.particles.size()>0,"Moving friends leave their trail")
	app.world.trails.update(app.actors,0.1,true,1.0)
	check(app.world.trails.particles.is_empty(),"Reduced motion removes trails")
	var TrailArt=preload("res://scripts/shop_trail_art.gd")
	var equipped_before=c.equipped.trail
	for id in app.world.trails.KINDS:
		var sample=TrailArt.make_still(id)
		check(not sample.particles.is_empty() and sample.particles.all(func(p):return p.kind==id),"Shop sample uses the in-room "+id+" particles")
	app.set_screen("wardrobe");app.action("shop_item_hearts")
	check(app.hit(Vector2(431,1446))=="shop_try","Trail detail offers a playable preview")
	app.action("shop_try");await frames(12)
	app.key_direction=1;await frames(35);app.key_direction=0
	check(app.screen=="control_preview" and app.control_preview.trails.particles.any(func(p):return p.kind=="hearts"),"Trying the heart trail emits the real effect during movement")
	app.action("reset_preview")
	check(app.control_preview.trails.styles==["hearts","hearts"] and c.equipped.trail==equipped_before,"Reset retains the previewed trail and keeps the saved outfit")
	app.back()
	check(app.screen=="item" and app.boutique.selected=="hearts","Leaving practice returns to the trail item")

	# Room codes: seven digits, older OP-XXXX codes still open and migrate.
	var code=Data.story(4).code
	check(code.length()==7 and code.is_valid_int(),"Share codes are numbers only")
	check(Data.decode(Data.pretty(code)).index==4 and Data.decode(code.left(3)+"-"+code.substr(3)).index==4,"Codes work with spaces or dashes")
	var legacy=""
	var value=int(code)
	for shift in [15,10,5,0]:legacy+=Data.ALPHABET[(value>>shift)&31]
	check(Data.decode("OP-"+legacy).code==code,"Old OP-XXXX codes still open the same room")
	var old=Data.defaults();old.leaf_bests={"OP-"+legacy:3};old.saved_codes=["OP-"+legacy];old.claims={"trail:OP-"+legacy+":0":true}
	var migrated=Data.clean(old)
	check(migrated.leaf_bests.get(code,0)==3 and migrated.saved_codes==[code] and migrated.claims.has("trail:"+code+":0"),"Saved records move to the numeric codes")
	app.coop_ui.code_input.text="12AB34";app.coop_ui.clean_code(app.coop_ui.code_input.text)
	check(app.coop_ui.code_input.text=="1234","Online room code field keeps digits only")

	# The redesigned shop exposes every tab, the featured pack and the coin packs.
	app.set_screen("wardrobe");await frames(2)
	for tab in app.boutique.TABS:
		app.boutique.action("shop_tab_"+tab);await frames(1)
		check(app.hitboxes.any(func(h):return h.id.begins_with("shop_item_" if tab!="packs" else "shop_pack_")),"Shop tab %s lists items"%tab)
	check(app.hitboxes.any(func(h):return h.id=="shop_pack_onepair_starter_pack"),"Starter pack is tappable on the Packs tab")
	check(app.hitboxes.any(func(h):return h.id=="shop_subscription"),"No-ads banner is tappable")
	app.set_screen("store_packs");await frames(2)
	check(app.hitboxes.filter(func(h):return h.id.begins_with("shop_pack_onepair")).size()==2,"Packs page exposes the visible contents buttons")
	app.boutique.set_scroll(app.boutique.max_scroll())
	check(app.hitboxes.any(func(h):return h.id=="shop_pack_onepair_night_garden"),"Packs page scrolls to its last pack")
	app.boutique.open_pack("onepair_rainbow_trails")
	var bundle=Catalog.BUNDLES[app.boutique.selected_pack]
	check(bundle.items.size()==6 and app.boutique.pack_item(5).end.y<app.boutique.pack_buy_button().position.y,"All six trail pictures fit before the purchase control")
	var pack_id=app.boutique.selected_pack
	app.services.state="ready";app.services.prices[pack_id]="$4.99";app.services.offers[pack_id]={}
	app.services.notify()
	check(app.hit(app.boutique.pack_buy_button().get_center())=="shop_pack_buy","The explicit buy button appears when Google Play prices arrive")
	for id in bundle.items:
		if not id in c.owned:c.owned.append(id)
	app.services.notify()
	check(app.hit(app.boutique.pack_buy_button().get_center())=="","Owning all included items removes the purchase action")
	app.back();check(app.screen=="store_packs","Back from pack contents returns to the full pack list")
	app.set_screen("leaderboard");await frames(2)
	check(app.hitboxes.any(func(h):return h.id=="board_world") and app.hitboxes.any(func(h):return h.id=="board_records"),"Leaderboard keeps its tabs and opens room records from Your Climb")
	app.action("board_records")
	check(app.hitboxes.any(func(h):return h.id.begins_with("board_room_")),"Personal room rows remain reachable behind the podium")
	app.set_screen("subscription");await frames(2)
	check(app.hitboxes.any(func(h):return h.id=="shop_subscribe"),"No-ads page has a subscribe button")
	print("SHOP ",passed," passed, ",failed," failed")
	quit(failed)
