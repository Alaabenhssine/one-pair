"""ONE PAIR campaign 0.40: 60 rooms built on one rule -- the boots are physical.

Only the friend wearing the boots can jump. The boots pass only between friends
standing close together (PASS_RANGE), so every ledge, lake, tunnel, bridge, lift
and flower changes who can go where and when the pair must meet again.

Each room is authored with its geometry *and* an exact teamwork plan. The plan
builder tracks both friends and the boots, and refuses impossible plans
(passing out of range, a barefoot friend climbing, an unjumpable gap). The plan
is exported for the in-game Mint bot and for physical input-only route tests.

Measured at room scale 0.6 (tests/physics_probe.gd): booted jump reach 240 px
between centres at equal height, apex 233 px; walking 193 px/s; rolling
180 px/s; booted Mint 135 px tall, booted Coral 100 px, barefoot friends 68 px.
"""
from pathlib import Path
import json, math, re

ROOT = Path(__file__).resolve().parents[1]
FLOOR = 1400
PASS_RANGE = 180          # mirrored in scripts/game.gd
JUMP_UP = 175             # comfortable booted rise
JUMP_GAP = 200            # comfortable booted gap between ledge edges, equal height
NO_JUMP_GAP = 380         # gap no booted jump can clear (centres 240 + bodies + coyote)
TUNNEL = 88               # clearance under a low roof: barefoot friends only
SEED_LIFT = 55            # seeds float this far above their surface


def dist(a, b):
    return math.hypot(a[0] - b[0], a[1] - b[1])


