extends Node

# ==============================================================================
# SFX
# ==============================================================================
# One autoload for every one-shot sound: a small pool of stereo players on the
# `SFX` bus, a fixed table of cues and their measured gains (set at import time
# so every pack lands at the same loudness), random variants and a light
# throttle so combat cannot stack the same hit ten times in a frame.
#
# Files live in `assets/audio/sfx/<category>/<cue>.ogg`; a cue with variants is
# `<cue>.ogg`, `<cue>_2.ogg`, ... and never repeats the previous variant back to
# back. UI buttons, sliders and checkboxes hook themselves up through
# `node_added`, so every screen gets feedback without per-scene wiring.

const SFX_DIR := "res://assets/audio/sfx/"
const SFX_BUS := "SFX"
const POOL_SIZE := 20
## Minimum seconds between two plays of the same cue.
const DEFAULT_THROTTLE := 0.025
## Max players allowed on the same cue at once.
const DEFAULT_MAX_VOICES := 3

## Files (without extension) and static gain in dB per variant.
const CUES := {
	"ui_click": {"files": ["ui/ui_click", "ui/ui_click_2"], "gain": [-5.0, -7.3]},
	"ui_hover": {"files": ["ui/ui_hover"], "gain": [-2.2]},
	"ui_back": {"files": ["ui/ui_back"], "gain": [-1.6]},
	"ui_error": {"files": ["ui/ui_error"], "gain": [-6.4]},
	"ui_open": {"files": ["ui/ui_open"], "gain": [10.5]},
	"ui_close": {"files": ["ui/ui_close"], "gain": [-3.6]},
	"ui_confirm": {"files": ["ui/ui_confirm"], "gain": [-9.7]},
	"ui_tick": {"files": ["ui/ui_tick"], "gain": [-7.4]},
	"swing_1": {"files": ["player/swing_1"], "gain": [-7.4]},
	"swing_2": {"files": ["player/swing_2"], "gain": [-5.8]},
	"swing_3": {"files": ["player/swing_3"], "gain": [-4.2]},
	"swing_heavy": {"files": ["player/swing_heavy"], "gain": [-3.3]},
	"player_jump": {"files": ["player/player_jump"], "gain": [-3.5]},
	"step_grass": {"files": ["player/step_grass", "player/step_grass_2", "player/step_grass_3", "player/step_grass_4", "player/step_grass_5", "player/step_grass_6", "player/step_grass_7"], "gain": [14.2, 12.8, 9.5, 14.5, 8.6, 11.7, 4.2]},
	"step_sand": {"files": ["player/step_sand", "player/step_sand_2", "player/step_sand_3", "player/step_sand_4", "player/step_sand_5", "player/step_sand_6"], "gain": [-0.7, -1.9, -0.7, -0.7, -0.3, -3.7]},
	"step_snow": {"files": ["player/step_snow", "player/step_snow_2", "player/step_snow_3", "player/step_snow_4", "player/step_snow_5"], "gain": [-6.9, -10.3, -10.1, -5.8, -7.1]},
	"step_stone": {"files": ["player/step_stone", "player/step_stone_2", "player/step_stone_3", "player/step_stone_4", "player/step_stone_5", "player/step_stone_6"], "gain": [-4.5, -5.1, -5.6, -3.2, -5.6, -5.0]},
	"player_land": {"files": ["player/player_land", "player/player_land_2"], "gain": [-5.7, -5.1]},
	"player_hurt": {"files": ["player/player_hurt"], "gain": [-1.9]},
	"player_death": {"files": ["player/player_death"], "gain": [-2.9]},
	"player_heal": {"files": ["player/player_heal"], "gain": [-0.5]},
	"player_parry": {"files": ["player/player_parry"], "gain": [-1.1]},
	"player_block": {"files": ["player/player_block"], "gain": [0.2]},
	"guard_raise": {"files": ["player/guard_raise"], "gain": [-6.8]},
	"guard_break": {"files": ["player/guard_break"], "gain": [0.0]},
	"player_teleport": {"files": ["player/player_teleport"], "gain": [1.4]},
	"freeze_crack": {"files": ["player/freeze_crack"], "gain": [0.2]},
	"enemy_swing": {"files": ["enemies/enemy_swing", "enemies/enemy_swing_2", "enemies/enemy_swing_3"], "gain": [-5.4, -4.9, -4.4]},
	"hit_flesh": {"files": ["enemies/hit_flesh", "enemies/hit_flesh_2", "enemies/hit_flesh_3", "enemies/hit_flesh_4", "enemies/hit_flesh_5", "enemies/hit_flesh_6", "enemies/hit_flesh_7", "enemies/hit_flesh_8", "enemies/hit_flesh_9", "enemies/hit_flesh_10"], "gain": [-0.7, -1.0, -3.4, -1.0, -1.0, -1.0, -1.0, -1.0, -0.9, -0.8]},
	"hit_crit": {"files": ["enemies/hit_crit", "enemies/hit_crit_2", "enemies/hit_crit_3"], "gain": [-1.2, -2.8, -0.7]},
	"hit_shatter": {"files": ["enemies/hit_shatter", "enemies/hit_shatter_2", "enemies/hit_shatter_3", "enemies/hit_shatter_4"], "gain": [0.2, -0.1, 0.0, 0.3]},
	"hit_slime": {"files": ["enemies/hit_slime", "enemies/hit_slime_2", "enemies/hit_slime_3"], "gain": [-0.9, 0.1, -0.6]},
	"hit_armor": {"files": ["enemies/hit_armor", "enemies/hit_armor_2", "enemies/hit_armor_3"], "gain": [-0.4, 0.2, -0.4]},
	"hit_bone": {"files": ["enemies/hit_bone", "enemies/hit_bone_2", "enemies/hit_bone_3"], "gain": [-1.0, -1.1, -1.4]},
	"hit_ghost": {"files": ["enemies/hit_ghost", "enemies/hit_ghost_2"], "gain": [-5.2, -3.4]},
	"blood_splat": {"files": ["enemies/blood_splat", "enemies/blood_splat_2", "enemies/blood_splat_3"], "gain": [-1.0, 13.4, -1.5]},
	"enemy_growl": {"files": ["enemies/enemy_growl"], "gain": [1.4]},
	"enemy_roar": {"files": ["enemies/enemy_roar"], "gain": [1.5]},
	"enemy_die": {"files": ["enemies/enemy_die"], "gain": [-2.2]},
	"enemy_die_slime": {"files": ["enemies/enemy_die_slime"], "gain": [1.7]},
	"enemy_die_shatter": {"files": ["enemies/enemy_die_shatter"], "gain": [-1.0]},
	"enemy_die_ghost": {"files": ["enemies/enemy_die_ghost"], "gain": [-2.3]},
	"slime_squish": {"files": ["enemies/slime_squish"], "gain": [-1.1]},
	"skeleton_clink": {"files": ["enemies/skeleton_clink"], "gain": [-1.0]},
	"ghost_teleport": {"files": ["enemies/ghost_teleport"], "gain": [-1.4]},
	"ghost_shot": {"files": ["enemies/ghost_shot"], "gain": [-2.2]},
	"arrow_shot": {"files": ["enemies/arrow_shot"], "gain": [-5.7]},
	"arrow_hit": {"files": ["enemies/arrow_hit"], "gain": [-0.1]},
	"wolf_growl": {"files": ["enemies/wolf_growl"], "gain": [2.0]},
	"wolf_charge": {"files": ["enemies/wolf_charge"], "gain": [-3.3]},
	"demon_fire": {"files": ["enemies/demon_fire"], "gain": [12.0]},
	"viking_clash": {"files": ["enemies/viking_clash"], "gain": [-1.0]},
	"grab_warn": {"files": ["enemies/grab_warn"], "gain": [-2.7]},
	"grab_deny": {"files": ["enemies/grab_deny"], "gain": [-0.2]},
	"grab_escape": {"files": ["enemies/grab_escape"], "gain": [-3.1]},
	"grab_finisher": {"files": ["enemies/grab_finisher"], "gain": [0.0]},
	"magic_cast": {"files": ["magic/magic_cast", "magic/magic_cast_2"], "gain": [-1.1, -0.5]},
	"magic_cast_big": {"files": ["magic/magic_cast_big"], "gain": [-0.9]},
	"fire_cast": {"files": ["magic/fire_cast"], "gain": [10.4]},
	"fire_burst": {"files": ["magic/fire_burst"], "gain": [-0.6]},
	"ice_cast": {"files": ["magic/ice_cast"], "gain": [-0.5]},
	"ice_burst": {"files": ["magic/ice_burst"], "gain": [-0.6]},
	"ice_shatter": {"files": ["magic/ice_shatter", "magic/ice_shatter_2"], "gain": [-0.1, -0.1]},
	"lightning_cast": {"files": ["magic/lightning_cast"], "gain": [-0.5]},
	"lightning_zap": {"files": ["magic/lightning_zap"], "gain": [2.6]},
	"lightning_strike": {"files": ["magic/lightning_strike"], "gain": [-0.5]},
	"thunder": {"files": ["magic/thunder"], "gain": [2.5]},
	"poison_cast": {"files": ["magic/poison_cast"], "gain": [-0.9]},
	"poison_burst": {"files": ["magic/poison_burst"], "gain": [1.2]},
	"void_cast": {"files": ["magic/void_cast"], "gain": [1.1]},
	"void_implode": {"files": ["magic/void_implode"], "gain": [-0.1]},
	"portal": {"files": ["magic/portal"], "gain": [11.0]},
	"portal_open": {"files": ["magic/portal_open"], "gain": [12.0]},
	"boss_phase": {"files": ["magic/boss_phase"], "gain": [-1.3]},
	"black_hole": {"files": ["magic/black_hole"], "gain": [0.5]},
	"coin": {"files": ["items/coin", "items/coin_2"], "gain": [3.0, 3.8]},
	"pickup": {"files": ["items/pickup"], "gain": [-1.0]},
	"passive_equip": {"files": ["items/passive_equip"], "gain": [12.0]},
	"potion": {"files": ["items/potion"], "gain": [-1.7]},
	"shop_buy": {"files": ["items/shop_buy"], "gain": [-0.9]},
	"shop_deny": {"files": ["items/shop_deny"], "gain": [-0.2]},
	"crate_hit": {"files": ["world/crate_hit"], "gain": [-1.0]},
	"crate_break": {"files": ["world/crate_break"], "gain": [0.0]},
	"bush_rustle": {"files": ["world/bush_rustle", "world/bush_rustle_2"], "gain": [12.0, 18.0]},
	"rat_spawn": {"files": ["world/rat_spawn"], "gain": [-7.4]},
	"rat_bite": {"files": ["world/rat_bite"], "gain": [-8.7]},
	"door_open": {"files": ["world/door_open"], "gain": [-1.6]},
	"door_close": {"files": ["world/door_close"], "gain": [-2.3]},
	"stairs": {"files": ["world/stairs"], "gain": [-0.5]},
}

