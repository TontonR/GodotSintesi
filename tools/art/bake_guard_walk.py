"""Bakes 'Defend Walk.png': the Defend pose (frame 0) with its two legs swung
from the hip like scissors, 6 frames of 128x128, so the knight walks behind
the shield. Pixel art: nearest-neighbour rotation of each leg only."""
import math, sys
from PIL import Image
src, out = sys.argv[1], sys.argv[2]
sheet = Image.open(src).convert("RGBA")
base = sheet.crop((0, 0, 128, 128))
HIP_Y = 100          # rows below this belong to the legs
BODY_KEEP_Y = 107    # the body still covers the top of the thighs (no gaps)
SPLIT_X = 34         # left leg | right leg
SWORD_X = 19         # left of this the hanging sword stays with the body...
FOOT_Y = 119         # ...except below the sword tip, where the left foot is
HIP_L, HIP_R = (29, 99), (39, 99)
FRAMES, SWING = 8, 7.5   # frames, degrees

def in_left(x, y):
    return x < SPLIT_X and (x >= SWORD_X or y >= FOOT_Y)


def in_right(x, y):
    return SPLIT_X <= x < 52


left = Image.new("RGBA", (128, 128))
right = Image.new("RGBA", (128, 128))
body = base.copy()
for y in range(HIP_Y, 128):
    for x in range(0, 52):
        pixel = base.getpixel((x, y))
        if in_left(x, y):
            left.putpixel((x, y), pixel)
        elif in_right(x, y):
            right.putpixel((x, y), pixel)
        else:
            continue
        if y >= BODY_KEEP_Y:
            body.putpixel((x, y), (0, 0, 0, 0))

strip = Image.new("RGBA", (128 * FRAMES, 128))
for i in range(FRAMES):
    phase = math.sin(i / FRAMES * math.tau)
    frame = Image.new("RGBA", (128, 128))
    # The leg going back lifts a little: that reads as a step.
    for leg, hip, sign in ((left, HIP_L, 1.0), (right, HIP_R, -1.0)):
        angle = SWING * phase * sign
        turned = leg.rotate(angle, resample=Image.NEAREST, center=hip)
        lift = -1 if angle * sign > SWING * 0.5 else 0
        frame.alpha_composite(turned, (0, lift))
    bob = -1 if abs(phase) < 0.5 else 0
    frame.alpha_composite(body, (0, bob))
    strip.paste(frame, (i * 128, 0))
strip.save(out)
