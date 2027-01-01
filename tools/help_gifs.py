#!/usr/bin/env python3
"""Build the animated Help previews (T-0220 / T-0221).

Each section of the in-game Help panel gets a 176x96 looping GIF for docs and a
horizontal spritesheet PNG (`frames * 176` x 96) that `HelpPreview` animates in
Godot (Godot has no native GIF playback). Sprites come from the project's own
assets and the timelines ease transitions with short loop fades so nothing pops
in or vanishes abruptly.

Run from the repo root:
    python tools/help_gifs.py
"""

from __future__ import annotations

import math
from pathlib import Path

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[1]
SHEET_OUT = ROOT / "assets" / "ui" / "help"
GIF_OUT = ROOT / "docs"
PLAYER_DIR = ROOT / "assets" / "player"
SLIME_DIR = (
    ROOT
    / "assets"
    / "enemies"
    / "Slime_Pixel_Monsters_Vol_1_BLACK_OUTLINE"
    / "Slime_Pixel_Monsters_Vol_1_BLACK_OUTLINE"
    / "spritesheets"
    / "green"
)
ICON_DIR = ROOT / "assets" / "items" / "iconos"
STRUCTURE_DIR = ROOT / "assets" / "map" / "structures"
BOSS_DIR = ROOT / "assets" / "enemies" / "Bad Faith Wizard"

W, H = 176, 96
FPS = 12
FRAMES = 24
NEW_FRAMES = 30

INK = (18, 14, 28, 255)
PANEL = (27, 23, 42, 255)
PANEL_LIGHT = (45, 39, 68, 255)
GOLD = (242, 201, 119, 255)
CREAM = (255, 247, 222, 255)
SLATE = (139, 155, 180, 255)
GREEN = (92, 163, 90, 255)
GREEN_DARK = (54, 104, 70, 255)
SOIL = (67, 86, 70, 255)
RED = (220, 74, 74, 255)
CYAN = (122, 224, 255, 255)

# 5x7 pixel font: crisp text at 1x or 2x in the tiny previews.
FONT: dict[str, list[str]] = {
    "A": ["01110", "10001", "10001", "11111", "10001", "10001", "10001"],
    "B": ["11110", "10001", "10001", "11110", "10001", "10001", "11110"],
    "C": ["01111", "10000", "10000", "10000", "10000", "10000", "01111"],
    "D": ["11110", "10001", "10001", "10001", "10001", "10001", "11110"],
    "E": ["11111", "10000", "10000", "11110", "10000", "10000", "11111"],
    "F": ["11111", "10000", "10000", "11110", "10000", "10000", "10000"],
    "G": ["01111", "10000", "10000", "10011", "10001", "10001", "01111"],
    "H": ["10001", "10001", "10001", "11111", "10001", "10001", "10001"],
    "I": ["11111", "00100", "00100", "00100", "00100", "00100", "11111"],
    "J": ["00111", "00010", "00010", "00010", "00010", "10010", "01100"],
    "K": ["10001", "10010", "10100", "11000", "10100", "10010", "10001"],
    "L": ["10000", "10000", "10000", "10000", "10000", "10000", "11111"],
    "M": ["10001", "11011", "10101", "10101", "10001", "10001", "10001"],
    "N": ["10001", "11001", "10101", "10011", "10001", "10001", "10001"],
    "O": ["01110", "10001", "10001", "10001", "10001", "10001", "01110"],
    "P": ["11110", "10001", "10001", "11110", "10000", "10000", "10000"],
    "Q": ["01110", "10001", "10001", "10001", "10101", "10010", "01101"],
    "R": ["11110", "10001", "10001", "11110", "10100", "10010", "10001"],
    "S": ["01111", "10000", "10000", "01110", "00001", "00001", "11110"],
    "T": ["11111", "00100", "00100", "00100", "00100", "00100", "00100"],
    "U": ["10001", "10001", "10001", "10001", "10001", "10001", "01110"],
    "V": ["10001", "10001", "10001", "10001", "10001", "01010", "00100"],
    "W": ["10001", "10001", "10001", "10101", "10101", "11011", "10001"],
    "X": ["10001", "10001", "01010", "00100", "01010", "10001", "10001"],
    "Y": ["10001", "10001", "01010", "00100", "00100", "00100", "00100"],
    "Z": ["11111", "00001", "00010", "00100", "01000", "10000", "11111"],
    "0": ["01110", "10001", "10011", "10101", "11001", "10001", "01110"],
    "1": ["00100", "01100", "00100", "00100", "00100", "00100", "01110"],
    "2": ["01110", "10001", "00001", "00010", "00100", "01000", "11111"],
    "3": ["11110", "00001", "00001", "01110", "00001", "00001", "11110"],
    "4": ["00010", "00110", "01010", "10010", "11111", "00010", "00010"],
    "5": ["11111", "10000", "10000", "11110", "00001", "00001", "11110"],
    "6": ["01110", "10000", "10000", "11110", "10001", "10001", "01110"],
    "7": ["11111", "00001", "00010", "00100", "01000", "01000", "01000"],
    "8": ["01110", "10001", "10001", "01110", "10001", "10001", "01110"],
    "9": ["01110", "10001", "10001", "01111", "00001", "00001", "01110"],
    "!": ["00100", "00100", "00100", "00100", "00100", "00000", "00100"],
    ".": ["00000", "00000", "00000", "00000", "00000", "00000", "00100"],
    "-": ["00000", "00000", "00000", "11111", "00000", "00000", "00000"],
    "+": ["00000", "00100", "00100", "11111", "00100", "00100", "00000"],
    "/": ["00001", "00010", "00010", "00100", "01000", "01000", "10000"],
    "&": ["01100", "10010", "10100", "01000", "10101", "10010", "01101"],
    " ": ["00000", "00000", "00000", "00000", "00000", "00000", "00000"],
}

PLAYER_SHEETS: dict[str, Image.Image] = {}
SLIME_IDLE: Image.Image | None = None
STRUCTURE_SPRITES: dict[str, Image.Image] = {}
BOSS_SHEETS: dict[str, Image.Image] = {}
ICON_SHEETS: dict[str, Image.Image] = {}


def rgba(c: tuple[int, int, int], a: int = 255) -> tuple[int, int, int, int]:
    return (c[0], c[1], c[2], a)


def lerp_color(
    a: tuple[int, int, int, int], b: tuple[int, int, int, int], t: float
) -> tuple[int, int, int, int]:
    t = max(0.0, min(1.0, t))
    return tuple(int(a[i] + (b[i] - a[i]) * t) for i in range(4))  # type: ignore[return-value]


def vertical_gradient(top: tuple[int, int, int, int], bottom: tuple[int, int, int, int]) -> Image.Image:
    img = Image.new("RGBA", (W, H), INK)
    px = img.load()
    for y in range(H):
        c = lerp_color(top, bottom, y / max(1, H - 1))
        for x in range(W):
            px[x, y] = c
    return img


def draw_text(
    img: Image.Image,
    x: int,
    y: int,
    text: str,
    color: tuple[int, int, int, int] = CREAM,
    scale: int = 1,
    shadow: bool = True,
) -> int:
    text = text.upper()
    draw = ImageDraw.Draw(img)
    cx = x
    if shadow:
        sx = x + scale
        sy = y + scale
        for ch in text:
            glyph = FONT.get(ch, FONT[" "])
            for row, bits in enumerate(glyph):
                for col, bit in enumerate(bits):
                    if bit == "1":
                        draw.rectangle(
                            [
                                sx + col * scale,
                                sy + row * scale,
                                sx + col * scale + scale - 1,
                                sy + row * scale + scale - 1,
                            ],
                            fill=(0, 0, 0, 150),
                        )
            sx += 6 * scale
    for ch in text:
        glyph = FONT.get(ch, FONT[" "])
        for row, bits in enumerate(glyph):
            for col, bit in enumerate(bits):
                if bit == "1":
                    draw.rectangle(
                        [
                            cx + col * scale,
                            y + row * scale,
                            cx + col * scale + scale - 1,
                            y + row * scale + scale - 1,
                        ],
                        fill=color,
                    )
        cx += 6 * scale
    return cx - x


def text_width(text: str, scale: int = 1) -> int:
    return len(text) * 6 * scale - scale


def panel(
    img: Image.Image,
    box: tuple[int, int, int, int],
    fill: tuple[int, int, int, int] = PANEL,
    border: tuple[int, int, int, int] = GOLD,
    radius: int = 3,
) -> None:
    draw = ImageDraw.Draw(img)
    draw.rounded_rectangle(box, radius=radius, fill=fill, outline=border, width=1)


def keycap(
    img: Image.Image,
    center_x: int,
    y: int,
    label: str,
    active: bool | float,
    h: int = 14,
) -> None:
    width = max(h, text_width(label) + 8)
    x0 = center_x - width // 2
    x1 = x0 + width
    glow = float(active) if not isinstance(active, bool) else (1.0 if active else 0.0)
    glow = max(0.0, min(1.0, glow))
    fill = lerp_color((42, 37, 61, 255), GOLD, glow)
    border = lerp_color(SLATE, CREAM, glow)
    fg = lerp_color((198, 204, 220, 255), INK, glow)
    draw = ImageDraw.Draw(img)
    draw.rounded_rectangle([x0, y + 1, x1, y + h], radius=2, fill=INK)
    draw.rounded_rectangle([x0, y, x1, y + h - 1], radius=2, fill=fill, outline=border, width=1)
    tx = center_x - text_width(label) // 2
    ty = y + (h - 7) // 2
    draw_text(img, tx, ty, label, fg, shadow=False)


