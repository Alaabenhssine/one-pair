extends Node
## Short AdMob interstitial between rooms ("ad break").
##
## Flow: a room is cleared -> the player taps NEXT (or the auto-advance fires)
## -> if an ad is ready and allowed, it plays full screen -> when it is closed
## (or fails) the next room starts. If anything is missing the game simply
## continues, so the game never gets stuck behind an ad.
##
## Ads are skipped when: [ads] enabled=false in services.cfg, the player has the
## Quiet Garden (No Ads) subscription, it's online co-op, tests/captures, the
## first few rooms (first_after_rooms), or the last ad was too recent.
##
## This talks to the Poing Studios "AdMob" Godot plugin (res://addons/admob).
## Its classes are looked up by name at runtime, so this script still parses
## and runs when the plugin is not installed (it just never shows ads).
## For a ~5 second ad: in the AdMob console create an Interstitial ad unit
## and allow only Video; video interstitials can be skipped after 5 seconds.

const GOOGLE_TEST_INTERSTITIAL="ca-app-pub-3940256099942544/1033173712"

var app
var interstitial=null      # InterstitialAd from the plugin
var loading=false
var showing=false
var initialized=false
var rooms_since_ad=0
var last_ad_time=-INF
var pending_continue:Callable=Callable()
var retry_left=0.0
var classes:Dictionary={}

func config()->ConfigFile:
	return app.services.config

func setting(key:String,default_value):
	return config().get_value("ads",key,default_value)

# Google UMP consent states (ConsentInformation.ConsentStatus)
const CONSENT_NOT_REQUIRED=1
const CONSENT_REQUIRED=2
const CONSENT_OBTAINED=3
const PRIVACY_OPTIONS_REQUIRED=2

func _ready():
	for entry in ProjectSettings.get_global_class_list():classes[entry["class"]]=entry["path"]
	if test_panel_enabled():
		panel=preload("res://scripts/ad_test_panel.gd").new();panel.ads=self;add_child(panel)
	if not available():
		log_ad(skip_reason())
		return
	log_ad("plugin found: %s" % ("yes" if Engine.has_singleton("PoingGodotAdMob") else "NO"))
	request_consent()

func test_panel_enabled()->bool:
	return app!=null and app.services!=null and bool(setting("show_status",false)) and bool(setting("use_test_ads",true))

## Google requires asking players in the EEA/UK (and some US states) for
## consent before ads load. UMP decides where the form is needed; it is set up
## in the AdMob console under Privacy & messaging.
func request_consent():
	if not classes.has("UserMessagingPlatform") or not classes.has("ConsentRequestParameters"):
		start_ads();return
	var params=plugin_class("ConsentRequestParameters").new()
	log_ad("checking consent")
	consent_wait=ANSWER_TIMEOUT
	consent().update(params,_on_consent_updated,_on_consent_error)

## If the consent check itself fails (no network, no message set up yet in the
## AdMob console) ads may still be requested unless consent is known to be needed.
func _on_consent_error(error):
	consent_wait=0.0
	log_ad("consent check failed: %s" % [error.message if error and "message" in error else error])
	_start_without_form()

## No form could be shown. Real builds never request ads while consent is known
## to be required. Test builds (Google's test ads, test App ID) go on, because
## the test App ID has no consent form and would otherwise block every test.
func _start_without_form():
	if consent().get_consent_status()!=CONSENT_REQUIRED:start_ads()
	elif test_panel_enabled():
		log_ad("consent required but no form: continuing, test build only")
		start_ads()
	else:log_ad("consent required, no ads")

func consent():
	return plugin_class("UserMessagingPlatform").consent_information

func _on_consent_updated():
	consent_wait=0.0
	if consent().get_consent_status()==CONSENT_REQUIRED and consent().get_is_consent_form_available():
		plugin_class("UserMessagingPlatform").load_consent_form(
			func(form):form.show(func(_error):_on_consent_finished()),
			func(_error):_on_consent_finished())
	else:_on_consent_finished()

func _on_consent_finished():
	var status=consent().get_consent_status()
	log_ad("consent status %d" % status)
	if status in [CONSENT_NOT_REQUIRED,CONSENT_OBTAINED]:start_ads()
	else:_start_without_form()

func start_ads():
	if initialized:return
	initialized=true
	log_ad("starting AdMob")
	init_wait=ANSWER_TIMEOUT
	if classes.has("OnInitializationCompleteListener"):
		var listener=plugin_class("OnInitializationCompleteListener").new()
		listener.on_initialization_complete=_on_ads_ready
		plugin_class("MobileAds").initialize(listener)
	else:
		plugin_class("MobileAds").initialize()
		load_ad()

## Settings > Privacy must let the player change their ad choices when UMP says so.
func privacy_options_required()->bool:
	return available() and classes.has("UserMessagingPlatform") and consent().get_privacy_options_requirement_status()==PRIVACY_OPTIONS_REQUIRED

func show_privacy_options():
	plugin_class("UserMessagingPlatform").show_privacy_options_form(func(_error):_on_consent_finished())

## The plugin is installed, we're on a phone and ads are switched on.
func available()->bool:
	if app==null or app.services==null:return false
	if app.test_mode or app.capture_mode or app.demo_mode:return false
	if not bool(setting("enabled",false)):return false
	if OS.get_name() not in ["Android","iOS"]:return false
	for name in ["MobileAds","InterstitialAdLoader","InterstitialAdLoadCallback","FullScreenContentCallback","AdRequest"]:
		if not classes.has(name):return false
	return true

