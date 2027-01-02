extends SceneTree

## Headless probe for T-0143: the shared theme exposes every variation used by
## the scenes, and the fixed-size screens still fit the 768x432 viewport.
## Run with: godot --headless --path . --script res://tools/ui_probe.gd

const THEME_PATH := "res://resources/ui/game_theme.tres"
const VIEWPORT := Vector2(768, 432)
## Every variation the scenes/scripts reference, with the type it extends.
const VARIATIONS := {
	"HelpBody": "Label",
	"HelpCard": "PanelContainer",
	"HelpPanelTitle": "Label",
	"HelpSectionTitle": "Label",
	"HudPanel": "Panel",
	"HudCycleBar": "ProgressBar",
	"HudCycleNightBar": "ProgressBar",
	"HudHealthBar": "ProgressBar",
	"HudStaminaBar": "ProgressBar",
	"HudMeter": "Label",
	"HudGold": "Label",
	"HudSmall": "Label",
	"HudPage": "Label",
	"HudToast": "Label",
	"HudStats": "Label",
	"HudDebug": "Label",
	"WorldPrompt": "Label",
	"ScreenWindow": "PanelContainer",
	"SectionPanel": "PanelContainer",
	"SectionTitle": "Label",
	"PageLabel": "Label",
	"ItemTitle": "Label",
	"ItemStats": "Label",
	"ItemBody": "Label",
	"SlotButton": "Button",
	"SlotButtonSelected": "Button",
	"ArrowButton": "Button",
	"MenuAction": "Button",
	"RowButton": "Button",
	"MidButton": "Button",
	"SmallButton": "Button",
	"DebugButton": "Button",
	"MenuTitle": "Label",
	"DialogTitle": "Label",
	"DialogBody": "Label",
	"DialogInput": "LineEdit",
	"DeathPanel": "PanelContainer",
	"DeathTitle": "Label",
	"DeathSubtitle": "Label",
	"DeathStats": "Label",
	"SettingsHint": "Label",
	"SmallLabel": "Label",
	"ShopPanel": "PanelContainer",
	"ShopTitle": "Label",
	"ShopSmall": "Label",
	"ShopHint": "Label",
	"ShopRowButton": "Button",
	"ShopRowSelected": "Button",
	"TooltipPanel": "PanelContainer",
	"TooltipTitle": "Label",
	"TooltipBody": "Label",
}

var _failures: int = 0


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var theme := load(THEME_PATH) as Theme
	if theme == null:
		_fail("theme does not load")
		_finish()
		return
	for variation in VARIATIONS:
		var base := theme.get_type_variation_base(StringName(variation))
		if String(base) != VARIATIONS[variation]:
			_fail("%s should extend %s, got '%s'" % [variation, VARIATIONS[variation], base])
	_check_screens()
	_finish()


func _check_screens() -> void:
	_check_screen("res://scenes/inventory/inventory_screen.tscn", Vector2(744, 380))
	_check_screen("res://scenes/ui/settings_panel.tscn", Vector2(700, 392))
	_check_screen("res://scenes/ui/help_panel.tscn", Vector2(744, 408))
	_check_screen("res://scenes/ui/pause_menu.tscn", Vector2(340, 220))
	_check_screen("res://scenes/ui/death_screen.tscn", Vector2(380, 236))


func _check_screen(path: String, expected: Vector2) -> void:
	var packed := load(path) as PackedScene
	if packed == null:
		_fail("%s does not load" % path)
		return
	var node := packed.instantiate()
	var panel := node.get_node_or_null("Window") as Control
	if panel == null:
		panel = node.get_node_or_null("Panel") as Control
	if panel == null:
		panel = node as Control
	var size := panel.size if panel != null else Vector2.ZERO
	if size != expected:
		_fail("%s is %s, expected %s" % [path, size, expected])
	if size.x > VIEWPORT.x or size.y > VIEWPORT.y:
		_fail("%s does not fit 768x432 (%s)" % [path, size])
	node.free()


func _fail(message: String) -> void:
	_failures += 1
	printerr("FAIL: ", message)


func _finish() -> void:
	if _failures == 0:
		print("ui_probe OK: all variations resolve and the screens fit 768x432")
	else:
		printerr("ui_probe: %d failure(s)" % _failures)
	quit(0 if _failures == 0 else 1)
