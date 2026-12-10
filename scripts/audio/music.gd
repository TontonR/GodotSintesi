extends Node

# ==============================================================================
# MUSIC
# ==============================================================================
# One autoload for the whole app: two players crossfade between themes and the
# music survives scene changes (menu -> run), so the transition never cuts.
# Tracks are bar-aligned loops baked by the OST generator; the import keeps
# `loop` on, so Godot restarts them seamlessly.

const MUSIC_DIR := "res://assets/audio/music/"
const SILENT_DB := -40.0
const MUSIC_BUS := "Music"

var _players: Array[AudioStreamPlayer] = []
var _streams: Dictionary = {}
var _current := ""
var _fade_seconds := 1.5
var _fade_left := 0.0
var _out := 0
var _in := 1


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_ensure_bus()
	for i in 2:
		var player := AudioStreamPlayer.new()
		player.bus = MUSIC_BUS
		player.process_mode = Node.PROCESS_MODE_ALWAYS
		add_child(player)
		_players.append(player)


## Crossfades to `track`; a repeat of the current track is ignored, so callers
## can ask every frame without restarting the loop.
func play(track: String, fade_seconds := 1.5) -> void:
	if track == _current:
		return
	var stream := _stream(track)
	if stream == null:
		return
	_current = track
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


func _stream(track: String) -> AudioStream:
	if _streams.has(track):
		return _streams[track]
	var path := MUSIC_DIR + track + ".ogg"
	if not ResourceLoader.exists(path):
		push_warning("Music: missing " + path)
		return null
	var stream := load(path) as AudioStreamOggVorbis
	if stream == null:
		push_warning("Music: " + path + " is not an OGG stream")
		return null
	stream.loop = true
	_streams[track] = stream
	return stream


## Creates the Music bus once so the tracks can be balanced against SFX later.
func _ensure_bus() -> void:
	if AudioServer.get_bus_index(MUSIC_BUS) != -1:
		return
	AudioServer.add_bus()
	var index := AudioServer.bus_count - 1
	AudioServer.set_bus_name(index, MUSIC_BUS)
	AudioServer.set_bus_send(index, "Master")
	AudioServer.set_bus_volume_db(index, -6.0)
