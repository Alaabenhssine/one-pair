extends RefCounted
## Authored starting arrangements on the eight client room layouts.
## Frozen ids keep shared codes and saved records stable across updates.
const START_DAY=298 # 26 October 2026. Earlier daily codes retain their v0.5 rooms.
## From 12 November 2026 (0.50) the daily room is one of the 60 campaign rooms,
## the same for everyone that day, skipping the first four tutorial rooms.
const CAMPAIGN_DAY=315
const NAMES=["Coral leads", "Mint's little roll", "Trade places", "Coral's turn", "Catch Mint", "Hold it for Mint", "Coral's crossing", "Home with Coral", "A longer hello", "Under together", "A little patience", "Across the dip", "Wait a moment", "Meet at the gate", "The lower road", "One last switch"]
const STARTS=[
	[Vector2(95,1122),Vector2(380,1122)],
	[Vector2(75,965),Vector2(255,1060)],
	[Vector2(165,955),Vector2(715,1077)],
	[Vector2(325,1067),Vector2(705,1093)],
	[Vector2(100,913),Vector2(600,1076)],
	[Vector2(235,1087),Vector2(640,1087)],
	[Vector2(62,882),Vector2(260,946)],
	[Vector2(65,941),Vector2(800,1048)]
]

static func descriptor(day: int) -> Dictionary:
	if day>=CAMPAIGN_DAY:
		return {"variant":-1,"index":4+posmod((day-CAMPAIGN_DAY)*23+7,56),"campaign":true}
	# A full cycle visits every arrangement before repeating.
	var variant=posmod((day-START_DAY)*5+5,24)
	return {"variant":variant,"index":variant%8}

static func title(variant: int, original: String) -> String:
	return original if variant<8 else ("Coral · " if variant<16 else "Encore · ")+original

static func apply(room: Dictionary, variant: int) -> void:
	room.initial_owner=0
	if room.get("temple",false):
		if variant>=8 and variant<16:
			# Swapping identity also swaps matching-seed ownership, keeping each
			# authored route valid while Coral starts with control; Mint keeps boots.
			var first=room.mint;room.mint=room.coral;room.coral=first;room.initial_owner=1
			room.key_owners=[1,0];room.name="Coral · "+room.name
			# The low tunnel belongs to round Coral even when Coral starts first.
			if room.mechanic=="tunnel":room.key_owners=[0,1]
		elif variant>=16:
			room.name="Encore · "+room.name
			# A fresh optional leaf route; mandatory paths and lift starts stay safe.
			room.leaves.reverse()
			for i in range(room.leaves.size()):room.leaves[i].x=clampf(room.leaves[i].x+(-22 if i%2==0 else 22),45,818)
		return
	if variant<8: return
	room.name=title(variant,room.name)
	if variant<16:
		var first=room.mint;room.mint=room.coral;room.coral=first
		room.initial_owner=1
		room.hint="Coral starts with control. Bring both friends home."
	else:
		room.mint=STARTS[variant-16][0];room.coral=STARTS[variant-16][1]
		if variant==22:
			room.hint="Find both seeds below. Pass under the bridge."
			room.keys=[Vector2(250,866),Vector2(535,975)]
