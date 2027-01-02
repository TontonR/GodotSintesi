class_name SpriteFusionFireFx
extends RefCounted
## Pixel-art fire sprite generator in the Sprite Fusion style: pre-bakes
## animated `ImageTexture` frames on a 2x2 world-pixel grid using a 6-tone
## fire ramp + 4x4 Bayer dithering, so runtime playback is crisp and 60+ FPS.
##
## T-0217 polish: the wave frames are wider with layered crests, an ember row
## and a hotter core, and the pillar frames are taller with a bright inner core
## and peeling side licks, so a wave and a pillar read clearly at 2x scale.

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
	var w := 30
	var h := 64
	for f in 8:
		var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
		var phase := float(f) * TAU / 8.0
		for y in h:
			var ny := float(h - 1 - y) / float(h - 1)  # 0 at bottom, 1 at top
			var sway := sin(ny * 5.5 - phase) * (1.2 + ny * 2.6)
			var body_half := (1.0 - pow(ny, 0.78)) * 11.5 + 1.2
			var core_half := (1.0 - pow(ny, 0.62)) * 5.2 + 0.8
			for x in w:
				var cx := float(w) * 0.5 + sway
				var dx := absf(float(x) - cx)
				var n := _hash(x * 13 + f * 7, y * 17 - f * 11)
				# Main flame body.
				var density := 1.0 - (dx / maxf(body_half, 0.5)) - ny * 0.16 + (n - 0.5) * 0.36
				# Detached side licks near the column.
				var side_x := float(w) * 0.5 + sin(ny * 4.0 + phase + (1.0 if x < w / 2 else 0.0)) * (4.0 + ny * 6.0)
				var side := 1.0 - absf(float(x) - side_x) / maxf(2.8 * (1.0 - ny * 0.85), 0.6) + (n - 0.5) * 0.25
				if side > 0.25 and ny > 0.15:
					density = maxf(density, side * 0.82)
				if density <= 0.06:
					continue
				var core := dx < core_half and ny < 0.7
				var tone_v := clampf(density * 0.95 - ny * 0.16 + (0.22 if core else 0.0), 0.0, 1.0)
				var tone := _dither_tone(tone_v, x, y)
				if tone >= 0:
					img.set_pixel(x, y, RAMP[tone])
		frames.append(ImageTexture.create_from_image(img))
	return frames


static func _bake_waves() -> Array[ImageTexture]:
	var frames: Array[ImageTexture] = []
	var w := 40
	var h := 24
	for f in 6:
		var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
		var phase := float(f) * TAU / 6.0
		for x in w:
			var nx := float(x) / float(w - 1)
			# Two crests so the front reads as a rolling wall of flame.
			var crest := 0.35 + 0.42 * maxf(sin(nx * 5.2 - phase), 0.0) + 0.28 * (1.0 - absf(nx - 0.55) * 1.8)
			var edge := minf(1.0, minf(nx, 1.0 - nx) * 6.0)
			var height := (crest * 0.72 + 0.2) * edge
			for y in h:
				var ny := float(h - 1 - y) / float(h - 1)
				var n := _hash(x * 19 + f * 5, y * 23 - f * 9)
				var density := height - ny * 0.82 + (n - 0.5) * 0.3
				if density <= 0.05:
					continue
				var core := ny < 0.34 and density > 0.42
				var tone_v := clampf(density * 1.08 + (0.2 if core else 0.0), 0.0, 1.0)
				var tone := _dither_tone(tone_v, x, y)
				if tone >= 0:
					img.set_pixel(x, y, RAMP[tone])
		# A row of detached cinders jumping ahead of the crest.
		for i in 4:
			var cx2 := int(posmod(i * 9 + f * 2, w - 2)) + 1
			var cy2 := int(maxf(0.0, 2.0 + sin(float(i) * 1.7 + phase) * 2.0))
			img.set_pixel(cx2, cy2, RAMP[4] if i % 2 == 0 else RAMP[3])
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