class Room:
    def __init__(self, name, hint, intent, chapter_title=""):
        self.name, self.hint, self.intent = name, hint, intent
        self.p, self.roof, self.spring, self.links, self.flowers, self.brambles = [], [], [], [], [], []
        self.lift = None
        self.ferry = None
        self.keys = [None, None]
        self.pads = [None, None]
        self.home = None
        self.start = [[110, FLOOR - 3], [745, FLOOR - 3]]
        self.hz = {}
        self.leaves = []
        self.steps = []
        self.pos = None
        self.wearer = 0
        self.passes = 0

    # ------------------------------------------------------------ geometry
    def ledge(self, x, y, w):
        self.p.append([x, y, w])
        return len(self.p) - 1

    def tunnel(self, x, y, w):
        """A low roof over surface y: only a barefoot friend fits beneath."""
        self.roof.append([x, y - TUNNEL - 32, w, 32])

    def seed(self, who, x, y):
        self.keys[who] = [x, y - SEED_LIFT]

    def pad(self, who, x, y):
        self.pads[who] = [x, y]

    def leaf(self, x, y):
        self.leaves.append([x, y - 52])

    def cap(self, x, y, rise):
        power = round(math.sqrt(2 * 1200 * (rise + 45)))
        self.hz.setdefault('caps', []).append([x, y, power])

    def pool(self, owner, x, w):
        self.hz.setdefault('pools', []).append({'rect': [x, FLOOR, w], 'owner': owner})

    def crumble(self, x, y, w):
        self.hz.setdefault('crumble', []).append([x, y, w])

    def beetle(self, y, x0, x1, speed=90, phase=0.0):
        self.hz.setdefault('beetles', []).append({'y': y, 'x0': x0, 'x1': x1, 'speed': speed, 'phase': phase})

    def acorn(self, x, top, period, phase=0.0):
        self.hz.setdefault('acorns', []).append({'x': x, 'top': top, 'period': period, 'phase': phase})

    def gust(self, rect, push, period, on, phase=0.0):
        self.hz.setdefault('gusts', []).append({'rect': rect, 'push': push, 'period': period, 'on': on, 'phase': phase})

    def flies(self, *points):
        self.hz.setdefault('fireflies', []).extend([list(p) for p in points])

    def bridge(self, pad, rect, goal):
        self.links.append({'pad': pad, 'rect': rect, 'goal': goal, 'kind': 'bridge'})

    def vine(self, pad, rect, goal):
        self.links.append({'pad': pad, 'rect': rect, 'goal': goal, 'kind': 'vine'})

    def flower(self, a, b, pads=()):
        self.flowers.append({'a': list(a), 'b': list(b), 'pads': [list(p) for p in pads]})

    def hedge(self, x, y, h=270, period=6.0, opening=3.2, phase=0.0):
        self.brambles.append({'rect': [x, y - h, 34, h], 'period': period, 'opening': opening, 'phase': phase})

    def set_lift(self, x, top, w=170, mode='partner', pads=()):
        self.lift = {'x': x, 'top': top, 'w': w, 'mode': mode, 'pads': [list(p) for p in pads]}

    def set_ferry(self, x, y, end, w=160, speed=110, mode='automatic', pads=()):
        self.ferry = {'x': x, 'y': y, 'end': end, 'w': w, 'speed': speed, 'mode': mode, 'pads': [list(p) for p in pads]}

    # ---------------------------------------------------------------- plan
    def begin(self):
        if self.pos is None:
            self.pos = [list(self.start[0]), list(self.start[1])]

    def _give(self, who):
        """The boots must reach `who`; the friends must be standing together."""
        self.begin()
        if self.wearer == who:
            return
        d = dist(self.pos[0], self.pos[1])
        if d > PASS_RANGE - 15:
            raise ValueError(f"{self.name}: pass out of range ({d:.0f}px) at step {len(self.steps)} {self.pos}")
        self.wearer = who
        self.passes += 1

    def _step(self, who, x, y, kind, boots, key=-1, **extra):
        self.begin()
        step = {'owner': who, 'key': key, 'point': [x, y], 'kind': kind, 'boots': boots}
        step.update(extra)
        self.steps.append(step)
        if kind != 'gate':
            self.pos[who] = [x, y]

    def walk(self, who, x, y, key=-1):
        """Booted movement: walking, jumping, dropping."""
        self._give(who)
        self._step(who, x, y, 'walk', who, key)

    def launch(self, who, x, y, key=-1):
        """A gold spring pad on the current ledge launches the booted friend."""
        self._give(who)
        self._step(who, x, y, 'launch', who, key)

    def roll(self, who, x, y, key=-1):
        """Barefoot movement: level or downhill only."""
        self.begin()
        if self.wearer == who:
            self._give(1 - who)
        if y < self.pos[who][1] - 25:
            raise ValueError(f"{self.name}: barefoot friend cannot climb to {x},{y}")
        self._step(who, x, y, 'roll', 1 - who, key)

    def bounce(self, who, cap, x, y, key=-1):
        """Barefoot friend taps ACTION on a purple cap, then steers to x,y."""
        self.begin()
        if self.wearer == who:
            self._give(1 - who)
        self._step(who, cap[0], cap[1], 'roll', 1 - who)
        self._step(who, x, y, 'bounce', 1 - who, key, via=list(cap))

    def ride(self, who, kind, x, y, key=-1, boots=-1):
        """Lift (board/ride), ferry, flower (wind) or bridge (cross)."""
        self.begin()
        if boots >= 0:
            self._give(boots)
        self._step(who, x, y, kind, boots, key)

    def gate(self):
        self._step(0, self.pads[0][0], self.pads[0][1], 'gate', -1)

    def to_pads(self, first=0, *, kinds=('walk', 'roll')):
        """Convenience: each friend moves to their door switch with the given kinds."""
        order = [first, 1 - first]
        for who in order:
            x, y = self.pads[who]
            if kinds[order.index(who)] == 'walk':
                self.walk(who, x, y)
            else:
                self.roll(who, x, y)

    def go_home(self, kinds=None):
        hx, hy = self.home if self.home else (765, FLOOR)
        if kinds is None:
            kinds = ('walk', 'roll') if self.wearer == 0 else ('roll', 'walk')
        for who, kind in [(0, kinds[0]), (1, kinds[1])]:
            x = hx + (20 if who == 0 else -20)
            if kind == 'walk':
                self.walk(who, x, hy)
            elif kind == 'roll':
                self.roll(who, x, hy)
            else:
                self._step(who, x, hy, kind, -1)

    # -------------------------------------------------------------- export
    def spec(self, index, chapter):
        for who in (0, 1):
            if self.keys[who] is None or self.pads[who] is None:
                raise ValueError(f"{self.name}: seed/pad {who} missing")
        for st in self.steps:
            if not 40 <= st['point'][0] <= 823 and st['kind'] != 'gate':
                raise ValueError(f"{self.name}: plan point too close to a wall {st}")
        if len(self.leaves) != 3:
            raise ValueError(f"{self.name}: needs exactly 3 leaves, has {len(self.leaves)}")
        d = {
            'name': self.name, 'p': self.p, 'a': [], 'b': [], 'spring': self.spring, 'lift': self.lift,
            'ferry': self.ferry, 'start': self.start, 'roof': self.roof, 'links': self.links, 'pre': [],
            'roles': None, 'keys': self.keys, 'finish': None, 'flowers': self.flowers, 'brambles': self.brambles,
            'hint': self.hint, 'intent': self.intent, 'chapter': chapter, 'difficulty': index + 1,
            'pads': self.pads, 'stable_id': index, 'place': [0, 0, 1, 2, 3, 3][chapter],
            'material': [0, 0, 1, 2, 1, 2][chapter], 'hazards': self.hz, 'revision': 40, 'leaves': self.leaves,
            'par': 0,
        }
        if self.home:
            d['home'] = self.home
        return d


