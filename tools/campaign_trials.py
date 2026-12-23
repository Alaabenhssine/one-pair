"""Build the independent hard campaign and audit its route dependencies."""
from pathlib import Path
import json
import math

import campaign_hard_rooms as authors
import campaign_hard_water as water
import campaign_hard_bells as bells
import campaign_hard_canopy as canopy
import campaign_hard_final as finale

ROOT = Path(__file__).resolve().parents[1]
CHAPTERS = [
    "Crossed Routes", "The Orchard Engine", "Rising Waters",
    "The Moonbell Works", "The Fragile Canopy", "The Garden's Heart",
]
BUILDERS = [
    authors.crossed_routes, authors.clockwork_routes, water.build,
    bells.build, canopy.build, finale.build,
]
BRAMBLE_FLOORS = {
    61:(455,350),63:(380,230),65:(565,90),66:(525,300),67:(600,230),
    68:(635,195),70:(720,110),71:(610,220),73:(660,170),74:(455,140),
    76:(650,180),77:(380,210),78:(650,180),79:(750,80),80:(630,200),
    81:(430,160),83:(620,200),85:(610,200),86:(390,160),88:(380,200),
    90:(590,240),95:(650,180),96:(610,210),99:(590,240),
    100:(610,220),102:(380,230),103:(530,290),104:(350,230),
    105:(600,220),106:(750,80),109:(550,270),110:(610,210),
    112:(600,220),114:(350,230),117:(610,220),118:(600,220),
    119:(610,220),120:(610,220),
}


def safe_starts(room):
    """Choose clear initial standing spots, before the player supplies input."""
    for who, start in enumerate(room.start):
        height = 134 if who == 0 else 69
        candidates = sorted(range(42, 822, 4), key=lambda x: abs(x-start[0]))
        for x in candidates:
            if start[1] < 1380 and not any(
                abs(y-start[1]-3)<5 and left+34<=x<=left+width-34
                for left,y,width in room.p
            ):
                continue
            occupied = any(
                x+35>left and x-35<left+width and
                start[1]>y+3 and start[1]-height<y+depth-8
                for left,y,width,depth in [p+[46] for p in room.p]+room.roof
            )
            traps = any(
                abs(start[1]-b["y"])<30 and b["x0"]-80<x<b["x1"]+80
                for b in room.hz.get("beetles",[])
            )
            traps=traps or any(
                abs(start[1]-bed[1])<40 and x+35>bed[0] and x-35<bed[0]+bed[2]
                for bed in room.hz.get("thorn_beds",[])
            )
            props = room.toys.get("crates",[])+room.hz.get("caps",[])+room.spring
            props += room.toys.get("blooms",{}).get("bells",[])
            occupied_prop=any(abs(start[1]-p[1])<80 and abs(x-p[0])<85 for p in props)
            seed_overlap=any(abs(start[1]-p[1])<110 and abs(x-p[0])<75 for p in room.keys)
            unsafe_water=any(
                p["owner"]!=who and abs(start[1]-p["rect"][1])<10 and
                p["rect"][0]+10<x<p["rect"][0]+p["rect"][2]-10
                for p in room.hz.get("pools",[])
            )
            if not occupied and not traps and not occupied_prop and not seed_overlap and not unsafe_water:
                start[0]=x
                break
        else:
            raise ValueError(f"{room.name}: no clear spawn for {who}")


def geometry(spec):
    return [spec[key] for key in (
        "p","roof","spring","links","flowers","lift","ferry","hazards","toys","keys","home"
    ) if key in spec]


def build():
    authors.ROOMS.clear()
    for make in BUILDERS:
        count=len(authors.ROOMS)
        make()
        assert len(authors.ROOMS)-count==10, make.__module__
    specs, plans = [], []
    measured_file=ROOT/"tools/campaign_hard_par.json"
    measured=json.loads(measured_file.read_text()) if measured_file.exists() else {}
    for i,room in enumerate(authors.ROOMS):
        if i+61 in BRAMBLE_FLOORS:
            left,width=BRAMBLE_FLOORS[i+61]
            room.hz["thorn_beds"]=[[left,1400,width]]
        safe_starts(room)
        for flower in room.flowers:
            if flower["pads"]:
                flower["latch"]=True
        if room.ferry and room.ferry.get("mode")=="partner":
            room.ferry["await_rider"]=True
        if room.lift:room.lift["bottom"]=1400
        last_pushes={}
        for step in room.steps:
            if step["kind"]=="push":last_pushes[step["crate"]]=step
        if last_pushes:
            room.toys["docks"]=[
                {"crate":crate,"x":step["point"][0],"y":step["point"][1]}
                for crate,step in last_pushes.items()
            ]
        if "blooms" in room.toys:
            room.toys["blooms"]["manual"]=True
        spec=room.spec(60+i,i//10,validate_layout=False)
        spec.update(
            chapter=6+i//10, revision=61, door_hold=0.65, pad_radius=33,
            place=[1,2,0,3,1,3][i//10],material=[1,0,0,2,1,2][i//10],
        )
        spec["par"]=math.ceil(float(measured.get(str(i+61),45))*(1.35-i//10*0.035))
        if spec["pads"]:
            spec["split_finish"]=abs(spec["pads"][0][1]-spec["pads"][1][1])>45
        specs.append(spec)
        plans.append(room.steps)
    assert len(specs)==120-60
    assert len({json.dumps(geometry(s),sort_keys=True) for s in specs})==60
    assert len({spec["name"] for spec in specs})==60
    assert len({json.dumps([(step["owner"],step["kind"],step["boots"],step["key"]) for step in plan]) for plan in plans})==60
    return specs,plans


def write():
    specs,plans=build()
    fields={
        "CHAPTERS":CHAPTERS,
        "TITLES":[spec["name"] for spec in specs],
        "TARGETS":[max(1,room.passes) for room in authors.ROOMS],
        "SPECS":specs,"PLANS":plans,
    }
    lines=[
        "extends RefCounted",
        "## Independent hard rooms. Authored in tools/campaign_hard_*.py.",
    ]
    for key,value in fields.items():
        lines.append("const "+key+"="+json.dumps(value,ensure_ascii=False,separators=(",",":")))
    (ROOT/"scripts/campaign_trials.gd").write_text("\n".join(lines)+"\n",encoding="utf-8")
    print("Built 60 independent rooms with",sum(map(len,plans)),"route steps and",
          sum(room.passes for room in authors.ROOMS),"physical boot handoffs.")


if __name__=="__main__":
    write()
