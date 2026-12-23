"""Render the game's stretchable matte-clay surfaces from a rounded relief."""

from pathlib import Path

import numpy as np
from PIL import Image, ImageFilter


TILE = 192
PADDING = 32
RADIUS = 44
COLORS = [
    ((248, 238, 218), (152, 123, 77)),   # cream
    ((205, 229, 203), (92, 132, 92)),    # mint
    ((255, 210, 81), (174, 107, 17)),    # gold
    ((244, 194, 172), (173, 112, 90)),   # coral
    ((99, 166, 128), (47, 96, 71)),      # green controls
    ((49, 107, 85), (25, 61, 47)),      # pine plaques
    ((196, 221, 228), (96, 133, 141)),  # rain-blue accents
]


def smooth(low, high, value):
    t = np.clip((value - low) / (high - low), 0, 1)
    return t * t * (3 - 2 * t)


y, x = np.mgrid[:TILE, :TILE].astype(np.float64) + 0.5
half = TILE / 2 - PADDING


def distance(dx=0, dy=0):
    qx = np.abs(x - TILE / 2 - dx) - half + RADIUS
    qy = np.abs(y - TILE / 2 - dy) - half + RADIUS
    return -(np.hypot(np.maximum(qx, 0), np.maximum(qy, 0)) + np.minimum(np.maximum(qx, qy), 0) - RADIUS)


inside = distance()
gy, gx = np.gradient(inside)
facing = np.clip(gx * 0.43 + gy * 0.90, -1, 1)
relief = (1 - smooth(0, 17, inside)) * np.where(facing >= 0, 0.23, 0.31) * facing
rim = np.exp(-((inside - 2.1) / 1.65) ** 2) * np.maximum(0, facing) * 0.21
lower_lip = (1 - smooth(0, 7, inside)) * np.maximum(0, -facing) * 0.34
opacity = smooth(-0.65, 0.65, inside)

rng = np.random.default_rng(54)
noise = rng.normal(0, 1, (TILE, TILE))
grain = np.array(Image.fromarray(np.uint8(np.clip(128 + noise * 41, 0, 255))).filter(ImageFilter.GaussianBlur(0.48)), dtype=float)
grain = (grain - 128) / 255 * 0.085

cast = distance(0, 10)
ambient = np.exp(-0.5 * (np.maximum(0, -cast) / 8.0) ** 2) * 0.32
contact = np.exp(-0.5 * (np.maximum(0, -distance(0, 4)) / 2.9) ** 2) * 0.27
shadow = (1 - (1 - ambient) * (1 - contact)) * smooth(1, 13, TILE - y)
atlas = Image.new("RGBA", (TILE * len(COLORS), TILE))

for index, (base, edge) in enumerate(COLORS):
    base = np.asarray(base, dtype=float)
    edge = np.asarray(edge, dtype=float)
    light = np.maximum(0, relief + rim + grain)[..., None]
    shade = (np.maximum(0, -relief - grain) + lower_lip)[..., None]
    rgb = np.clip(base + (255 - base) * light + (edge - base) * shade, 0, 255)
    clay = Image.fromarray(np.uint8(np.dstack((rgb, opacity * 255))))
    under = Image.fromarray(np.uint8(np.dstack((np.broadcast_to([76, 59, 34], rgb.shape), shadow * 255))))
    atlas.paste(Image.alpha_composite(under, clay), (TILE * index, 0))

target = Path(__file__).resolve().parents[1] / "assets" / "game" / "soft-clay-ui.png"
atlas.save(target, optimize=True)

# A fine stipple is drawn at design scale over the clay face so it stays
# natural when the nine-piece relief is stretched across a wide card.
stipple = rng.normal(0, 1, (512, 512))
light = np.where(stipple > 0, 255, 75).astype(np.uint8)
alpha = np.uint8(np.clip(np.abs(stipple) * 7.0, 0, 24))
Image.fromarray(np.dstack((light, light, light, alpha))).save(target.with_name("soft-clay-grain.png"), optimize=True)