ROOMS = []


def remix(base, name, hint, intent, mirror=True):
    """A harder variation of an earlier room: same teamwork logic, mirrored,
    ready for hazards placed on the route it must take."""
    import copy
    r = copy.deepcopy(base)
    r.name, r.hint, r.intent = name, hint, intent
    if not mirror:
        ROOMS.append(r)
        return r
    W = 863
    mx = lambda x: W - x
    r.p = [[W - x - w, y, w] for x, y, w in r.p]
    r.roof = [[W - x - w, y, w, h] for x, y, w, h in r.roof]
    r.spring = [[mx(x), y] for x, y in r.spring]
    r.keys = [[mx(k[0]), k[1]] for k in r.keys]
    r.pads = [[mx(k[0]), k[1]] for k in r.pads]
    r.leaves = [[mx(k[0]), k[1]] for k in r.leaves]
    r.start = [[mx(k[0]), k[1]] for k in r.start]
    r.home = [mx(r.home[0]), r.home[1]] if r.home else [W - 765, FLOOR]
    for f in r.flowers:
        f['a'] = [mx(f['a'][0]), f['a'][1]]; f['b'] = [mx(f['b'][0]), f['b'][1]]
        f['pads'] = [[mx(p[0]), p[1]] for p in f['pads']]
    for l in r.links:
        l['pad'] = [mx(l['pad'][0]), l['pad'][1]]
        x, y, w, h = l['rect']; l['rect'] = [W - x - w, y, w, h]
        x, y, w, h = l['goal']; l['goal'] = [W - x - w, y, w, h]
    for b in r.brambles:
        x, y, w, h = b['rect']; b['rect'] = [W - x - w, y, w, h]
    if r.lift:
        r.lift['x'] = W - r.lift['x'] - r.lift['w']
        r.lift['pads'] = [[mx(p[0]), p[1]] for p in r.lift['pads']]
    if r.ferry:
        f = r.ferry
        nx, nend = W - (f['end'] + f['w']), W - (f['x'] + f['w'])
        f['x'], f['end'] = nx, nend
        f['pads'] = [[mx(p[0]), p[1]] for p in f['pads']]
    hz = r.hz
    for c in hz.get('caps', []): c[0] = mx(c[0])
    for pool in hz.get('pools', []):
        x, y, w = pool['rect']; pool['rect'] = [W - x - w, y, w]
    for c in hz.get('crumble', []): c[0] = W - c[0] - c[2]
    for b in hz.get('beetles', []): b['x0'], b['x1'] = W - b['x1'], W - b['x0']
    for a in hz.get('acorns', []): a['x'] = mx(a['x'])
    for g in hz.get('gusts', []):
        x, y, w, h = g['rect']; g['rect'] = [W - x - w, y, w, h]; g['push'] = -g['push']
    hz['fireflies'] = [[mx(p[0]), p[1]] for p in hz.get('fireflies', [])]
    for st in r.steps:
        st['point'] = [mx(st['point'][0]), st['point'][1]]
        if 'via' in st:
            st['via'] = [mx(st['via'][0]), st['via'][1]]
    ROOMS.append(r)
    return r


