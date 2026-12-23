extends RefCounted
## Google Play catalogue. Real prices always come from Google Play; SUGGESTED
## prices (USD) are shown only in previews and as the Play Console setup guide.
const Data=preload("res://scripts/collection.gd")
const SUBSCRIPTION="onepair_ad_free"
const BUNDLES={
 "onepair_starter_pack":{"name":"Starter pack","tag":"BEST FIRST BUY","blurb":"Ocean boots, a sparkle trail and a petal scarf.","items":["ocean","sparkle","rose-scarf"]},
 "onepair_candy_shop":{"name":"Candy shop","tag":"NEW","blurb":"Sweet boots, hearts and a sugar-pink garden.","items":["bubblegum","cherry","hearts","candy"]},
 "onepair_four_seasons":{"name":"Four seasons","tag":"NEW","blurb":"Blossom, autumn and snow rooms with matching looks.","items":["cherry-blossom","autumn","snowfall","snow","leafy"]},
 "onepair_rainbow_trails":{"name":"Every trail","tag":"SAVE 50%","blurb":"All six trails for both friends to leave behind.","items":["sparkle","leafy","petals","bubbles","hearts","rainbow"]},
 "onepair_orchard_collection":{"name":"Orchard collection","tag":"","blurb":"Honeybee, strawberry, rose petals and peach skies.","items":["honeybee","strawberry","rose-scarf","peach-glow"]},
 "onepair_night_garden":{"name":"Night garden collection","tag":"","blurb":"Moonflowers, bluebells and a forest at dusk.","items":["moonflower","sky-scarf","forest-dusk"]}}
## Every look is bought with real money through Google Play; there are no coin packs.
const PACK_COLORS={"onepair_starter_pack":["ffd45c","f6a531"],"onepair_candy_shop":["ffb3cf","f2789a"],"onepair_four_seasons":["ffc38a","ef8a4c"],"onepair_rainbow_trails":["cdb2ff","8f6be8"],"onepair_orchard_collection":["ffa79a","e8645f"],"onepair_night_garden":["9aa6ff","5b62c9"]}
const SUGGESTED={
 "common":"$0.99","rare":"$1.49","epic":"$1.99","legendary":"$2.99",
 "onepair_starter_pack":"$1.99","onepair_candy_shop":"$3.99","onepair_four_seasons":"$4.99","onepair_rainbow_trails":"$4.99",
 "onepair_orchard_collection":"$3.99","onepair_night_garden":"$3.49",
 "onepair_ad_free":"$2.99"}
static func product_for(item:String)->String:return "onepair_"+item.replace("-","_")
static func suggested(product:String)->String:
 if SUGGESTED.has(product):return SUGGESTED[product]
 for id in Data.ITEMS:
  if product_for(id)==product:return SUGGESTED.get(Data.rarity(id),"")
 return ""
static func products()->Dictionary:
 var result={}
 for id in Data.ITEMS:
  if Data.ITEMS[id].price>0:result[product_for(id)]={"name":Data.ITEMS[id].name,"items":[id],"type":"inapp"}
 for id in BUNDLES:
  result[id]={"name":BUNDLES[id].name,"items":BUNDLES[id].items.duplicate(),"type":"inapp"}
 result[SUBSCRIPTION]={"name":"Quiet garden","items":[],"type":"subs"}
 for id in result:result[id].suggested_price=suggested(id)
 return result
## What a pack's looks would cost one by one, in suggested USD (for the "save" label).
static func bundle_value(id:String)->float:
 var total=0.0
 for item in BUNDLES[id].items:total+=float(suggested(product_for(item)).trim_prefix("$"))
 return total
