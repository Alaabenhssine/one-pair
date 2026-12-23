extends RefCounted
const Campaign=preload("res://scripts/campaign_v24.gd")
const Trials=preload("res://scripts/campaign_trials.gd")
const Expert=preload("res://scripts/campaign_expert.gd")
const ORIGINAL_COUNT=60
static var TITLES=make_titles()

static func make_titles()->Array:
	var result=Campaign.TITLES+Trials.TITLES
	for index in Expert.ACTIVE:result[index]=Expert.SPECS[index-10].name
	return result
const COUNT=120
const PAGE_COUNT=12
const PAGE_SIZE=10
const RECORD_PAGES=15
static var CHAPTER_NAMES=["One pair","The waking roots","Borrowed paths","The canopy machines","Thorn and tide","The weight of trust","Wild crossings","The moonlit climb","No safe shortcut","Against the clock","The last promises","The expert garden"]

static func get_room(index:int)->Dictionary:
	index=clampi(index,0,COUNT-1)
	if index in Expert.ACTIVE:return Campaign.build_room(Expert.SPECS[index-10],index)
	if index<ORIGINAL_COUNT:return Campaign.get_room(index)
	return Campaign.build_room(Trials.SPECS[index-ORIGINAL_COUNT],index)

static func stable_id(index:int)->int:
	return int(Campaign.SPECS[index].stable_id) if index<ORIGINAL_COUNT else int(Trials.SPECS[index-ORIGINAL_COUNT].stable_id)
