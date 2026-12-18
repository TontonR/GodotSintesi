class_name CastlePainter
extends RefCounted
## Paints a CastleLayout on the four TileMapLayers.
## Solid terrain (outer frame + all floor blocks) is built as a pure boolean
## grid first, then autotiled by inspecting 4 cardinal + 4 diagonal neighbors
## so every border, outer corner and inner corner merges cleanly without seams.

const Tiles := preload("res://scripts/structures/castle/castle_tiles.gd")


## `row_shift` moves the whole hall down/up in the layers: the dungeon paints
## every floor of the tower at once, each one higher and shifted right by one
## hall. `col_shift` is the X displacement of this floor.
static func paint(
	back: TileMapLayer,
	decor: TileMapLayer,
	walls: TileMapLayer,
	platforms: TileMapLayer,
	layout: Dictionary,
	row_shift: int = 0,
	col_shift: int = 0
) -> void:
	# The boss arena is open air: sky behind the room and stone only around both
	# doors; the side flanks are painted as solid wall cells below.
	if layout.get("arena", false):
		_paint_door_bricks(back, layout, row_shift, col_shift)
	else:
		_paint_backdrop(back, layout, row_shift, col_shift)
	_paint_solid_grid(walls, layout, row_shift, col_shift)
	for platform in layout["platforms"]:
		_paint_wood_platform(platforms, platform, row_shift, col_shift)
	if decor != null:
		_paint_windows(decor, layout, row_shift, col_shift)
		_paint_banners(decor, layout, row_shift, col_shift)


## Stone wall behind the interior (from ceiling + 1 down to floor_bottom).
static func _paint_backdrop(
		back: TileMapLayer, layout: Dictionary, row_shift: int, col_shift: int
) -> void:
	var width: int = layout["width"]
	var top: int = layout["top_row"]
	var bottom: int = layout["bottom_row"]
	for y in range(top + 1, bottom):
		for x in range(1, width - 1):
			back.set_cell(Vector2i(x + col_shift, y + row_shift), 0, Tiles.atlas_tile(Tiles.STONE_BODY))


## Turret backdrop behind each arena door (entry and exit): a 3-tile-wide
## stone pillar from `floor_top - 4` down to `floor_top - 1`, topped with
## battlements at `floor_top - 5` on `center - 1` and `center + 1`.
static func _paint_door_bricks(
		back: TileMapLayer, layout: Dictionary, row_shift: int, col_shift: int
) -> void:
	var floor_top: int = layout["blocks"][0]["rect"].position.y
	for key in ["spawn_cell", "exit_cell"]:
		var cell: Vector2i = layout[key]
		var center_x: int = cell.x
		for y in range(floor_top - 4, floor_top):
			for x in range(center_x - 1, center_x + 2):
				back.set_cell(
					Vector2i(x + col_shift, y + row_shift), 0,
					Tiles.atlas_tile(Tiles.STONE_BODY)
				)
		for x in [center_x - 1, center_x + 1]:
			back.set_cell(
				Vector2i(x + col_shift, floor_top - 5 + row_shift), 0,
				Tiles.atlas_tile(Tiles.STONE_BODY)
			)


