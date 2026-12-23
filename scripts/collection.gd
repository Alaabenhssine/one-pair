extends RefCounted
## Offline content identity and cosmetic economy. Codes identify bundled, tested
## rooms; they never deserialize geometry, execute commands, or claim rankings.
const Campaign=preload("res://scripts/temple_rooms.gd")
const DailyRooms=preload("res://scripts/daily_rooms.gd")
const Rooms=preload("res://scripts/levels.gd")
const ALPHABET = "23456789ABCDEFGHJKLMNPQRSTUVWXYZ"
const EPOCH = 1767225600 # 2026-01-01 UTC
const FIRST_DAY = 291 # 2026-10-19
const ITEMS = {
	"classic":{"name":"Classic yellow","type":"boots","price":0},
	"raincloud":{"name":"Raincloud boots","type":"boots","price":120},
	"confetti":{"name":"Confetti boots","type":"boots","price":180},
	"garden":{"name":"Garden party","type":"boots","price":180},
	"bare":{"name":"Just Coral","type":"friend","price":0},
	"scarf":{"name":"Coral's tiny scarf","type":"friend","price":120},
	"meadow":{"name":"Warm meadow","type":"theme","price":0},
	"sea-glass":{"name":"Sea Glass room","type":"theme","price":180},
	"moonlight":{"name":"Moonlight room","type":"theme","price":180},
	"honeybee":{"name":"Honeybee boots","type":"boots","price":240},
	"strawberry":{"name":"Strawberry boots","type":"boots","price":240},
	"moonflower":{"name":"Moonflower boots","type":"boots","price":280},
	"sky-scarf":{"name":"Bluebell scarf","type":"friend","price":160},
	"rose-scarf":{"name":"Rose petal scarf","type":"friend","price":160},
	"peach-glow":{"name":"Peach sunrise","type":"theme","price":220},
	"forest-dusk":{"name":"Forest dusk","type":"theme","price":220},
	# 0.26.0: dyed boots (recoloured from the classic pair), trails and room palettes.
	"bubblegum":{"name":"Bubblegum boots","type":"boots","price":260,"new":true},
	"ocean":{"name":"Ocean boots","type":"boots","price":260,"new":true},
	"lavender":{"name":"Lavender boots","type":"boots","price":300,"new":true},
	"cherry":{"name":"Cherry boots","type":"boots","price":300,"new":true},
	"snow":{"name":"Snowdrop boots","type":"boots","price":360,"new":true},
	"midnight":{"name":"Midnight boots","type":"boots","price":420,"new":true},
	"no-trail":{"name":"No trail","type":"trail","price":0},
	"sparkle":{"name":"Sparkle trail","type":"trail","price":200,"new":true},
	"leafy":{"name":"Falling leaves","type":"trail","price":200,"new":true},
	"petals":{"name":"Petal trail","type":"trail","price":240,"new":true},
	"bubbles":{"name":"Bubble trail","type":"trail","price":240,"new":true},
	"hearts":{"name":"Heart trail","type":"trail","price":320,"new":true},
	"rainbow":{"name":"Rainbow trail","type":"trail","price":480,"new":true},
	"cherry-blossom":{"name":"Cherry blossom","type":"theme","price":300,"new":true},
	"autumn":{"name":"Autumn glow","type":"theme","price":300,"new":true},
	"snowfall":{"name":"Snowfall","type":"theme","price":340,"new":true},
	"candy":{"name":"Candy garden","type":"theme","price":380,"new":true}
}
const BASE_OWNED=["classic","bare","meadow","no-trail"]
const PALETTES={"meadow":0,"sea-glass":1,"moonlight":2,"peach-glow":4,"forest-dusk":5,"cherry-blossom":6,"autumn":7,"snowfall":8,"candy":9}

## Rarity follows the coin price, so shop ribbons stay consistent as items are added.
static func rarity(id: String) -> String:
	var price=int(ITEMS[id].price)
	if price<=0:return "starter"
	if price<220:return "common"
	if price<300:return "rare"
	if price<450:return "epic"
	return "legendary"
const SCARF_COLORS={"scarf":Color.WHITE,"sky-scarf":Color(0.65,0.86,1.0),"rose-scarf":Color(1.0,0.66,0.76)}

static func defaults() -> Dictionary:
	return {"tokens":240,"owned":BASE_OWNED.duplicate(),"earned_owned":BASE_OWNED.duplicate(),"store_grants":{},"equipped":{"boots":"classic","friend":"bare","theme":"meadow","trail":"no-trail"},"claims":{},"daily_bests":{},"code_bests":{},"saved_codes":[],"leaf_bests":{}}

