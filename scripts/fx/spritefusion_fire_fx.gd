class_name SpriteFusionFireFx
extends RefCounted
## Pixel-art fire sprite generator in the Sprite Fusion style: pre-bakes
## animated `ImageTexture` frames on a 2x2 world-pixel grid using a 6-tone
## fire ramp + 4x4 Bayer dithering, so runtime playback is crisp and 60+ FPS.

const RAMP: Array[Color] = [
	Color("#2e0604"),
	Color("#7a1208"),
	Color("#c92a0e"),
	Color("#ff6a14"),
	Color("#ffbe3b"),
	Color("#fff6c4"),
]
const BAYER := [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5]

static var _pillar_frames: Array[ImageTexture] = []
static var _wave_frames: Array[ImageTexture] = []


static func pillar_frames() -> Array[ImageTexture]:
	if _pillar_frames.is_empty():
		_pillar_frames = _bake_pillars()
	return _pillar_frames


static func wave_frames() -> Array[ImageTexture]:
	if _wave_frames.is_empty():
		_wave_frames = _bake_waves()
	return _wave_frames


static func _bake_pillars() -> Array[ImageTexture]:
	var frames: Array[ImageTexture] = []
	var w := 22
	var h := 52
	for f in 8:
		var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
		var phase := float(f) * TAU / 8.0
		for y in h:
			var ny := float(h - 1 - y) / float(h - 1) # 0 at bottom, 1 at top
			var sway := sin(ny * 5.5 - phase) * (1.5 + ny * 2.2)
			var half_w := (1.0 - pow(ny, 0.75)) * 8.5 + 1.0
			for x in w:
				var dx := absf(float(x) - (float(w) * 0.5 + sway))
				var n := _hash(x * 13 + f * 7, y * 17 - f * 11)
				var density := 1.0 - (dx / maxf(half_w, 0.5)) - ny * 0.18 + (n - 0.5) * 0.35
				if density <= 0.05:
					continue
				var tone := _dither_tone(clampf(density * 0.95 - ny * 0.2, 0.0, 1.0), x, y)
				if tone >= 0:
					img.set_pixel(x, y, RAMP[tone])
		frames.append(ImageTexture.create_from_image(img))
	return frames


static func _bake_waves() -> Array[ImageTexture]:
	var frames: Array[ImageTexture] = []
	var w := 24
	var h := 18
	for f in 6:
		var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
		var phase := float(f) * TAU / 6.0
		for y in h:
			var ny := float(h - 1 - y) / float(h - 1)
			for x in w:
				var nx := float(x) / float(w - 1)
				var crest := sin(nx * 4.5 - phase) * 0.18 + (1.0 - absf(nx - 0.55) * 1.7) * 0.75
				var n := _hash(x * 19 + f * 5, y * 23 - f * 9)
				var density := crest - ny * 0.85 + (n - 0.5) * 0.28
				if density <= 0.05:
					continue
				var tone := _dither_tone(clampf(density * 1.05, 0.0, 1.0), x, y)
				if tone >= 0:
					img.set_pixel(x, y, RAMP[tone])
		frames.append(ImageTexture.create_from_image(img))
	return frames


static func _dither_tone(v: float, x: int, y: int) -> int:
	if v <= 0.05:
		return -1
	var scaled := v * float(RAMP.size() - 1)
	var base := floori(scaled)
	var frac := scaled - float(base)
	var threshold := float(BAYER[(x & 3) + ((y & 3) << 2)]) / 16.0
	return mini(base + (1 if frac > threshold else 0), RAMP.size() - 1)


static func _hash(x: int, y: int) -> float:
	var n := (x * 374761393 + y * 668265263) & 0x7FFFFFFF
	n = (n ^ (n >> 13)) * 1274126177
	return float((n ^ (n >> 16)) & 0xFFFF) / 65535.0
