extends Node

# ==============================================================================
# MUSIC
# ==============================================================================
# One autoload for the whole app: two players crossfade between themes and the
# music survives scene changes (menu -> run), so the transition never cuts.
# Tracks are bar-aligned loops baked by the OST generator; the import keeps
# `loop` on, so Godot restarts them seamlessly.
#
# Each theme is a group with one or more variants (`_2` suffix on disk): the
# group is what the game asks for, so adding a third take only touches this
# table. A group never repeats its previous variant back to back.

const MUSIC_DIR := "res://assets/audio/music/"
const SILENT_DB := -40.0
const MUSIC_BUS := "Music"

## Variant files per theme, without extension.
const GROUPS := {
	"title": ["title"],
	"meadow_day": ["meadow_day", "meadow_day_2"],
	"meadow_night": ["meadow_night", "meadow_night_2"],
	"forest_day": ["forest_day", "forest_day_2"],
	"forest_night": ["forest_night", "forest_night_2"],
	"cemetery_day": ["cemetery_day", "cemetery_day_2"],
	"cemetery_night": ["cemetery_night", "cemetery_night_2"],
	"desert_day": ["desert_day", "desert_day_2"],
	"desert_night": ["desert_night", "desert_night_2"],
	"snow_day": ["snow_day", "snow_day_2"],
	"snow_night": ["snow_night", "snow_night_2"],
	"castle": ["castle", "castle_2"],
	"boss": ["boss", "boss_2"],
	"boss_poison": ["boss_poison", "boss_poison_2"],
	"shop": ["shop", "shop_2"],
}

var _players: Array[AudioStreamPlayer] = []
var _streams: Dictionary = {}
var _last_variant: Dictionary = {}
var _current := ""
var _fade_seconds := 1.5
var _fade_left := 0.0
var _out := 0
var _in := 1


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	# The settings singleton owns the `Music`/`SFX` buses and their saved
	# volumes; creating it here guarantees the bus exists before the players
	# ask for it.
	GameSettings.get_instance().apply_audio()
	for i in 2:
		var player := AudioStreamPlayer.new()
		player.bus = MUSIC_BUS
		player.process_mode = Node.PROCESS_MODE_ALWAYS
		add_child(player)
		_players.append(player)


## Crossfades to `group`; a repeat of the current theme is ignored, so callers
## can ask every frame without restarting the loop.
func play(group: String, fade_seconds := 1.5) -> void:
	if group == _current:
		return
	var stream := _stream(group)
	if stream == null:
		return
	_current = group
	_out = _in
	_in = 1 - _in
	var old := _players[_out]
	var player := _players[_in]
	player.stream = stream
	player.volume_db = SILENT_DB
	player.play()
	_fade_seconds = maxf(fade_seconds, 0.01)
	_fade_left = _fade_seconds
	if not old.playing:
		old.stop()


func _process(delta: float) -> void:
	if _fade_left <= 0.0:
		return
	_fade_left = maxf(_fade_left - delta, 0.0)
	var t := 1.0 - _fade_left / _fade_seconds
	_players[_in].volume_db = lerpf(SILENT_DB, 0.0, t)
	var old := _players[_out]
	if old.playing:
		old.volume_db = lerpf(0.0, SILENT_DB, t)
		if t >= 1.0:
			old.stop()


## Random variant of `group`, never the same one twice in a row.
func _stream(group: String) -> AudioStream:
	if not GROUPS.has(group):
		push_warning("Music: unknown theme " + group)
		return null
	var variants: Array = GROUPS[group]
	var index := randi_range(0, variants.size() - 1)
	if variants.size() > 1 and index == int(_last_variant.get(group, -1)):
		index = (index + 1) % variants.size()
	_last_variant[group] = index
	var file_name := String(variants[index])
	if _streams.has(file_name):
		return _streams[file_name]
	var path := MUSIC_DIR + file_name + ".ogg"
	if not ResourceLoader.exists(path):
		push_warning("Music: missing " + path)
		return null
	var stream := load(path) as AudioStreamOggVorbis
	if stream == null:
		push_warning("Music: " + path + " is not an OGG stream")
		return null
	stream.loop = true
	_streams[file_name] = stream
	return stream
