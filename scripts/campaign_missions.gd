extends RefCounted
## Firefly jobs use actual crossings, lookout landings, and switch routes.
## Indices are zero-based. A link job opens only once the crossing latches.
## 0.40: firefly jobs and timed crossings are authored with each room in
## tools/campaign_v40_rooms.py, so this table is empty.
const JOBS={}
const CROSSING_HAZARDS={}

static func apply(room:Dictionary,index:int):
	if room.get("mission_spec")!=null:
		room.mission=room.mission_spec