func plugin_class(name:String):
	return load(classes[name])

func unit_id()->String:
	if bool(setting("use_test_ads",true)):return GOOGLE_TEST_INTERSTITIAL
	return str(setting("android_interstitial_id",""))

func load_ad():
	if loading or interstitial!=null or not initialized or unit_id().is_empty():return
	if not classes.has("InterstitialAdLoader"):return
	loading=true
	log_ad("loading ad %s" % unit_id())
	var callback=plugin_class("InterstitialAdLoadCallback").new()
	callback.on_ad_loaded=_on_loaded
	callback.on_ad_failed_to_load=_on_failed_to_load
	plugin_class("InterstitialAdLoader").new().load(unit_id(),plugin_class("AdRequest").new(),callback)

func _on_loaded(ad):
	loading=false
	interstitial=ad
	log_ad("ad loaded")
	var content=plugin_class("FullScreenContentCallback").new()
	content.on_ad_showed_full_screen_content=_on_showed
	content.on_ad_dismissed_full_screen_content=_on_closed
	content.on_ad_failed_to_show_full_screen_content=_on_failed_to_show
	interstitial.full_screen_content_callback=content
	if show_when_loaded:test_show()

func _on_showed():
	log_ad("ad is on screen")

func _on_failed_to_show(error):
	log_ad("ad failed to show: %s" % [error.message if error and "message" in error else error])
	_on_closed()

## SHOW TEST AD button (test builds only): no levels or cooldown needed.
func test_show():
	if not test_panel_enabled() or showing:return
	show_when_loaded=false
	if interstitial!=null:
		showing=true
		pending_continue=Callable()
		log_ad("showing ad (button)")
		interstitial.show()
		return
	if not available():log_ad(skip_reason());return
	show_when_loaded=true
	if loading:log_ad("ad still loading, it will open when ready")
	elif not initialized:request_consent()
	else:retry_left=0.0;load_ad()

func _on_failed_to_load(error):
	log_ad("ad failed to load: %s" % [error.message if error and "message" in error else error])
	loading=false
	retry_left=30.0   # try again later, quietly

func _process(delta:float):
	# Never wait forever for an answer from Google.
	if consent_wait>0.0:
		consent_wait-=delta
		if consent_wait<=0.0:
			log_ad("no answer from the consent check")
			_start_without_form()
	if init_wait>0.0:
		init_wait-=delta
		if init_wait<=0.0:
			log_ad("AdMob start is slow, loading anyway")
			load_ad()
	if retry_left>0.0:
		retry_left-=delta
		if retry_left<=0.0:load_ad()

## Should a break play before the next room?
func due()->bool:
	return skip_reason().is_empty()

## Why no ad plays right now ("" = an ad is due).
func skip_reason()->String:
	if app==null or app.services==null:return "game services not ready"
	if not bool(setting("enabled",false)):return "ads are off in services.cfg"
	if not initialized:
		if OS.get_name() not in ["Android","iOS"]:return "not on a phone"
		if not classes.has("MobileAds"):return "AdMob plugin missing from the build"
		return "AdMob not started yet (%s)" % last_event
	if showing:return "an ad is already showing"
	if interstitial==null:return ("ad still loading" if loading else "no ad loaded (%s)" % last_event)
	if not app.services.ads_allowed():return "No Ads is active"
	if app.coop and app.coop.active and app.screen!="coop_clear":return "online co-op room in progress"
	if app.progress.completed.size()<int(setting("first_after_rooms",2)):return "first rooms are ad-free"
	if rooms_since_ad+1<int(setting("every_rooms",1)):return "not this room"
	var now=Time.get_ticks_msec()/1000.0
	if now-last_ad_time<float(setting("min_seconds_between",45)):return "last ad was under %d s ago" % int(setting("min_seconds_between",45))
	return ""

## Test builds ([ads] show_status=true) say on screen why an ad did not play.
func report(text:String):
	log_ad(text)
	last_report=text

## Call when a room is finished and the player moves on. `then` always runs:
## right away if no ad plays, otherwise when the ad is closed.
func room_finished(then:Callable):
	var reason=skip_reason()
	if not reason.is_empty():
		report("skipped, "+reason)
		rooms_since_ad+=1
		then.call()
		return
	if interstitial.has_method("can_show_ad") and not interstitial.can_show_ad():
		drop_ad();load_ad()
		rooms_since_ad+=1
		then.call()
		return
	showing=true
	pending_continue=then
	rooms_since_ad=0
	last_ad_time=Time.get_ticks_msec()/1000.0
	report("showing ad")
	interstitial.show()

func _on_closed():
	showing=false
	drop_ad()
	load_ad()
	var then=pending_continue
	pending_continue=Callable()
	# Resume on the next frame: the ad SDK calls back from its own thread.
	if then.is_valid():then.call_deferred()

func _on_ads_ready(_status):
	init_wait=0.0
	log_ad("AdMob ready")
	load_ad()

const ANSWER_TIMEOUT=10.0
var consent_wait=0.0
var init_wait=0.0
var show_when_loaded=false
var panel
var history:Array=[]
var last_event="waiting"
var last_report=""
func log_ad(text:String):
	last_event=text
	history.append(text)
	if history.size()>6:history.pop_front()
	if panel:panel.refresh()
	print("ONEPAIR_ADS: ",text)
	if app and app.is_inside_tree():app.queue_redraw()

func drop_ad():
	if interstitial!=null and interstitial.has_method("destroy"):interstitial.destroy()
	interstitial=null

func _exit_tree():
	drop_ad()
