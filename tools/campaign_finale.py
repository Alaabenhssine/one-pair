"""Four distinct teamwork routes for the last trial chapter."""

from campaign_v50 import FLOOR as F, Room


def canopy_signal():
    r = Room("The canopy signal",
             "Hold the leaf to send Coral up. Her leaf powers Mint's flight across the canopy.",
             "Two powered flowers with remote switches. Both friends take a turn as the operator.")
    r.start = [[409, F - 3], [54, F - 3]]
    r.home = [745, F]
    r.ledge(205, 1240, 168)
    r.ledge(364, 1080, 216)
    r.ledge(606, 950, 235)
    r.ledge(41, 822, 221)
    r.flower([151, F], [660, 950], pads=[[421, 1080]])
    r.flower([537, 1080], [149, 822], pads=[[768, 950]])
    r.seed(1, 701, 950)
    r.seed(0, 101, 822)
    r.leaf(234, 1240); r.leaf(806, 950); r.leaf(204, 822)
    r.walk(0, 283, 1240)
    r.walk(0, 421, 1080)
    r.roll(1, 151, F)
    r.ride(1, 'wind', 660, 950, boots=0)
    r.roll(1, 701, 950, key=1)
    r.roll(1, 768, 950)
    r.walk(0, 537, 1080)
    r.ride(0, 'wind', 149, 822, boots=0)
    r.walk(0, 101, 822, key=0)
    r.walk(0, 767, F)
    r.roll(1, 723, F)
    return r


def roots_and_roof():
    r = Room("Roots and roof",
             "Mint opens the tunnel from above. Coral opens Mint's gate from below.",
             "Two vine gates at different heights. The only route between the switches is through the other gate.")
    r.start = [[482, F - 3], [56, F - 3]]
    r.home = [753, F]
    r.ledge(535, 1242, 128)
    r.ledge(46, 1080, 288)
    r.ledge(334, 1080, 319)
    r.tunnel(103, F, 340)
    r.roof.append([273, 910, 194, 34])
    r.vine([549, 1080], [265, 1312, 35, 88], [345, 1344, 85, 56])
    r.vine([570, F], [361, 944, 32, 136], [81, 1024, 235, 56])
    r.links[1]['requires'] = [0]
    r.seed(1, 394, F)
    r.seed(0, 128, 1080)
    r.leaf(627, 1242); r.leaf(475, 1080); r.leaf(76, 1080)
    r.walk(0, 622, 1242)
    r.walk(0, 549, 1080)
    r.roll(1, 394, F, key=1)
    r.roll(1, 570, F)
    r.walk(0, 128, 1080, key=0)
    r.walk(0, 611, 1080)
    r.walk(0, 777, F)
    r.roll(1, 731, F)
    return r


def floodbell():
    r = Room("The floodbell relay",
             "Fling Coral to the bell. Her seed starts the flood, so climb as soon as the blossoms turn blue.",
             "Coral builds the escape stairs from above, then Mint opens her bridge before the water rises.")
    r.start = [[592, F - 3], [76, F - 3]]
    r.home = [772, 1020]
    r.ledge(45, 1020, 210)
    r.ledge(394, 1250, 157)
    r.ledge(404, 945, 169)
    r.ledge(598, 1020, 251)
    seesaw = r.seesaw(250, F, 242, left_to=[147, 1020])
    r.bloom_platform(1, 533, 1105, 110)
    bell = r.bell(214, 1020)
    r.flood(after=1, speed=32, top=1080, delay=0.8)
    r.bridge([645, 1020], [255, 1020, 343, 30], [696, 960, 114, 60])
    r.seed(1, 99, 1020)
    r.seed(0, 504, 945)
    r.leaf(425, 1250); r.leaf(442, 945); r.leaf(307, 1020)
    r.roll(1, *r.end(seesaw, -1))
    r.walk(0, *r.end(seesaw, 1))
    r.stomp(0, seesaw, 1)
    r.ring(1, bell)
    r.roll(1, 99, 1020, key=1)
    r.walk(0, 484, 1250)
    r.walk(0, 580, 1105)
    r.walk(0, 504, 945, key=0)
    r.walk(0, 645, 1020)
    r.roll(1, 226, 1020)
    r.ride(1, 'cross', 707, 1020, boots=0)
    r.steps[-1]['link'] = 0
    r.walk(0, 796, 1020)
    r.roll(1, 748, 1020)
    return r


def lantern_handoff():
    r = Room("The lantern handoff",
             "Give Coral the boots to ring the high bell. The falling crate frees Mint's tunnel route.",
             "The pair trades the boots twice: to ring the bell, then to reach the upper exit switch.")
    r.start = [[657, F - 3], [787, 1213]]
    r.home = [454, F]
    r.ledge(629, 1216, 189)
    r.ledge(589, 840, 234)
    r.spring.append([750, F])
    r.tunnel(53, F, 287)
    r.vine([575, F], [233, 1312, 35, 88], [72, 1343, 140, 57])
    r.bloom_platform(0, 527, 1150, 119)
    bell = r.bell(699, 840)
    r.crate(575, 1150)
    r.seed(0, 114, F)
    r.seed(1, 629, 840)
    r.leaf(782, 840); r.leaf(674, 1216); r.leaf(364, F)
    r.walk(0, 699, 1216)
    r.walk(1, 787, 1216)
    r.roll(0, 316, F)
    r.walk(1, 750, F)
    r.launch(1, 721, 840)
    r.ring(1, bell)
    r.walk(1, 629, 840, key=1)
    r.roll(0, 114, F, key=0)
    r.roll(0, 434, F)
    r.walk(1, 434, F)
    r.pad(0, 693, 1216)
    r.pad(1, 327, F)
    r.walk(0, 693, 1216)
    r.steps[-1].update(kind='hold_exit', switch=0)
    r.roll(1, 327, F)
    r.steps[-1].update(kind='hold_exit', switch=1)
    r.gate()
    r.walk(0, 478, F)
    r.roll(1, 432, F)
    return r


FINALE = (canopy_signal, roots_and_roof, floodbell, lantern_handoff)
