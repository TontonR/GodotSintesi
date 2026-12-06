extends SceneTree

## Saves one screenshot per UI screen at the real 768x432 viewport, for the
## before/after review of T-0143.
## Run with: xvfb-run -a godot --path . --resolution 768x432 --rendering-driver opengl3 --script res://tools/ui_shot.gd

const OUT_DIR := "res://docs/"
const CONSUMABLES: Array[String] = [
	"res://resources/pocion_cura.tres",
	"res://resources/pocion_stamina.tres",
	"res://resources/teleport.tres",
]
const PASSIVES: Array[String] = [
	"res://resources/cenizas_sufrimiento.tres",
	"res://resources/tuberculos_cutaneos.tres",
	"res://resources/capa_caza.tres",
	"res://resources/amuleto_critico.tres",
	"res://resources/garras_lobo.tres",
	"res://resources/moco_compacto.tres",
	"res://resources/talisman_regen.tres",
	"res://resources/codicia.tres",
	"res://resources/segundo_aliento.tres",
]


## Offscreen stage at the design resolution: the window backbuffer is the whole
## Xvfb screen, so the screens are rendered here and captured at 768x432.
var _stage: SubViewport


func _initialize() -> void:
	DisplayServer.window_set_size(Vector2i(768, 432))
	call_deferred("_run")


func _run() -> void:
	_stage = SubViewport.new()
	_stage.size = Vector2i(768, 432)
	_stage.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_stage.transparent_bg = false
	root.add_child(_stage)
	await _frames(2)
	await _shot_main_menu()
	await _shot_game_screens()
	quit(0)


func _shot_main_menu() -> void:
	var menu := (load("res://scenes/main_menu.tscn") as PackedScene).instantiate()
	_stage.add_child(menu)
	await _frames(8)
	_shot("ui-main-menu.png")
	menu.queue_free()
	await _frames(3)


func _shot_game_screens() -> void:
	var game := (load("res://scenes/game.tscn") as PackedScene).instantiate()
	_stage.add_child(game)
	await _frames(2)
	_hide_debug_ui(game)
	await _frames(158)
	_shot("ui-hud.png")
	await _fill_loadout(game)

	var inventory := game.get_node_or_null("InventoryScreen")
	if inventory != null:
		inventory.call("open")
		await _frames(4)
		_shot("ui-inventory.png")
		inventory.call("close")
		await _frames(2)

	var pause := game.get_node_or_null("PauseMenu")
	if pause != null:
		pause.call("_open_pause")
		await _frames(3)
		_shot("ui-pause.png")
		pause.call("_open_settings")
		await _frames(4)
		_shot("ui-settings.png")
		pause.call("_resume")

	await _shot_shop(game)

	var death := game.get_node_or_null("DeathScreen")
	if death != null:
		death.call("show_death", 12345, 87)
		await _frames(3)
		_shot("ui-death.png")
	game.queue_free()
	await _frames(3)


func _shot_shop(game: Node) -> void:
	var merchant := Merchant.new()
	for path in CONSUMABLES:
		merchant.stock.append(load(path) as Items)
	var shop := ShopScreen.new()
	game.add_child(shop)
	shop.open(merchant)
	await _frames(3)
	_shot("ui-shop.png")
	shop.close()
	merchant.free()
	await _frames(2)


## The local settings file may have the debug tools on; a review shot should not
## show the notice, the loadout button or the training dummy.
func _hide_debug_ui(game: Node) -> void:
	var tools := game.get_node_or_null("debug_tools")
	if tools != null and tools.has_method("_set_active"):
		tools.call("_set_active", false)
	for name in ["DebugHint", "DebugLoadoutButton"]:
		var node := game.get_node_or_null("UILayer/%s" % name)
		if node != null:
			node.queue_free()
	var dummy := game.get_node_or_null("TrainingDummy")
	if dummy != null:
		dummy.queue_free()


func _fill_loadout(game: Node) -> void:
	var player := game.get_node_or_null("player")
	if player == null:
		return
	var inventory := player.get_node_or_null("Inventory")
	if inventory != null:
		for path in CONSUMABLES:
			inventory.call("add_item", load(path))
	var passives := player.get_node_or_null("PlayerPassives")
	if passives != null:
		for path in PASSIVES:
			passives.call("add_passive", load(path))
	await _frames(3)


func _frames(count: int) -> void:
	for _i in count:
		await process_frame


func _shot(file_name: String) -> void:
	var image := _stage.get_texture().get_image()
	if image == null:
		printerr("no image for ", file_name)
		return
	var path := OUT_DIR + file_name
	image.save_png(path)
	print("shot ", path, " ", image.get_size())