var _players: Array[AudioStreamPlayer] = []
var _streams: Dictionary = {}
var _last_variant: Dictionary = {}
var _last_played: Dictionary = {}
var _warned: Dictionary = {}
var _next := 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	GameSettings.get_instance().apply_audio()
	_add_limiter()
	for i in POOL_SIZE:
		var player := AudioStreamPlayer.new()
		player.bus = SFX_BUS
		player.process_mode = Node.PROCESS_MODE_ALWAYS
		add_child(player)
		_players.append(player)
	get_tree().node_added.connect(_hook_ui)


## Plays `cue` on a free pooled player. Unknown cues warn once and do nothing.
func play(cue: String, pitch_scale := 1.0, volume_db := 0.0) -> void:
	var entry: Variant = CUES.get(cue)
	if entry == null:
		_warn_once("unknown", "Sfx: unknown cue " + cue)
		return
	var now := Time.get_ticks_msec() / 1000.0
	if now - float(_last_played.get(cue, -99.0)) < DEFAULT_THROTTLE:
		return
	if _voices_for(cue) >= DEFAULT_MAX_VOICES:
		return
	_last_played[cue] = now

	var files: Array = entry["files"]
	var index := randi_range(0, files.size() - 1)
	if files.size() > 1 and index == int(_last_variant.get(cue, -1)):
		index = (index + 1) % files.size()
	_last_variant[cue] = index
	var stream := _stream(String(files[index]))
	if stream == null:
		return
	var player := _pick_player()
	player.set_meta("cue", cue)
	player.stream = stream
	player.pitch_scale = pitch_scale
	player.volume_db = float(entry["gain"][index]) + volume_db
	player.play()


