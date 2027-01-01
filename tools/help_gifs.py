#!/usr/bin/env python3
"""Build the animated Help previews (T-0220).

Each section of the in-game Help panel gets a 176x96 looping GIF for docs and a
horizontal 176*24 x 96 spritesheet PNG that `HelpPreview` animates in Godot
(Godot has no native GIF playback). Sprites come from the project's own assets.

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

W, H = 176, 96
FPS = 12
FRAMES = 24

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
    active: bool,
    h: int = 14,
) -> None:
    width = max(h, text_width(label) + 8)
    x0 = center_x - width // 2
    x1 = x0 + width
    fill = GOLD if active else (42, 37, 61, 255)
    border = CREAM if active else SLATE
    fg = INK if active else (198, 204, 220, 255)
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
    scale: int = 2,
    alpha: float = 1.0,
) -> None:
    icon = Image.open(ICON_DIR / f"{name}.png").convert("RGBA")
    icon = icon.resize((icon.width * scale, icon.height * scale), Image.Resampling.NEAREST)
    if alpha < 1.0:
        icon.putalpha(icon.getchannel("A").point(lambda v: int(v * alpha)))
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
        # Clouds.
        cloud(draw, (10 - t * 2) % 220 - 22, 14, (232, 244, 250, 235))
        cloud(draw, (132 - t) % 220 - 22, 8, (242, 250, 253, 220))
        # Far mountains and pines.
        draw_mountains(img, t * 0.4, 76, (126, 148, 172, 255), (230, 238, 245, 255))
        draw_pines(img, t * 1.0, 76, (68, 108, 104, 255), spacing=20)
        draw_ground(img, 76, GREEN, SOIL, offset=t * 2)
        # Small flowers scroll by.
        for i in range(4):
            fx = (i * 58 - t * 2) % 210 - 15
            draw.rectangle([fx, 80, fx + 1, 82], fill=(40, 80, 56, 255))
            draw.rectangle([fx - 1, 79, fx + 2, 80], fill=CREAM)
        # Hero walking; next to the grass line.
        paste_player(img, "Walk", t, 63, 90)
        # Loot sparkles trail behind.
        for i in range(2):
            sx = 34 - ((t + i * 7) % 12) * 2
            sy = 74 + (i * 5)
            draw_sparkle(img, sx, sy, (255, 244, 190, 255), size=1)
        # Distance pill.
        panel(img, (6, 5, 54, 21), PANEL, GOLD, 3)
        draw_text(img, 11, 9, f"{t * 2} M", CREAM, 1)
        # Coin counter pill.
        panel(img, (128, 5, 170, 21), PANEL, GOLD, 3)
        draw_coin(img, 137, 13, 4)
        draw_text(img, 145, 9, str(12 + (t // 4)), GOLD, 1)
        draw.rectangle([0, 0, W - 1, H - 1], outline=INK)
        frames.append(img)
    return frames


# ---------------------------------------------------------------------------
# 2. Controls: move, jump, guard/parry, attack
# ---------------------------------------------------------------------------


def make_controls() -> list[Image.Image]:
    frames: list[Image.Image] = []
    for t in range(FRAMES):
        img = vertical_gradient((42, 40, 82, 255), (91, 74, 120, 255))
        draw = ImageDraw.Draw(img)
        draw_mountains(img, t * 0.2, 76, (54, 52, 92, 255), (143, 139, 174, 255))
        draw_pines(img, t * 0.6, 76, (38, 52, 70, 255), spacing=24)
        draw_ground(img, 76, (62, 118, 86, 255), (40, 65, 57, 255), offset=t)
        # Keycap strip at the top (active keys glow gold).
        phase = t // 6
        key_y = 5
        row = [("A", 12), ("D", 28), ("SPACE", 59), ("SHIFT", 94), ("LMB", 124), ("RMB", 152), ("E", 169)]
        active: set[str] = set()
        if phase == 0:
            active = {"A", "D"}
        elif phase == 1:
            active = {"SPACE"}
        elif phase == 2:
            active = {"LMB"}
        else:
            active = {"RMB", "E"}
        for label, cx in row:
            keycap(img, cx, key_y, label, label in active)
        # Hero shadow.
        draw.ellipse([55, 86, 79, 91], fill=(20, 18, 30, 120))
        if phase == 0:
            # Pacing left/right with A/D.
            step = t % 6
            fx = 68 + (step - 2) * 3
            flip = step < 3
            paste_player(img, "Walk", t, fx, 90, flip=flip)
        elif phase == 1:
            # Jump arc.
            step = (t - 6) / 5.0
            dy = -int(22 * math.sin(math.pi * step))
            paste_player(img, "Jump", t, 68, 90, offset_y=dy)
        elif phase == 2:
            # Swift attack with a gold slash.
            paste_player(img, "Attack 1", (t - 12) + 1, 68, 90)
            if (t - 12) in (1, 2, 3):
                draw_slash(img, 82, 64, 16, -65 - (t - 12) * 12, 20, GOLD, 2)
                draw_sparkle(img, 94, 64, CREAM, 2)
        else:
            # Guard and parry flash.
            paste_player(img, "Defend", (t - 18) + 1, 68, 90)
            if (t - 18) >= 2:
                pulse = (t - 18) % 3
                draw_star(img, 86, 68, 7 + pulse, CYAN)
                draw_star(img, 86, 68, 3, CREAM)
                draw_sparkle(img, 78, 60, GOLD, 1)
        draw.rectangle([0, 0, W - 1, H - 1], outline=INK)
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
    stops = [day, red, night, day]
    u = (t % FRAMES) / FRAMES * 3.0
    i = int(u) % 3
    f = u - int(u)
    a, b = stops[i], stops[i + 1]
    return tuple(lerp_color(a[k], b[k], f) for k in range(len(day)))  # type: ignore[return-value]


def make_world() -> list[Image.Image]:
    frames: list[Image.Image] = []
    for t in range(FRAMES):
        sky_top, sky_bot, far, ground, soil, pines = world_palette(float(t))
        img = vertical_gradient(sky_top, sky_bot)
        draw = ImageDraw.Draw(img)
        # Sun/moon crossfade with the cycle.
        night_amount = 0.0
        if 8 <= t <= 15:
            night_amount = (t - 8) / 7.0
        elif 16 <= t <= 20:
            night_amount = 1.0
        elif 21 <= t <= 23:
            night_amount = 1.0 - (t - 20) / 3.0
        elif t < 4:
            night_amount = 0.0
        if night_amount < 0.75:
            draw.ellipse([140, 10, 158, 28], fill=(255, 232, 155, 255))
        if night_amount > 0.25:
            # Stars twinkle.
            for i in range(7):
                sx = (i * 27 + 11) % (W - 16) + 6
                sy = (i * 13 + 5) % 26 + 5
                if (t + i) % 4 != 0:
                    draw.rectangle([sx, sy, sx + 1, sy + 1], fill=(236, 240, 255, 255))
            draw.ellipse([136, 10, 154, 28], fill=(232, 238, 255, 255))
            draw.ellipse([140, 8, 158, 26], fill=lerp_color(sky_top, sky_bot, 0.2))
        # Background layers scroll.
        draw_mountains(img, t * 0.6, 76, far, lerp_color(far, CREAM, 0.35))
        draw_pines(img, t * 1.1, 76, pines, spacing=22)
        # Castle silhouette arrives from the right during the night.
        castle_x = 150 - max(0, t - 10) * 7
        if 10 <= t <= 22:
            draw.rectangle([castle_x, 48, castle_x + 26, 76], fill=lerp_color(pines, INK, 0.35))
            for bx in range(castle_x, castle_x + 27, 8):
                draw.rectangle([bx, 43, bx + 4, 49], fill=lerp_color(pines, INK, 0.35))
            draw.rectangle([castle_x + 10, 60, castle_x + 16, 76], fill=INK)
            draw.rectangle([castle_x + 12, 64, castle_x + 14, 71], fill=GOLD)
        draw_ground(img, 76, ground, soil, offset=t * 2, pattern=1 if night_amount > 0.5 else 0)
        # Snowflakes during night.
        if night_amount > 0.5:
            for i in range(12):
                sx = (i * 17 + t * 3) % W
                sy = (i * 23 + t * 2) % 70
                draw.rectangle([sx, sy, sx + 1, sy + 1], fill=(244, 247, 255, 255))
        paste_player(img, "Walk", t, 62, 90)
        # Distance pill.
        panel(img, (6, 5, 54, 21), PANEL, GOLD, 3)
        draw_text(img, 11, 9, f"{max(0, t * 4)} M", CREAM, 1)
        draw.rectangle([0, 0, W - 1, H - 1], outline=INK)
        frames.append(img)
    return frames


# ---------------------------------------------------------------------------
# 4. Combat: three-hit combo, enemy health and parry
# ---------------------------------------------------------------------------


def make_combat() -> list[Image.Image]:
    frames: list[Image.Image] = []
    for t in range(FRAMES):
        img = vertical_gradient((58, 74, 106, 255), (112, 138, 156, 255))
        draw = ImageDraw.Draw(img)
        draw_mountains(img, 12, 76, (72, 88, 120, 255), (170, 186, 204, 255))
        draw_pines(img, 8, 76, (46, 68, 76, 255), spacing=26)
        draw_ground(img, 76, (72, 128, 88, 255), (42, 68, 56, 255), offset=4, pattern=1)
        # HUD bars.
        panel(img, (6, 5, 76, 21), PANEL, SLATE, 3)
        draw_text(img, 10, 8, "HP", CREAM, 1)
        draw.rectangle([27, 8, 71, 13], fill=(52, 35, 45, 255))
        hp_ratio = 1.0 if t < 20 else 0.62
        draw.rectangle([28, 9, 28 + int(42 * hp_ratio), 12], fill=RED)
        draw_text(img, 10, 14, "ST", (160, 220, 170, 255), 1)
        draw.rectangle([27, 15, 71, 19], fill=(36, 48, 42, 255))
        st_ratio = 0.85 if t < 21 else 0.55
        draw.rectangle([28, 16, 28 + int(42 * st_ratio), 18], fill=(104, 210, 132, 255))
        # Enemy health and state.
        enemy_hp = 100
        enemy_visible = True
        enemy_flash = 0.0
        enemy_squash = 1.0
        enemy_x = 124
        hero_action = "Idle"
        hero_frame = t
        slash = None
        damage = None
        parry = False
        # 0-5: Attack 1
        if t <= 5:
            hero_action = "Attack 1"
            hero_frame = t
            if t in (2, 3):
                slash = (82, 64, 14, -70, 15, GOLD)
            if t == 3:
                enemy_hp = 70
                enemy_flash = 0.85 if t == 3 else 0.0
                damage = "-12"
        # 6-11: Attack 2
        elif t <= 11:
            hero_action = "Attack 2"
            hero_frame = t - 6
            if t in (8, 9):
                slash = (82, 66, 15, 15, 100, GOLD)
            if t == 9:
                enemy_hp = 40
                enemy_flash = 0.85 if t == 9 else 0.0
                damage = "-14"
        # 12-17: Attack 3 (stab)
        elif t <= 17:
            hero_action = "Attack 3"
            hero_frame = t - 12
            if t in (13, 14, 15):
                draw_slash(img, 72, 68, 20, -40, 40, GOLD, 2)
                draw_sparkle(img, 98, 68, CREAM, 2)
            if t == 14:
                enemy_hp = 0
                enemy_flash = 1.0
                damage = "-22"
            if t >= 15:
                enemy_hp = 0
                enemy_visible = t < 16
                enemy_squash = 0.35 if t == 15 else 0.2
            if t >= 16:
                # Enemy respawns for the parry beat.
                enemy_visible = False
        # 18-23: guard and parry
        else:
            hero_action = "Defend"
            hero_frame = t - 18
            enemy_hp = 100
            enemy_visible = True
            enemy_x = 124 - (2 if t >= 20 else 0)
            if t >= 21:
                parry = True
                slash = (104, 68, 12, 110, 250, RED)
                if t == 21:
                    damage = None
        # Enemy health bar.
        if enemy_hp > 0 or t >= 16:
            panel(img, (104, 4, 154, 14), PANEL, SLATE, 2)
            ratio = max(0, enemy_hp) / 100.0
            if ratio > 0:
                draw.rectangle([107, 7, 107 + int(35 * ratio), 10], fill=(206, 76, 76, 255))
        # Shadows.
        draw.ellipse([43, 86, 67, 90], fill=(20, 18, 30, 120))
        if enemy_visible:
            draw.ellipse([enemy_x - 16, 86, enemy_x + 16, 90], fill=(20, 18, 30, 110))
        paste_player(img, hero_action, hero_frame, 56, 90, flash=0.5 if parry and t == 21 else 0.0)
        if enemy_visible:
            paste_slime(
                img,
                0 if t < 14 else t,
                enemy_x,
                90,
                flash=enemy_flash if t in (3, 9, 14) else 0.0,
                squash=enemy_squash if t == 15 else 1.0,
                alpha=0.35 if t == 15 else 1.0,
            )
        if slash is not None:
            cx, cy, radius, start, end, color = slash
            draw_slash(img, cx, cy, radius, start, end, color, 2)
        if damage is not None:
            pop_y = 40 - (1 if t in (3, 9, 14) else 0) * 3
            draw_text(img, 118, pop_y, damage, GOLD, 1)
        if parry:
            pulse = (t - 21) % 3
            draw_star(img, 78, 68, 8 + pulse, GOLD)
            draw_star(img, 78, 68, 3, CREAM)
            for i in range(4):
                angle = math.pi / 2 + i * math.pi / 2
                sx = int(78 + math.cos(angle) * (12 + pulse))
                sy = int(68 + math.sin(angle) * (12 + pulse))
                draw_sparkle(img, sx, sy, CYAN, 1)
            draw_text(img, 58, 22, "PARRY!", CREAM, 1)
        draw.rectangle([0, 0, W - 1, H - 1], outline=INK)
        frames.append(img)
    return frames


# ---------------------------------------------------------------------------
# 5. Items and shop: loot, 3 consumable slots, using slot 1, buying
# ---------------------------------------------------------------------------


def _slot_box(img: Image.Image, x: int, y: int, label: str, active: bool = False) -> None:
    draw = ImageDraw.Draw(img)
    border = GOLD if active else SLATE
    fill = PANEL_LIGHT if active else PANEL
    draw.rounded_rectangle([x, y, x + 33, y + 33], radius=3, fill=fill, outline=border, width=2 if active else 1)
    # Slot number in a tiny badge.
    draw.rectangle([x + 1, y + 1, x + 8, y + 8], fill=INK)
    draw_text(img, x + 3, y + 2, label, CREAM if not active else GOLD, 1, shadow=False)


def _ease_out(u: float) -> float:
    u = max(0.0, min(1.0, u))
    return 1 - (1 - u) * (1 - u)


def make_items() -> list[Image.Image]:
    frames: list[Image.Image] = []
    slot_x = [31, 71, 111]
    slot_y = 46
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
        coins = 35 if t < 18 else max(25, 35 - (t - 18) * 2)
        draw_text(img, 145, 9, str(coins), GOLD, 1)
        # Shop awning appears for the purchase beat.
        if t >= 16:
            draw.rectangle([40, 5, 102, 13], fill=(255, 247, 222, 255))
            for i, x in enumerate(range(40, 102, 10)):
                draw.rectangle([x, 5, x + 5, 13], fill=RED if i % 2 == 0 else CREAM)
            draw.rectangle([44, 14, 98, 26], fill=PANEL, outline=GOLD)
            draw_text(img, 50, 18, "SHOP", CREAM, 1)
        # Slots.
        active_slot = None
        if 9 <= t <= 15:
            active_slot = 0
        if t >= 16:
            active_slot = 0
        for i, sx in enumerate(slot_x):
            _slot_box(img, sx, slot_y, str(i + 1), active=active_slot == i)
        # Slot contents.
        slot1_icon = "healthW"
        if 11 <= t <= 15:
            slot1_icon = None
        if t >= 21:
            slot1_icon = "starsW"
        if slot1_icon is not None:
            if t >= 21:
                # New item slides from shop to slot 1.
                u = _ease_out((t - 21) / 3.0)
                cx = int(71 + (47 - 71) * u)
                cy = int(24 + (62 - 24) * u)
                paste_icon(img, slot1_icon, cx, cy, 2)
            else:
                paste_icon(img, slot1_icon, slot_x[0] + 17, slot_y + 17, 2)
        # Slot 2 / 3 icons fly in from the top.
        if t >= 0:
            u = _ease_out((t - 2) / 3.0)
            cx = int(86 + (slot_x[1] + 17 - 86) * u)
            cy = int(20 + (slot_y + 17 - 20) * u)
            paste_icon(img, "fireW", cx, cy, 2)
        if t >= 4:
            u = _ease_out((t - 4) / 3.0)
            cx = int(86 + (slot_x[2] + 17 - 86) * u)
            cy = int(20 + (slot_y + 17 - 20) * u)
            paste_icon(img, "shieldW", cx, cy, 2)
        # Key 1 press flash + heal sparkles.
        keycap(img, slot_x[0] + 17, 82, "1", 10 <= t <= 12, h=11)
        keycap(img, slot_x[1] + 17, 82, "2", False, h=11)
        keycap(img, slot_x[2] + 17, 82, "3", False, h=11)
        if 11 <= t <= 15:
            for i in range(4):
                ang = t * 1.7 + i * math.pi / 2
                rx = int(slot_x[0] + 17 + math.cos(ang) * (14 + (t - 11) * 2))
                ry = int(slot_y + 17 + math.sin(ang) * (12 + (t - 11) * 2))
                draw_sparkle(img, rx, ry, (150, 240, 165, 255), 1)
        # Health bar fills when slot 1 is used.
        panel(img, (6, 5, 70, 20), PANEL, SLATE, 3)
        draw_heart(img, 16, 12, RED)
        draw.rectangle([25, 9, 64, 15], fill=(52, 35, 45, 255))
        hp_ratio = 0.35 if t < 12 else min(1.0, 0.35 + (t - 11) * 0.22)
        draw.rectangle([26, 10, 26 + int(38 * hp_ratio), 14], fill=(222, 86, 86, 255))
        # Coins fly to the stall when buying.
        if 18 <= t <= 21:
            u = _ease_out((t - 18) / 3.0)
            cx = int(134 + (72 - 134) * u)
            cy = int(28 + (20 - 28) * u)
            draw_coin(img, cx, cy, 4)
        draw.rectangle([0, 0, W - 1, H - 1], outline=INK)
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


def _row(img: Image.Image, x: int, y: int, w: int, icon: str, label: str, active: bool) -> None:
    draw = ImageDraw.Draw(img)
    fill = PANEL_LIGHT if active else PANEL
    border = GOLD if active else (74, 68, 94, 255)
    draw.rounded_rectangle([x, y, x + w, y + 12], radius=2, fill=fill, outline=border)
    icon_color = GOLD if active else (210, 214, 226, 255)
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
    frames: list[Image.Image] = []
    for t in range(FRAMES):
        img = vertical_gradient((23, 19, 38, 255), (34, 29, 52, 255))
        draw = ImageDraw.Draw(img)
        for gy in range(0, H, 12):
            for gx in range(0, W, 12):
                if (gx // 12 + gy // 12) % 2 == 0:
                    draw.rectangle([gx, gy, gx + 11, gy + 11], fill=(27, 23, 44, 255))
        if t < 8:
            # Pause menu: Resume / Settings / Save and quit.
            keycap(img, 18, 6, "ESC", True, h=13)
            panel(img, (28, 18, 148, 78), PANEL, GOLD, 4)
            if t < 2:
                selected = "play"
            elif t < 4:
                selected = "gear"
            else:
                selected = "save"
            _row(img, 36, 24, 104, "play", "RESUME", selected == "play")
            _row(img, 36, 40, 104, "gear", "SETTINGS", selected == "gear")
            _row(img, 36, 56, 104, "save", "SAVE & QUIT", selected == "save")
            if t >= 6:
                draw.rectangle([30, 57, 146, 69], outline=CREAM)
                draw_sparkle(img, 148, 58, GOLD, 2)
                # Arrow points down toward the slots beat.
                draw.polygon([(88, 80), (82, 74), (94, 74)], fill=GOLD)
        elif t < 16:
            # Slot picker: 3 run slots; slot 2 gets the save check.
            panel(img, (16, 16, 160, 80), PANEL, SLATE, 4)
            draw_text(img, 67, 20, "3 SLOTS", CREAM, 1)
            for i in range(3):
                x = 28 + i * 43
                active = i == 1 and t >= 9
                border = GOLD if active else SLATE
                fill = PANEL_LIGHT if active else PANEL
                draw.rounded_rectangle([x, 28, x + 32, 66], radius=3, fill=fill, outline=border, width=2 if active else 1)
                draw_text(img, x + 13, 52, str(i + 1), GOLD if active else CREAM, 1)
                if active:
                    _check(img, x + 16, 40, GOLD)
                    draw.rectangle([x + 4, 64, x + 28, 65], fill=GOLD)
            if t < 10:
                draw_sparkle(img, 88, 26, GOLD, 2)
            if t >= 12:
                draw.polygon([(158, 48), (152, 42), (152, 54)], fill=GOLD)
        else:
            # Main menu: Continue / Load / New Game.
            panel(img, (18, 18, 158, 78), PANEL, GOLD, 4)
            _row(img, 26, 24, 124, "play", "CONTINUE", True)
            _row(img, 26, 41, 124, "folder", "LOAD", False)
            _row(img, 26, 58, 124, "plus", "NEW GAME", False)
            # Slot 2 check flies toward Continue.
            if t < 19:
                u = _ease_out((t - 16) / 3.0)
                cx = int(118 + (132 - 118) * u)
                cy = int(52 + (30 - 52) * u)
                _check(img, cx, cy, GOLD)
            if t >= 20:
                u = _ease_out((t - 20) / 3.0)
                draw.rectangle([28, 25, 28 + int(120 * u), 35], outline=CREAM)
                draw_sparkle(img, 142, 30, GOLD, 2)
        draw.rectangle([0, 0, W - 1, H - 1], outline=INK)
        frames.append(img)
    return frames


BUILDERS = {
    "help_goal": make_goal,
    "help_controls": make_controls,
    "help_world": make_world,
    "help_combat": make_combat,
    "help_items": make_items,
    "help_saves": make_saves,
}


def save_animation(name: str, frames: list[Image.Image]) -> None:
    assert len(frames) == FRAMES
    SHEET_OUT.mkdir(parents=True, exist_ok=True)
    GIF_OUT.mkdir(parents=True, exist_ok=True)
    # Horizontal spritesheet for Godot's HelpPreview.
    sheet = Image.new("RGBA", (W * FRAMES, H), (0, 0, 0, 0))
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
    for name, builder in BUILDERS.items():
        save_animation(name, builder())


if __name__ == "__main__":
    main()