static func clean(raw) -> Dictionary:
	var result=defaults()
	if not raw is Dictionary: return result
	if raw.get("tokens") is float or raw.get("tokens") is int: result.tokens=clampi(int(raw.tokens),0,1000000)
	if raw.get("owned") is Array:
		for id in raw.owned:
			if id is String and ITEMS.has(id) and not id in result.owned: result.owned.append(id)
	result.earned_owned=[]
	for id in raw.get("earned_owned",result.owned) if raw.get("earned_owned",result.owned) is Array else result.owned:
		if id is String and ITEMS.has(id) and not id in result.earned_owned:result.earned_owned.append(id)
	result.store_grants={}
	if raw.get("store_grants") is Dictionary:
		for product in raw.store_grants:
			if product is String and product.begins_with("onepair_") and product.length()<80 and raw.store_grants[product] is Array:
				result.store_grants[product]=[]
				for id in raw.store_grants[product]:
					if id is String and ITEMS.has(id) and not id in result.store_grants[product]:result.store_grants[product].append(id)
	if raw.get("equipped") is Dictionary:
		for slot in result.equipped:
			var id=raw.equipped.get(slot,"")
			if id is String and id in result.owned and ITEMS[id].type==slot: result.equipped[slot]=id
	for field in ["daily_bests","code_bests","leaf_bests"]:
		if raw.get(field) is Dictionary:
			for old_key in raw[field]:
				var value=raw[field][old_key]
				var key=migrate_code(old_key) if field!="daily_bests" else old_key
				if key is String and (value is int or value is float) and value>=0 and value<=(3 if field=="leaf_bests" else 99999):
					if (field=="daily_bests" and valid_date(key)) or (field in ["code_bests","leaf_bests"] and not decode(key).is_empty()): result[field][key]=int(value)
	if raw.get("claims") is Dictionary:
		for key in raw.claims:
			if key is String and key.length()<48 and raw.claims[key]==true:
				var parts=key.split(":")
				if parts.size()==3 and parts[0]=="trail":key="trail:"+migrate_code(parts[1])+":"+parts[2]
				result.claims[key]=true
	if raw.get("saved_codes") is Array:
		for old_code in raw.saved_codes:
			var code=migrate_code(old_code) if old_code is String else ""
			if not decode(code).is_empty() and not code in result.saved_codes and result.saved_codes.size()<256: result.saved_codes.append(code)
	return result

## Old OP-XXXX keys become their seven-digit equivalent; anything else is unchanged.
static func migrate_code(key) -> String:
	if not key is String:return ""
	var found=decode(key)
	return found.code if not found.is_empty() else key

static func today() -> int:
	return maxi(FIRST_DAY,int(floor((Time.get_unix_time_from_system()-EPOCH)/86400.0)))

static func date(day: int) -> String:
	return Time.get_date_string_from_unix_time(EPOCH+day*86400)

static func valid_date(value: String) -> bool:
	if value.length()!=10: return false
	var regex=RegEx.new();regex.compile("^[0-9]{4}-[0-9]{2}-[0-9]{2}$")
	if regex.search(value)==null: return false
	var year=int(value.left(4));var month=int(value.substr(5,2));var day=int(value.substr(8,2))
	if year<2026 or year>2115 or month<1 or month>12 or day<1: return false
	var leap=year%4==0 and (year%100!=0 or year%400==0)
	var days=[31,29 if leap else 28,31,30,31,30,31,31,30,31,30,31]
	if day>days[month-1]: return false
	var parsed=Time.get_unix_time_from_datetime_string(value+"T00:00:00")
	return parsed>=EPOCH and Time.get_date_string_from_unix_time(parsed)==value

static func date_label(day: int, long_form: bool=false) -> String:
	var d=Time.get_datetime_dict_from_unix_time(EPOCH+day*86400)
	var names=["JANUARY","FEBRUARY","MARCH","APRIL","MAY","JUNE","JULY","AUGUST","SEPTEMBER","OCTOBER","NOVEMBER","DECEMBER"]
	return str(d.day)+" "+(names[d.month-1] if long_form else names[d.month-1].left(3))

static func daily(day: int) -> Dictionary:
	day=clampi(day,FIRST_DAY,32751)
	var setup={"index":posmod(day*5+3,8),"variant":-1}
	if day>=DailyRooms.START_DAY: setup=DailyRooms.descriptor(day)
	return {"kind":"daily","index":setup.index,"variant":setup.variant,"date":date(day),"day":day,"code":encode(day+16),"campaign":setup.get("campaign",false)}