func _pick_player() -> AudioStreamPlayer:
	for player in _players:
		if not player.playing:
			return player
	var player := _players[_next]
	_next = (_next + 1) % _players.size()
	return player


func _voices_for(cue: String) -> int:
	var count := 0
	for player in _players:
		if player.playing and String(player.get_meta("cue", "")) == cue:
			count += 1
	return count


func _stream(file_name: String) -> AudioStream:
	if _streams.has(file_name):
		return _streams[file_name]
	var path := SFX_DIR + file_name + ".ogg"
	if not ResourceLoader.exists(path):
		_warn_once(file_name, "Sfx: missing " + path)
		return null
	var stream := load(path) as AudioStreamOggVorbis
	if stream == null:
		_warn_once(file_name, "Sfx: " + path + " is not an OGG stream")
		return null
	_streams[file_name] = stream
	return stream


func _warn_once(key: String, message: String) -> void:
	if _warned.has(key):
		return
	_warned[key] = true
	push_warning(message)


func _add_limiter() -> void:
	var index := AudioServer.get_bus_index(SFX_BUS)
	if index == -1:
		return
	for i in AudioServer.get_bus_effect_count(index):
		if AudioServer.get_bus_effect(index, i) is AudioEffectLimiter:
			return
	var limiter := AudioEffectLimiter.new()
	limiter.ceiling_db = -1.0
	limiter.threshold_db = -3.0
	AudioServer.add_bus_effect(index, limiter)


# ------------------------------------------------------------------------------
# Automatic UI feedback: buttons click, sliders tick, hover is quiet.
# ------------------------------------------------------------------------------
func _hook_ui(node: Node) -> void:
	if node is BaseButton:
		var button := node as BaseButton
		button.pressed.connect(func() -> void: play("ui_click"))
		button.mouse_entered.connect(func() -> void: play("ui_hover"))
	elif node is HSlider:
		(node as HSlider).value_changed.connect(func(_value: float) -> void: play("ui_tick"))
