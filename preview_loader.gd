extends Node
## Loads the table preview images (portrait 2:3) in the background.
##
## - Indexes all image files of the image folders once (file name without extension -> path).
## - An image belongs to a table when the file names without extension are identical:
##       Barracora (Williams 1981) v3.0.1.vpx  <->  Barracora (Williams 1981) v3.0.1.png
##   (upper/lower case is ignored)
## - Decodes the images on the WorkerThreadPool so scrolling in VR does not stutter.
## - Keeps the most recently used textures in a small LRU cache.

signal texture_ready(path: String)

# Order = priority if a table has the same picture in several formats
const IMAGE_EXTENSIONS: Array[String] = ["png", "jpg", "jpeg", "webp"]
# Preview videos: only Ogg Theora (.ogv), the format Godot plays by itself.
# Other video files are counted so the log can remind to convert them.
const VIDEO_EXTENSIONS: Array[String] = ["ogv"]
const OTHER_VIDEO_EXTENSIONS: Array[String] = ["mp4", "m4v", "mov", "mkv", "avi", "webm"]
const MAX_CACHE: int = 40
const MAX_IMAGE_HEIGHT: int = 2048

var _index: Dictionary = {}        # basename (lowercase) -> absolute path
var _video_index: Dictionary = {}  # basename (lowercase) -> absolute video path
var ignored_videos: int = 0        # mp4 & co. (not playable, need converting to .ogv)
var _cache: Dictionary = {}        # path -> Texture2D
var _lru: Array[String] = []
var _failed: Dictionary = {}       # path -> true (image could not be loaded)
var _tasks: Dictionary = {}        # path -> WorkerThreadPool task id
var _results: Dictionary = {}      # path -> Image (or null), written by the worker
var _mutex: Mutex = Mutex.new()


func build_index(folders: Array) -> int:
	_index.clear()
	_video_index.clear()
	ignored_videos = 0
	var seen: Dictionary = {}
	for folder in folders:
		var dir_path: String = str(folder).strip_edges().replace("\\", "/").trim_suffix("/")
		if dir_path.is_empty() or seen.has(dir_path.to_lower()):
			continue
		seen[dir_path.to_lower()] = true

		var dir := DirAccess.open(dir_path)
		if dir == null:
			continue
		dir.list_dir_begin()
		var file_name := dir.get_next()
		while file_name != "":
			if not dir.current_is_dir():
				var ext := file_name.get_extension().to_lower()
				if ext in VIDEO_EXTENSIONS:
					var vkey := file_name.get_basename().to_lower()
					if not _video_index.has(vkey):
						_video_index[vkey] = dir_path.path_join(file_name)
				elif ext in OTHER_VIDEO_EXTENSIONS:
					ignored_videos += 1
				var rank := IMAGE_EXTENSIONS.find(ext)
				if rank != -1:
					var key := file_name.get_basename().to_lower()
					var full_path := dir_path.path_join(file_name)
					if not _index.has(key):
						_index[key] = full_path
					else:
						# Same name in the same folder, but a "better" format -> replace.
						var old_path: String = _index[key]
						if old_path.get_base_dir() == dir_path and rank < IMAGE_EXTENSIONS.find(old_path.get_extension().to_lower()):
							_index[key] = full_path
			file_name = dir.get_next()
		dir.list_dir_end()
	return _index.size()


## Returns the video path for a .vpx file, or "" if there is no playable video.
func find_video(vpx_filename: String) -> String:
	return _video_index.get(vpx_filename.get_basename().to_lower(), "")


func video_count() -> int:
	return _video_index.size()


## Returns the image path for a .vpx file, or "" if there is no image.
func find_image(vpx_filename: String) -> String:
	return _index.get(vpx_filename.get_basename().to_lower(), "")


func get_cached(path: String) -> Texture2D:
	if _cache.has(path):
		_lru.erase(path)
		_lru.append(path)
		return _cache[path]
	return null


func is_failed(path: String) -> bool:
	return _failed.has(path)


func request(path: String) -> void:
	if path.is_empty() or _cache.has(path) or _failed.has(path) or _tasks.has(path):
		return
	_tasks[path] = WorkerThreadPool.add_task(_load_image.bind(path), false, "VPX preview")


# Runs on the worker thread
func _load_image(path: String) -> void:
	var img: Image = Image.load_from_file(path)
	if img != null and not img.is_empty():
		if img.is_compressed():
			img.decompress()
		if img.get_height() > MAX_IMAGE_HEIGHT:
			var new_w := int(round(img.get_width() * float(MAX_IMAGE_HEIGHT) / img.get_height()))
			img.resize(maxi(new_w, 1), MAX_IMAGE_HEIGHT, Image.INTERPOLATE_LANCZOS)
		# Mipmaps = clean, flicker-free picture at a distance in VR
		img.generate_mipmaps()
	else:
		img = null
	_mutex.lock()
	_results[path] = img
	_mutex.unlock()


func _process(_delta: float) -> void:
	if _tasks.is_empty():
		return

	_activity("previews: checking loaded images")
	var done: Array[String] = []
	for path in _tasks.keys():
		if WorkerThreadPool.is_task_completed(_tasks[path]):
			WorkerThreadPool.wait_for_task_completion(_tasks[path])
			done.append(path)

	for path in done:
		_tasks.erase(path)
		_mutex.lock()
		var img: Image = _results.get(path)
		_results.erase(path)
		_mutex.unlock()

		if img == null:
			_failed[path] = true
			push_warning("Preview image could not be loaded: " + path)
		else:
			_activity("previews: creating texture " + path.get_file())
			_store(path, ImageTexture.create_from_image(img))
		_activity("previews: showing " + path.get_file())
		texture_ready.emit(path)
	_activity("previews: done")


# Tells the stall watchdog in main.gd what is happening (diagnostics only).
func _activity(what: String) -> void:
	var p := get_parent()
	if p and p.has_method("wd_activity"):
		p.wd_activity(what)


func _store(path: String, tex: Texture2D) -> void:
	_cache[path] = tex
	_lru.erase(path)
	_lru.append(path)
	while _lru.size() > MAX_CACHE:
		var oldest: String = _lru.pop_front()
		_cache.erase(oldest)


func _exit_tree() -> void:
	# Finish open tasks cleanly, otherwise Godot warns on exit.
	for path in _tasks.keys():
		WorkerThreadPool.wait_for_task_completion(_tasks[path])
	_tasks.clear()
