class_name PoisonBubbleTexture
extends RefCounted
## Sprite Fusion `poison` recipe bubble (assets/vfx/spritefusion/poison.ts):
## the recipe's 8 acid tones, light/dark ring, faint fill and white highlight.
## Rendered once into an 8x8 RGBA8 pixel texture so CPUParticles2D emits the
## recipe's bubble instead of a square pixel or an invented colour.

const TONES: Array[Color] = [
	Color(0.965, 1.0, 0.761),
	Color(0.812, 1.0, 0.388),
	Color(0.557, 0.918, 0.247),
	Color(0.333, 0.725, 0.184),
]
const RADIUS := 3.4


static func make() -> ImageTexture:
	var image := Image.create(8, 8, false, Image.FORMAT_RGBA8)
	image.fill(Color(0.0, 0.0, 0.0, 0.0))
	for y in 8:
		for x in 8:
			var dx := float(x) + 0.5 - 4.0
			var dy := float(y) + 0.5 - 4.0
			var dist := sqrt(dx * dx + dy * dy)
			if dist <= RADIUS + 0.4:
				if dist > RADIUS - 0.6:
					image.set_pixel(x, y, TONES[1] if (dx < 0.0 and dy < 0.0) else TONES[3])
				else:
					image.set_pixel(x, y, Color(TONES[2].r, TONES[2].g, TONES[2].b, 0.35))
	image.set_pixel(2, 1, Color.WHITE)
	return ImageTexture.create_from_image(image)
