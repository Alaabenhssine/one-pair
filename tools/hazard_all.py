"""Obstacles for every room (0.25.0).

Rooms 2-7 keep the hand-placed pilot layouts from hazard_rooms.py. Every other
room gets geometry-aware placements that avoid the spots friends must stand on
(switches, seeds, home, springs, lifts, ferries, flowers, route points), with
difficulty rising by chapter. tests/campaign_playthrough.gd then proves each
room is still solvable; `--drop room:kind,...` removes placements that broke
a route, and `--pars file.json` stores measured par times.

Usage (project root):
  python tools/hazard_all.py [--drop drops.json] [--pars pars.json]
"""
import json, random, sys
sys.path.insert(0, 'tools')
from hazard_rooms import PILOT, load_line, save_line

FLOOR = 1400
W = 863

def protected_points(spec, plan):
    pts = []
    for step in plan:
        pts.append(tuple(step['point']))
    for k in ('pads',):
        pts += [tuple(p) for p in spec.get(k) or []]
    for k in spec.get('keys') or []:
        pts.append((k[0], k[1] + 52))
    for s in spec.get('start') or []:
        pts.append(tuple(s))
    for s in spec.get('spring') or []:
        pts.append(tuple(s))
    if spec.get('home'):
        hx, hy = spec['home']
        for dx in (-90, 0, 90):
            pts.append((hx + dx, hy))
    else:
        for x in (680, 765, 850):
            pts.append((x, FLOOR))
    for f in spec.get('flowers') or []:
        pts += [tuple(f['a']), tuple(f['b'])] + [tuple(p) for p in f.get('pads', [])]
    for l in spec.get('links') or []:
        pts.append(tuple(l['pad']))
        g = l['goal']
        pts.append((g[0] + g[2] / 2, g[1] + g[3]))
    lift = spec.get('lift')
    if lift:
        pts += [tuple(p) for p in lift.get('pads', [])]
    ferry = spec.get('ferry')
    if ferry:
        pts += [tuple(p) for p in ferry.get('pads', [])]
    return [(float(x), float(y)) for x, y in pts]

def blocked_columns(spec):
    """x-intervals that are busy at every height (lift shafts, ferry decks, flower paths)."""
    cols = []
    lift = spec.get('lift')
    if lift:
        cols.append((lift['x'] - 40, lift['x'] + lift['w'] + 40, lift['top'] - 40, FLOOR + 10))
        if lift.get('mode') == 'balance':
            cols.append((863 - lift['x'] - lift['w'] - 40, 863 - lift['x'] + 40, lift['top'] - 40, FLOOR + 10))
    ferry = spec.get('ferry')
    if ferry:
        cols.append((ferry['x'] - 40, ferry['end'] + ferry['w'] + 40, ferry['y'] - 160, ferry['y'] + 40))
    for f in spec.get('flowers') or []:
        x0, x1 = sorted((f['a'][0], f['b'][0]))
        y0, y1 = sorted((f['a'][1], f['b'][1]))
        cols.append((x0 - 60, x1 + 60, y0 - 200, y1 + 10))
    for b in spec.get('brambles') or []:
        r = b['rect']
        cols.append((r[0] - 60, r[0] + r[2] + 60, r[1] - 40, r[1] + r[3] + 20))
    for l in spec.get('links') or []:
        r = l['rect']
        cols.append((r[0] - 30, r[0] + r[2] + 30, r[1] - 60, r[1] + max(r[3], 30) + 10))
    return cols

def surfaces(spec):
    out = [(float(p[0]), float(p[1]), float(p[2])) for p in spec['p']]
    out.append((0.0, float(FLOOR), float(W)))
    return out

def free_segments(surf, pts, cols, margin):
    x0, y, w = surf
    lo, hi = x0 + 10, x0 + w - 10
    cuts = []
    for px, py in pts:
        if abs(py - y) < 40:
            cuts.append((px - margin, px + margin))
    for c in cols:
        if c[2] - 20 <= y <= c[3]:
            cuts.append((c[0], c[1]))
    cuts.sort()
    segs = []
    cur = lo
    for a, b in cuts:
        if b <= cur:
            continue
        if a > cur:
            segs.append((cur, min(a, hi)))
        cur = max(cur, b)
        if cur >= hi:
            break
    if cur < hi:
        segs.append((cur, hi))
    return [(a, b) for a, b in segs if b - a > 0]

def overlaps_any(rect, spec, extra=60):
    x, y, w, h = rect
    for p in spec['p']:
        if x < p[0] + p[2] + extra and x + w > p[0] - extra and y < p[1] + 46 + extra and y + h > p[1] - extra:
            return True
    for r in spec.get('roof') or []:
        if x < r[0] + r[2] + extra and x + w > r[0] - extra and y < r[1] + r[3] + extra and y + h > r[1] - extra:
            return True
    return False

def in_cols(x0, x1, y0, y1, cols):
    return any(x0 < c[1] and x1 > c[0] and y0 < c[3] and y1 > c[2] for c in cols)

