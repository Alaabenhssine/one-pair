extends SceneTree
## Review card timing and AdMob break flow. Run:
## godot --headless --path . --script res://tests/review_ads_suite.gd
const Review=preload("res://scripts/review_prompt.gd")
const DAY=86400.0
var app
var count=0
var failed=[]

class FakeAd:
	var shown=0
	var destroyed=false
	func can_show_ad()->bool:return true
	func show():shown+=1
	func destroy():destroyed=true

func _initialize(): call_deferred("run")
func check(ok: bool, message: String):
	count+=1
	if not ok: failed.append(message)
	print("PASS: " if ok else "FAIL: ",message)
func frames(n: int):
	for i in range(n): await process_frame
func ids()->Array:
	return app.hitboxes.map(func(h):return h.id)

func run():
	app=load("res://main.tscn").instantiate();root.add_child(app);app.test_mode=true
	await frames(2)
	app.save_path="user://test-review-ads.json"
	app.progress.completed=[];app.progress.review_done=false;app.progress.review_last_ask=0.0
	app.test_mode=false   # the card is disabled in test mode; saves go to the scratch file above
	var now=Time.get_unix_time_from_system()

	app.progress.completed=[0,1]
	check(not Review.should_show(app),"No review card before 3 cleared rooms")
	app.progress.completed=[0,1,2]
	check(Review.should_show(app),"Review card offered after 3 rooms when never asked")
	app.progress.review_last_ask=now-4.9*DAY
	check(not Review.should_show(app),"Not asked again within 5 days")
	app.progress.review_last_ask=now-5.1*DAY
	check(Review.should_show(app),"Asked again once 5 days have passed")
	app.progress.review_done=true
	check(not Review.should_show(app),"Never asked again after rating or 'Don't ask again'")
	app.progress.review_done=false

	# Real clear-screen flow
	app.start_room(3)
	await frames(2)
	app.complete_room()
	check(app.screen=="clear" and app.review_pending,"Clearing a room queues the review card")
	check(not app.review_open,"Card waits for the celebration before appearing")
	app.screen_age=Review.APPEAR_AFTER+0.01
	app._process(0.016)
	check(app.review_open,"Card opens on the clear screen")
	check(abs(float(app.progress.review_last_ask)-now)<60,"Opening the card records the time it was asked")
	check(app.clear_auto_left==0.0,"Auto-advance is paused under the card")
	var hit_ids=ids()
	check(hit_ids.all(func(id):return id.begins_with("review_")) and "review_rate" in hit_ids and "review_later" in hit_ids,"Only the card's buttons are tappable while it is open")
	app.action("next")
	check(app.screen=="clear","Buttons under the card do nothing while it is open")
	app.action("review_later")
	check(not app.review_open and "next" in ids(),"'Maybe later' closes the card and restores the clear buttons")
	check(not Review.should_show(app),"After 'Maybe later' it waits another 5 days")

	app.review_open=true;app.configure_buttons()
	app.back()
	check(not app.review_open,"Android back button closes the card")
	app.review_open=true;app.configure_buttons()
	app.action("review_never")
	check(not app.review_open and app.progress.review_done,"'Don't ask again' stops the card permanently")

	# Ad breaks: without the plugin the game just continues
	var ads=app.ad_breaks
	check(ads!=null and not ads.available(),"On desktop ad breaks stay off (ads play only on phones)")
	var found=true
	for name in ["MobileAds","InterstitialAdLoader","InterstitialAdLoadCallback","FullScreenContentCallback","AdRequest","UserMessagingPlatform","ConsentRequestParameters"]:
		if not ads.classes.has(name) or load(ads.classes[name])==null:found=false
	check(found,"The installed AdMob plugin provides every class the ad code uses")
	var loader=load(ads.classes["InterstitialAdLoader"])
	check(loader.new().has_method("load") and load(ads.classes["InterstitialAdLoadCallback"]).new().get("on_ad_loaded") is Callable,"Plugin loader and callback match the calls in ad_breaks.gd")
	app.action("next")
	await frames(2)
	check(app.screen=="play" and app.level==4,"NEXT goes straight to the next room when no ad is available")

	# Simulated loaded ad
	app.services.config.set_value("ads","enabled",true)
	app.progress.completed=[0,1,2,3,4]
	var fake=FakeAd.new()
	ads.initialized=true;ads.interstitial=fake;ads.last_ad_time=-INF;ads.rooms_since_ad=0
	app.complete_room()
	app.review_open=false;app.configure_buttons()
	app.action("next")
	check(fake.shown==1 and ads.showing and app.screen=="clear","NEXT shows the loaded ad first and holds the next room")
	app.action("next")
	check(fake.shown==1,"Tapping again while the ad plays does nothing")
	ads._on_closed()
	await frames(2)
	check(app.screen=="play" and app.level==5 and fake.destroyed and not ads.showing,"Closing the ad starts the next room and frees the ad")

	var fake2=FakeAd.new();ads.interstitial=fake2
	check(not ads.due(),"Cooldown: no second ad within min_seconds_between")
	ads.last_ad_time=-INF
	app.services.no_ads_remaining=3600.0
	check(not ads.due(),"Quiet Garden (No Ads) subscribers never see ad breaks")
	app.services.no_ads_remaining=0.0
	check(ads.due(),"Ad is due again after the cooldown")
	app.progress.completed=[0]
	check(not ads.due(),"No ads during the first rooms")
	app.progress.completed=[0,1,2,3,4]
	app.services.config.set_value("ads","enabled",false)
	check(not ads.due(),"services.cfg [ads] enabled=false turns ad breaks off")
	ads.interstitial=null

	# Online co-op: the break plays when the player taps Ready on the result screen
	app.services.config.set_value("ads","enabled",true)
	var net=app.coop
	net.active=true;net.slot=0;net.players=[{"ready":false,"connected":true,"character":0},{"ready":false,"connected":true,"character":1}]
	app.set_screen("coop_clear")
	var fake3=FakeAd.new()
	ads.interstitial=fake3;ads.last_ad_time=-INF;ads.showing=false;ads.rooms_since_ad=0
	check(ads.due(),"An ad is allowed on the online co-op result screen")
	net.last_heard=0.0
	app.coop_ui.action("online_ready")
	check(fake3.shown==1 and ads.showing,"Co-op Ready plays the ad first")
	app.coop_ui.action("online_ready")
	check(fake3.shown==1,"Tapping Ready again during the ad does nothing")
	ads._on_closed()
	await frames(2)
	check(not ads.showing and net.last_heard>0.0,"After the ad the player is readied and the connection timer is reset")
	app.set_screen("play")
	check(not ads.due(),"No ads in the middle of an online co-op room")
	net.active=false;net.slot=-1;net.players=[]

	# Test panel button and consent rules
	var fake4=FakeAd.new()
	ads.interstitial=fake4;ads.showing=false
	ads.test_show()
	check(fake4.shown==0,"SHOW TEST AD does nothing in normal builds")
	app.services.config.set_value("ads","show_status",true)
	ads.test_show()
	check(fake4.shown==1 and ads.showing,"SHOW TEST AD opens the loaded ad right away in test builds")
	ads._on_closed()
	check(not ads.showing and fake4.destroyed,"Closing the button's ad frees it")
	app.services.config.set_value("ads","use_test_ads",false)
	check(not ads.test_panel_enabled(),"The test panel can never appear with live ads")
	app.services.config.set_value("ads","use_test_ads",true)
	app.services.config.set_value("ads","show_status",false)
	ads.interstitial=null
	app.services.config.set_value("ads","enabled",false)

	app.test_mode=true
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://test-review-ads.json"))
	print("%d checks, %d failed" % [count,failed.size()])
	for f in failed:print("FAILED: ",f)
	quit(1 if failed.size()>0 else 0)