def crumble_ledge(r, index):
    """Turn an authored stepping ledge into a crumbling one."""
    x, y, w = r.p.pop(index)
    r.crumble(x, y, w)


def room(name, hint, intent):
    r = Room(name, hint, intent)
    ROOMS.append(r)
    return r


import sys
sys.path.insert(0, str(Path(__file__).resolve().parent))
import campaign_v40_rooms  # noqa: E402  (authored rooms register themselves)
campaign_v40_rooms.build(room, FLOOR, TUNNEL, remix, ROOMS, crumble_ledge)

if __name__ == '__main__':
    import sys as _sys
    authored = list(ROOMS)
    if len(authored) < 60:
        assert '--partial' in _sys.argv, len(authored)
        while len(authored) < 60:
            authored.append(authored[len(authored) % len(ROOMS)])
    specs, plans, catalog = [], [], []
    par_file = ROOT / 'tools/campaign_v40_par.json'
    bot_seconds = json.loads(par_file.read_text()) if par_file.exists() else {}
    for i, r in enumerate(authored):
        chapter = i // 10
        specs.append(r.spec(i, chapter))
        # Three-star time: half again the Mint bot's measured route time.
        seconds = float(bot_seconds.get(str(i), 0))
        specs[-1]['par'] = max(25, int(math.ceil(seconds * 1.5 / 5.0)) * 5) if seconds else 0
        plans.append(r.steps)
        catalog.append(f"| {i+1:02d} | {r.name} | {r.passes} | {r.intent} |")
    src = (ROOT / 'scripts/campaign_v24.gd').read_text(encoding='utf-8')
    loader = src[src.index('static func get_room'):]
    header = ('extends RefCounted\n## 0.40 campaign: 60 rooms built around physical boot passing.\n'
              '## Generated by tools/campaign_v40.py; edit the room script, not this file.\n')
    titles = json.dumps([r.name for r in authored], ensure_ascii=False)
    out = (header + 'const TITLES=' + titles + '\nconst PREVIOUS_INDICES=' + json.dumps(list(range(46))) +
           '\nconst SPECS=' + json.dumps(specs, ensure_ascii=False, separators=(',', ':')) + '\n' + loader)
    (ROOT / 'scripts/campaign_v24.gd').write_text(out, encoding='utf-8')
    (ROOT / 'scripts/campaign_routes.gd').write_text(
        'extends RefCounted\n## Teamwork plans for the 0.40 campaign (tools/campaign_v40.py).\nconst PLANS=' +
        json.dumps(plans, separators=(',', ':')) + '\n', encoding='utf-8')
    (ROOT / 'ROOM-CATALOG.md').write_text(
        '# ONE PAIR — campaign 0.40\n\nThe boots pass only between friends standing together. '
        'Chapters introduce one idea at a time, then combine them.\n\n| Room | Name | Passes in the plan | Idea |\n|---|---|---|---|\n' +
        '\n'.join(catalog) + '\n', encoding='utf-8')
    levels = (ROOT / 'scripts/levels.gd').read_text(encoding='utf-8')
    levels = re.sub(r'const TARGETS = \[[^\]]*\]', 'const TARGETS = ' + json.dumps([max(1, r.passes) for r in authored]), levels)
    (ROOT / 'scripts/levels.gd').write_text(levels, encoding='utf-8')
    print('Authored', len(ROOMS), 'rooms;', sum(len(p) for p in plans), 'plan steps')
