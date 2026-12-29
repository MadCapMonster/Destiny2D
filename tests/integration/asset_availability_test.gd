extends Node

var count := 0

func _ready() -> void:
	if not _check_directory("res://assets"):
		get_tree().quit(1)
		return
	print("PASS: %d image assets load as scene textures" % count)
	get_tree().quit(0)

func _check_directory(path: String) -> bool:
	var directory := DirAccess.open(path)
	if directory == null:
		push_error("Cannot open asset directory: " + path)
		return false
	for file in directory.get_files():
		if file.get_extension().to_lower() != "png":
			continue
		var asset_path := path.path_join(file)
		var texture := load(asset_path) as Texture2D
		if texture == null or texture.get_width() <= 0 or texture.get_height() <= 0:
			push_error("Asset cannot be used as a texture: " + asset_path)
			return false
		count += 1
	for child in directory.get_directories():
		if not _check_directory(path.path_join(child)):
			return false
	return true
