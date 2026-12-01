class_name WorldPersistence
extends RefCounted

## What a run must remember between chunks and across a save (T-0114): killed
## enemies, taken coins, broken crates and bought merchant items.
##
## Leaf module: it does not know the generator, the scene tree or `SaveGame`, so
## the save format is decided by the facade and this class only stores ids.

var _defeated: Dictionary = {}
var _collected: Dictionary = {}
## Crates already broken, by stable id (`b:chunk_x:chunk_y:tile_x`).
var _broken: Dictionary = {}
## Merchant items already bought, keyed by `spawn_id|resource_path` (T-0104).
var _sold: Dictionary = {}


## True when that enemy was killed earlier in this run.
func is_defeated(spawn_id: String) -> bool:
	return _defeated.has(spawn_id)


## True when that coin was taken earlier in this run.
func is_collected(spawn_id: String) -> bool:
	return _collected.has(spawn_id)


## True when that crate was broken earlier in this run.
func is_broken(spawn_id: String) -> bool:
	return _broken.has(spawn_id)


func mark_defeated(spawn_id: String) -> void:
	_defeated[spawn_id] = true


func mark_collected(spawn_id: String) -> void:
	_collected[spawn_id] = true


## A broken crate stays broken for the rest of the run, like a defeated enemy.
func mark_broken(spawn_id: String) -> void:
	_broken[spawn_id] = true


## True when that merchant item was bought earlier in this run (T-0104).
func is_item_sold(spawn_id: String, item_path: String) -> bool:
	return _sold.has("%s|%s" % [spawn_id, item_path])


## Remembers a purchase: survives a chunk unload and the save.
func mark_item_sold(spawn_id: String, item_path: String) -> void:
	if spawn_id.is_empty() or item_path.is_empty():
		return
	_sold["%s|%s" % [spawn_id, item_path]] = true


## Spawn ids that must survive a save/load (killed enemies, taken coins).
## Same keys and id formats as always: old saves keep loading.
func to_dictionary() -> Dictionary:
	return {
		"defeated": PackedStringArray(_defeated.keys()),
		"collected": PackedStringArray(_collected.keys()),
		"broken": PackedStringArray(_broken.keys()),
		"sold": PackedStringArray(_sold.keys()),
	}


## Loads a saved dictionary (Continue). Unknown or missing keys are ignored.
func restore(data: Dictionary) -> void:
	for id in data.get("defeated", []):
		_defeated[String(id)] = true
	for id in data.get("collected", []):
		_collected[String(id)] = true
	for id in data.get("broken", []):
		_broken[String(id)] = true
	for id in data.get("sold", []):
		_sold[String(id)] = true