def near_points(x, y, pts, dx=120, dy=160):
    return any(abs(px - x) < dx and abs(py - y) < dy for px, py in pts)

def generate(index, spec, plan):
    ch = int(spec['chapter'])
    rnd = random.Random(1000 + index)
    pts = protected_points(spec, plan)
    cols = blocked_columns(spec)
    surfs = surfaces(spec)
    hz = {'fireflies': []}
    flies = hz['fireflies']
    budget = 0 if index == 0 else (1 if ch <= 1 else 2 if ch <= 3 else 3 if ch <= 6 else 4)
    kinds_allowed = ['crumble', 'beetles', 'acorns', 'pools', 'caps', 'gusts']
    if ch < 2:
        kinds_allowed.remove('gusts')
    used = set()

    # Bonus branch: one crumbling branch (two in later chapters) floating
    # beside a ledge, each with a firefly reward. Never on the critical route.
    branches = []
    order = list(range(len(spec['p'])))
    rnd.shuffle(order)
    for i in order:
        if len(branches) >= (1 if ch < 5 else 2):
            break
        px, py, pw = spec['p'][i]
        for side in (1, -1):
            bw = 100 if ch < 5 else 85
            bx = px + pw + 45 if side > 0 else px - 45 - bw
            by = py - 125
            if bx < 20 or bx + bw > W - 20 or by < 300:
                continue
            rect = (bx, by, bw, 46)
            if overlaps_any(rect, spec, 50) or in_cols(bx - 20, bx + bw + 20, by - 240, by + 60, cols):
                continue
            if near_points(bx + bw / 2, by, pts, 130, 150):
                continue
            if any(abs(b[0] - bx) < 220 and abs(b[1] - by) < 200 for b in branches):
                continue
            branches.append([bx, by, bw])
            flies.append([bx + bw / 2, by - 62])
            if by - 205 > 220:
                flies.append([bx + bw / 2 + side * 40, by - 200])
            break
    if branches and index != 0:
        hz['crumble'] = branches

    floor_path = {0: [], 1: []}
    for o in (0, 1):
        seq = [tuple(spec['start'][o])] + [tuple(st['point']) for st in plan if int(st['owner']) == o]
        floor_path[o] = seq

    def crosses(owner, x0, x1):
        seq = floor_path[owner]
        for (ax, ay), (bx, by) in zip(seq, seq[1:]):
            lo, hi = min(ax, bx), max(ax, bx)
            if (ay >= FLOOR - 70 or by >= FLOOR - 70) and lo < x1 and hi > x0:
                return True
        for (px, py) in seq:
            if py >= FLOOR - 70 and x0 - 40 < px < x1 + 40:
                return True
        return False

    def take(kind):
        return kind in kinds_allowed and kind not in used and len(used) < budget

    def beetles():
      # Beetles patrol dead-end ends of long ledges (never between two route stops).
      if take('beetles'):
          cands = []
          for s in surfs:
              for a, b in free_segments(s, pts, cols, 70):
                  touches_end = a <= s[0] + 15 or b >= s[0] + s[2] - 15
                  if b - a >= 105 and touches_end:
                      cands.append((s, a, b))
          rnd.shuffle(cands)
          if cands:
              s, a, b = cands[0]
              hz['beetles'] = [dict(y=s[1], x0=round(a + 20), x1=round(b - 20), speed=40 + ch * 6, phase=rnd.randint(0, 200))]
              flies.append([round((a + b) / 2), s[1] - 60])
              used.add('beetles')

    def acorns():
      # Acorns drop over traversed stretches of ledge, with a long warning.
      if take('acorns'):
          cands = []
          for s in surfs:
              for a, b in free_segments(s, pts, cols, 75):
                  if b - a >= 70:
                      x = (a + b) / 2
                      if not in_cols(x - 30, x + 30, s[1] - 300, s[1], cols):
                          cands.append((s, x))
          rnd.shuffle(cands)
          if cands:
              n = 1 if ch < 6 else 2
              hz['acorns'] = []
              for s, x in cands[:n]:
                  top = max(160, s[1] - 270)
                  hz['acorns'].append(dict(x=round(x), top=round(top), period=round(max(2.9, 4.0 - ch * 0.1), 2), phase=round(rnd.uniform(0, 2.5), 2)))
              used.add('acorns')

    def pools():
      # Colour lakes on free stretches of the floor, one per friend when possible.
      if take('pools'):
          floor = (0.0, float(FLOOR), float(W))
          segs = [(a, b) for a, b in free_segments(floor, pts, cols, 85) if b - a >= 150]
          rnd.shuffle(segs)
          pools = []
          for a, b in segs:
              if len(pools) >= 2:
                  break
              w = min(230, b - a - 20)
              x = round((a + b) / 2 - w / 2)
              # The lake belongs to whoever must cross it on the floor; skip shared crossings.
              crossers = [o for o in (0, 1) if crosses(o, x - 40, x + w + 40)]
              if len(crossers) == 2:
                  continue
              owner = crossers[0] if crossers else len(pools) % 2
              pools.append(dict(rect=[x, FLOOR, round(w)], owner=owner))
              flies.append([x + w / 2, FLOOR - 58])
          if pools:
              hz['pools'] = pools
              used.add('pools')

    def caps():
      # Bounce caps beside the side walls, with a firefly column above.
      if take('caps'):
          cands = []
          for s in surfs:
              for a, b in free_segments(s, pts, cols, 95):
                  ends = [a + 40] if a <= s[0] + 15 else []
                  ends += [b - 40] if b >= s[0] + s[2] - 15 else []
                  for x in ends:
                      if b - a >= 90:
                          if not in_cols(x - 50, x + 50, s[1] - 420, s[1], cols) and not overlaps_any((x - 40, s[1] - 400, 80, 350), spec, 0):
                              cands.append((x, s[1]))
          rnd.shuffle(cands)
          if cands:
              x, y = cands[0]
              hz['caps'] = [[round(x), y, 900]]
              for h in (170, 250, 320):
                  if y - h > 220:
                      flies.append([round(x), y - h])
              used.add('caps')

    def gusts():
      # Gusts sweep an open stretch above a ledge (later chapters).
      if take('gusts'):
          cands = []
          for s in surfs:
              if s[1] >= FLOOR:
                  continue
              for a, b in free_segments(s, pts, cols, 100):
                  if b - a >= 140:
                      cands.append((s, a, b))
          rnd.shuffle(cands)
          if cands:
              s, a, b = cands[0]
              centre = (a + b) / 2
              push = -150 if centre < W / 2 else 150
              hz['gusts'] = [dict(rect=[round(a), s[1] - 210, round(b - a), 210], push=push, period=round(5.2 - min(ch, 9) * 0.1, 2), on=1.2, phase=round(rnd.uniform(0, 3), 2))]
              used.add('gusts')

    kinds=[beetles, acorns, pools, caps, gusts]
    shift=index % len(kinds)
    kinds=kinds[shift:]+kinds[:shift]
    for fn in kinds:fn()

    # Fill to at least three fireflies: jump-height rewards over free ledge stretches.
    if len(flies) < 3:
        spots = []
        for srf in surfs:
            for a, b in free_segments(srf, pts, cols, 60):
                if b - a > 40:
                    x = (a + b) / 2
                    if not overlaps_any((x - 20, srf[1] - 230, 40, 150), spec, 10):
                        spots.append([x, srf[1] - 185])
        rnd.shuffle(spots)
        flies.extend(spots[:3 - len(flies)])

    # Room 1 stays a tutorial: a few easy fireflies along the ledges only.
    if index == 0:
        flies[:] = [[s[0] + s[2] * 0.5, s[1] - 70] for s in surfs[:-1]] + [[430, FLOOR - 70]]
    # Keep every firefly inside the sky and under six per room.
    clean = []
    for f in flies:
        x, y = f
        if 30 < x < W - 30 and 230 < y < FLOOR - 30 and all(abs(x - c[0]) + abs(y - c[1]) > 50 for c in clean):
            clean.append([round(x), round(y)])
    hz['fireflies'] = clean[:6]
    return {k: v for k, v in hz.items() if v}