def cloud(draw: ImageDraw.ImageDraw, x: int, y: int, color: tuple[int, int, int, int]) -> None:
    draw.rectangle([x + 3, y + 7, x + 27, y + 12], fill=color)
    draw.rectangle([x + 7, y + 3, x + 17, y + 9], fill=color)
    draw.rectangle([x + 14, y + 5, x + 26, y + 10], fill=color)
    shade = rgba((140, 175, 198), 150)
    draw.rectangle([x + 4, y + 12, x + 25, y + 13], fill=shade)


def draw_mountains(
    img: Image.Image,
    offset: float,
    base_y: int,
    color: tuple[int, int, int, int],
    snow: tuple[int, int, int, int] | None = None,
) -> None:
    draw = ImageDraw.Draw(img)
    period = 64
    shift = int(offset) % period
    for i in range(-1, 4):
        x = i * period - shift
        peak_x = x + 22
        draw.polygon(
            [(x - 4, base_y), (peak_x, base_y - 34), (x + period + 4, base_y)],
            fill=color,
        )
        if snow is not None:
            draw.polygon(
                [
                    (peak_x, base_y - 34),
                    (peak_x + 8, base_y - 20),
                    (peak_x + 3, base_y - 22),
                    (peak_x - 1, base_y - 18),
                    (peak_x - 6, base_y - 22),
                ],
                fill=snow,
            )


