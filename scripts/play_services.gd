extends Node
## Real store and leaderboard adapters. Unconfigured services never simulate sales.
signal changed
const Catalog=preload("res://scripts/commerce_catalog.gd")
var app
var config=ConfigFile.new()
var billing
var games
var prices={}
var offers={}
var state="unavailable"
var message="Purchases open with the Google Play release. Prices shown are previews."
var verify_queue=[]
var verifying={}
var requests:HTTPRequest
var no_ads_until=0.0
var no_ads_remaining=0.0
var pending_board=false
var pending_purchase=""
var purchase_deadline=0.0
var authenticated=false
var last_score=-1
func _ready():
 config.load("res://services.cfg")
 requests=HTTPRequest.new();requests.timeout=30.0;requests.body_size_limit=16384;add_child(requests)
 requests.request_completed.connect(_verified)
 if not app.test_mode:connect_services()
func notify(text:String=""):
 if not text.is_empty():message=text
 changed.emit()
 if app:app.queue_redraw()
func store_configured()->bool:
 return bool(config.get_value("store","enabled",false)) and str(config.get_value("store","verification_url","")).begins_with("https://")
func connect_services():
 if store_configured() and Engine.has_singleton("GodotGooglePlayBilling"):
  billing=load("res://addons/GodotGooglePlayBilling/BillingClient.gd").new();add_child(billing)
  billing.connected.connect(_connected)
  billing.disconnected.connect(func():state="unavailable";notify("Store disconnected. Your earned items are still available."))
  billing.connect_error.connect(func(_code,_detail):state="unavailable";notify("Google Play is unavailable. Please try again later."))
  billing.query_product_details_response.connect(_products)
  billing.query_purchases_response.connect(_purchases)
  billing.on_purchase_updated.connect(_purchases)
  state="connecting";billing.start_connection()
 if bool(config.get_value("games","enabled",false)) and not str(config.get_value("games","leaderboard_id","")).is_empty() and Engine.has_singleton("GodotPlayGameServices"):
  games=Engine.get_singleton("GodotPlayGameServices")
  games.userAuthenticated.connect(_authenticated)
  games.scoreSubmitted.connect(_score_submitted)
  games.initialize()
func _connected():
 state="ready"
 var ids=PackedStringArray()
 for id in Catalog.products():
  if id!=Catalog.SUBSCRIPTION:ids.append(id)
 billing.query_product_details(ids,0)
 if bool(config.get_value("ads","enabled",false)):billing.query_product_details(PackedStringArray([Catalog.SUBSCRIPTION]),1)
 restore(false)
 notify("Choose a look. Purchases are confirmed by Google Play.")
func _products(result:Dictionary):
 if int(result.get("response_code",-1))!=0:notify("Prices could not load. Please try again later.");return
 for detail in result.get("product_details",[]):
  var id=str(detail.get("product_id",""))
  if not Catalog.products().has(id):continue
  if id==Catalog.SUBSCRIPTION:
   for offer in detail.get("subscription_offer_details",[]) if detail.get("subscription_offer_details")!=null else []:
    if str(offer.get("base_plan_id",""))!=str(config.get_value("store","subscription_base_plan","monthly")) or offer.get("offer_id")!=null:continue
    var phases=offer.get("pricing_phases",[])
    # One regular monthly price; introductory offers require their own disclosure UI.
    if phases.size()!=1 or phases[0].get("billing_period","")!="P1M" or int(phases[0].get("recurrence_mode",0))!=1:continue
    prices[id]=str(phases[0].get("formatted_price",""));offers[id]={"base_plan_id":offer.base_plan_id}
  else:
   for offer in detail.get("one_time_purchase_offer_details_list",[]) if detail.get("one_time_purchase_offer_details_list")!=null else []:
    if offer.get("offer_id")!=null or offer.get("rental_details")!=null:continue
    prices[id]=str(offer.get("formatted_price",""));offers[id]={"purchase_option_id":str(offer.get("purchase_option_id",""))};break
 notify()
func can_buy(id:String)->bool:
 if not Catalog.products().has(id):return false
 if id==Catalog.SUBSCRIPTION:
  if no_ads_remaining>0:return false
 else:
  var all_owned=true
  for item in Catalog.products()[id].items:
   if not item in app.progress.collection.owned:all_owned=false
  if all_owned:return false
 return state=="ready" and pending_purchase.is_empty() and prices.has(id) and not str(prices[id]).is_empty() and offers.has(id) and (id!=Catalog.SUBSCRIPTION or bool(config.get_value("ads","enabled",false)))
func buy(id:String):
 if not can_buy(id):notify("Purchases are unavailable here right now. Restore purchases can check an existing purchase.");return
 pending_purchase=id;purchase_deadline=Time.get_ticks_msec()/1000.0+120
 var result=billing.purchase_subscription(id,offers[id].base_plan_id) if id==Catalog.SUBSCRIPTION else billing.purchase(id,offers[id].get("purchase_option_id",""))
 if int(result.get("response_code",-1))!=0:
  pending_purchase="";notify("Google Play could not start the purchase. Please try again.")
 else:notify("Confirm in Google Play to continue.")