## Builds a boolean solid grid (frame + floor blocks) and resolves every tile
## from its 8 neighbors so walls, steps and corners fuse seamlessly.
static func _paint_solid_grid(
		walls: TileMapLayer, layout: Dictionary, row_shift: int, col_shift: int
) -> void:
	var width: int = layout["width"]
	var top_row: int = layout["top_row"]
	var bottom_row: int = layout["bottom_row"]

	var solid := {}
	# Outer frame (ceiling, floor base, left & right walls). The arena is open
	# to the sky, so it has no ceiling and its side walls stop at `floor_top - 5`.
	var is_arena: bool = layout.get("arena", false)
	var has_ceiling: bool = not is_arena
	var wall_top: int = top_row
	var floor_top := -1
	if is_arena and not layout.get("blocks", []).is_empty():
		floor_top = layout["blocks"][0]["rect"].position.y
		wall_top = floor_top - 5
	for x in width:
		if has_ceiling:
			solid[Vector2i(x, top_row)] = true
		solid[Vector2i(x, bottom_row)] = true
	for y in range(wall_top, bottom_row + 1):
		solid[Vector2i(0, y)] = true
		solid[Vector2i(width - 1, y)] = true

	# Arena flanks are solid wall cells: the border continues the frame corner
	# across their top and outer edge, and their body/base is dark SOLID_FILL.
	var min_x := 0
	var max_x := width - 1
	if is_arena:
		for rect in layout.get("flanks", []):
			var flank: Rect2i = rect
			for y in range(maxi(flank.position.y, wall_top), flank.end.y):
				for x in range(flank.position.x, flank.end.x):
					solid[Vector2i(x, y)] = true
			min_x = mini(min_x, flank.position.x)
			max_x = maxi(max_x, flank.end.x - 1)

	# Floor blocks
	for block in layout["blocks"]:
		var rect: Rect2i = block["rect"]
		for y in range(rect.position.y, bottom_row + 1):
			for x in range(rect.position.x, rect.end.x):
				solid[Vector2i(x, y)] = true

	# Autotile every solid cell based on air neighbors.
	for cell in solid.keys():
		var x: int = cell.x
		var y: int = cell.y
		var tile := Tiles.SOLID_FILL
		if is_arena and y > floor_top:
			tile = Tiles.SOLID_FILL
		else:
			var n := _is_solid(solid, x, y - 1, top_row, bottom_row, min_x, max_x, is_arena)
			var s := _is_solid(solid, x, y + 1, top_row, bottom_row, min_x, max_x, is_arena)
			var w := _is_solid(solid, x - 1, y, top_row, bottom_row, min_x, max_x, is_arena)
			var e := _is_solid(solid, x + 1, y, top_row, bottom_row, min_x, max_x, is_arena)
			if not n and not w:
				tile = Tiles.FLOOR_TOP_LEFT
			elif not n and not e:
				tile = Tiles.FLOOR_TOP_RIGHT
			elif not s and not w:
				tile = Tiles.FLOOR_BOTTOM_LEFT
			elif not s and not e:
				tile = Tiles.FLOOR_BOTTOM_RIGHT
			elif not n:
				tile = Tiles.FLOOR_TOP
			elif not s:
				tile = Tiles.FLOOR_BOTTOM
			elif not w:
				tile = Tiles.FLOOR_LEFT
			elif not e:
				tile = Tiles.FLOOR_RIGHT
			else:
				var nw := _is_solid(solid, x - 1, y - 1, top_row, bottom_row, min_x, max_x, is_arena)
				var ne := _is_solid(solid, x + 1, y - 1, top_row, bottom_row, min_x, max_x, is_arena)
				var sw := _is_solid(solid, x - 1, y + 1, top_row, bottom_row, min_x, max_x, is_arena)
				var se := _is_solid(solid, x + 1, y + 1, top_row, bottom_row, min_x, max_x, is_arena)
				if not se:
					tile = Tiles.FRAME_TOP_LEFT
				elif not sw:
					tile = Tiles.FRAME_TOP_RIGHT
				elif not ne:
					tile = Tiles.FRAME_BOTTOM_LEFT
				elif not nw:
					tile = Tiles.FRAME_BOTTOM_RIGHT

		walls.set_cell(Vector2i(x + col_shift, y + row_shift), 0, Tiles.atlas_tile(tile))


## Out-of-bounds is solid above/below so the base stays dark; on normal floors
## the outer sides are solid too, while the arena flanks expose their outer
## border to the sky.
static func _is_solid(
	solid: Dictionary,
	x: int,
	y: int,
	top_row: int,
	bottom_row: int,
	min_x: int,
	max_x: int,
	open_sides: bool
) -> bool:
	if y < top_row or y > bottom_row:
		return true
	if x < min_x or x > max_x:
		return not open_sides
	return solid.has(Vector2i(x, y))


## Wooden strip from the atlas: left cap, repeated middle and right cap.
static func _paint_wood_platform(
		platforms: TileMapLayer, rect: Rect2i, row_shift: int, col_shift: int
) -> void:
	var width := rect.size.x
	for i in width:
		var index := Tiles.PLATFORM_MIDDLE
		if i == 0:
			index = Tiles.PLATFORM_LEFT
		elif i == width - 1:
			index = Tiles.PLATFORM_RIGHT
		elif i == width - 2:
			index = Tiles.PLATFORM_MIDDLE_END
		platforms.set_cell(
			Vector2i(rect.position.x + i + col_shift, rect.position.y + row_shift), 0,
			Tiles.atlas_tile(index)
		)


static func _paint_windows(
		decor: TileMapLayer, layout: Dictionary, row_shift: int, col_shift: int
) -> void:
	var windows: Array = layout["windows"]
	for i in windows.size():
		var cell: Vector2i = windows[i]
		var window: Array = Tiles.WINDOW_VARIANTS[i % Tiles.WINDOW_VARIANTS.size()]
		for row in 2:
			decor.set_cell(
				Vector2i(cell.x + col_shift, cell.y + row + row_shift), 0,
				Tiles.atlas_tile(int(window[row * 2]))
			)
			decor.set_cell(
				Vector2i(cell.x + 1 + col_shift, cell.y + row + row_shift), 0,
				Tiles.atlas_tile(int(window[row * 2 + 1]))
			)


static func _paint_banners(
		decor: TileMapLayer, layout: Dictionary, row_shift: int, col_shift: int
) -> void:
	var banners: Array = layout["banners"]
	for cell in banners:
		for row in Tiles.BANNER_TILES.size():
			decor.set_cell(
				Vector2i(cell.x + col_shift, cell.y + row + row_shift), 0,
				Tiles.atlas_tile(Tiles.BANNER_TILES[row])
			)