HINTS = {
    'beetles': 'Beetles patrol the ledge ends',
    'acorns': 'acorns drop where shadows grow',
    'pools': 'swim only in your own colour',
    'gusts': 'wait for the wind to calm',
    'caps': 'purple caps bounce anyone',
    'crumble': 'shaky branches hold fireflies',
}

def main(args):
    drops, pars = {}, {}
    if '--drop' in args:
        drops = json.load(open(args[args.index('--drop') + 1]))
    if '--pars' in args:
        pars = json.load(open(args[args.index('--pars') + 1]))
    _, lines, i, specs = load_line('scripts/campaign_v24.gd', 'const SPECS=')
    _, plines, pi, plans = load_line('scripts/campaign_routes.gd', 'const PLANS=')
    for index, spec in enumerate(specs):
        if index in PILOT:
            hz = PILOT[index]['hazards']
        else:
            hz = generate(index, spec, plans[index])
            for kind in drops.get(str(index), []):
                hz.pop(kind, None)
            # Base hint keeps the puzzle guidance; one short obstacle tip is appended.
            base = spec.get('base_hint', spec['hint'])
            spec['base_hint'] = base
            tips = [HINTS[k] for k in ('beetles', 'acorns', 'pools', 'gusts', 'caps', 'crumble') if k in hz]
            spec['hint'] = base + (' Tip: ' + tips[0] + '.' if tips else '')
        spec['hazards'] = hz
        if str(index) in pars:
            spec['par'] = pars[str(index)]
        spec['revision'] = max(int(spec.get('revision', 0)), 31 if index in PILOT else 32)
    save_line('scripts/campaign_v24.gd', lines, i, 'const SPECS=', specs)
    summary = {}
    for index, spec in enumerate(specs):
        summary[index + 1] = sorted(k for k in spec['hazards'] if k != 'fireflies') + ['flies:%d' % len(spec['hazards'].get('fireflies', []))]
    print(json.dumps(summary))

if __name__ == '__main__':
    main(sys.argv[1:])