static func room_title(context: Dictionary) -> String:
	var names=preload("res://scripts/temple_legacy_rooms.gd").TITLES if context.get("kind","")=="daily" and not context.get("campaign",false) else Rooms.NAMES
	return DailyRooms.title(context.get("variant",-1),names[context.index])

static func story(index: int) -> Dictionary:
	index=clampi(index,0,Rooms.COUNT-1)
	return {"kind":"story","index":index,"code":encode(Campaign.stable_id(index)+1)}

static func checksum(payload: int) -> int:
	var crc=0x1f
	for bit in range(14,-1,-1):
		var feedback=((crc>>4)^ (payload>>bit))&1
		crc=(crc<<1)&31
		if feedback: crc^=5
	return crc

## Room codes are seven digits (numbers only). Older OP-XXXX codes still open.
const CODE_DIGITS=7
static func encode(payload: int) -> String:
	var value=(payload<<5)|checksum(payload)
	return str(value).pad_zeros(CODE_DIGITS)

static func pretty(code: String) -> String:
	return code.left(3)+" "+code.substr(3) if code.length()==CODE_DIGITS else code

static func legacy_value(code: String) -> int:
	if code.begins_with("OP-"): code=code.substr(3)
	elif code.begins_with("OP"): code=code.substr(2)
	if code.length()!=4: return -1
	var value=0
	for c in code:
		var digit=ALPHABET.find(c)
		if digit<0: return -1
		value=(value<<5)|digit
	return value

static func decode(input: String) -> Dictionary:
	var code=input.strip_edges().to_upper().replace(" ","").replace("-","").replace("\n","").replace("\r","")
	var value=-1
	if code.length()==CODE_DIGITS and code.is_valid_int() and not code.begins_with("+"):value=int(code)
	elif code.begins_with("OP"):value=legacy_value(input.strip_edges().to_upper().replace(" ",""))
	if value<0 or value>=(1<<20): return {}
	var payload=value>>5
	if (value&31)!=checksum(payload): return {}
	if payload>=1 and payload<=Rooms.COUNT:
		for i in range(Rooms.COUNT):
			if Campaign.stable_id(i)==payload-1:return story(i)
	if payload>=FIRST_DAY+16 and payload<=32767: return daily(payload-16)
	return {}

static func buy(data: Dictionary, id: String) -> String:
	if not ITEMS.has(id): return "invalid"
	if id in data.owned:
		data.equipped[ITEMS[id].type]=id
		return "equipped"
	var price=int(ITEMS[id].price)
	if int(data.tokens)<price: return "insufficient"
	if not data.has("earned_owned"):data.earned_owned=data.owned.duplicate()
	if not id in data.earned_owned:data.earned_owned.append(id)
	data.tokens=int(data.tokens)-price
	data.owned.append(id);data.equipped[ITEMS[id].type]=id
	return "purchased"

const BUNDLE=["raincloud","sea-glass","scarf"]

static func bundle_price(data: Dictionary) -> int:
	var price=0
	for id in BUNDLE:
		if not id in data.owned: price+=int(ITEMS[id].price)
	return price

static func buy_bundle(data: Dictionary) -> String:
	var price=bundle_price(data)
	if int(data.tokens)<price: return "insufficient"
	if not data.has("earned_owned"):data.earned_owned=data.owned.duplicate()
	data.tokens=int(data.tokens)-price
	for id in BUNDLE:
		if not id in data.owned:
			data.owned.append(id);data.earned_owned.append(id)
		data.equipped[ITEMS[id].type]=id
	return "purchased" if price>0 else "equipped"

static func store_grant(data:Dictionary,product:String,items:Array):
	# Earned looks survive a refund; overlapping store packs keep their valid items.
	if not data.has("earned_owned"):data.earned_owned=data.owned.duplicate()
	if not data.has("store_grants"):data.store_grants={}
	data.store_grants[product]=items.duplicate()
	data.owned=BASE_OWNED.duplicate()
	for id in data.earned_owned:
		if not id in data.owned:data.owned.append(id)
	for grant in data.store_grants.values():
		for id in grant:
			if not id in data.owned:data.owned.append(id)
	for slot in data.equipped:
		if not data.equipped[slot] in data.owned:data.equipped[slot]=defaults().equipped[slot]

static func reward(data: Dictionary, key: String, amount: int) -> int:
	if data.claims.has(key): return 0
	data.claims[key]=true;data.tokens=mini(1000000,int(data.tokens)+amount)
	return amount

