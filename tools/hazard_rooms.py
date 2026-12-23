"""Pilot obstacle pass for rooms 2-7 (indices 1-6).

Adds crumbling branches, beetles, gusts, acorns, colour lakes, bounce caps,
fireflies and par times to campaign_v24.gd SPECS, and adjusts the matching
input-only routes in scripts/campaign_routes.gd. Run from the project root.
"""
import json, sys

PILOT = {
    1: dict(  # The bridge between us
        hazards=dict(
            pools=[dict(rect=[300, 1400, 260], owner=0)],
            crumble=[[330, 960, 110], [480, 880, 100]],
            caps=[[60, 1400, 760]],
            fireflies=[[385, 905], [530, 825], [640, 760], [420, 1150], [470, 1150]],
        ),
        hint='Coral can’t swim in Mint’s lake: grow the bridge. Mint holds the leaf; the purple cap is a barefoot shortcut.',
    ),
    2: dict(  # The root cellar
        hazards=dict(
            beetles=[dict(y=990, x0=450, x1=545, speed=60, phase=0)],
            pools=[dict(rect=[120, 1400, 240], owner=1)],
            acorns=[dict(x=560, top=1010, period=3.4, phase=0.0)],
            fireflies=[[505, 935], [545, 925], [835, 1180]],
        ),
        plan_patch={1: dict(owner=0, key=-1, point=[330, 990], kind='walk'),
                    13: dict(owner=0, key=-1, point=[370, 990], kind='walk'),
                    14: dict(owner=0, key=-1, point=[620, 1400], kind='walk')},
        hint='DROP down past the beetle, pass the boots and roll into Mint’s nook. Mint can’t touch Coral’s lake: jump back over it.',
    ),
    3: dict(  # One lift, two favors
        hazards=dict(
            gusts=[dict(rect=[430, 640, 235, 200], push=-170, period=4.6, on=1.4, phase=1.0)],
            caps=[[630, 840, 900]],
            acorns=[dict(x=630, top=880, period=3.8, phase=1.5)],
            fireflies=[[630, 700], [630, 640], [630, 585], [480, 1000]],
        ),
        hint='Hold the leaf for Mint. Wind sweeps the top floor: wait for a lull. Bounce the purple cap for fireflies.',
    ),
    4: dict(  # The spring post
        hazards=dict(
            crumble=[[330, 930, 90], [470, 860, 90]],
            acorns=[dict(x=505, top=900, period=3.6, phase=0.6)],
            fireflies=[[375, 870], [515, 795], [610, 755]],
        ),
        plan_patch={11: dict(owner=0, key=-1, point=[400, 1220], kind='walk'),
                    12: dict(owner=0, key=-1, point=[380, 1220], kind='walk'),
                    13: dict(owner=1, key=-1, point=[420, 1220], kind='walk'),
                    14: dict(owner=1, key=-1, point=[360, 1220], kind='walk')},
        hint='Mint jumps first and powers Coral’s flower. Acorns fall on the post office: wait for the shadow to pass.',
    ),
    5: dict(  # The far-bank gardener
        hazards=dict(
            beetles=[dict(y=920, x0=790, x1=850, speed=40, phase=0)],
            gusts=[dict(rect=[200, 960, 500, 120], push=110, period=6.0, on=1.0, phase=2.0)],
            fireflies=[[350, 935], [450, 935], [835, 860]],
        ),
        hint='Cross to opposite banks. Gusts push the ferry riders: keep walking into the wind.',
    ),
    6: dict(  # Hold the amber vine
        hazards=dict(
            pools=[dict(rect=[150, 1400, 210], owner=1), dict(rect=[440, 1400, 200], owner=0)],
            beetles=[dict(y=1160, x0=775, x1=850, speed=55, phase=0)],
            fireflies=[[255, 1345], [540, 1340], [812, 1100]],
        ),
        hint='Each friend may only swim in their own colour of lake. Fireflies hide in both lakes.',
    ),
}

def load_line(path, prefix):
    raw = open(path, 'rb').read().decode('utf-8')
    lines = raw.splitlines(keepends=True)
    for i, line in enumerate(lines):
        if line.startswith(prefix):
            return raw, lines, i, json.loads(line[len(prefix):])
    raise SystemExit('missing ' + prefix)

def save_line(path, lines, i, prefix, data):
    original = lines[i]
    ending = original[len(original.rstrip('\r\n')):]
    lines[i] = prefix + json.dumps(data, ensure_ascii=False, separators=(',', ':')) + ending
    open(path, 'wb').write(''.join(lines).encode('utf-8'))

def main(pars):
    raw, lines, i, specs = load_line('scripts/campaign_v24.gd', 'const SPECS=')
    for index, change in PILOT.items():
        specs[index]['hazards'] = change['hazards']
        specs[index]['hint'] = change['hint']
        specs[index]['revision'] = 31
        if str(index) in pars:
            specs[index]['par'] = pars[str(index)]
    save_line('scripts/campaign_v24.gd', lines, i, 'const SPECS=', specs)
    raw, lines, i, plans = load_line('scripts/campaign_routes.gd', 'const PLANS=')
    for index, change in PILOT.items():
        for step, value in change.get('plan_patch', {}).items():
            plans[index][step] = value
    save_line('scripts/campaign_routes.gd', lines, i, 'const PLANS=', plans)

if __name__ == '__main__':
    main(json.loads(sys.argv[1]) if len(sys.argv) > 1 else {})
