class_name SaveGame
extends RefCounted
# Writes a Dictionary to a file and reads it back. Keeps the save before as a spare.

const FILE := "user://save.json"
const SPARE := "user://save_before.json"
const VERSION := 1


static func write(data: Dictionary) -> bool:
	var fresh := FILE + ".new"
	var file := FileAccess.open(fresh, FileAccess.WRITE)
	if file == null:
		push_warning("Cannot save: %s" % error_string(FileAccess.get_open_error()))
		return false
	file.store_string(JSON.stringify({"version": VERSION, "data": data}, "\t"))
	var result := file.get_error()
	file.close()
	if result != OK:
		return false
	# Only now, with the new file complete, touch the old one.
	if not _open(FILE).is_empty():
		DirAccess.rename_absolute(FILE, SPARE)
	return DirAccess.rename_absolute(fresh, FILE) == OK


static func read() -> Dictionary:
	var data := _open(FILE)
	return data if not data.is_empty() else _open(SPARE)


static func _open(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(path)) != OK:
		return {}
	if json.data is Dictionary and json.data.get("version") == float(VERSION) and json.data.get("data") is Dictionary:
		return json.data.data
	return {}
