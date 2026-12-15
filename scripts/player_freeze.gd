class_name PlayerFreeze
extends Node2D
## Ice shell around a frozen player, a port of Sprite Fusion's `ice` `freeze`
## recipe (`SpriteFusionIce`, MIT): the body is wrapped in a faceted ice shell
## shaped like the knight's current sprite frame, spires grow around its feet,
## each jump cracks the shell and the last one shatters it into shards, mist and
## glints. The shell follows the player so the ice stays on the body while
## jumping out of it; the pose is sampled once at freeze time and the 3 px
## dilation hides the idle breathing frames underneath.

var hits_left: int = 3
var hits_max: int = 3
var _vis: SpriteFusionIce = null
var _built := false
var _shattered := false
var _player: Node2D = null


func setup(hits: int) -> void:
	hits_left = maxi(hits, 1)
	hits_max = hits_left
	if _vis != null and is_instance_valid(_vis) and not _shattered:
		_rebuild()


func crack() -> void:
	if _shattered or hits_left <= 0:
		return
	hits_left = maxi(hits_left - 1, 0)
	if _vis != null and is_instance_valid(_vis):
		_vis.crack()
	if hits_left <= 0:
		shatter()


## Bursts the shell now; the node stays only while the shards fade, then frees
## itself. The shards stay in the world where the shell broke.
func shatter() -> void:
	if _shattered:
		return
	_shattered = true
	hits_left = 0
	if _vis != null and is_instance_valid(_vis):
		_vis.follow_target(null, Vector2.ZERO)
		_vis.thaw()
	var t := get_tree().create_timer(1.2)
	t.timeout.connect(queue_free)


func _ready() -> void:
	_build()


func _build() -> void:
	if _built:
		return
	_built = true
	_player = get_parent() as Node2D
	var world_parent: Node = _player.get_parent() if _player != null else get_parent()
	if world_parent == null:
		world_parent = get_parent()
	if world_parent == null:
		return
	# Freeze is added to the player's parent (world space, unscaled) so the
	# canvas pixels keep their size.
	_vis = SpriteFusionIce.new()
	world_parent.add_child(_vis)
	_rebuild()


func _rebuild() -> void:
	if _vis == null or not is_instance_valid(_vis) or _shattered:
		return
	var sil := _silhouette()
	var rect: Rect2 = sil.get("rect", Rect2())
	var mask: PackedByteArray = sil.get("mask", PackedByteArray())
	if rect.size.x < 2.0 or rect.size.y < 2.0:
		rect = _fallback_rect()
		mask = PackedByteArray()
	_vis.setup_freeze(rect, hits_left, 3, mask)
	if _player != null and is_instance_valid(_player):
		_vis.follow_target(_player, _vis.global_position - _player.global_position)


## Mask of the knight's current sprite frame in world pixels: 1 where the
## frame has opaque pixels. Empty when the sprite or its frame cannot be read.
func _silhouette() -> Dictionary:
	var player := _player
	if player == null or not is_instance_valid(player):
		return {}
	var sprite := player.get_node_or_null("SpritePivot/AnimatedSprite2D") as AnimatedSprite2D
	if sprite == null or sprite.sprite_frames == null:
		return {}
	if not sprite.sprite_frames.has_animation(sprite.animation):
		return {}
	var tex := sprite.sprite_frames.get_frame_texture(sprite.animation, sprite.frame)
	if tex == null:
		return {}
	var img: Image = null
	var region := Rect2i(Vector2i.ZERO, Vector2i(tex.get_size()))
	var atlas := tex as AtlasTexture
	if atlas != null:
		if atlas.atlas == null:
			return {}
		img = atlas.atlas.get_image()
		region = Rect2i(atlas.region)
	else:
		img = tex.get_image()
	if img == null:
		return {}
	if img.is_compressed():
		img.decompress()
	var frame_size := Vector2(region.size)
	var local_rect := Rect2(-frame_size * 0.5, frame_size) if sprite.centered else Rect2(Vector2.ZERO, frame_size)
	var xf := sprite.global_transform
	var c0 := xf * local_rect.position
	var c1 := xf * (local_rect.position + local_rect.size)
	var wx0 := floori(minf(c0.x, c1.x))
	var wy0 := floori(minf(c0.y, c1.y))
	var w := ceili(maxf(c0.x, c1.x)) - wx0
	var h := ceili(maxf(c0.y, c1.y)) - wy0
	if w <= 0 or h <= 0 or w > 256 or h > 256:
		return {}
	var inv := xf.affine_inverse()
	var mask := PackedByteArray()
	mask.resize(w * h)
	var min_x := w
	var min_y := h
	var max_x := -1
	var max_y := -1
	var rx := int(region.position.x)
	var ry := int(region.position.y)
	var rex := rx + int(region.size.x)
	var rey := ry + int(region.size.y)
	for y in h:
		for x in w:
			var local := inv * Vector2(float(wx0 + x) + 0.5, float(wy0 + y) + 0.5)
			var texel := Vector2(float(rx), float(ry)) + local + frame_size * 0.5
			var ix := int(floor(texel.x))
			var iy := int(floor(texel.y))
			if ix < rx or iy < ry or ix >= rex or iy >= rey:
				continue
			if img.get_pixel(ix, iy).a < 0.35:
				continue
			mask[y * w + x] = 1
			min_x = mini(min_x, x)
			max_x = maxi(max_x, x)
			min_y = mini(min_y, y)
			max_y = maxi(max_y, y)
	if max_x < 0:
		return {}
	var tw := max_x - min_x + 1
	var th := max_y - min_y + 1
	var trimmed := PackedByteArray()
	trimmed.resize(tw * th)
	for y in th:
		for x in tw:
			trimmed[y * tw + x] = mask[(y + min_y) * w + x + min_x]
	return {"rect": Rect2(wx0 + min_x, wy0 + min_y, tw, th), "mask": trimmed}


func _fallback_rect() -> Rect2:
	if _player == null or not is_instance_valid(_player):
		return Rect2()
	return Rect2(_player.global_position + Vector2(-12.0, -27.0), Vector2(24.0, 54.0))