def draw_pines(
    img: Image.Image,
    offset: float,
    base_y: int,
    color: tuple[int, int, int, int],
    trunk: tuple[int, int, int, int] | None = None,
    spacing: int = 22,
    scale: int = 1,
) -> None:
    draw = ImageDraw.Draw(img)
    shift = int(offset) % spacing
    for i in range(-1, W // spacing + 2):
        x = i * spacing - shift
        h = (18 + ((i * 7) % 3) * 4) * scale
        half = (8 + (i % 2)) * scale
        if trunk is not None:
            draw.rectangle([x - 1, base_y - 4 * scale, x + 1, base_y], fill=trunk)
        draw.polygon([(x, base_y - h), (x - half, base_y - 4 * scale), (x + half, base_y - 4 * scale)], fill=color)
        draw.polygon(
            [(x, base_y - h + 4 * scale), (x - half + 1, base_y - 1 * scale), (x + half - 1, base_y - 1 * scale)],
            fill=color,
        )


def draw_ground(
    img: Image.Image,
    ground_y: int,
    top_color: tuple[int, int, int, int],
    soil_color: tuple[int, int, int, int],
    offset: float = 0.0,
    pattern: int = 0,
) -> None:
    draw = ImageDraw.Draw(img)
    draw.rectangle([0, ground_y, W, H], fill=soil_color)
    draw.rectangle([0, ground_y, W, ground_y + 2], fill=top_color)
    draw.rectangle([0, ground_y + 3, W, ground_y + 4], fill=lerp_color(top_color, soil_color, 0.55))
    shift = int(offset) % 16
    for x in range(-16, W + 16, 16):
        px = x - shift
        if pattern == 0:
            draw.rectangle([px, ground_y + 8, px + 3, ground_y + 9], fill=lerp_color(soil_color, CREAM, 0.12))
            draw.rectangle([px + 8, ground_y + 14, px + 10, ground_y + 15], fill=lerp_color(soil_color, INK, 0.2))
        elif pattern == 1:
            draw.rectangle([px, ground_y - 1, px + 2, ground_y + 1], fill=top_color)
        elif pattern == 2:
            draw.rectangle([px + 2, ground_y + 7, px + 5, ground_y + 8], fill=(80, 59, 74, 255))
            draw.rectangle([px + 4, ground_y + 3, px + 6, ground_y + 9], fill=(96, 92, 116, 255))


def load_player_sheets() -> None:
    for action in ("Idle", "Walk", "Run", "Jump", "Attack 1", "Attack 2", "Attack 3", "Defend"):
        PLAYER_SHEETS[action] = Image.open(PLAYER_DIR / f"{action}.png").convert("RGBA")


def player_frame(action: str, frame: int) -> Image.Image:
    sheet = PLAYER_SHEETS[action]
    count = max(1, sheet.width // 128)
    i = frame % count
    return sheet.crop((i * 128, 60, i * 128 + 80, 128))


def paste_player(
    img: Image.Image,
    action: str,
    frame: int,
    feet_x: int,
    feet_y: int,
    flip: bool = False,
    flash: float = 0.0,
    offset_y: int = 0,
) -> None:
    sprite = player_frame(action, frame)
    if flip:
        sprite = sprite.transpose(Image.Transpose.FLIP_LEFT_RIGHT)
    if flash > 0.0:
        overlay = Image.new("RGBA", sprite.size, (255, 255, 255, 255))
        overlay.putalpha(sprite.getchannel("A"))
        sprite = Image.blend(sprite, overlay, flash)
    img.alpha_composite(sprite, (feet_x - 40, feet_y - 68 + offset_y))


def slime_frame() -> Image.Image:
    global SLIME_IDLE
    if SLIME_IDLE is None:
        sheet = Image.open(SLIME_DIR / "idle.png").convert("RGBA")
        SLIME_IDLE = sheet.crop((27, 29, 55, 47))
    return SLIME_IDLE.copy()


def paste_slime(
    img: Image.Image,
    frame: int,
    feet_x: int,
    feet_y: int,
    flash: float = 0.0,
    squash: float = 1.0,
    alpha: float = 1.0,
) -> None:
    sprite = slime_frame()
    sprite = sprite.resize((sprite.width * 2, sprite.height * 2), Image.Resampling.NEAREST)
    # Subtle idle bounce uses the spritesheet's frame cadence.
    bounce = 1 if (frame // 2) % 2 else 0
    if squash != 1.0:
        nh = max(4, int(sprite.height * squash))
        sprite = sprite.resize((sprite.width, nh), Image.Resampling.NEAREST)
    if flash > 0.0:
        overlay = Image.new("RGBA", sprite.size, (255, 255, 255, 255))
        overlay.putalpha(sprite.getchannel("A"))
        sprite = Image.blend(sprite, overlay, flash)
    if alpha < 1.0:
        a = sprite.getchannel("A").point(lambda v: int(v * alpha))
        sprite.putalpha(a)
    img.alpha_composite(sprite, (feet_x - sprite.width // 2, feet_y - sprite.height + bounce))


def paste_icon(
    img: Image.Image,
    name: str,
    cx: int,
    cy: int,
    scale: float = 2.0,
    alpha: float = 1.0,
) -> None:
    if name not in ICON_SHEETS:
        ICON_SHEETS[name] = Image.open(ICON_DIR / f"{name}.png").convert("RGBA")
    icon = ICON_SHEETS[name]
    pw = max(1, int(round(icon.width * scale)))
    ph = max(1, int(round(icon.height * scale)))
    icon = icon.resize((pw, ph), Image.Resampling.NEAREST)
    if alpha < 1.0:
        icon.putalpha(icon.getchannel("A").point(lambda v: int(v * max(0.0, min(1.0, alpha)))))
    img.alpha_composite(icon, (cx - icon.width // 2, cy - icon.height // 2))


def draw_coin(img: Image.Image, cx: int, cy: int, r: int = 4) -> None:
    draw = ImageDraw.Draw(img)
    draw.ellipse([cx - r, cy - r, cx + r, cy + r], fill=(242, 201, 119, 255), outline=(126, 86, 34, 255))
    draw.rectangle([cx - 1, cy - r + 2, cx, cy + r - 2], fill=(255, 239, 188, 255))


def draw_sparkle(img: Image.Image, cx: int, cy: int, color: tuple[int, int, int, int] = GOLD, size: int = 2) -> None:
    draw = ImageDraw.Draw(img)
    draw.rectangle([cx - size, cy, cx + size, cy], fill=color)
    draw.rectangle([cx, cy - size, cx, cy + size], fill=color)


def draw_slash(img: Image.Image, cx: int, cy: int, radius: int, start: int, end: int, color: tuple[int, int, int, int], width: int = 2) -> None:
    draw = ImageDraw.Draw(img)
    draw.arc([cx - radius, cy - radius, cx + radius, cy + radius], start=start, end=end, fill=color, width=width)


def draw_star(img: Image.Image, cx: int, cy: int, r: int, color: tuple[int, int, int, int]) -> None:
    draw = ImageDraw.Draw(img)
    points = []
    for i in range(8):
        angle = math.pi * i / 4 - math.pi / 2
        rr = r if i % 2 == 0 else r // 2
        points.append((cx + math.cos(angle) * rr, cy + math.sin(angle) * rr))
    draw.polygon(points, fill=color)


def draw_heart(img: Image.Image, cx: int, cy: int, color: tuple[int, int, int, int]) -> None:
    draw = ImageDraw.Draw(img)
    draw.rectangle([cx - 3, cy - 1, cx + 3, cy + 2], fill=color)
    draw.rectangle([cx - 2, cy - 2, cx - 1, cy - 1], fill=color)
    draw.rectangle([cx + 1, cy - 2, cx + 2, cy - 1], fill=color)
    draw.rectangle([cx - 1, cy + 3, cx + 1, cy + 3], fill=color)


def smoothstep(a: float, b: float | None = None, x: float | None = None) -> float:
    if b is not None and x is not None:
        if b == a:
            return 1.0 if x >= b else 0.0
        a = (x - a) / (b - a)
    u = max(0.0, min(1.0, a))
    return u * u * (3.0 - 2.0 * u)


def ease_in_out(u: float) -> float:
    return smoothstep(u)


def ease_out(u: float) -> float:
    u = max(0.0, min(1.0, u))
    return 1.0 - (1.0 - u) * (1.0 - u)


def loop_fade(img: Image.Image, t: int, count: int, strength: float = 0.5, width: int = 2) -> Image.Image:
    """Fade both ends of a loop so the jump back to frame 0 is not abrupt."""
    edge = min(t, count - 1 - t)
    if edge >= width:
        return img
    k = strength * (1.0 - edge / width)
    dark = Image.new("RGBA", img.size, INK)
    return Image.blend(img, dark, k)


def crossfade(a: Image.Image, b: Image.Image, u: float) -> Image.Image:
    return Image.blend(a, b, smoothstep(u))


def load_extra_sprites() -> None:
    for name in ("tower_test", "merchant_stall", "crate"):
        STRUCTURE_SPRITES[name] = Image.open(STRUCTURE_DIR / f"{name}.png").convert("RGBA")
    for action in ("Idle", "Attack1", "Attack2", "Take hit", "Death"):
        BOSS_SHEETS[action] = Image.open(BOSS_DIR / f"{action}.png").convert("RGBA")


def paste_structure(
    img: Image.Image,
    name: str,
    cx: int,
    feet_y: int,
    height: int | None = None,
    alpha: float = 1.0,
    flash: float = 0.0,
) -> Image.Image:
    sprite = STRUCTURE_SPRITES[name]
    if height is not None and height != sprite.height:
        scale = height / sprite.height
        sprite = sprite.resize((max(1, int(round(sprite.width * scale))), height), Image.Resampling.NEAREST)
    else:
        sprite = sprite.copy()
    if flash > 0.0:
        overlay = Image.new("RGBA", sprite.size, (255, 255, 255, 255))
        overlay.putalpha(sprite.getchannel("A"))
        sprite = Image.blend(sprite, overlay, flash)
    if alpha < 1.0:
        sprite.putalpha(sprite.getchannel("A").point(lambda v: int(v * max(0.0, min(1.0, alpha)))))
    img.alpha_composite(sprite, (cx - sprite.width // 2, feet_y - sprite.height))
    return sprite


def boss_frame(action: str, frame: int) -> Image.Image:
    sheet = BOSS_SHEETS[action]
    count = max(1, sheet.width // 250)
    i = frame % count
    frame_img = sheet.crop((i * 250, 0, i * 250 + 250, 250))
    # Fixed crop around the wizard; keeps the body still between sheets.
    crop = frame_img.crop((60, 55, 195, 170))
    return crop.resize((94, 80), Image.Resampling.NEAREST)


def paste_boss(
    img: Image.Image,
    action: str,
    frame: int,
    feet_x: int,
    feet_y: int,
    flash: float = 0.0,
    alpha: float = 1.0,
    offset_y: int = 0,
) -> None:
    sprite = boss_frame(action, frame)
    if flash > 0.0:
        overlay = Image.new("RGBA", sprite.size, (255, 255, 255, 255))
        overlay.putalpha(sprite.getchannel("A"))
        sprite = Image.blend(sprite, overlay, flash)
    if alpha < 1.0:
        sprite.putalpha(sprite.getchannel("A").point(lambda v: int(v * max(0.0, min(1.0, alpha)))))
    img.alpha_composite(sprite, (feet_x - sprite.width // 2, feet_y - sprite.height + offset_y))


def draw_telegraph(img: Image.Image, cx: int, feet_y: int, width: int, height: int, progress: float, color: tuple[int, int, int, int]) -> None:
    layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    a = int(70 + 140 * max(0.0, min(1.0, progress)))
    d.ellipse([cx - width, feet_y - height, cx + width, feet_y + 2], fill=(color[0], color[1], color[2], a), outline=color)
    img.alpha_composite(layer)


def draw_particles(img: Image.Image, cx: int, cy: int, age: float, color: tuple[int, int, int, int], count: int = 8) -> None:
    layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    fade = max(0.0, 1.0 - age)
    a = int(255 * fade)
    for i in range(count):
        ang = i * math.tau / count + 0.4
        dist = 4 + age * 22 + (i % 2) * 3
        px = int(cx + math.cos(ang) * dist)
        py = int(cy + math.sin(ang) * dist * 0.65 - age * 4)
        size = 2 if i % 3 == 0 else 1
        d.rectangle([px, py, px + size, py + size], fill=(color[0], color[1], color[2], a))
    img.alpha_composite(layer)


# ---------------------------------------------------------------------------
# 1. Goal: endless run, distance and coins
# ---------------------------------------------------------------------------


def make_goal() -> list[Image.Image]:
    frames: list[Image.Image] = []
    for t in range(FRAMES):
        img = vertical_gradient((113, 190, 230, 255), (188, 226, 243, 255))
        draw = ImageDraw.Draw(img)
        # Sun.
        draw.ellipse([142, 10, 162, 30], fill=(255, 236, 160, 255), outline=(255, 247, 222, 255))
        # Clouds drift seamlessly (192 px per loop).
        cloud(draw, (10 - t * 8) % 192 - 22, 14, (232, 244, 250, 235))
        cloud(draw, (132 - t * 8) % 192 - 22, 8, (242, 250, 253, 220))
        # Far mountains and pines move by whole periods over the loop.
        draw_mountains(img, t * (64.0 / FRAMES), 76, (126, 148, 172, 255), (230, 238, 245, 255))
        draw_pines(img, t * 2.0, 76, (68, 108, 104, 255), spacing=24)
        draw_ground(img, 76, GREEN, SOIL, offset=t * 4.0)
        # Small flowers scroll by.
        for i in range(4):
            fx = (i * 44 - t * (176.0 / FRAMES)) % 176.0 - 8.0
            draw.rectangle([int(fx), 80, int(fx) + 1, 82], fill=(40, 80, 56, 255))
            draw.rectangle([int(fx) - 1, 79, int(fx) + 2, 80], fill=CREAM)
        # Hero walking; next to the grass line.
        paste_player(img, "Walk", t, 63, 90)
        # Soft loot sparkles behind the hero (no popping on/off).
        for i in range(2):
            glow = 0.5 + 0.5 * math.sin(t * 0.9 + i * 2.1)
            col = lerp_color((86, 132, 110, 255), GOLD, glow)
            draw_sparkle(img, 30 - i * 7, 74 + i * 6, col, size=1)
        # Distance pill and coin counter.
        panel(img, (6, 5, 54, 21), PANEL, GOLD, 3)
        draw_text(img, 11, 9, f"{t * 2} M", CREAM, 1)
        panel(img, (128, 5, 170, 21), PANEL, GOLD, 3)
        draw_coin(img, 137, 13, 4)
        draw_text(img, 145, 9, str(12 + (t // 4)), GOLD, 1)
        img = loop_fade(img, t, FRAMES, 0.45, 2)
        ImageDraw.Draw(img).rectangle([0, 0, W - 1, H - 1], outline=INK)
        frames.append(img)
    return frames


# ---------------------------------------------------------------------------
# 2. Controls: move, jump, guard/parry, attack
# ---------------------------------------------------------------------------


def make_controls() -> list[Image.Image]:
    frames: list[Image.Image] = []

    def phase_glow(t: int, start: int, end: int, edge: float = 1.4) -> float:
        if start <= t < end:
            return 1.0
        if start - edge <= t < start:
            return smoothstep((t - (start - edge)) / edge)
        if end <= t < end + edge:
            return 1.0 - smoothstep((t - end) / edge)
        return 0.0

    for t in range(FRAMES):
        img = vertical_gradient((42, 40, 82, 255), (91, 74, 120, 255))
        draw = ImageDraw.Draw(img)
        draw_mountains(img, t * (64.0 / FRAMES), 76, (54, 52, 92, 255), (143, 139, 174, 255))
        draw_pines(img, t * 2.0, 76, (38, 52, 70, 255), spacing=24)
        draw_ground(img, 76, (62, 118, 86, 255), (40, 65, 57, 255), offset=t * 4.0)
        # Keycap strip at the top (active keys fade in and out smoothly).
        phase = t // 6
        key_y = 5
        row = [("A", 12), ("D", 28), ("SPACE", 59), ("SHIFT", 94), ("LMB", 124), ("RMB", 152), ("E", 169)]
        glows = {
            "A": phase_glow(t, 0, 6),
            "D": phase_glow(t, 0, 6),
            "SPACE": phase_glow(t, 6, 12),
            "LMB": phase_glow(t, 12, 18),
            "RMB": phase_glow(t, 18, 24),
            "E": phase_glow(t, 18, 24),
        }
        for label, cx in row:
            keycap(img, cx, key_y, label, glows.get(label, 0.0))
        if phase == 1:
            step = (t - 6) / 5.0
            dy = -int(22 * math.sin(math.pi * step))
        else:
            dy = 0
        # Shadow shrinks while jumping.
        shadow_w = 12 - int(abs(dy) * 0.25)
        draw.ellipse([68 - shadow_w, 86, 68 + shadow_w, 91], fill=(20, 18, 30, 120))
        if phase == 0:
            step = t % 6
            fx = 68 + (step - 2) * 3
            flip = step < 3
            paste_player(img, "Walk", t, fx, 90, flip=flip)
        elif phase == 1:
            paste_player(img, "Jump", t, 68, 90, offset_y=dy)
        elif phase == 2:
            paste_player(img, "Attack 1", (t - 12) + 1, 68, 90)
            if (t - 12) in (1, 2, 3):
                k = (t - 12) / 3.0
                draw_slash(img, 82, 64, 13 + int(k * 5), -78 - int(k * 28), 12 + int(k * 12), GOLD, 2)
                draw_sparkle(img, 92 + int(k * 4), 64, CREAM, 2)
        else:
            paste_player(img, "Defend", (t - 18) + 1, 68, 90)
            if (t - 18) >= 2:
                pulse = 0.5 + 0.5 * math.sin((t - 18) * 1.4)
                draw_star(img, 86, 68, 6 + int(pulse * 3), CYAN)
                draw_star(img, 86, 68, 2 + int(pulse * 2), CREAM)
                draw_sparkle(img, 78, 60, GOLD, 1)
        img = loop_fade(img, t, FRAMES, 0.45, 2)
        ImageDraw.Draw(img).rectangle([0, 0, W - 1, H - 1], outline=INK)
        frames.append(img)
    return frames


# ---------------------------------------------------------------------------
# 3. World: biomes, day/night, distance
# ---------------------------------------------------------------------------


def world_palette(t: float) -> tuple[tuple[int, int, int, int], ...]:
    day = (
        (113, 190, 230, 255),
        (188, 226, 243, 255),
        (126, 148, 172, 255),
        GREEN,
        SOIL,
        (68, 108, 104, 255),
    )
    red = (
        (218, 116, 88, 255),
        (255, 201, 149, 255),
        (166, 86, 96, 255),
        (168, 84, 58, 255),
        (92, 52, 48, 255),
        (120, 52, 54, 255),
    )
    night = (
        (14, 18, 44, 255),
        (38, 45, 88, 255),
        (42, 48, 84, 255),
        (184, 196, 220, 255),
        (89, 96, 132, 255),
        (48, 58, 84, 255),
    )
    stops = [day, red, night, red, day]
    u = (t % FRAMES) / FRAMES * 4.0
    i = int(u) % 4
    f = smoothstep(u - int(u))
    a, b = stops[i], stops[i + 1]
    return tuple(lerp_color(a[k], b[k], f) for k in range(len(day)))  # type: ignore[return-value]


def make_world() -> list[Image.Image]:
    frames: list[Image.Image] = []
    for t in range(FRAMES):
        sky_top, sky_bot, far, ground, soil, pines = world_palette(float(t))
        img = vertical_gradient(sky_top, sky_bot)
        draw = ImageDraw.Draw(img)
        # Periodic night factor: 0 at dawn, 1 at midnight, 0 again at the loop seam.
        night = 0.5 - 0.5 * math.cos(math.tau * t / FRAMES)
        sun_alpha = 1.0 - night
        moon_alpha = night
        # Sun and moon crossfade on a transparent layer.
        sky_layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        sd = ImageDraw.Draw(sky_layer)
        if sun_alpha > 0.01:
            sd.ellipse([140, 10, 158, 28], fill=(255, 232, 155, int(255 * sun_alpha)))
        if moon_alpha > 0.01:
            sd.ellipse([138, 10, 156, 28], fill=(232, 238, 255, int(255 * moon_alpha)))
            sd.ellipse([143, 7, 160, 24], fill=(sky_top[0], sky_top[1], sky_top[2], int(235 * moon_alpha)))
        if night > 0.02:
            for i in range(7):
                sx = (i * 27 + 11) % (W - 16) + 6
                sy = (i * 13 + 5) % 26 + 5
                twinkle = 0.55 + 0.45 * math.sin(t * 0.8 + i * 1.7)
                a = int(255 * night * max(0.0, twinkle))
                sd.rectangle([sx, sy, sx + 1, sy + 1], fill=(236, 240, 255, a))
        img.alpha_composite(sky_layer)
        # Background layers.
        draw_mountains(img, t * (64.0 / FRAMES), 76, far, lerp_color(far, CREAM, 0.35))
        draw_pines(img, t * 2.0, 76, pines, spacing=24)
        # Castle slides smoothly across the scene (off-screen at both loop ends).
        castle_x = 190 - t * 11
        if -34 < castle_x < W + 34:
            castle_col = lerp_color(pines, INK, 0.35)
            draw.rectangle([castle_x, 48, castle_x + 26, 76], fill=castle_col)
            for bx in range(castle_x, castle_x + 27, 8):
                draw.rectangle([bx, 43, bx + 4, 49], fill=castle_col)
            draw.rectangle([castle_x + 10, 60, castle_x + 16, 76], fill=INK)
            draw.rectangle([castle_x + 12, 64, castle_x + 14, 71], fill=GOLD)
        draw_ground(img, 76, ground, soil, offset=t * 4.0, pattern=0)
        # Snowflakes during night, faded with the night factor.
        if night > 0.02:
            flake_layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
            fd = ImageDraw.Draw(flake_layer)
            for i in range(12):
                sx = (i * 17 + t * 3) % W
                sy = (i * 23 + t * 2) % 70
                fd.rectangle([sx, sy, sx + 1, sy + 1], fill=(244, 247, 255, int(220 * night)))
            img.alpha_composite(flake_layer)
        paste_player(img, "Walk", t, 62, 90)
        # Distance pill.
        panel(img, (6, 5, 54, 21), PANEL, GOLD, 3)
        draw_text(img, 11, 9, f"{max(0, t * 4)} M", CREAM, 1)
        img = loop_fade(img, t, FRAMES, 0.4, 2)
        ImageDraw.Draw(img).rectangle([0, 0, W - 1, H - 1], outline=INK)
        frames.append(img)
    return frames


# ---------------------------------------------------------------------------
# 4. Combat: three-hit combo, enemy health and parry
# ---------------------------------------------------------------------------


def make_combat() -> list[Image.Image]:
    frames: list[Image.Image] = []
    enemy_hp_display = 1.0
    st_display = 0.85
    for t in range(FRAMES):
        img = vertical_gradient((58, 74, 106, 255), (112, 138, 156, 255))
        draw = ImageDraw.Draw(img)
        draw_mountains(img, t * (64.0 / FRAMES), 76, (72, 88, 120, 255), (170, 186, 204, 255))
        draw_pines(img, t * 2.0, 76, (46, 68, 76, 255), spacing=26)
        draw_ground(img, 76, (72, 128, 88, 255), (42, 68, 56, 255), offset=t * 4.0, pattern=0)
        # HUD bars.
        panel(img, (6, 5, 76, 21), PANEL, SLATE, 3)
        draw_text(img, 10, 8, "HP", CREAM, 1)
        draw.rectangle([27, 8, 71, 13], fill=(52, 35, 45, 255))
        hp_ratio = 1.0
        draw.rectangle([28, 9, 28 + int(42 * hp_ratio), 12], fill=RED)
        draw_text(img, 10, 14, "ST", (160, 220, 170, 255), 1)
        draw.rectangle([27, 15, 71, 19], fill=(36, 48, 42, 255))
        st_target = 0.55 if t >= 21 else 0.85
        st_display += (st_target - st_display) * 0.4
        draw.rectangle([28, 16, 28 + int(42 * st_display), 18], fill=(104, 210, 132, 255))

        enemy_x = 124
        enemy_visible = True
        enemy_flash = 0.0
        enemy_squash = 1.0
        enemy_alpha = 1.0
        hero_action = "Idle"
        hero_frame = t
        slash = None
        damage_events = []
        parry = False
        # Enemy health: hits at 3, 9 and 14; a new slime walks in during 18-23.
        if t < 3:
            enemy_hp = 100
        elif t < 9:
            enemy_hp = 70
        elif t < 14:
            enemy_hp = 40
        else:
            enemy_hp = 0

        if t <= 5:
            hero_action = "Attack 1"
            hero_frame = t
            if t in (2, 3):
                slash = (82, 64, 14, -70, 15, GOLD)
            if t == 3:
                enemy_flash = 0.85
                damage_events.append(("-12", 3))
        elif t <= 11:
            hero_action = "Attack 2"
            hero_frame = t - 6
            if t in (8, 9):
                slash = (82, 66, 15, 15, 100, GOLD)
            if t == 9:
                enemy_flash = 0.85
                damage_events.append(("-14", 9))
        elif t <= 17:
            hero_action = "Attack 3"
            hero_frame = t - 12
            if t in (13, 14, 15):
                k = (t - 12) / 4.0
                draw_slash(img, 72, 68, 17 + int(k * 4), -40, 40, GOLD, 2)
                draw_sparkle(img, 98, 68, CREAM, 2)
            if t == 14:
                enemy_flash = 1.0
                damage_events.append(("-22", 14))
                enemy_squash = 0.85
            elif t == 15:
                enemy_squash = 0.68
                enemy_alpha = 0.85
            elif t == 16:
                enemy_squash = 0.5
                enemy_alpha = 0.55
            elif t == 17:
                enemy_squash = 0.35
                enemy_alpha = 0.25
        else:
            hero_action = "Defend"
            hero_frame = t - 18
            # New slime enters from the right edge with eased motion.
            enter = ease_out((t - 17) / 7.0)
            enemy_x = int(124 + (1.0 - enter) * 68)
            enemy_visible = enter > 0.02
            enemy_hp = int(100 * min(1.0, enter * 1.3))
            if t in (19, 20):
                slash = (104, 68, 12, 110, 250, RED)
            elif t >= 21:
                parry = True

        # Enemy health bar drains quickly and refills as the new slime walks in.
        target_ratio = max(0.0, min(1.0, enemy_hp / 100.0))
        enemy_hp_display += (target_ratio - enemy_hp_display) * 0.55
        panel(img, (104, 4, 154, 14), PANEL, SLATE, 2)
        ratio = enemy_hp_display
        if ratio > 0.005:
            draw.rectangle([107, 7, 107 + int(35 * ratio), 10], fill=(206, 76, 76, 255))

        # Shadows.
        draw.ellipse([43, 86, 67, 90], fill=(20, 18, 30, 120))
        if enemy_visible:
            draw.ellipse([enemy_x - 16, 86, enemy_x + 16, 90], fill=(20, 18, 30, 110))
        hero_flash = 0.0
        if parry:
            hero_flash = {21: 0.42, 22: 0.22, 23: 0.08}.get(t, 0.0)
        paste_player(img, hero_action, hero_frame, 56, 90, flash=hero_flash)
        if enemy_visible:
            paste_slime(
                img,
                t,
                enemy_x,
                90,
                flash=enemy_flash,
                squash=enemy_squash if 14 <= t <= 16 else 1.0,
                alpha=enemy_alpha,
            )
        # Death particles fade over four frames instead of popping out.
        if 14 <= t <= 17:
            age = (t - 14) / 4.0
            draw_particles(img, 124, 78, age, (150, 230, 150, 255), count=9)
        if slash is not None:
            cx, cy, radius, start, end, color = slash
            draw_slash(img, cx, cy, radius, start, end, color, 2)
        # Damage numbers linger for a few frames and drift up.
        for text, hit_t in damage_events:
            age = t - hit_t
            if 0 <= age <= 2:
                draw_text(img, 116, 40 - age * 2, text, GOLD, 1)
        if parry:
            age = t - 21
            pulse = 0.5 + 0.5 * math.sin(age * 1.6)
            draw_star(img, 78, 68, 7 + int(pulse * 3) + age, GOLD)
            draw_star(img, 78, 68, 3, CREAM)
            for i in range(4):
                angle = math.pi / 2 + i * math.pi / 2
                sx = int(78 + math.cos(angle) * (12 + pulse * 3 + age * 2))
                sy = int(68 + math.sin(angle) * (12 + pulse * 3 + age * 2))
                draw_sparkle(img, sx, sy, CYAN, 1)
            draw_text(img, 58, 22 - age, "PARRY!", CREAM, 1)
        img = loop_fade(img, t, FRAMES, 0.45, 2)
        ImageDraw.Draw(img).rectangle([0, 0, W - 1, H - 1], outline=INK)
        frames.append(img)
    return frames


# ---------------------------------------------------------------------------
# 5. Items and shop: loot, 3 consumable slots, using slot 1, buying
# ---------------------------------------------------------------------------


def _slot_box(img: Image.Image, x: int, y: int, label: str, active: bool | float = False) -> None:
    draw = ImageDraw.Draw(img)
    glow = float(active) if not isinstance(active, bool) else (1.0 if active else 0.0)
    glow = max(0.0, min(1.0, glow))
    border = lerp_color(SLATE, GOLD, glow)
    fill = lerp_color(PANEL, PANEL_LIGHT, glow)
    draw.rounded_rectangle([x, y, x + 33, y + 33], radius=3, fill=fill, outline=border, width=2 if glow > 0.5 else 1)
    # Slot number in a tiny badge.
    draw.rectangle([x + 1, y + 1, x + 8, y + 8], fill=INK)
    draw_text(img, x + 3, y + 2, label, lerp_color(CREAM, GOLD, glow), 1, shadow=False)


def _ease_out(u: float) -> float:
    u = max(0.0, min(1.0, u))
    return 1 - (1 - u) * (1 - u)


def make_items() -> list[Image.Image]:
    frames: list[Image.Image] = []
    slot_x = [31, 71, 111]
    slot_y = 46
    target_centers = [(slot_x[i] + 17, slot_y + 17) for i in range(3)]
    for t in range(FRAMES):
        img = vertical_gradient((26, 22, 43, 255), (34, 29, 50, 255))
        draw = ImageDraw.Draw(img)
        # Subtle diagonal grid.
        for gy in range(0, H, 12):
            for gx in range(0, W, 12):
                if (gx // 12 + gy // 12) % 2 == 0:
                    draw.rectangle([gx, gy, gx + 11, gy + 11], fill=(30, 26, 47, 255))
        # Coin counter (top right).
        panel(img, (128, 5, 170, 21), PANEL, GOLD, 3)
        draw_coin(img, 137, 13, 4)
        draw_text(img, 145, 9, "35", GOLD, 1)
        # Health bar (top left).
        panel(img, (6, 5, 70, 20), PANEL, SLATE, 3)
        draw_heart(img, 16, 12, RED)
        draw.rectangle([25, 9, 64, 15], fill=(52, 35, 45, 255))
        hp_ratio = 0.35 if t < 11 else min(1.0, 0.35 + 0.65 * smoothstep((t - 11) / 5.0))
        draw.rectangle([26, 10, 26 + int(38 * hp_ratio), 14], fill=(222, 86, 86, 255))
        # Passive chip (top center): empty until the passive flies in at 16-21.
        lock = smoothstep((t - 19) / 4.0) if t >= 19 else 0.0
        chip_border = lerp_color(SLATE, GOLD, lock)
        draw.rounded_rectangle([82, 4, 118, 38], radius=3, fill=PANEL, outline=chip_border, width=2 if lock > 0.5 else 1)

        # Slots.
        active_slot = 0.0
        if 9 <= t <= 14:
            active_slot = smoothstep((t - 9) / 2.0) * (1.0 - smoothstep((t - 12) / 2.5))
        for i, sx in enumerate(slot_x):
            _slot_box(img, sx, slot_y, str(i + 1), active_slot if i == 0 else 0.0)
        # Consumable icons enter from above the preview and fly into their slots.
        entries = [
            ("healthW", 0, 0, 3),
            ("fireW", 1, 2, 3),
            ("shieldW", 2, 4, 3),
        ]
        for name, idx, start_t, dur in entries:
            if t < start_t:
                continue
            u = ease_out((t - start_t) / dur)
            tx, ty = target_centers[idx]
            if name == "healthW" and 11 <= t <= 14:
                k = smoothstep((t - 11) / 3.0)
                paste_icon(img, name, tx, ty, 2.0 - 0.7 * k, 1.0 - k)
                continue
            paste_icon(img, name, tx, ty, 0.7 + 1.3 * u, u)
        # Key 1 press flash + heal particles.
        key1_glow = smoothstep((t - 9) / 2.0) * (1.0 - smoothstep((t - 12) / 2.5))
        keycap(img, slot_x[0] + 17, 82, "1", key1_glow, h=11)
        keycap(img, slot_x[1] + 17, 82, "2", False, h=11)
        keycap(img, slot_x[2] + 17, 82, "3", False, h=11)
        if 11 <= t <= 15:
            age = (t - 11) / 4.0
            draw_particles(img, target_centers[0][0], target_centers[0][1], age, (150, 240, 165, 255), count=7)
        # Passive icon drops from above and equips into the top-center chip.
        if t >= 16:
            u = ease_out((t - 16) / 5.0)
            px = 100
            py = int(-18 + (21 + 18) * u)
            paste_icon(img, "boostW", px, py, 2.0)
            if t >= 21:
                pulse = 0.5 + 0.5 * math.sin((t - 21) * 1.4)
                draw_sparkle(img, 84, 8, lerp_color((86, 70, 48, 255), GOLD, pulse), 1)
                draw_sparkle(img, 116, 34, lerp_color((86, 70, 48, 255), CREAM, pulse), 1)
        img = loop_fade(img, t, FRAMES, 0.45, 2)
        ImageDraw.Draw(img).rectangle([0, 0, W - 1, H - 1], outline=INK)
        frames.append(img)
    return frames


# ---------------------------------------------------------------------------
# 6. Saving: pause -> save and quit -> 3 slots -> continue
# ---------------------------------------------------------------------------


def _floppy(img: Image.Image, cx: int, cy: int, color: tuple[int, int, int, int] = CREAM) -> None:
    draw = ImageDraw.Draw(img)
    draw.rectangle([cx - 5, cy - 5, cx + 5, cy + 5], fill=color)
    draw.rectangle([cx - 3, cy - 5, cx + 2, cy - 1], fill=PANEL)
    draw.rectangle([cx - 2, cy, cx + 2, cy + 4], fill=PANEL_LIGHT)


def _gear(img: Image.Image, cx: int, cy: int, color: tuple[int, int, int, int] = CREAM) -> None:
    draw = ImageDraw.Draw(img)
    draw.rectangle([cx - 4, cy - 1, cx + 4, cy + 1], fill=color)
    draw.rectangle([cx - 1, cy - 4, cx + 1, cy + 4], fill=color)
    draw.rectangle([cx - 3, cy - 3, cx + 3, cy + 3], fill=color)
    draw.rectangle([cx - 1, cy - 1, cx + 1, cy + 1], fill=PANEL)


def _play(img: Image.Image, cx: int, cy: int, color: tuple[int, int, int, int] = CREAM) -> None:
    draw = ImageDraw.Draw(img)
    draw.polygon([(cx - 3, cy - 4), (cx + 4, cy), (cx - 3, cy + 4)], fill=color)


def _folder(img: Image.Image, cx: int, cy: int, color: tuple[int, int, int, int] = CREAM) -> None:
    draw = ImageDraw.Draw(img)
    draw.rectangle([cx - 5, cy - 3, cx + 5, cy + 4], fill=color)
    draw.rectangle([cx - 5, cy - 5, cx - 1, cy - 2], fill=color)


def _plus(img: Image.Image, cx: int, cy: int, color: tuple[int, int, int, int] = CREAM) -> None:
    draw = ImageDraw.Draw(img)
    draw.rectangle([cx - 4, cy - 1, cx + 4, cy + 1], fill=color)
    draw.rectangle([cx - 1, cy - 4, cx + 1, cy + 4], fill=color)


def _check(img: Image.Image, cx: int, cy: int, color: tuple[int, int, int, int] = GOLD) -> None:
    draw = ImageDraw.Draw(img)
    draw.rectangle([cx - 4, cy, cx - 2, cy + 2], fill=color)
    draw.rectangle([cx - 1, cy + 2, cx + 1, cy + 4], fill=color)
    draw.rectangle([cx + 1, cy - 2, cx + 4, cy + 1], fill=color)


def _row(img: Image.Image, x: int, y: int, w: int, icon: str, label: str, active: bool | float) -> None:
    draw = ImageDraw.Draw(img)
    glow = float(active) if not isinstance(active, bool) else (1.0 if active else 0.0)
    glow = max(0.0, min(1.0, glow))
    fill = lerp_color(PANEL, PANEL_LIGHT, glow)
    border = lerp_color((74, 68, 94, 255), GOLD, glow)
    draw.rounded_rectangle([x, y, x + w, y + 12], radius=2, fill=fill, outline=border)
    icon_color = lerp_color((210, 214, 226, 255), GOLD, glow)
    cx, cy = x + 9, y + 6
    if icon == "play":
        _play(img, cx, cy, icon_color)
    elif icon == "gear":
        _gear(img, cx, cy, icon_color)
    elif icon == "save":
        _floppy(img, cx, cy, icon_color)
    elif icon == "folder":
        _folder(img, cx, cy, icon_color)
    elif icon == "plus":
        _plus(img, cx, cy, icon_color)
    elif icon == "check":
        _check(img, cx, cy, icon_color)
    draw_text(img, x + 19, y + 3, label, icon_color, 1, shadow=False)


def make_saves() -> list[Image.Image]:
    def base_scene() -> Image.Image:
        img = vertical_gradient((23, 19, 38, 255), (34, 29, 52, 255))
        draw = ImageDraw.Draw(img)
        for gy in range(0, H, 12):
            for gx in range(0, W, 12):
                if (gx // 12 + gy // 12) % 2 == 0:
                    draw.rectangle([gx, gy, gx + 11, gy + 11], fill=(27, 23, 44, 255))
        return img

    def render_pause(t: int) -> Image.Image:
        img = base_scene()
        draw = ImageDraw.Draw(img)
        keycap(img, 18, 6, "ESC", True, h=13)
        panel(img, (28, 18, 148, 78), PANEL, GOLD, 4)
        # Smooth selection hand-off between rows.
        g1 = max(0.0, 1.0 - max(0, t - 1) / 1.5)
        g2 = smoothstep((t - 1) / 1.5) * (1.0 - smoothstep((t - 3) / 1.5))
        g3 = smoothstep((t - 3) / 1.5)
        _row(img, 36, 24, 104, "play", "RESUME", g1)
        _row(img, 36, 40, 104, "gear", "SETTINGS", g2)
        _row(img, 36, 56, 104, "save", "SAVE & QUIT", g3)
        if t >= 5:
            pulse = 0.5 + 0.5 * math.sin((t - 5) * 1.5)
            layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
            ld = ImageDraw.Draw(layer)
            ld.rectangle([35, 55, 141, 69], outline=(255, 247, 222, int(60 + 80 * pulse)))
            img.alpha_composite(layer)
            draw_sparkle(img, 146, 57, GOLD, 2)
            draw.polygon([(88, 80), (82, 74), (94, 74)], fill=GOLD)
        return img

    def render_slots(t: int) -> Image.Image:
        img = base_scene()
        draw = ImageDraw.Draw(img)
        panel(img, (16, 16, 160, 80), PANEL, SLATE, 4)
        draw_text(img, 67, 20, "3 SLOTS", CREAM, 1)
        for i in range(3):
            x = 28 + i * 43
            active = smoothstep((t - 8) / 2.0) if i == 1 else 0.0
            border = lerp_color(SLATE, GOLD, active)
            fill = lerp_color(PANEL, PANEL_LIGHT, active)
            draw.rounded_rectangle([x, 28, x + 32, 66], radius=3, fill=fill, outline=border, width=2 if active > 0.5 else 1)
            draw_text(img, x + 13, 52, str(i + 1), GOLD if active > 0.5 else CREAM, 1)
            if i == 1 and t >= 9:
                layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
                ld = ImageDraw.Draw(layer)
                a = int(255 * smoothstep((t - 9) / 2.0))
                c = (GOLD[0], GOLD[1], GOLD[2], a)
                ld.rectangle([x + 12, 40, x + 14, 42], fill=c)
                ld.rectangle([x + 15, 42, x + 17, 44], fill=c)
                ld.rectangle([x + 17, 38, x + 20, 41], fill=c)
                img.alpha_composite(layer)
                draw.rectangle([x + 4, 64, x + 28, 65], fill=lerp_color(PANEL, GOLD, active))
        if t < 11:
            draw_sparkle(img, 88, 26, GOLD, 2)
        if t >= 11:
            draw.polygon([(158, 48), (152, 42), (152, 54)], fill=GOLD)
        return img

    def render_menu(t: int) -> Image.Image:
        img = base_scene()
        draw = ImageDraw.Draw(img)
        panel(img, (18, 18, 158, 78), PANEL, GOLD, 4)
        glow = smoothstep((t - 19) / 3.0)
        _row(img, 26, 24, 124, "play", "CONTINUE", glow)
        _row(img, 26, 41, 124, "folder", "LOAD", 0.0)
        _row(img, 26, 58, 124, "plus", "NEW GAME", 0.0)
        if t < 20:
            u = ease_out((t - 15) / 5.0)
            cx = int(88 + (132 - 88) * u)
            cy = int(47 + (30 - 47) * u)
            _check(img, cx, cy, GOLD)
        if t >= 20:
            pulse = 0.5 + 0.5 * math.sin((t - 20) * 1.4)
            layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
            ld = ImageDraw.Draw(layer)
            ld.rectangle([25, 23, 151, 37], outline=(255, 247, 222, int(70 + 70 * pulse)))
            img.alpha_composite(layer)
            draw_sparkle(img, 142, 30, GOLD, 2)
        return img

    frames: list[Image.Image] = []
    dark = Image.new("RGBA", (W, H), (18, 15, 30, 255))
    for t in range(FRAMES):
        if t <= 6:
            img = render_pause(t)
        elif t == 7:
            img = Image.blend(render_pause(6), dark, 0.68)
        elif t == 8:
            img = Image.blend(render_slots(8), dark, 0.25)
        elif t <= 13:
            img = render_slots(t)
        elif t == 14:
            img = Image.blend(render_slots(13), dark, 0.68)
        elif t == 15:
            img = Image.blend(render_menu(15), dark, 0.25)
        else:
            img = render_menu(t)
        img = loop_fade(img, t, FRAMES, 0.45, 2)
        ImageDraw.Draw(img).rectangle([0, 0, W - 1, H - 1], outline=INK)
        frames.append(img)
    return frames


# ---------------------------------------------------------------------------
# 7. Days: 5 min day, 3 min night, day counter and cycle bar
# ---------------------------------------------------------------------------


def make_days() -> list[Image.Image]:
    frames: list[Image.Image] = []
    day_len = 19
    for t in range(NEW_FRAMES):
        night_in = smoothstep((t - 17) / 4.0)
        night_out = 1.0 - smoothstep((t - 27) / 3.0)
        night = night_in * night_out
        day_top = (113, 190, 230, 255)
        day_bot = (188, 226, 243, 255)
        night_top = (14, 18, 44, 255)
        night_bot = (38, 45, 88, 255)
        sky_top = lerp_color(day_top, night_top, night)
        sky_bot = lerp_color(day_bot, night_bot, night)
        warm = 4.0 * night * (1.0 - night)
        sky_top = lerp_color(sky_top, (226, 132, 96, 255), warm * 0.45)
        sky_bot = lerp_color(sky_bot, (255, 196, 142, 255), warm * 0.45)
        img = vertical_gradient(sky_top, sky_bot)
        draw = ImageDraw.Draw(img)
        # Stars and night overlay.
        sky_layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        sd = ImageDraw.Draw(sky_layer)
        if night > 0.02:
            for i in range(8):
                sx = (i * 23 + 9) % (W - 16) + 6
                sy = (i * 11 + 4) % 24 + 5
                tw = 0.55 + 0.45 * math.sin(t * 0.7 + i * 1.9)
                sd.rectangle([sx, sy, sx + 1, sy + 1], fill=(236, 240, 255, int(255 * night * max(0.0, tw))))
        # Sun path during the day, otherwise it hides and reappears at dawn on the left.
        sun_alpha = max(0.0, 1.0 - smoothstep(17.0, 20.0, t)) * (1.0 - night)
        if t >= 27:
            sun_alpha = 1.0 - night
        if sun_alpha > 0.01:
            day_u = min(1.0, t / day_len) if t < 27 else 0.0
            sun_x = 18 + 140 * day_u
            sun_y = 40 - 26 * math.sin(math.pi * day_u)
            sd.ellipse([sun_x - 8, sun_y - 8, sun_x + 8, sun_y + 8], fill=(255, 232, 155, int(255 * sun_alpha)))
        # Moon path during the night.
        if night > 0.01:
            night_u = min(1.0, max(0.0, (t - 17) / 13.0))
            moon_x = 20 + 136 * night_u
            moon_y = 38 - 24 * math.sin(math.pi * night_u)
            sd.ellipse([moon_x - 8, moon_y - 8, moon_x + 8, moon_y + 8], fill=(232, 238, 255, int(255 * night)))
            sd.ellipse([moon_x - 3, moon_y - 11, moon_x + 13, moon_y + 5], fill=(sky_top[0], sky_top[1], sky_top[2], int(230 * night)))
        img.alpha_composite(sky_layer)
        # Landscape.
        ground = lerp_color(GREEN, (84, 96, 126, 255), night)
        soil = lerp_color(SOIL, (52, 58, 86, 255), night)
        pines = lerp_color((68, 108, 104, 255), (38, 48, 76, 255), night)
        draw_mountains(img, t * (64.0 / NEW_FRAMES), 76, lerp_color((126, 148, 172, 255), (46, 54, 86, 255), night), lerp_color((230, 238, 245, 255), (150, 162, 194, 255), night))
        draw_pines(img, t * 2.0, 76, pines, spacing=24)
        draw_ground(img, 76, ground, soil, offset=t * 4.0)
        # Fireflies at night.
        if night > 0.05:
            for i in range(5):
                fx = 24 + i * 31 + math.sin(t * 0.6 + i) * 5
                fy = 58 + math.sin(t * 0.9 + i * 1.7) * 5
                a = int(255 * night * (0.55 + 0.45 * math.sin(t * 1.3 + i)))
                layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
                ImageDraw.Draw(layer).rectangle([int(fx), int(fy), int(fx) + 1, int(fy) + 1], fill=(255, 236, 140, max(0, a)))
                img.alpha_composite(layer)
        paste_player(img, "Walk", t, 62, 90)
        # Day counter pill (DAY 1 -> DAY 2 at dawn).
        panel(img, (6, 5, 56, 21), PANEL, GOLD, 3)
        draw_text(img, 11, 9, "DAY 1" if t < 27 else "DAY 2", CREAM, 1)
        if t >= 27:
            pulse = smoothstep((t - 27) / 2.0)
            draw_sparkle(img, 54, 7, lerp_color(SLATE, GOLD, pulse), 1)
        # 5:3 day/night cycle bar.
        panel(img, (108, 5, 170, 21), PANEL, GOLD, 3)
        bar_x0, bar_x1 = 112, 166
        bar_w = bar_x1 - bar_x0
        day_w = int(bar_w * 5 / 8)
        draw.rectangle([bar_x0, 10, bar_x0 + day_w, 14], fill=(242, 201, 119, 255))
        draw.rectangle([bar_x0 + day_w + 1, 10, bar_x1, 14], fill=(74, 86, 130, 255))
        marker_x = bar_x0 + int(bar_w * t / (NEW_FRAMES - 1))
        draw.rectangle([marker_x, 8, marker_x + 1, 16], fill=CREAM)
        img = loop_fade(img, t, NEW_FRAMES, 0.45, 2)
        ImageDraw.Draw(img).rectangle([0, 0, W - 1, H - 1], outline=INK)
        frames.append(img)
    return frames


# ---------------------------------------------------------------------------
# 8. Structures: castle gate, dungeon stairs, merchant stall and crate
# ---------------------------------------------------------------------------


def _meadow_bg(offset: float) -> Image.Image:
    img = vertical_gradient((113, 190, 230, 255), (188, 226, 243, 255))
    draw = ImageDraw.Draw(img)
    cloud(draw, (10 - offset * 2) % 192 - 22, 14, (232, 244, 250, 235))
    draw_mountains(img, offset * (64.0 / 24.0), 76, (126, 148, 172, 255), (230, 238, 245, 255))
    draw_pines(img, offset * 2.0, 76, (68, 108, 104, 255), spacing=24)
    draw_ground(img, 76, GREEN, SOIL, offset=offset * 4.0)
    return img


def _dungeon_bg(t: int) -> Image.Image:
    img = vertical_gradient((24, 20, 34, 255), (42, 34, 52, 255))
    draw = ImageDraw.Draw(img)
    # Brick wall.
    for row in range(6):
        y = 24 + row * 9
        for col in range(-1, 12):
            x = col * 18 + (9 if row % 2 else 0)
            draw.rectangle([x, y, x + 16, y + 7], outline=(58, 48, 72, 255))
    # Floor and frame.
    draw.rectangle([0, 78, W, H], fill=(52, 45, 65, 255))
    draw.rectangle([0, 78, W, 80], fill=(98, 84, 112, 255))
    # Torches with soft flicker.
    for tx in (24, 152):
        draw.rectangle([tx, 34, tx + 2, 48], fill=(104, 78, 58, 255))
        flick = int(2 + (t % 3))
        layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        ImageDraw.Draw(layer).ellipse([tx - 5, 22 - flick, tx + 7, 36 + flick], fill=(255, 170, 70, 170))
        img.alpha_composite(layer)
        draw.ellipse([tx - 2, 27, tx + 4, 35], fill=(255, 220, 130, 255))
    return img


def _castle_frame(t: int) -> Image.Image:
    scroll = t * 1.5
    img = _meadow_bg(scroll)
    draw = ImageDraw.Draw(img)
    # Castle gate on the right.
    paste_structure(img, "tower_test", 138, 86, height=64)
    hero_x = int(30 + 74 * smoothstep(t / 9.0))
    paste_player(img, "Walk", t, hero_x, 90)
    # Door glow opens as the hero arrives.
    open_u = smoothstep((t - 7) / 2.5)
    if open_u > 0.02:
        layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        ld = ImageDraw.Draw(layer)
        ld.rectangle([130, 62, 146, 85], fill=(255, 212, 120, int(210 * open_u)))
        ld.rectangle([133, 67, 143, 85], fill=(255, 247, 222, int(230 * open_u)))
        img.alpha_composite(layer)
    # F prompt rises near the gate.
    prompt = smoothstep((t - 3) / 2.0)
    if t >= 3:
        keycap(img, 112, 60 - int((1.0 - prompt) * 4), "F", 0.55 + 0.45 * prompt, h=13)
    return img


def _dungeon_frame(t: int) -> Image.Image:
    img = _dungeon_bg(t)
    draw = ImageDraw.Draw(img)
    # Exit stairs: dark doorway with gold frame and an up arrow.
    panel(img, (120, 34, 148, 80), PANEL, GOLD, 3)
    draw.rectangle([124, 39, 144, 79], fill=(8, 7, 14, 255))
    draw.polygon([(134, 44), (127, 55), (141, 55)], fill=GOLD)
    draw.rectangle([132, 53, 136, 66], fill=GOLD)
    # Floor steps.
    for i in range(3):
        draw.rectangle([112 + i * 12, 78 - i * 2, 176, 80], outline=(86, 74, 104, 255))
    hero_x = int(34 + 66 * smoothstep(t / 8.0))
    paste_player(img, "Walk", t, hero_x, 90)
    if t >= 5:
        prompt = smoothstep((t - 5) / 2.0)
        keycap(img, 104, 58 - int((1.0 - prompt) * 4), "F", 0.55 + 0.45 * prompt, h=13)
    return img


def _merchant_frame(t: int) -> Image.Image:
    scroll = 30 + t * 1.5
    img = _meadow_bg(scroll)
    draw = ImageDraw.Draw(img)
    # Merchant stall and crate.
    paste_structure(img, "merchant_stall", 94, 86, height=56)
    paste_structure(img, "crate", 146, 86, height=32)
    hero_x = int(34 + 26 * smoothstep(t / 5.0))
    paste_player(img, "Walk", 10 + t, hero_x, 90)
    if t >= 4:
        prompt = smoothstep((t - 4) / 2.0)
        keycap(img, 70, 62 - int((1.0 - prompt) * 4), "F", 0.55 + 0.45 * prompt, h=13)
    # Purchase beat: coin flies to stall and item rises from the awning.
    if t >= 5:
        u = ease_out((t - 5) / 4.0)
        coin_x = int(62 + (86 - 62) * u)
        coin_y = int(70 - 26 * math.sin(math.pi * u))
        draw_coin(img, coin_x, coin_y, 4)
    if t >= 6:
        u = ease_out((t - 6) / 4.0)
        icon_y = int(40 - 18 * u)
        paste_icon(img, "healthW", 94, icon_y, 1.5, min(1.0, u * 1.5))
        if t >= 8:
            pulse = 0.5 + 0.5 * math.sin((t - 8) * 1.4)
            draw_sparkle(img, 108, icon_y - 8, lerp_color((86, 70, 48, 255), GOLD, pulse), 1)
    # A small hit on the crate makes it wobble without popping.
    if 6 <= t <= 9:
        wobble = int(math.sin((t - 6) * 2.4) * 2)
        draw.rectangle([144 + wobble, 80, 152 + wobble, 85], fill=(210, 172, 102, 255))
    return img


def make_structures() -> list[Image.Image]:
    frames: list[Image.Image] = []
    for t in range(NEW_FRAMES):
        if t <= 8:
            img = _castle_frame(t)
        elif t <= 10:
            u = 0.5 if t == 9 else 1.0
            img = crossfade(_castle_frame(9), _dungeon_frame(0), u)
        elif t <= 18:
            img = _dungeon_frame(t - 10)
        elif t <= 20:
            u = 0.5 if t == 19 else 1.0
            img = crossfade(_dungeon_frame(9), _merchant_frame(0), u)
        else:
            img = _merchant_frame(t - 20)
        img = loop_fade(img, t, NEW_FRAMES, 0.45, 2)
        ImageDraw.Draw(img).rectangle([0, 0, W - 1, H - 1], outline=INK)
        frames.append(img)
    return frames


# ---------------------------------------------------------------------------
# 9. Bosses: arena, boss bar, telegraph, combo, parry and exclusive drop
# ---------------------------------------------------------------------------


def _boss_hp_at(t: int) -> float:
    if t < 13:
        return 1.0
    if t < 16:
        return 0.82
    if t < 19:
        return 0.62
    if t < 25:
        return 0.36
    return 0.0


def make_bosses() -> list[Image.Image]:
    frames: list[Image.Image] = []
    boss_hp_display = 1.0
    for t in range(NEW_FRAMES):
        img = vertical_gradient((26, 24, 66, 255), (74, 52, 108, 255))
        draw = ImageDraw.Draw(img)
        # Cloud streaks and castle arena flanks.
        cloud(draw, (16 - t * 3) % 192 - 22, 20, (74, 72, 118, 190))
        cloud(draw, (120 - t * 3) % 192 - 22, 12, (92, 86, 132, 170))
        draw_pines(img, t * 0.8, 80, (28, 28, 58, 255), spacing=28)
        # Side walls and floor.
        draw.rectangle([0, 36, 14, 80], fill=(30, 26, 48, 255))
        draw.rectangle([W - 14, 36, W, 80], fill=(30, 26, 48, 255))
        for ty in (0, W - 14):
            for bx in range(ty, ty + 15, 5):
                draw.rectangle([bx, 32, bx + 2, 37], fill=(30, 26, 48, 255))
        draw.rectangle([0, 80, W, H], fill=(54, 48, 70, 255))
        draw.rectangle([0, 80, W, 82], fill=(110, 96, 128, 255))
        # Torches on the flanks.
        for tx in (7, W - 7):
            draw.rectangle([tx - 1, 40, tx + 1, 48], fill=(104, 78, 58, 255))
            layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
            ImageDraw.Draw(layer).ellipse([tx - 5, 31, tx + 5, 42], fill=(255, 170, 70, 170))
            img.alpha_composite(layer)

        boss_action = "Idle"
        boss_frame = t
        boss_flash = 0.0
        boss_alpha = 1.0
        boss_y = 88
        hero_action = "Idle"
        hero_frame = t
        hero_x = 48
        if t <= 2:
            hero_x = int(20 + 28 * ease_out(t / 2.0))
        elif t <= 7:
            # Boss starts the fire cast; telegraph under the hero.
            boss_action = "Attack1"
            boss_frame = t - 3
            telegraph = smoothstep((t - 3) / 5.0)
            draw_telegraph(img, 56, 80, 14, 6, telegraph, (230, 86, 70, 255))
        elif t <= 11:
            # Pillar erupts; hero runs away to the left.
            boss_action = "Attack1"
            boss_frame = 7
            hero_x = int(56 + (34 - 56) * ease_out((t - 7) / 4.0))
            hero_action = "Run"
            age = (t - 7) / 4.0
            layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
            ld = ImageDraw.Draw(layer)
            a = int(230 * max(0.2, 1.0 - age * 0.8))
            ld.rectangle([50, 80 - int(64 * min(1.0, age * 2.2)), 64, 81], fill=(255, 140, 60, a))
            ld.rectangle([54, 80 - int(50 * min(1.0, age * 2.2)), 60, 81], fill=(255, 232, 150, a))
            img.alpha_composite(layer)
            draw_particles(img, 57, 76, age * 0.7, (255, 170, 80, 255), count=7)
        elif t <= 19:
            # Hero combo; boss takes hits.
            hero_x = int(34 + (60 - 34) * ease_out((t - 12) / 3.0))
            if t <= 14:
                hero_action = "Attack 1"
                hero_frame = t - 12
            elif t <= 17:
                hero_action = "Attack 2"
                hero_frame = t - 15
            else:
                hero_action = "Attack 3"
                hero_frame = t - 18
            if t in (13, 16, 19):
                boss_action = "Take hit"
                boss_frame = t - 13
                boss_flash = 0.7
            elif t in (14, 17):
                boss_action = "Take hit"
                boss_frame = 1
            k = max(0.0, min(1.0, (t - 12) / 7.0))
            draw_slash(img, 84, 66, 16 + int(k * 5), -78 - int(k * 40), 30 + int(k * 40), GOLD, 2)
            for hit_t, dmg in ((13, "-10"), (16, "-12"), (19, "-18")):
                age = t - hit_t
                if 0 <= age <= 2:
                    draw_text(img, 104, 42 - age * 2, dmg, GOLD, 1)
        elif t <= 24:
            # Boss casts a violet ring; hero parries at 23-24.
            hero_x = 60
            boss_action = "Attack2"
            boss_frame = t - 20
            if t >= 21:
                hero_action = "Defend"
                hero_frame = t - 21
            k = (t - 20) / 4.0
            layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
            ld = ImageDraw.Draw(layer)
            radius = int(8 + 38 * ease_out(k))
            a = int(210 * (1.0 - k * 0.75))
            ld.ellipse([118 - radius, 58 - radius // 2, 118 + radius, 58 + radius // 2], outline=(190, 120, 255, a), width=2)
            img.alpha_composite(layer)
            if t >= 23:
                pulse = 0.5 + 0.5 * math.sin((t - 23) * 1.5)
                draw_star(img, 80, 68, 7 + int(pulse * 3), GOLD)
                draw_star(img, 80, 68, 3, CREAM)
                draw_text(img, 58, 22, "PARRY!", CREAM, 1)
        else:
            # Boss death animation, fade and exclusive passive drop.
            hero_x = 60
            hero_action = "Idle"
            boss_action = "Death"
            boss_frame = t - 25
            k = (t - 25) / 4.0
            boss_alpha = max(0.0, 1.0 - smoothstep((t - 27) / 2.0))
            if t >= 26:
                u = ease_out((t - 26) / 4.0)
                loot_y = int(30 + (66 - 30) * u)
                glow = 0.5 + 0.5 * math.sin((t - 26) * 1.4)
                draw_star(img, 118, loot_y, 15 + int(glow * 3), lerp_color((80, 66, 42, 255), GOLD, glow * 0.7))
                paste_icon(img, "poisonW", 118, loot_y, 1.5)
                draw_sparkle(img, 134, loot_y - 10, GOLD, 1)
        # Hero shadow.
        draw.ellipse([hero_x - 12, 86, hero_x + 12, 91], fill=(20, 18, 30, 120))
        paste_player(img, hero_action, hero_frame, hero_x, 90)
        if boss_action == "Death":
            draw.ellipse([100, 86, 136, 92], fill=(20, 18, 30, 110))
            paste_boss(img, "Death", boss_frame, 118, boss_y, flash=boss_flash, alpha=boss_alpha)
        else:
            draw.ellipse([100, 86, 136, 92], fill=(20, 18, 30, 110))
            paste_boss(img, boss_action, boss_frame, 118, boss_y, flash=boss_flash, alpha=boss_alpha)
        # Boss health bar (top center) with a crown icon; drains over a few frames.
        panel(img, (42, 4, 150, 18), PANEL, GOLD, 3)
        draw.polygon([(48, 14), (47, 8), (51, 11), (54, 7), (57, 11), (61, 8), (60, 14)], fill=GOLD)
        draw.rectangle([48, 14, 60, 14], fill=(126, 86, 34, 255))
        draw.rectangle([63, 8, 146, 14], fill=(52, 35, 45, 255))
        target_hp = _boss_hp_at(t)
        boss_hp_display += (target_hp - boss_hp_display) * 0.45
        hp = boss_hp_display
        if hp > 0.005:
            draw.rectangle([64, 9, 64 + int(81 * hp), 13], fill=(214, 76, 86, 255))
            draw.rectangle([64, 9, 64 + int(81 * hp), 10], fill=(255, 144, 130, 255))
        img = loop_fade(img, t, NEW_FRAMES, 0.45, 2)
        ImageDraw.Draw(img).rectangle([0, 0, W - 1, H - 1], outline=INK)
        frames.append(img)
    return frames

BUILDERS = {
    "help_goal": make_goal,
    "help_controls": make_controls,
    "help_world": make_world,
    "help_days": make_days,
    "help_structures": make_structures,
    "help_combat": make_combat,
    "help_bosses": make_bosses,
    "help_items": make_items,
    "help_saves": make_saves,
}


def save_animation(name: str, frames: list[Image.Image]) -> None:
    count = len(frames)
    SHEET_OUT.mkdir(parents=True, exist_ok=True)
    GIF_OUT.mkdir(parents=True, exist_ok=True)
    # Horizontal spritesheet for Godot's HelpPreview.
    sheet = Image.new("RGBA", (W * count, H), (0, 0, 0, 0))
    for i, frame in enumerate(frames):
        sheet.alpha_composite(frame, (i * W, 0))
    sheet_path = SHEET_OUT / f"{name}_sheet.png"
    sheet.save(sheet_path)
    # Looping GIF for docs / preview.
    gif_path = GIF_OUT / f"ui-{name.replace('_', '-')}.gif"
    gif_frames = []
    for frame in frames:
        pal = frame.convert("P", palette=Image.Palette.ADAPTIVE, colors=64)
        gif_frames.append(pal)
    gif_frames[0].save(
        gif_path,
        save_all=True,
        append_images=gif_frames[1:],
        duration=int(1000 / FPS),
        loop=0,
        disposal=2,
        optimize=False,
    )
    print(f"{name}: gif={ gif_path.stat().st_size // 1024 } KB, sheet={ sheet_path.stat().st_size // 1024 } KB")


def main() -> None:
    load_player_sheets()
    load_extra_sprites()
    for name, builder in BUILDERS.items():
        save_animation(name, builder())


if __name__ == "__main__":
    main()
