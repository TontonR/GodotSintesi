extends Node

# ==============================================================================
# VFX SETTINGS (autoload)
# ==============================================================================
# Shared by SettingsPanel and the ambient emitters. The panel edits the display
# section; this singleton owns the `[vfx]` section of the same file, so both
# write through a load-modify-save instead of replacing the other section.

## Emitted after any VFX toggle changes, so the live effects can react.
signal changed

const SETTINGS_PATH := "user://settings.cfg"

## Leaves from trees, bushes and the ground litter.
var leaves_enabled := true
## Fancier leaf motion: gravity, bounces, spin and stronger impulses.
var enhanced_vfx_physics := true
## Poison pool, aura and tick sparks of the poison status (T-0145).
var poison_enabled := true
## Fireflies over the forests at night (T-0147).
var fireflies_enabled := true
## Electric arcs, impacts and the screen shock of the storm wizard (T-0161).
var lightning_enabled := true
## Fire, frost and void kit of the biome bosses (T-0163/T-0164/T-0165).
var elemental_enabled := true


func _ready() -> void:
	_load_settings()


func set_leaves_enabled(enabled: bool) -> void:
	if leaves_enabled == enabled:
		return
	leaves_enabled = enabled
	_save_settings()
	changed.emit()


func set_enhanced_vfx_physics(enabled: bool) -> void:
	if enhanced_vfx_physics == enabled:
		return
	enhanced_vfx_physics = enabled
	_save_settings()
	changed.emit()


func set_poison_enabled(enabled: bool) -> void:
	if poison_enabled == enabled:
		return
	poison_enabled = enabled
	_save_settings()
	changed.emit()


func set_fireflies_enabled(enabled: bool) -> void:
	if fireflies_enabled == enabled:
		return
	fireflies_enabled = enabled
	_save_settings()
	changed.emit()


func set_lightning_enabled(enabled: bool) -> void:
	if lightning_enabled == enabled:
		return
	lightning_enabled = enabled
	_save_settings()
	changed.emit()


func set_elemental_enabled(enabled: bool) -> void:
	if elemental_enabled == enabled:
		return
	elemental_enabled = enabled
	_save_settings()
	changed.emit()


func _load_settings() -> void:
	var config := ConfigFile.new()
	if config.load(SETTINGS_PATH) != OK:
		return
	leaves_enabled = bool(config.get_value("vfx", "leaves", true))
	enhanced_vfx_physics = bool(config.get_value("vfx", "enhanced_physics", true))
	poison_enabled = bool(config.get_value("vfx", "poison", true))
	fireflies_enabled = bool(config.get_value("vfx", "fireflies", true))
	lightning_enabled = bool(config.get_value("vfx", "lightning", true))
	elemental_enabled = bool(config.get_value("vfx", "elemental", true))


func _save_settings() -> void:
	var config := ConfigFile.new()
	# Keep the display section written by SettingsPanel.
	config.load(SETTINGS_PATH)
	config.set_value("vfx", "leaves", leaves_enabled)
	config.set_value("vfx", "enhanced_physics", enhanced_vfx_physics)
	config.set_value("vfx", "poison", poison_enabled)
	config.set_value("vfx", "fireflies", fireflies_enabled)
	config.set_value("vfx", "lightning", lightning_enabled)
	config.set_value("vfx", "elemental", elemental_enabled)
	config.save(SETTINGS_PATH)
