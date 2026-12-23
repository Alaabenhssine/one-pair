"""ONE PAIR campaign 0.50: 60 unique rooms built on one rule -- the boots are physical.

0.50 adds toys that use the friends' differences (seesaws, crates, twig
bridges, bloom bells, floods), drops the forced switch ending, and checks
every room for overlapping objects and purposeless obstacles.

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
        self.toys = {}
        self.crate_at = []
        self.bloom = 0
        self.pods = {}
        self.missions = None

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

    # ------------------------------------------------------------ 0.50 toys
    def seesaw(self, x, y, w=240, left_to=None, right_to=None, lob=0):
        """A plank flush with the surface at y. A hard landing on one end flings
        the friend on the other end: left_to is where the LEFT-end friend lands."""
        self.toys.setdefault('seesaws', []).append({'x': x, 'y': y, 'w': w, 'to': [left_to, right_to], 'lob': lob})
        return len(self.toys['seesaws']) - 1

    def end(self, s, side):
        sw = self.toys['seesaws'][s]
        return [sw['x'] + side * (sw['w'] / 2 - 38), sw['y']]

    def crate(self, x, y):
        self.toys.setdefault('crates', []).append([x, y])
        self.crate_at.append([x, y])
        return len(self.crate_at) - 1

    def twig(self, x, y, w):
        """A twig bridge: holds a barefoot friend, snaps under the boots or a crate."""
        self.toys.setdefault('planks', []).append([x, y, w])

    def bloom_platform(self, kind, x, y, w):
        b = self.toys.setdefault('blooms', {'sets': [[], []], 'bells': [], 'start': 0})
        b['sets'][kind].append([x, y, w])

    def bell(self, x, y):
        b = self.toys.setdefault('blooms', {'sets': [[], []], 'bells': [], 'start': 0})
        b['bells'].append([x, y])
        return len(b['bells']) - 1

    def blooms_start(self, kind):
        self.toys.setdefault('blooms', {'sets': [[], []], 'bells': [], 'start': 0})['start'] = kind
        self.bloom = kind

    def flood(self, after=-1, speed=20, top=900, delay=1.2):
        self.toys['flood'] = {'after': after, 'speed': speed, 'top': top, 'delay': delay}

    def pod(self, who, open_time, shut_time, phase=0.0, mode='pod'):
        self.pods[str(who)] = [open_time, shut_time, phase, mode]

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
        if self.pads[0] is None:
            raise ValueError(f"{self.name}: gate() without door switches")
        self._step(0, self.pads[0][0], self.pads[0][1], 'gate', -1)

    def stomp(self, who, s, side):
        """`who` lands hard on the `side` end (-1 left, +1 right) of seesaw s;
        the friend sitting on the other end is flung to its target."""
        self.begin()
        sw = self.toys['seesaws'][s]
        flyer = 1 - who
        seat = self.end(s, -side)
        target = sw['to'][0 if side > 0 else 1]
        if target is None:
            raise ValueError(f"{self.name}: seesaw {s} has no target for side {-side}")
        if abs(self.pos[flyer][0] - seat[0]) > 40 or abs(self.pos[flyer][1] - seat[1]) > 5:
            raise ValueError(f"{self.name}: flyer not seated on seesaw {s} ({self.pos[flyer]} vs {seat})")
        point = self.end(s, side)
        if self.wearer == who:
            boots = who
        else:
            if self.pos[who][1] > sw['y'] - 110:
                raise ValueError(f"{self.name}: barefoot stomp needs a drop of 110px onto seesaw {s}")
            boots = 1 - who
        self._step(who, point[0], point[1], 'stomp', boots, flyer=flyer, to=list(target))
        self.pos[flyer] = list(target)

    def push(self, who, c, x, y=None, stop=None):
        """Push crate c until its centre reaches x (y: where it lands if it
        falls off an edge; stop: where the pusher halts in that case)."""
        self.begin()
        cx, cy = self.crate_at[c]
        y = cy if y is None else y
        d = 1 if x > cx else -1
        if abs(self.pos[who][1] - cy) > 5:
            raise ValueError(f"{self.name}: pusher not level with crate {c}")
        if (self.pos[who][0] - cx) * d > 0:
            raise ValueError(f"{self.name}: pusher on the wrong side of crate {c}")
        self._step(who, x, y, 'push', -1, crate=c)
        self.crate_at[c] = [x, y]
        self.pos[who] = [stop if stop is not None else x - d * 76, cy]

    def ring(self, who, b):
        self.begin()
        bx, by = self.toys['blooms']['bells'][b]
        self.bloom = 1 - self.bloom
        self._step(who, bx, by, 'ring', -1, state=self.bloom)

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
    def spec(self, index, chapter, *, validate_layout=True):
        for who in (0, 1):
            if self.keys[who] is None:
                raise ValueError(f"{self.name}: seed {who} missing")
        if (self.pads[0] is None) != (self.pads[1] is None):
            raise ValueError(f"{self.name}: door switches come in pairs")
        for st in self.steps:
            if not 40 <= st['point'][0] <= 823 and st['kind'] != 'gate':
                raise ValueError(f"{self.name}: plan point too close to a wall {st}")
        if len(self.leaves) != 3:
            raise ValueError(f"{self.name}: needs exactly 3 leaves, has {len(self.leaves)}")
        if validate_layout:
            validate(self)
        d = {
            'name': self.name, 'p': self.p, 'a': [], 'b': [], 'spring': self.spring, 'lift': self.lift,
            'ferry': self.ferry, 'start': self.start, 'roof': self.roof, 'links': self.links, 'pre': [],
            'roles': None, 'keys': self.keys, 'finish': None, 'flowers': self.flowers, 'brambles': self.brambles,
            'hint': self.hint, 'intent': self.intent, 'chapter': chapter, 'difficulty': index + 1,
            'pads': self.pads if self.pads[0] is not None else [], 'stable_id': index,
            'place': [0, 1, 2, 3, 1, 3][chapter],
            'material': [0, 1, 2, 1, 0, 2][chapter], 'hazards': self.hz, 'revision': 50, 'leaves': self.leaves,
            'par': 0, 'toys': self.toys, 'pods': self.pods,
        }
        if self.missions:
            d['mission'] = self.missions
        if self.home:
            d['home'] = self.home
        return d


# ------------------------------------------------------------------ checks
def _box(x, y, w, h):
    return (x, y, x + w, y + h)


def _hit(a, b, pad=0):
    return a[0] + pad < b[2] and b[0] + pad < a[2] and a[1] + pad < b[3] and b[1] + pad < a[3]


def validate(r):
    """Reject rooms whose objects overlap or whose obstacles have no purpose."""
    errors = []

    class Bad(Exception):
        pass

    def fail(msg):
        errors.append(msg)
    plats = []   # (label, body box below the walking line, top y)
    for i, (x, y, w) in enumerate(r.p):
        plats.append((f"ledge{i}", _box(x, y + 8, w, 34), y, (x, y, w)))
    for i, (x, y, w, h) in enumerate(r.roof):
        plats.append((f"roof{i}", _box(x, y, w, h), y, (x, y, w)))
    for i, (x, y, w) in enumerate(r.hz.get('crumble', [])):
        plats.append((f"crumble{i}", _box(x, y + 8, w, 34), y, (x, y, w)))
    for i, (x, y, w) in enumerate(r.toys.get('planks', [])):
        plats.append((f"twig{i}", _box(x, y + 4, w, 22), y, (x, y, w)))
    for k, group in enumerate(r.toys.get('blooms', {}).get('sets', [[], []])):
        for i, (x, y, w) in enumerate(group):
            plats.append((f"bloom{k}.{i}", _box(x, y + 6, w, 28), y, (x, y, w)))
    for i, l in enumerate(r.links):
        x, y, w, h = l['rect']
        if l['kind'] == 'bridge':
            plats.append((f"bridge{i}", _box(x, y + 6, w, 22), y, (x, y, w)))
    # Platforms must not overlap each other (a bridge may rest on its banks).
    for a in range(len(plats)):
        for b in range(a + 1, len(plats)):
            la, lb = plats[a][0], plats[b][0]
            if la.startswith('bridge') or lb.startswith('bridge'):
                continue
            if la.startswith('bloom') and lb.startswith('bloom') and la[5] != lb[5]:
                continue  # pink and blue blossoms never exist at once
            if _hit(plats[a][1], plats[b][1], 2):
                fail(f"{r.name}: {la} overlaps {lb}")

    def support(x, y, half=10):
        if y == FLOOR:
            return True
        for _, _, top, (px, py, pw) in plats:
            if abs(py - y) < 3 and px - 4 <= x - half and x + half <= px + pw + 4:
                return True
        if r.lift and abs(y - r.lift['top']) < 3:
            return True
        return False

    objs = []    # (label, box, rest_y or None)
    for who in (0, 1):
        x, y = r.keys[who]
        objs.append((f"seed{who}", _box(x - 19, y - 29, 38, 58), None))
        if r.pads[who] is not None:
            px, py = r.pads[who]
            objs.append((f"switch{who}", _box(px - 52, py - 14, 104, 30), py))
            if not support(px, py, 40):
                fail(f"{r.name}: switch {who} floats at {px},{py}")
    for i, (x, y) in enumerate(r.leaves):
        objs.append((f"leaf{i}", _box(x - 11, y - 15, 22, 30), None))
    for i, l in enumerate(r.links):
        px, py = l['pad']
        objs.append((f"linkpad{i}", _box(px - 52, py - 14, 104, 30), py))
        if not support(px, py, 40):
            fail(f"{r.name}: link pad {i} floats")
        x, y, w, h = l['rect']
        if l['kind'] == 'vine':
            objs.append((f"vine{i}", _box(x, y, w, h), None))
            # A vine must be a real wall: tall, and standing on a surface.
            if h < 240 and not any(abs(ry + rh - y) < 4 and rx <= x and x + w <= rx + rw for rx, ry, rw, rh in r.roof):
                fail(f"{r.name}: vine {i} is short and not under a roof (jumpable)")
        else:
            # A bridge must span a gap no booted jump can clear.
            if w < NO_JUMP_GAP - 40:
                fail(f"{r.name}: bridge {i} gap {w} is jumpable")
            for label, box, top, (px, py, pw) in plats:
                if label.startswith('ledge') and abs(py - y) < 3 and px < x + w - 20 and x + 20 < px + pw:
                    fail(f"{r.name}: bridge {i} lies over {label}")
    for i, (x, y, power) in enumerate(r.hz.get('caps', [])):
        objs.append((f"cap{i}", _box(x - 36, y - 26, 72, 30), y))
    for i, f in enumerate(r.flowers):
        objs.append((f"flowerA{i}", _box(f['a'][0] - 58, f['a'][1] - 22, 116, 34), f['a'][1]))
        if not any(g['a'] == f['b'] for g in r.flowers):
            objs.append((f"flowerB{i}", _box(f['b'][0] - 58, f['b'][1] - 22, 116, 34), f['b'][1]))
        for j, (px, py) in enumerate(f['pads']):
            objs.append((f"flowerpad{i}.{j}", _box(px - 45, py - 14, 90, 28), py))
    if r.lift:
        for j, (px, py) in enumerate(r.lift['pads']):
            objs.append((f"liftpad{j}", _box(px - 52, py - 14, 104, 30), py))
    if r.ferry:
        for j, (px, py) in enumerate(r.ferry['pads']):
            objs.append((f"ferrypad{j}", _box(px - 48, py - 14, 96, 28), py))
    for i, (x, y) in enumerate(r.spring):
        objs.append((f"spring{i}", _box(x - 60, y - 22, 120, 30), y))
    for i, s in enumerate(r.toys.get('seesaws', [])):
        objs.append((f"seesaw{i}", _box(s['x'] - s['w'] / 2, s['y'] - 16, s['w'], 22), s['y']))
        if not support(s['x'], s['y'], s['w'] / 2 - 6):
            fail(f"{r.name}: seesaw {i} does not lie on one surface")
    for i, (x, y) in enumerate(r.toys.get('crates', [])):
        objs.append((f"crate{i}", _box(x - 39, y - 72, 78, 72), y))
        if not support(x, y, 27):
            fail(f"{r.name}: crate {i} floats")
    for i, (x, y) in enumerate(r.toys.get('blooms', {}).get('bells', [])):
        objs.append((f"bell{i}", _box(x - 38, y - 90, 76, 90), y))
        if not support(x, y, 30):
            fail(f"{r.name}: bell {i} floats")
    for i, b in enumerate(r.brambles):
        x, y, w, h = b['rect']
        objs.append((f"hedge{i}", _box(x - 4, y - 46, w + 8, h + 46), None))
    hx, hy = r.home if r.home else (765, FLOOR)
    objs.append(("door", _box(hx - 62, hy - 248, 124, 248), hy))
    for i, (x, y, w, h) in enumerate(r.roof):
        if abs(y - (FLOOR - TUNNEL - 32)) < 2 or True:
            pass
    for who in (0, 1):
        x, y = r.start[who]
        objs.append((f"start{who}", _box(x - 30, y - (132 if who == 0 else 66), 60, 128 if who == 0 else 62), None))
    for b in r.hz.get('beetles', []):
        for who in (0, 1):
            x, y = r.start[who]
            if abs(y - b['y']) < 20 and b['x0'] - 90 < x < b['x1'] + 90:
                fail(f"{r.name}: start{who} is inside a beetle's patrol")
    for label, box, rest in objs:
        if box[1] < 250:
            fail(f"{r.name}: {label} reaches into the top bar (y {box[1]:.0f})")
        for plabel, pbox, top, _ in plats:
            if rest is not None and abs(rest - top) < 3:
                continue
            if label.startswith('vine') and plabel.startswith('roof'):
                continue
            if _hit(box, pbox, 3):
                fail(f"{r.name}: {label} overlaps {plabel}")
    for a in range(len(objs)):
        for b in range(a + 1, len(objs)):
            la, lb = objs[a][0], objs[b][0]
            pair = {la[:4], lb[:4]}
            if pair <= {'star', 'leaf'} and la[:4] != lb[:4]:
                continue
            if la[:4] == lb[:4] == 'star':
                continue  # friends may start side by side
            if 'crat' in pair and pair & {'cap0'[:4], 'swit', 'link', 'bell', 'lift', 'flow', 'ferr'}:
                continue  # a crate may start on a cap or a switch on purpose
            if _hit(objs[a][1], objs[b][1], 3):
                fail(f"{r.name}: {la} overlaps {lb}")
    if errors:
        raise ValueError("\n  ".join(errors))


ROOMS = []


def room(name, hint, intent):
    r = Room(name, hint, intent)
    ROOMS.append(r)
    return r


import sys
sys.path.insert(0, str(Path(__file__).resolve().parent))
import campaign_v50_rooms  # noqa: E402  (authored rooms register themselves)
campaign_v50_rooms.build(room, FLOOR, TUNNEL)

if __name__ == '__main__':
    import sys as _sys
    authored = list(ROOMS)
    if len(authored) < 60:
        assert '--partial' in _sys.argv, len(authored)
        while len(authored) < 60:
            authored.append(authored[len(authored) % len(ROOMS)])
    specs, plans, catalog = [], [], []
    par_file = ROOT / 'tools/campaign_v50_par.json'
    bot_seconds = json.loads(par_file.read_text()) if par_file.exists() else {}
    problems = []
    for i, r in enumerate(authored):
        chapter = i // 10
        try:
            specs.append(r.spec(i, chapter))
        except ValueError as e:
            if i < len(ROOMS):
                problems.append(f"{i+1:02d} {e}")
            continue
        # Three-star time: half again the Mint bot's measured route time.
        seconds = float(bot_seconds.get(str(i), 0))
        specs[-1]['par'] = max(25, int(math.ceil(seconds * 1.5 / 5.0)) * 5) if seconds else 0
        plans.append(r.steps)
        catalog.append(f"| {i+1:02d} | {r.name} | {r.passes} | {r.intent} |")
    if problems:
        print('\n'.join(problems))
        raise SystemExit(f"{len(problems)} rooms need fixing")
    src = (ROOT / 'scripts/campaign_v24.gd').read_text(encoding='utf-8')
    loader = src[src.index('static func get_room'):]
    header = ('extends RefCounted\n## 0.50 campaign: 60 unique rooms with physical boots, seesaws, crates, twigs, bells and floods.\n'
              '## Generated by tools/campaign_v50.py; edit tools/campaign_v50_rooms.py, not this file.\n')
    titles = json.dumps([r.name for r in authored], ensure_ascii=False)
    out = (header + 'const TITLES=' + titles + '\nconst PREVIOUS_INDICES=' + json.dumps(list(range(46))) +
           '\nconst SPECS=' + json.dumps(specs, ensure_ascii=False, separators=(',', ':')) + '\n' + loader)
    (ROOT / 'scripts/campaign_v24.gd').write_text(out, encoding='utf-8')
    (ROOT / 'scripts/campaign_routes.gd').write_text(
        'extends RefCounted\n## Teamwork plans for the 0.50 campaign (tools/campaign_v50.py).\nconst PLANS=' +
        json.dumps(plans, separators=(',', ':')) + '\n', encoding='utf-8')
    (ROOT / 'ROOM-CATALOG.md').write_text(
        '# ONE PAIR — campaign 0.50\n\nThe boots pass only between friends standing together. '
        'Every room has its own idea; chapters introduce new toys, then combine them.\n\n| Room | Name | Passes in the plan | Idea |\n|---|---|---|---|\n' +
        '\n'.join(catalog) + '\n', encoding='utf-8')
    levels = (ROOT / 'scripts/levels.gd').read_text(encoding='utf-8')
    levels = re.sub(r'const TARGETS = \[[^\]]*\]', 'const TARGETS = ' + json.dumps([max(1, r.passes) for r in authored]), levels)
    (ROOT / 'scripts/levels.gd').write_text(levels, encoding='utf-8')
    print('Authored', len(ROOMS), 'rooms;', sum(len(p) for p in plans), 'plan steps')