func restore(show_message:bool=true):
 if billing==null or not billing.is_ready():notify("Restore purchases will be available when the Google Play shop opens.");return
 billing.query_purchases(0);billing.query_purchases(1)
 if show_message:notify("Checking your Google Play purchases…")
func _purchases(result:Dictionary):
 pending_purchase=""
 if int(result.get("response_code",-1))!=0:
  notify("Purchase cancelled." if int(result.get("response_code",-1))==1 else "Google Play could not complete the request. Please try again.");return
 for purchase in result.get("purchases",[]):
  if int(purchase.get("purchase_state",0))==2:notify("Payment is pending. Your items unlock after Google Play confirms it.");continue
  if int(purchase.get("purchase_state",0))!=1 or purchase.get("is_suspended",false):continue
  var token=str(purchase.get("purchase_token",""))
  if token.is_empty() or token.length()>4096:continue
  for id in purchase.get("product_ids",[]):
   if Catalog.products().has(id):
    var task={"product_id":id,"purchase_token":token}
    if task!=verifying and not task in verify_queue:verify_queue.append(task)
 _next_verification()
func _next_verification():
 if not verifying.is_empty() or verify_queue.is_empty():return
 if not store_configured():verify_queue.clear();notify("Purchase verification is not available yet.");return
 verifying=verify_queue.pop_front()
 var error=requests.request(str(config.get_value("store","verification_url","")),PackedStringArray(["Content-Type: application/json"]),HTTPClient.METHOD_POST,JSON.stringify(verifying))
 if error!=OK:verifying={};notify("Could not verify your purchase. Use Restore purchases to retry.")
func _verified(result:int,code:int,_headers:PackedStringArray,body:PackedByteArray):
 var task=verifying;verifying={}
 var response=JSON.parse_string(body.get_string_from_utf8())
 if result!=HTTPRequest.RESULT_SUCCESS or code!=200 or not response is Dictionary or not apply_entitlement(response,str(task.get("product_id","")),str(task.get("purchase_token",""))):
  notify("Purchase could not be confirmed. Use Restore purchases to retry.")
 else:notify("Purchase restored." if response.get("active",false)==false else "Your purchase is ready. Thank you!")
 _next_verification()
func apply_entitlement(response:Dictionary,expected:String,token:String="")->bool:
 if not Catalog.products().has(expected) or response.get("product_id","")!=expected or not response.get("verified",false):return false
 if expected==Catalog.SUBSCRIPTION:
  no_ads_until=float(response.get("expires_at",0)) if response.get("active",false) else 0.0
  no_ads_remaining=maxf(0,minf(no_ads_until-Time.get_unix_time_from_system(),86400.0))
 else:
  var allowed=Catalog.products()[expected].items
  if response.get("active",false) and response.get("items",[])!=allowed:return false
  app.Collection.store_grant(app.progress.collection,expected,allowed if response.get("active",false) else [])
  app.apply_cosmetics()
  app.save_progress()
 return true
func ads_allowed()->bool:
 return bool(config.get_value("ads","enabled",false)) and no_ads_remaining<=0
func _process(delta:float):
 no_ads_remaining=maxf(0,no_ads_remaining-delta)
 if not pending_purchase.is_empty() and Time.get_ticks_msec()/1000.0>purchase_deadline:pending_purchase="";notify("Check your purchase status with Restore purchases.")
func _notification(what:int):
 if what==NOTIFICATION_APPLICATION_RESUMED and is_instance_valid(billing):restore(false)
func manage_subscription():
 if billing:billing.open_subscriptions_page(Catalog.SUBSCRIPTION)
 else:notify("Subscription management becomes available when the shop opens.")
func show_leaderboard():
 if games==null:notify("Global rankings are coming with the Google Play release. Your journey is saved here.");return
 pending_board=true
 if authenticated:_authenticated(true)
 else:games.signIn()
func _authenticated(ok:bool):
 authenticated=ok
 if not ok:pending_board=false;notify("Sign-in cancelled. You can keep playing without an account.");return
 submit_journey()
 if pending_board:pending_board=false;games.showLeaderboard(str(config.get_value("games","leaderboard_id","")))
func journey_score()->int:
 if app.preview_room>=0:return 0
 var leaves=0
 for i in app.progress.completed:leaves+=clampi(int(app.progress.collection.leaf_bests.get(app.Collection.story(i).code,0)),0,3)
 return app.progress.completed.size()*100+leaves
func submit_journey():
 if app.test_mode or app.preview_room>=0 or not authenticated or games==null:return
 var score=journey_score()
 if score>last_score:games.submitScore(str(config.get_value("games","leaderboard_id","")),score);last_score=score
func _score_submitted(ok:bool,_id:String):
 if not ok:last_score=-1
 notify("Your journey is on the leaderboard." if ok else "Score could not sync. It is saved on this phone.")
func _exit_tree():
 if billing:billing.end_connection()
