class_name PoisonBubbleTexture
extends RefCounted
## Pixel-art poison bubble used by the puddle telegraph and orb bursts: a white
## ring with a transparent centre and a hot highlight, so a color ramp can tint
## it acid green while it stays round instead of a square particle.


## 9x9 RGBA bubble texture (1 px ring, faint fill, white highlight).
static func make() -> ImageTexture:
	var image := Image.create(9, 9, false, Image.FORMAT_RGBA8)
	image.fill(Color(0.0, 0.0, 0.0, 0.0))
	for y in 9:
		for x in 9:
			var dx := float(x - 4)
			var dy := float(y - 4)
			var dist := sqrt(dx * dx + dy * dy)
			if dist <= 4.0 and dist >= 2.4:
				image.set_pixel(x, y, Color.WHITE)
			elif dist <= 2.3:
				image.set_pixel(x, y, Color(1.0, 1.0, 1.0, 0.16))
	image.set_pixel(3, 2, Color.WHITE)
	image.set_pixel(3, 3, Color.WHITE)
	return ImageTexture.create_from_image(image)
