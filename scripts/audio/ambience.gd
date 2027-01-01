extends Node

# ==============================================================================
# AMBIENCE
# ==============================================================================
# Crossfades one looping background bed under the music: rain in the cemetery,
# night insects in the forest and meadow, wind in the desert and snow, fire in
# the ember arena and a stone drone inside the castle. Same shape as `Music`
# (two players, idempotent `play`), but routed to the `SFX` bus so the SFX
# slider also governs ambience and `Sfx`'s limiter protects it.

const AMBIENCE_DIR := "res://assets/audio/sfx/"
const SILENT_DB := -45.0
const SFX_BUS := "SFX"

## File (without extension) and static gain per bed.
const BEDS := {
	"rain": ["ambience/rain", -9.8],
	"wind": ["ambience/wind", 8.2],
	"night": ["ambience/night", 13.0],
	"fire": ["ambience/fire", 10.2],
	"castle": ["ambience/castle", -0.5],
}

var _players: Array[AudioStreamPlayer] = []
var _streams: Dictionary = {}
var _current := ""
var _fade_seconds := 1.5
var _fade_left := 0.0
var _active := 0
var _old := 1
var _new_target := 0.0
var _old_gain := 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	GameSettings.get_instance().apply_audio()
	for i in 2:
		var player := AudioStreamPlayer.new()
		player.bus = SFX_BUS
		player.process_mode = Node.PROCESS_MODE_ALWAYS
		add_child(player)
		_players.append(player)


## Crossfades to `bed`; an empty string fades out. Repeating is ignored.
func play(bed: String, fade_seconds := 1.5) -> void:
	if bed == _current:
		return
	if bed == "":
		stop(fade_seconds)
		return
	if not BEDS.has(bed):
		push_warning("Ambience: unknown bed " + bed)
		return
	var file_name := String(BEDS[bed][0])
	var stream := _stream(file_name)
	if stream == null:
		return
	_current = bed
	_old = _active
	_old_gain = _players[_old].volume_db if _players[_old].playing else SILENT_DB
	_active = 1 - _active
	_new_target = float(BEDS[bed][1])
	var player := _players[_active]
	player.stream = stream
	player.volume_db = SILENT_DB
	player.play()
	_fade_seconds = maxf(fade_seconds, 0.01)
	_fade_left = _fade_seconds
	if not _players[_old].playing:
		_players[_old].stop()


func stop(fade_seconds := 1.5) -> void:
	if _current == "":
		return
	_current = ""
	_old = _active
	_old_gain = _players[_old].volume_db if _players[_old].playing else SILENT_DB
	_fade_seconds = maxf(fade_seconds, 0.01)
	_fade_left = _fade_seconds


func _process(delta: float) -> void:
	if _fade_left <= 0.0:
		return
	_fade_left = maxf(_fade_left - delta, 0.0)
	var t := 1.0 - _fade_left / _fade_seconds
	if _current != "":
		_players[_active].volume_db = lerpf(SILENT_DB, _new_target, t)
	var old := _players[_old]
	if old.playing and _old != _active:
		old.volume_db = lerpf(_old_gain, SILENT_DB, t)
		if t >= 1.0:
			old.stop()


func _stream(file_name: String) -> AudioStream:
	if _streams.has(file_name):
		return _streams[file_name]
	var path := AMBIENCE_DIR + file_name + ".ogg"
	if not ResourceLoader.exists(path):
		push_warning("Ambience: missing " + path)
		return null
	var stream := load(path) as AudioStreamOggVorbis
	if stream == null:
		push_warning("Ambience: " + path + " is not an OGG stream")
		return null
	stream.loop = true
	_streams[file_name] = stream
	return stream
