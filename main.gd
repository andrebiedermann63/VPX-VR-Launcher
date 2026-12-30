extends Node3D

# Version shown in the footer
# The version shown bottom left comes from version.txt next to the launcher, so it can be changed
# without exporting the Godot project. This constant is only used when version.txt is missing.
const LAUNCHER_VERSION: String = "07"

const PreviewLoader = preload("res://preview_loader.gd")
const WorldSponge = preload("res://world/world_sponge.gd")
const WorldCabinets = preload("res://world/world_cabinets.gd")

var xr_interface: XRInterface

# Paths & settings from launcher_settings.ini
var vpx_exe_path: String = ""   # = variant A (kept for older code paths)
# VPX variants A-D: each table in tables.csv names one (column "VPX"); empty = A.
# Keys in launcher_settings.ini: vpx_exe_a..d, vpx_args_a..d, vpx_label_a..d
# (older files: vpx_exe / vpx_arguments = variant A). The arguments are read by relaunch.ps1.
const VPX_VARIANTS := ["A", "B", "C", "D"]
var vpx_variants := {
	"A": {"exe": "", "label": ""}, "B": {"exe": "", "label": ""},
	"C": {"exe": "", "label": ""}, "D": {"exe": "", "label": ""},
}
var table_folder_path: String = ""
var image_folder_path: String = ""   # empty = table folder
var preview_side: int = 1            # 1 = right, -1 = left, 0 = off
var preview_angle_deg: float = 25.0  # how far the preview panel is turned towards the player
var preview_scale: float = 1.0       # 1.0 = normal, 1.5 = 150 %; the inner edge (next to the list) stays in place
var window_size_setting: String = ""   # window_size in the INI: empty = Godot default, "max" or e.g. 2560x1440
var world_style: String = "sponge"   # sponge = Menger sponge, cabinets = flying cabinets, plain = simple sky
var cabinet_textures_path: String = ""   # folder with the cabinet textures for world=cabinets
var cabinet_count: int = 20
var cabinet_size: float = 3.0   # 1 = small (0.56 m long), 3 = default
var preview_media: String = "image"  # image or video: what the preview panel prefers (the other is the fallback)
var filters: Array[Dictionary] = []
var active_filter_index: int = 0
var visible_rows: int = 21          # default: 21 rows
var endless_scroll: bool = true     # default: endless scrolling
var endless_filters: bool = false   # filter list: false = stops at the first/last filter, no wrapping

# Holding Shift / Ctrl repeats the step (seconds between steps, 0 = no repeat)
var shift_repeat: float = 0.3        # Shift L/R: previous / next table
var ctrl_repeat: float = 0.5         # Ctrl L/R: previous / next letter A-Z
var repeat_delay: float = 0.5        # hold this long before the repeating starts
var shift_dir := 0                   # -1 / +1 while a Shift key is held, else 0
var shift_timer := 0.0
var ctrl_dir := 0
var ctrl_timer := 0.0
var language_file: String = "english.ini"

# Language dictionary
var tr_dict: Dictionary = {}

# Table data
var all_tables: Array[Dictionary] = []
var displayed_tables: Array[Dictionary] = []
var selected_index: int = 0
var view_details_mode: bool = true

# Hold ESC for 3 seconds to exit the launcher
var is_holding_esc: bool = false
var esc_hold_time: float = 0.0

# UI elements
var sub_viewport: SubViewport
var lbl_table_counter: Label
var lbl_mode: Label
var lbl_col_filter: Label
var h_title: Label
var h_mfg: Label
var h_year: Label
var h_star: Label

# Left column (filters)
var filter_containers: Array[PanelContainer] = []
var filter_labels: Array[Label] = []
# The filter column has room for about 16 rows. With more filters it rolls like the table
# list: the active filter stays in the middle slot (odd number so there is a middle).
const MAX_FILTER_SLOTS := 15

# Right column (tables)
var row_containers: Array[PanelContainer] = []
var row_titles: Array[Label] = []
var row_mfgs: Array[Label] = []
var row_years: Array[Label] = []
var row_stars: Array[Label] = []
var col_header_box: HBoxContainer

var esc_exit_overlay: PanelContainer
var esc_exit_label: Label
var lbl_footer_hint: Label
var lbl_version: Label
var package_version := ""      # version.txt: version shown in the launcher

# Preview image (own portrait 2:3 3D panel next to the main panel)
const PANEL_SIZE: Vector2 = Vector2(2.4, 1.35)
const PREVIEW_ASPECT: float = 2.0 / 3.0
const PREVIEW_GAP: float = 0.06
const PREVIEW_BORDER: float = 0.015
const PREVIEW_PREFETCH: int = 3          # pre-load pictures before/after the selection
const PREVIEW_BG: Color = Color(0.08, 0.09, 0.12, 1.0)
const PREVIEW_DIM: Color = Color(0.3, 0.3, 0.3, 1.0)

var preview_loader: Node
var preview_root: Node3D
var preview_size: Vector2
var preview_quad: QuadMesh
var preview_image: MeshInstance3D
var preview_material: StandardMaterial3D
var preview_placeholder: Label3D
var preview_caption_title: Label3D
var preview_caption_meta: Label3D
var preview_current_path: String = ""

# Preview videos (.ogv, looped, muted). The VideoStreamPlayer lives in a tiny SubViewport that is
# never drawn; only its texture is shown on the preview panel.
const VIDEO_START_DELAY := 0.35   # start a video only when the selection rests this long
const VIDEO_FIRST_FRAME_TIMEOUT := 4.0
var video_host: SubViewport
var video_player: VideoStreamPlayer
var video_current := ""      # path of the video that is playing / starting
var video_pending := ""      # path waiting for VIDEO_START_DELAY
var video_pending_timer := 0.0
var video_wait_time := 0.0
var video_has_frame := false
var video_failed: Dictionary = {}
var preview_tween: Tween

func _notification(what):
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		quit_launcher("window close request (Alt+F4, taskbar or Windows)")
	elif what == NOTIFICATION_CRASH:
		launcher_log("CRASH: Godot reports a crash, see godot.log for the backtrace")
	elif what == NOTIFICATION_APPLICATION_FOCUS_IN:
		focus_log("Godot: application focus IN")
		launcher_log("focus IN")
	elif what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		focus_log("Godot: application focus OUT")
		launcher_log("focus OUT")
		shift_dir = 0
		ctrl_dir = 0
		# A key released while another window has the focus never reaches us. Without this,
		# an ESC press could stay "held" and end the launcher after 3 s.
		if is_holding_esc:
			launcher_log("ESC hold cancelled (focus lost)")
		is_holding_esc = false
		esc_hold_time = 0.0


# --- launcher.log -------------------------------------------------------------
# Appends what happens at start, with OpenXR and when/why the launcher ends, so a rare
# "launcher shows up and disappears" can be traced afterwards. Kept over many runs
# (renamed to launcher.old.log at 1 MB).
var _launcher_log: FileAccess = null

var _log_mutex := Mutex.new()

func launcher_log(msg: String) -> void:
	_log_mutex.lock()   # the stall watchdog writes from its own thread
	_launcher_log_locked(msg)
	_log_mutex.unlock()

func _launcher_log_locked(msg: String) -> void:
	if _launcher_log == null:
		var path := get_base_dir().path_join("launcher.log")
		if FileAccess.file_exists(path):
			var probe := FileAccess.open(path, FileAccess.READ)
			var big := probe != null and probe.get_length() > 1024 * 1024
			if probe:
				probe.close()
			if big:
				DirAccess.rename_absolute(path, get_base_dir().path_join("launcher.old.log"))
		if FileAccess.file_exists(path):
			_launcher_log = FileAccess.open(path, FileAccess.READ_WRITE)
			if _launcher_log:
				_launcher_log.seek_end()
		else:
			_launcher_log = FileAccess.open(path, FileAccess.WRITE)
		if _launcher_log == null:
			return
	_launcher_log.store_line("%s  %7.2f s  [%d]  %s" % [Time.get_datetime_string_from_system(false, true), Time.get_ticks_msec() / 1000.0, OS.get_process_id(), msg])
	_launcher_log.flush()


# ---------------------------------------------------------------------------
# Desktop window (the mirror of the headset picture, e.g. for video recordings).
# The picture always fills the window, also when it is resized by hand. Its start size
# comes from window_size in launcher_settings.ini: "max" = maximized, "2560x1440" = that size
# in pixels, empty = Godot's default size.
# ---------------------------------------------------------------------------
func setup_desktop_window() -> void:
	var w := get_window()
	# Without stretching, the main viewport follows the window size, so the mirrored
	# headset picture is drawn at the full window size instead of the original 1152x648.
	w.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	var screen := DisplayServer.window_get_current_screen()
	var area := DisplayServer.screen_get_usable_rect(screen)
	if window_size_setting in ["max", "maximized", "maximiert"]:
		w.mode = Window.MODE_MAXIMIZED
	elif "x" in window_size_setting:
		var parts := window_size_setting.split("x")
		var want := Vector2i(int(parts[0]), int(parts[1]))
		if want.x >= 320 and want.y >= 200:
			want = want.min(area.size)
			w.size = want
			w.position = area.position + (area.size - want) / 2
	launcher_log("desktop window: setting '%s', size %s" % [window_size_setting, str(w.size)])
	w.size_changed.connect(func(): launcher_log("desktop window resized: window %s, picture %s" % [str(w.size), str(get_viewport().get_visible_rect().size)]))


func quit_launcher(reason: String) -> void:
	launcher_log("QUIT: " + reason)
	stop_stall_watchdog()
	get_tree().quit()

# ---------------------------------------------------------------------------
# Stall watchdog (diagnostics only, never acts): a small thread notices when no new frame
# has started for more than 2 s - e.g. the picture in the headset freezes - and writes to
# launcher.log how long it lasts and what the launcher did last ("frame done" = it was
# waiting inside the engine, i.e. for rendering / the OpenXR runtime). It never ends or
# restarts anything.
# ---------------------------------------------------------------------------
const STALL_MS := 2000
var _wd_thread: Thread
var _wd_mutex := Mutex.new()
var _wd_last_frame := 0
var _wd_activity := "start"
var _wd_run := true

func wd_activity(what: String) -> void:
	_wd_mutex.lock()
	_wd_activity = what
	if what == "frame start":
		_wd_last_frame = Time.get_ticks_msec()
	_wd_mutex.unlock()

func start_stall_watchdog() -> void:
	_wd_thread = Thread.new()
	_wd_thread.start(_stall_watchdog_loop)

func stop_stall_watchdog() -> void:
	_wd_mutex.lock()
	_wd_run = false
	_wd_mutex.unlock()
	if _wd_thread and _wd_thread.is_started():
		_wd_thread.wait_to_finish()
		_wd_thread = null

func _stall_watchdog_loop() -> void:
	var stalled := false
	var reported_s := 0
	var stall_activity := ""
	while true:
		OS.delay_msec(250)
		_wd_mutex.lock()
		var run := _wd_run
		var last := _wd_last_frame
		var act := _wd_activity
		_wd_mutex.unlock()
		if not run:
			return
		if last == 0:
			continue   # no frame yet (still starting)
		var gap := Time.get_ticks_msec() - last
		if gap > STALL_MS:
			if not stalled:
				stalled = true
				reported_s = 2
				stall_activity = act
				launcher_log("STALL: no new frame for %.1f s - last activity: %s" % [gap / 1000.0, act])
			elif gap >= reported_s * 2000 and reported_s < 120:
				reported_s = int(gap / 1000.0)
				launcher_log("STALL: still no new frame after %d s - last activity: %s" % [reported_s, act])
		elif stalled:
			stalled = false
			launcher_log("STALL ended: frames again (last activity during the stall: %s)" % stall_activity)

# ---------------------------------------------------------------------------
# Focus diagnostics: writes focus_debug.log next to the launcher.
# For the first 20 s the launcher also asks for the focus itself while it does not have it.
# ---------------------------------------------------------------------------
const FOCUS_WATCH_SECONDS := 20.0
var focus_watch_time := 0.0
var focus_check_timer := 0.0
var focus_last_state := -1
var focus_keys_logged := 0
var focus_file: FileAccess

func focus_log(msg: String):
	if focus_file == null:
		focus_file = FileAccess.open(get_base_dir().path_join("focus_debug.log"), FileAccess.WRITE)
		if focus_file == null:
			return
	focus_file.store_line("%8.2f s  %s" % [Time.get_ticks_msec() / 1000.0, msg])
	focus_file.flush()

func watch_focus(delta: float):
	if focus_watch_time > FOCUS_WATCH_SECONDS:
		return
	focus_watch_time += delta
	focus_check_timer -= delta
	if focus_check_timer > 0.0:
		return
	focus_check_timer = 0.5
	var focused := 1 if DisplayServer.window_is_focused() else 0
	if focused != focus_last_state:
		focus_log("window focused: %s" % ("yes" if focused == 1 else "NO"))
		focus_last_state = focused
	if focused == 0:
		DisplayServer.window_move_to_foreground()
	if focus_watch_time > FOCUS_WATCH_SECONDS:
		focus_log("watch ended")

const ESC_IGNORE_MS := 2500   # ESC presses this soon after the start are ignored

func _ready():
	get_tree().set_auto_accept_quit(false)
	launcher_log("---- launcher start, args: " + " ".join(OS.get_cmdline_args()))
	start_stall_watchdog()
	# Finer markers for the stall watchdog: when Godot starts and finishes drawing the frame.
	# A stall with "drawn" = waiting between frames (OpenXR runtime / headset),
	# "drawing" = stuck in rendering (GPU / driver).
	RenderingServer.frame_pre_draw.connect(wd_activity.bind("drawing the frame (GPU / driver)"))
	RenderingServer.frame_post_draw.connect(wd_activity.bind("frame drawn, waiting for the next one (OpenXR runtime / headset)"))

	# 1. Load settings, language & data
	load_ini()
	load_language(language_file)
	load_csv()
	load_last_state()
	read_package_version()
	launcher_log("version " + version_text() + ", " + str(all_tables.size()) + " tables, world " + world_style)
	init_preview_loader()

	setup_desktop_window()

	# 2. Keep the window on top
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_ALWAYS_ON_TOP, true)
	# Ask for keyboard focus ourselves too (relaunch.ps1 also forces it from outside)
	DisplayServer.window_move_to_foreground()
	focus_log("launcher started")
	DisplayServer.window_move_to_foreground()

	# 3. Robust OpenXR start with 6 attempts
	init_openxr_robust()

	# 4. 3D panel size (16:9)
	if has_node("MeshInstance3D/Label3D"):
		$MeshInstance3D/Label3D.visible = false
	var mesh_inst: MeshInstance3D = $MeshInstance3D
	if mesh_inst and mesh_inst.mesh is QuadMesh:
		mesh_inst.mesh.size = PANEL_SIZE

	# 5. Build the arcade UI in the SubViewport
	build_arcade_ui()

	# 6. Show the SubViewport on the 3D panel
	var mat = StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_texture = sub_viewport.get_texture()
	mesh_inst.material_override = mat

	# 7. Preview panel next to the main panel
	build_preview_panel(mesh_inst)

	# 7b. The world around the panels
	build_world()

	# 8. Render the menu
	apply_filter()
	update_display()

func t(key: String, fallback: String) -> String:
	return tr_dict.get(key.to_lower(), fallback)

func load_language(file_name: String):
	tr_dict.clear()
	var lang_path = get_base_dir().path_join(file_name)
	if not FileAccess.file_exists(lang_path) and FileAccess.file_exists("res://" + file_name):
		lang_path = "res://" + file_name

	var file = FileAccess.open(lang_path, FileAccess.READ)
	if not file:
		return

	while not file.eof_reached():
		var line = file.get_line().replace("\ufeff", "").strip_edges()
		if line.is_empty() or line.begins_with(";") or line.begins_with("#") or line.begins_with("["):
			continue
		if "=" in line:
			var parts = line.split("=", true, 1)
			var key = parts[0].strip_edges().to_lower()
			var val = parts[1].strip_edges()
			if (val.begins_with('"') and val.ends_with('"')) or (val.begins_with("'") and val.ends_with("'")):
				val = val.substr(1, val.length() - 2).strip_edges()
			val = val.replace("\\n", "\n")
			tr_dict[key] = val
	file.close()

func init_openxr_robust():
	xr_interface = XRServer.find_interface("OpenXR")
	if not xr_interface:
		print("No OpenXR interface found.")
		launcher_log("OpenXR: no interface found")
		setup_desktop_camera()
		return

	# what the VR runtime does with our session (e.g. a runtime that ends it right away)
	for sig in ["session_begun", "session_visible", "session_focussed", "session_stopping", "session_loss_pending", "instance_exiting"]:
		if xr_interface.has_signal(sig):
			xr_interface.connect(sig, launcher_log.bind("OpenXR: " + sig))

	for attempt in range(6):
		if not xr_interface.is_initialized():
			xr_interface.initialize()
		if xr_interface.is_initialized():
			DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
			get_viewport().use_xr = true
			print("OpenXR active (attempt ", attempt + 1, ").")
			launcher_log("OpenXR: initialized (attempt %d)" % (attempt + 1))
			return
		launcher_log("OpenXR: attempt %d failed" % (attempt + 1))
		OS.delay_msec(250)

	print("WARNING: OpenXR could not be initialized.")
	launcher_log("OpenXR: could NOT be initialized, desktop view")
	setup_desktop_camera()

# Without a headset (e.g. testing in the editor): place the camera so both panels are visible
func setup_desktop_camera():
	var cam = get_node_or_null("XROrigin3D/XRCamera3D")
	if cam:
		cam.position = Vector3(0, 1.4, 1.3)

func build_arcade_ui():
	sub_viewport = SubViewport.new()
	sub_viewport.size = Vector2i(1920, 1080)
	sub_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(sub_viewport)

	var bg = ColorRect.new()
	bg.size = Vector2(1920, 1080)
	bg.color = Color(0.08, 0.09, 0.12, 1.0)
	sub_viewport.add_child(bg)

	var root_margin = MarginContainer.new()
	root_margin.size = Vector2(1920, 1080)
	root_margin.add_theme_constant_override("margin_left", 50)
	root_margin.add_theme_constant_override("margin_right", 50)
	root_margin.add_theme_constant_override("margin_top", 35)
	root_margin.add_theme_constant_override("margin_bottom", 35)
	sub_viewport.add_child(root_margin)

	var main_vbox = VBoxContainer.new()
	main_vbox.add_theme_constant_override("separation", 10)
	root_margin.add_child(main_vbox)

	# Header
	var top_bar = HBoxContainer.new()
	main_vbox.add_child(top_bar)

	lbl_table_counter = Label.new()
	lbl_table_counter.text = "TABLES: 0 / 0"
	lbl_table_counter.add_theme_font_size_override("font_size", 30)
	lbl_table_counter.add_theme_color_override("font_color", Color(0.2, 0.8, 1.0))
	top_bar.add_child(lbl_table_counter)

	var spacer = Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_bar.add_child(spacer)

	lbl_mode = Label.new()
	lbl_mode.text = "VIEW: Details"
	lbl_mode.add_theme_font_size_override("font_size", 30)
	lbl_mode.add_theme_color_override("font_color", Color(1.0, 0.8, 0.2))
	top_bar.add_child(lbl_mode)

	# Columns side by side
	var columns_hbox = HBoxContainer.new()
	columns_hbox.add_theme_constant_override("separation", 105)   # wide gap: filters and tables visibly apart
	main_vbox.add_child(columns_hbox)

	# Left column (filters)
	var filter_column = VBoxContainer.new()
	filter_column.custom_minimum_size = Vector2(380, 0)
	filter_column.add_theme_constant_override("separation", 8)
	columns_hbox.add_child(filter_column)

	lbl_col_filter = Label.new()
	lbl_col_filter.text = t("col_filter_header", "FILTERS / CATEGORIES")
	lbl_col_filter.add_theme_font_size_override("font_size", 22)
	lbl_col_filter.add_theme_color_override("font_color", Color(0.5, 0.8, 0.6))
	filter_column.add_child(lbl_col_filter)

	filter_containers.clear()
	filter_labels.clear()

	for f_slot in range(mini(filters.size(), MAX_FILTER_SLOTS)):
		var f_panel = PanelContainer.new()
		f_panel.custom_minimum_size = Vector2(0, 52)

		var f_lbl = Label.new()
		f_lbl.text = ""   # set in update_display (the slots roll when there are many filters)
		f_lbl.clip_text = true
		f_lbl.add_theme_font_size_override("font_size", 22)
		f_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		f_panel.add_child(f_lbl)

		filter_column.add_child(f_panel)
		filter_containers.append(f_panel)
		filter_labels.append(f_lbl)

	# Right column (tables)
	var table_column = VBoxContainer.new()
	table_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	table_column.add_theme_constant_override("separation", 6)
	columns_hbox.add_child(table_column)

	col_header_box = HBoxContainer.new()
	table_column.add_child(col_header_box)

	# Column headers look like the filter column header (size 22, light green)
	var header_font_size = 22
	var header_color = Color(0.5, 0.8, 0.6)

	h_title = Label.new()
	h_title.text = t("col_table_name", "  PINBALL TABLE NAME")
	h_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h_title.size_flags_stretch_ratio = 5.2
	h_title.add_theme_font_size_override("font_size", header_font_size)
	h_title.add_theme_color_override("font_color", header_color)
	col_header_box.add_child(h_title)

	h_mfg = Label.new()
	h_mfg.text = t("col_manufacturer", "MANUFACTURER")
	h_mfg.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h_mfg.size_flags_stretch_ratio = 2.0
	h_mfg.add_theme_font_size_override("font_size", header_font_size)
	h_mfg.add_theme_color_override("font_color", header_color)
	col_header_box.add_child(h_mfg)

	h_year = Label.new()
	h_year.text = t("col_year", "YEAR")
	h_year.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h_year.size_flags_stretch_ratio = 1.2
	h_year.add_theme_font_size_override("font_size", header_font_size)
	h_year.add_theme_color_override("font_color", header_color)
	col_header_box.add_child(h_year)

	h_star = Label.new()
	h_star.text = t("col_favorite", "FAVORITE")
	h_star.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h_star.size_flags_stretch_ratio = 1.4
	h_star.add_theme_font_size_override("font_size", header_font_size)
	h_star.add_theme_color_override("font_color", header_color)
	col_header_box.add_child(h_star)

	var list_sep = 2 if visible_rows >= 17 else (4 if visible_rows >= 11 else 6)
	var list_vbox = VBoxContainer.new()
	list_vbox.add_theme_constant_override("separation", list_sep)
	table_column.add_child(list_vbox)

	var total_spacing = (visible_rows - 1) * list_sep
	var row_height = int((856.0 - total_spacing) / visible_rows)   # 856: room for the size-22 header
	var font_title = clampi(int(row_height * 0.58), 16, 32)
	var font_details = clampi(int(row_height * 0.52), 15, 28)

	row_containers.clear()
	row_titles.clear()
	row_mfgs.clear()
	row_years.clear()
	row_stars.clear()

	for i in range(visible_rows):
		var p_cont = PanelContainer.new()
		p_cont.custom_minimum_size = Vector2(0, row_height)

		var hbox = HBoxContainer.new()
		p_cont.add_child(hbox)

		var l_title = Label.new()
		l_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		l_title.size_flags_stretch_ratio = 5.2
		l_title.add_theme_font_size_override("font_size", font_title)
		hbox.add_child(l_title)

		var l_mfg = Label.new()
		l_mfg.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		l_mfg.size_flags_stretch_ratio = 2.0
		l_mfg.add_theme_font_size_override("font_size", font_details)
		hbox.add_child(l_mfg)

		var l_year = Label.new()
		l_year.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		l_year.size_flags_stretch_ratio = 1.2
		l_year.add_theme_font_size_override("font_size", font_details)
		hbox.add_child(l_year)

		var l_stars = Label.new()
		l_stars.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		l_stars.size_flags_stretch_ratio = 1.4
		l_stars.add_theme_font_size_override("font_size", font_title)
		hbox.add_child(l_stars)

		list_vbox.add_child(p_cont)

		row_containers.append(p_cont)
		row_titles.append(l_title)
		row_mfgs.append(l_mfg)
		row_years.append(l_year)
		row_stars.append(l_stars)

	# Footer area
	var footer_spacer = Control.new()
	footer_spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	main_vbox.add_child(footer_spacer)

	# Footer: version left, help centered
	var footer_container = Control.new()
	footer_container.custom_minimum_size = Vector2(1820, 35)
	main_vbox.add_child(footer_container)

	lbl_version = Label.new()
	lbl_version.text = version_text()
	lbl_version.add_theme_font_size_override("font_size", 18)
	lbl_version.add_theme_color_override("font_color", Color(0.4, 0.45, 0.55))
	lbl_version.position = Vector2(0, 5)
	footer_container.add_child(lbl_version)

	lbl_footer_hint = Label.new()
	lbl_footer_hint.text = t("footer_hint", "[Numpad 8/2] Filter  |  [Numpad 4/6] Stars -/+  |  [Shift L/R] Scroll Table  |  [Ctrl L/R] A-Z  |  [5] View  |  [Up Arrow] START  |  [Hold ESC 3s / Q] Exit")
	lbl_footer_hint.add_theme_font_size_override("font_size", 21)
	lbl_footer_hint.add_theme_color_override("font_color", Color(0.7, 0.75, 0.85))
	lbl_footer_hint.size = Vector2(1820, 35)
	lbl_footer_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	footer_container.add_child(lbl_footer_hint)

	# Overlay for the ESC countdown
	esc_exit_overlay = PanelContainer.new()
	esc_exit_overlay.size = Vector2(900, 240)
	esc_exit_overlay.position = Vector2(510, 420)
	var style_esc = StyleBoxFlat.new()
	style_esc.bg_color = Color(0.12, 0.02, 0.02, 0.95)
	style_esc.border_width_left = 4
	style_esc.border_width_top = 4
	style_esc.border_width_right = 4
	style_esc.border_width_bottom = 4
	style_esc.border_color = Color(1.0, 0.25, 0.25)
	style_esc.corner_radius_top_left = 16
	style_esc.corner_radius_top_right = 16
	style_esc.corner_radius_bottom_left = 16
	style_esc.corner_radius_bottom_right = 16
	esc_exit_overlay.add_theme_stylebox_override("panel", style_esc)

	esc_exit_label = Label.new()
	esc_exit_label.add_theme_font_size_override("font_size", 32)
	esc_exit_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	esc_exit_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	esc_exit_overlay.add_child(esc_exit_label)
	esc_exit_overlay.visible = false
	sub_viewport.add_child(esc_exit_overlay)

# ---------------------------------------------------------------------------
# Preview images
# ---------------------------------------------------------------------------

func resolve_path(p: String) -> String:
	p = p.strip_edges().replace("\\", "/")
	if p.is_empty():
		return ""
	if p.is_absolute_path():
		return p
	return get_base_dir().path_join(p)

func init_preview_loader():
	if preview_side == 0:
		return
	preview_loader = PreviewLoader.new()
	preview_loader.name = "PreviewLoader"
	add_child(preview_loader)
	preview_loader.texture_ready.connect(_on_preview_texture_ready)

	# Search order: image folder from the INI -> table folder -> "previews" next to the launcher
	var folders: Array = []
	if not image_folder_path.is_empty():
		folders.append(resolve_path(image_folder_path))
	folders.append(resolve_path(table_folder_path))
	# Tables in their own sub folder (VPX 10.9 layout): pictures next to the .vpx are found there
	var seen_sub := {}
	for t_item in all_tables:
		if t_item["valid"] and not t_item["folder"].is_empty() and not seen_sub.has(t_item["folder"].to_lower()):
			seen_sub[t_item["folder"].to_lower()] = true
			folders.append(resolve_path(table_folder_path).path_join(t_item["folder"]))
	folders.append(get_base_dir().path_join("previews"))
	var count: int = preview_loader.build_index(folders)
	print("Preview images found: ", count)
	print("Preview videos found (.ogv): ", preview_loader.video_count())
	if preview_loader.ignored_videos > 0:
		push_warning("%d other video files (e.g. .mp4) ignored: the launcher plays only .ogv, please convert them" % preview_loader.ignored_videos)
	print("Preview prefers: ", preview_media)

	write_missing_previews_list()

# Writes missing_previews.txt with all tables that have no picture
func write_missing_previews_list():
	var missing: PackedStringArray = []
	for t_item in all_tables:
		if not t_item["valid"]:
			continue
		if preview_loader.find_image(t_item["file"]).is_empty() and preview_loader.find_video(t_item["file"]).is_empty():
			missing.append(t_item["file"].get_basename())

	var path = get_base_dir().path_join("missing_previews.txt")
	if missing.is_empty():
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)
		return

	missing.sort()
	var f = FileAccess.open(path, FileAccess.WRITE)
	if f:
		f.store_line("; Tables without a preview image or video (%d). Name = table file name + .png/.jpg or .ogv" % missing.size())
		for n in missing:
			f.store_line(n)
		f.close()
	print("Tables without a preview image or video: ", missing.size(), " (see missing_previews.txt)")

func make_unshaded_material(color: Color) -> StandardMaterial3D:
	var m = StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = color
	return m

func make_label3d(font_size: int, color: Color, width_m: float) -> Label3D:
	var l = Label3D.new()
	l.pixel_size = 0.0018
	l.font_size = font_size
	l.outline_size = 0
	l.modulate = color
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.width = width_m / l.pixel_size
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.double_sided = false
	return l

# Captions under the preview (title, and manufacturer · year · stars): one line each, normal
# font size, up to 3x the preview width (there is room below the panels). A second line used
# to overlap the line below. Only names longer than that are shortened with "…".
const CAPTION_WIDTH_FACTOR := 3.0

func set_caption_text(l: Label3D, text: String):
	var font: Font = l.font if l.font else ThemeDB.fallback_font
	var max_px := preview_size.x * CAPTION_WIDTH_FACTOR / l.pixel_size
	var t := text
	if font.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, l.font_size).x > max_px:
		while t.length() > 1 and font.get_string_size(t + "…", HORIZONTAL_ALIGNMENT_LEFT, -1, l.font_size).x > max_px:
			t = t.substr(0, t.length() - 1)
		t = t.strip_edges() + "…"
	l.text = t

func build_preview_panel(main_panel: MeshInstance3D):
	if preview_side == 0 or preview_loader == null:
		return

	var base_size = Vector2(PANEL_SIZE.y * PREVIEW_ASPECT, PANEL_SIZE.y)   # 0.9 x 1.35 m at 100 %
	preview_size = base_size * preview_scale
	var angle = deg_to_rad(clampf(preview_angle_deg, 0.0, 60.0))

	# Center the whole setup (main panel + preview) in front of the player.
	# Uses the 100 % size on purpose: with a larger preview the main panel and the inner edge of the
	# preview stay where they are, the preview only grows outwards (and up/down around its middle).
	var extent = (PREVIEW_GAP + base_size.x) * cos(angle)
	main_panel.position.x -= preview_side * extent * 0.5

	# Pivot at the outer edge of the main panel; the preview folds towards the player
	preview_root = Node3D.new()
	preview_root.name = "PreviewPanel"
	add_child(preview_root)
	preview_root.transform = Transform3D(main_panel.transform.basis.orthonormalized(), main_panel.transform.origin)
	preview_root.translate_object_local(Vector3(preview_side * PANEL_SIZE.x * 0.5, 0, 0))
	preview_root.rotate_object_local(Vector3.UP, -preview_side * angle)

	var holder = Node3D.new()
	holder.position = Vector3(preview_side * (PREVIEW_GAP + preview_size.x * 0.5), 0, 0)
	preview_root.add_child(holder)

	# Frame: almost black (a red frame distracted from the table picture)
	var frame = MeshInstance3D.new()
	var frame_quad = QuadMesh.new()
	frame_quad.size = preview_size + Vector2.ONE * PREVIEW_BORDER * 2.0
	frame.mesh = frame_quad
	frame.material_override = make_unshaded_material(Color(0.03, 0.035, 0.045))   # almost black
	frame.position.z = -0.006
	holder.add_child(frame)

	# Background (visible when there is no picture or the aspect ratio differs)
	var bg = MeshInstance3D.new()
	var bg_quad = QuadMesh.new()
	bg_quad.size = preview_size
	bg.mesh = bg_quad
	bg.material_override = make_unshaded_material(PREVIEW_BG)
	bg.position.z = -0.003
	holder.add_child(bg)

	# The picture itself
	preview_image = MeshInstance3D.new()
	preview_quad = QuadMesh.new()
	preview_quad.size = preview_size
	preview_image.mesh = preview_quad
	preview_material = make_unshaded_material(Color.WHITE)
	preview_material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	preview_image.material_override = preview_material
	preview_image.visible = false
	holder.add_child(preview_image)

	# Placeholder text when there is no picture
	preview_placeholder = make_label3d(44, Color(0.75, 0.8, 0.9), preview_size.x * 0.85)
	preview_placeholder.position.z = 0.004
	holder.add_child(preview_placeholder)

	# Caption below the picture
	preview_caption_title = make_label3d(46, Color.WHITE, preview_size.x + 0.2)
	preview_caption_title.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	preview_caption_title.autowrap_mode = TextServer.AUTOWRAP_OFF   # one line, see set_caption_text()
	preview_caption_title.position = Vector3(0, -preview_size.y * 0.5 - 0.04, 0)
	holder.add_child(preview_caption_title)

	preview_caption_meta = make_label3d(38, Color(1.0, 0.9, 0.4), preview_size.x + 0.2)
	preview_caption_meta.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	preview_caption_meta.autowrap_mode = TextServer.AUTOWRAP_OFF    # one line, see set_caption_text()
	preview_caption_meta.position = Vector3(0, -preview_size.y * 0.5 - 0.14, 0)
	holder.add_child(preview_caption_meta)

	# Video player for preview videos (never drawn itself, its texture goes on the panel)
	video_host = SubViewport.new()
	video_host.name = "VideoHost"
	video_host.size = Vector2i(2, 2)
	video_host.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(video_host)
	video_player = VideoStreamPlayer.new()
	video_player.loop = true
	video_player.volume_db = -80.0   # muted
	video_player.expand = false
	video_host.add_child(video_player)

func update_preview():
	if preview_root == null:
		return

	if displayed_tables.is_empty():
		preview_current_path = ""
		preview_caption_title.text = ""
		preview_caption_meta.text = ""
		stop_video()
		set_preview_texture(null, "")
		return

	var t_row = displayed_tables[selected_index]
	set_caption_text(preview_caption_title, t_row["title"])
	var meta_text = t_row["manufacturer"]
	if t_row["year"] > 0:
		meta_text += "  ·  " + str(t_row["year"])
	if t_row["stars"] > 0:
		meta_text += "  ·  " + "★".repeat(t_row["stars"])
	# which VPX the table starts with, e.g. "VPX C · 10.9"
	if not table_start_file(t_row).is_empty():
		meta_text += "  ·  " + t("start_file_caption", "Start file .bat")
	else:
		var vk := table_variant(t_row)
		var vlabel: String = vpx_variants[vk]["label"] if vpx_variants.has(vk) else ""
		meta_text += "  ·  VPX " + vk + (" · " + vlabel if not vlabel.is_empty() else "")
	set_caption_text(preview_caption_meta, meta_text)

	var path = preview_loader.find_image(t_row["file"])
	preview_current_path = path
	var no_image_text = t("preview_no_image", "NO PREVIEW IMAGE\n\n{title}").replace("{title}", t_row["title"])

	# Image or video? The chosen kind first, the other one as fallback.
	var image_ok: bool = not path.is_empty() and not preview_loader.is_failed(path)
	var vid_path: String = preview_loader.find_video(t_row["file"])
	var video_ok: bool = not vid_path.is_empty() and not video_failed.has(vid_path) and video_player != null
	var use_video: bool = video_ok and (preview_media == "video" or not image_ok)

	if use_video:
		if vid_path == video_current and video_has_frame:
			prefetch_previews()
			return   # this video is already on the panel
		request_video(vid_path)
		# Until the first video frame the panel stays dark (no picture flashing up first).
		# The picture is only used if the table has no video or the video fails.
		if preview_tween:
			preview_tween.kill()
		preview_image.visible = false
		preview_placeholder.visible = false
		prefetch_previews()
		return
	else:
		stop_video()

	if not image_ok:
		set_preview_texture(null, no_image_text)
	else:
		var tex: Texture2D = preview_loader.get_cached(path)
		if tex:
			set_preview_texture(tex, "")
		else:
			# Still loading: keep the old picture dimmed until the new one is ready
			preview_loader.request(path)
			if preview_tween:
				preview_tween.kill()
			preview_material.albedo_color = PREVIEW_DIM
			preview_placeholder.visible = false

	prefetch_previews()

func set_preview_texture(tex: Texture2D, placeholder_text: String):
	if preview_tween:
		preview_tween.kill()

	if tex == null:
		preview_material.albedo_texture = null
		preview_image.visible = false
		preview_placeholder.text = placeholder_text
		preview_placeholder.visible = true
		return

	preview_placeholder.visible = false

	# Fit the picture into the 2:3 area (in case it is not exactly 2:3)
	var tex_aspect = float(tex.get_width()) / maxf(1.0, float(tex.get_height()))
	if tex_aspect > PREVIEW_ASPECT:
		preview_quad.size = Vector2(preview_size.x, preview_size.x / tex_aspect)
	else:
		preview_quad.size = Vector2(preview_size.y * tex_aspect, preview_size.y)

	var is_new = preview_material.albedo_texture != tex or not preview_image.visible
	preview_material.albedo_texture = tex
	preview_image.visible = true

	if is_new:
		# Short fade-in when the picture changes
		preview_material.albedo_color = PREVIEW_DIM
		preview_tween = create_tween()
		preview_tween.tween_property(preview_material, "albedo_color", Color.WHITE, 0.15)
	else:
		preview_material.albedo_color = Color.WHITE

func request_video(path: String):
	if path == video_current or path == video_pending:
		return
	stop_video()
	video_pending = path
	video_pending_timer = VIDEO_START_DELAY

func stop_video():
	video_pending = ""
	video_has_frame = false
	if video_current != "":
		video_current = ""
		if video_player:
			video_player.stop()
			video_player.stream = null

func make_video_stream(path: String) -> VideoStream:
	if path.get_extension().to_lower() != "ogv":
		return null
	var theora := VideoStreamTheora.new()
	theora.file = path
	return theora

func start_video(path: String):
	var stream := make_video_stream(path)
	if stream == null:
		push_warning("Video cannot be played: " + path)
		video_failed[path] = true
		update_preview()
		return
	video_player.stream = stream
	video_player.play()
	video_current = path
	video_has_frame = false
	video_wait_time = 0.0

# called every frame from _process
func process_video(delta: float):
	if video_player == null:
		return
	if video_pending != "":
		video_pending_timer -= delta
		if video_pending_timer <= 0.0:
			var p = video_pending
			video_pending = ""
			start_video(p)
		return
	if video_current != "" and not video_has_frame:
		video_wait_time += delta
		var tex := video_player.get_video_texture()
		if tex and tex.get_width() > 0 and tex.get_height() > 0:
			video_has_frame = true
			set_preview_texture(tex, "")
		elif video_wait_time > VIDEO_FIRST_FRAME_TIMEOUT:
			push_warning("Video shows no picture, using the still image instead: " + video_current)
			video_failed[video_current] = true
			stop_video()
			update_preview()

func prefetch_previews():
	var total = displayed_tables.size()
	if total <= 1:
		return
	var wraps = endless_scroll and total >= visible_rows
	for d in range(1, PREVIEW_PREFETCH + 1):
		for dir in [1, -1]:
			var idx = selected_index + d * dir
			if wraps:
				idx = posmod(idx, total)
			elif idx < 0 or idx >= total:
				continue
			preview_loader.request(preview_loader.find_image(displayed_tables[idx]["file"]))

func _on_preview_texture_ready(path: String):
	if path == preview_current_path:
		update_preview()

# ---------------------------------------------------------------------------
# World
# ---------------------------------------------------------------------------

func build_world():
	print("World setting: ", world_style)
	var world
	if world_style == "cabinets":
		world = WorldCabinets.new()
		world.texture_folder = resolve_path(cabinet_textures_path) if not cabinet_textures_path.is_empty() else ""
		world.cabinet_count = cabinet_count
		world.cabinet_size = cabinet_size
	elif world_style == "sponge":
		world = WorldSponge.new()
	else:
		return   # plain: keep the simple sky from the scene
	world.name = "World"
	add_child(world)
	# On failure the world node stays: it shows a red message in the room
	world.build(get_node_or_null("WorldEnvironment"), get_node_or_null("DirectionalLight3D"))

# ---------------------------------------------------------------------------
# Version: from version.txt (line "version=06"), LAUNCHER_VERSION only as fallback
# ---------------------------------------------------------------------------
func read_package_version():
	var path = get_base_dir().path_join("version.txt")
	if not FileAccess.file_exists(path):
		return
	var f = FileAccess.open(path, FileAccess.READ)
	while f and not f.eof_reached():
		var line = f.get_line().replace("\ufeff", "").strip_edges()
		if line.begins_with("version="):
			package_version = line.substr(8).strip_edges()
	print("Version (version.txt): ", package_version)

func version_text() -> String:
	return "Version " + (package_version if package_version != "" else LAUNCHER_VERSION)

func get_base_dir() -> String:
	if OS.has_feature("editor"):
		return ProjectSettings.globalize_path("res://")
	return OS.get_executable_path().get_base_dir()

func load_ini():
	var ini_path = get_base_dir().path_join("launcher_settings.ini")
	if not FileAccess.file_exists(ini_path) and FileAccess.file_exists("res://launcher_settings.ini"):
		ini_path = "res://launcher_settings.ini"

	var file = FileAccess.open(ini_path, FileAccess.READ)
	if not file:
		return

	var current_section = ""
	filters.clear()

	while not file.eof_reached():
		var line = file.get_line().replace("\ufeff", "").strip_edges()
		if line.is_empty() or line.begins_with(";") or line.begins_with("#"):
			continue
		if line.begins_with("[") and line.ends_with("]"):
			current_section = line.substr(1, line.length() - 2).strip_edges().to_lower()
			continue
		if not "=" in line:
			continue

		var parts = line.split("=", true, 1)
		var key = parts[0].strip_edges().to_lower()
		var val = parts[1].strip_edges()
		if (val.begins_with('"') and val.ends_with('"')) or (val.begins_with("'") and val.ends_with("'")):
			val = val.substr(1, val.length() - 2).strip_edges()

		# [Filters] (older files: [Filter])
		if current_section == "filters" or current_section == "filter":
			var fparts = val.split("|")
			if fparts.size() >= 5:
				filters.append({
					"name": fparts[0].strip_edges(),
					"stars": fparts[1].strip_edges(),
					"manufacturer": fparts[2].strip_edges(),
					"year_from": int(fparts[3].strip_edges()),
					"year_to": int(fparts[4].strip_edges())
				})
			continue

		# [Paths] and [Settings]. The key decides, not the section.
		# The German names of older files (sprache, bilder_ordner, ...) are still understood.
		match key:
			"vpx_exe", "vpx_exe_a":
				vpx_exe_path = val
				vpx_variants["A"]["exe"] = val
			"vpx_exe_b", "vpx_exe_c", "vpx_exe_d":
				vpx_variants[key.right(1).to_upper()]["exe"] = val
			"vpx_label_a", "vpx_label_b", "vpx_label_c", "vpx_label_d":
				vpx_variants[key.right(1).to_upper()]["label"] = val
			"table_folder":
				table_folder_path = val
			"image_folder", "preview_folder", "bilder_ordner":
				image_folder_path = val
			"language", "lang", "sprache":
				language_file = val
			"visible_rows", "sichtbare_tische":
				visible_rows = int(val)
			"endless_filters":
				endless_filters = val.to_lower() in ["true", "1", "yes", "ja"]
			"shift_repeat":
				shift_repeat = maxf(0.0, float(val.replace(",", ".")))
			"ctrl_repeat":
				ctrl_repeat = maxf(0.0, float(val.replace(",", ".")))
			"repeat_delay":
				repeat_delay = maxf(0.0, float(val.replace(",", ".")))
			"endless_scroll", "endlos_rollen":
				endless_scroll = val.to_lower() in ["true", "1", "yes", "ja"]
			"preview", "vorschau":
				var v = val.to_lower()
				if v in ["left", "links"]:
					preview_side = -1
				elif v in ["off", "none", "false", "0", "no", "aus", "nein"]:
					preview_side = 0
				else:
					preview_side = 1
			"preview_angle", "vorschau_winkel":
				preview_angle_deg = float(val)
			"preview_scale":
				var ps = float(val.replace(",", "."))
				if ps > 5.0:
					ps /= 100.0   # also accept 150 for 150 %
				preview_scale = clampf(ps, 0.5, 2.0) if ps > 0.0 else 1.0
			"world":
				world_style = val.to_lower()
			"window_size", "fenster_groesse":
				window_size_setting = val.to_lower().replace(" ", "")
			"cabinet_textures":
				cabinet_textures_path = val
			"cabinet_count":
				cabinet_count = clampi(int(val), 1, 28)
			"cabinet_size":
				cabinet_size = clampf(float(val.replace(",", ".")), 0.5, 5.0)
			"preview_media":
				var pm = val.to_lower()
				preview_media = "video" if pm in ["video", "videos", "movie"] else "image"
	file.close()

	visible_rows = clampi(visible_rows, 3, 21)
	if visible_rows % 2 == 0:
		visible_rows += 1
		if visible_rows > 21:
			visible_rows = 19

	if filters.is_empty():
		filters.append({"name": t("default_filter_name", "All Tables"), "stars": "all", "manufacturer": "all", "year_from": 0, "year_to": 9999})

# ---------------------------------------------------------------------------
# tables.csv: read in any encoding Excel produces, write back in the same one
# ---------------------------------------------------------------------------
# Excel saves "CSV (Trennzeichen-getrennt)" as Windows-1252 (ANSI), "CSV UTF-8" as UTF-8 with BOM.
# Reading ANSI as UTF-8 breaks names with characters like – ü é, so the file is checked first.

var csv_encoding := "utf8"   # utf8 | utf8bom | cp1252 (the one the file had when it was read)

# Windows-1252 code points for the bytes 0x80..0x9F (the rest equals Latin-1)
const CP1252_80_9F := [0x20AC, 0x81, 0x201A, 0x0192, 0x201E, 0x2026, 0x2020, 0x2021,
	0x02C6, 0x2030, 0x0160, 0x2039, 0x0152, 0x8D, 0x017D, 0x8F,
	0x90, 0x2018, 0x2019, 0x201C, 0x201D, 0x2022, 0x2013, 0x2014,
	0x02DC, 0x2122, 0x0161, 0x203A, 0x0153, 0x9D, 0x017E, 0x0178]

func _is_valid_utf8(b: PackedByteArray, start: int) -> bool:
	var i := start
	var n := b.size()
	while i < n:
		var c := b[i]
		var extra := 0
		if c < 0x80:
			i += 1
			continue
		elif c >= 0xC2 and c <= 0xDF:
			extra = 1
		elif c >= 0xE0 and c <= 0xEF:
			extra = 2
		elif c >= 0xF0 and c <= 0xF4:
			extra = 3
		else:
			return false
		if i + extra >= n:
			return false
		for k in range(1, extra + 1):
			if (b[i + k] & 0xC0) != 0x80:
				return false
		i += extra + 1
	return true

func _append_utf8(out: PackedByteArray, cp: int):
	if cp < 0x80:
		out.append(cp)
	elif cp < 0x800:
		out.append(0xC0 | (cp >> 6))
		out.append(0x80 | (cp & 0x3F))
	else:
		out.append(0xE0 | (cp >> 12))
		out.append(0x80 | ((cp >> 6) & 0x3F))
		out.append(0x80 | (cp & 0x3F))

func read_text_auto(path: String) -> Dictionary:
	var b := FileAccess.get_file_as_bytes(path)
	if b.size() >= 3 and b[0] == 0xEF and b[1] == 0xBB and b[2] == 0xBF:
		return {"text": b.slice(3).get_string_from_utf8(), "encoding": "utf8bom"}
	if _is_valid_utf8(b, 0):
		return {"text": b.get_string_from_utf8(), "encoding": "utf8"}
	# Windows-1252 -> convert byte by byte to UTF-8, then decode
	var u := PackedByteArray()
	for c in b:
		if c < 0x80:
			u.append(c)
		elif c < 0xA0:
			_append_utf8(u, CP1252_80_9F[c - 0x80])
		else:
			_append_utf8(u, c)
	return {"text": u.get_string_from_utf8(), "encoding": "cp1252"}

func encode_text(text: String, encoding: String) -> PackedByteArray:
	if encoding == "cp1252":
		var out := PackedByteArray()
		for ch in text:
			var cp := ch.unicode_at(0)
			if cp < 0x80 or (cp >= 0xA0 and cp <= 0xFF):
				out.append(cp)
			else:
				var idx := CP1252_80_9F.find(cp)
				out.append(0x80 + idx if idx >= 0 else 0x3F)   # "?" if ANSI has no such character
		return out
	var bytes := text.to_utf8_buffer()
	if encoding == "utf8bom":
		var bom := PackedByteArray([0xEF, 0xBB, 0xBF])
		bom.append_array(bytes)
		return bom
	return bytes

# One CSV line with ";" as separator; fields may be quoted ("a;b", "say ""hi""")
func parse_csv_line(line: String) -> PackedStringArray:
	var fields := PackedStringArray()
	var cur := ""
	var in_quotes := false
	var i := 0
	while i < line.length():
		var ch := line[i]
		if in_quotes:
			if ch == '"':
				if i + 1 < line.length() and line[i + 1] == '"':
					cur += '"'
					i += 1
				else:
					in_quotes = false
			else:
				cur += ch
		elif ch == '"':
			in_quotes = true
		elif ch == ";":
			fields.append(cur)
			cur = ""
		else:
			cur += ch
		i += 1
	fields.append(cur)
	return fields

func csv_field(v: String) -> String:
	if v.contains(";") or v.contains('"'):
		return '"' + v.replace('"', '""') + '"'
	return v

# Columns: Title;Manufacturer;Year;Filename;Stars;VPX[;more columns]
# "VPX" (variant A-D) is optional; older files without it still work (empty = A).
# Columns the launcher does not know are kept as they are when the file is written back.
var csv_extra_headers := PackedStringArray()

func load_csv():
	var csv_file = get_base_dir().path_join("tables.csv")
	if not FileAccess.file_exists(csv_file) and FileAccess.file_exists("res://tables.csv"):
		csv_file = "res://tables.csv"

	all_tables.clear()
	csv_extra_headers = PackedStringArray()
	if not FileAccess.file_exists(csv_file):
		return
	var res := read_text_auto(csv_file)
	csv_encoding = res["encoding"]
	print("tables.csv read as ", csv_encoding)

	var is_header = true
	var skipped := 0
	var vpx_col := -1
	var extra_cols: Array[int] = []
	for line in res["text"].replace("\r\n", "\n").replace("\r", "\n").split("\n"):
		if line.strip_edges().is_empty():
			continue
		if is_header:
			is_header = false
			var head := parse_csv_line(line)
			for i in range(5, head.size()):
				var h := head[i].strip_edges()
				if h.to_lower() == "vpx" and vpx_col < 0:
					vpx_col = i
				elif not h.is_empty():
					extra_cols.append(i)
					csv_extra_headers.append(h)
			continue
		var row := parse_csv_line(line)
		if row.size() >= 5:
			var tp := parse_table_path(row[3])
			if not tp["ok"]:
				skipped += 1
				launcher_log("tables.csv: table skipped, Filename '%s': %s" % [row[3], tp["reason"]])
			var variant := ""
			if vpx_col >= 0 and row.size() > vpx_col:
				variant = row[vpx_col].strip_edges().to_upper()
			var extra := PackedStringArray()
			for c in extra_cols:
				extra.append(row[c] if row.size() > c else "")
			all_tables.append({
				"title": row[0].strip_edges(),
				"manufacturer": row[1].strip_edges(),
				"year": int(row[2].strip_edges()),
				"filename": row[3],         # exactly as in tables.csv (written back unchanged)
				"file": tp["file"],         # file name without folder: display, sorting, pictures, logs
				"rel": tp["rel"],           # path relative to the tables folder, with "\\"
				"folder": tp["folder"],     # sub folder or ""
				"valid": tp["ok"],
				"stars": int(row[4].strip_edges()),
				"vpx": variant,
				"extra": extra
			})
	print("tables.csv: ", all_tables.size(), " tables, VPX column ", "found" if vpx_col >= 0 else "not present (all tables use variant A)")
	if skipped > 0:
		print("tables.csv: ", skipped, " tables skipped because of an invalid Filename (see launcher.log)")

# Filename in tables.csv: relative to the tables folder, either just the file
#   24 (Stern 2009) v.2.4.1.vpx
# or one sub folder and the file (folder layout of VPX 10.9, one folder per table):
#   Checkpoint (Data East 1991)\Checkpoint (Data East 1991)2.1.vpx
# "\" and "/" both work. Absolute paths, "..", empty parts and more than one folder level are refused.
# ".vpx" is added for the path if it is missing (the field itself is written back unchanged).
func parse_table_path(raw: String) -> Dictionary:
	var res := {"ok": false, "rel": "", "file": "", "folder": "", "reason": ""}
	var s := raw.strip_edges().replace("/", "\\")
	if s.is_empty():
		res["reason"] = "empty"
		return res
	if not s.to_lower().ends_with(".vpx"):
		s += ".vpx"
	res["file"] = s.get_slice("\\", s.get_slice_count("\\") - 1)
	if s.begins_with("\\") or s.contains(":"):
		res["reason"] = "absolute path not allowed"
		return res
	var parts := s.split("\\")
	if parts.size() > 2:
		res["reason"] = "more than one folder level"
		return res
	for part in parts:
		if part.strip_edges().is_empty() or part == ".." or part == ".":
			res["reason"] = "empty part, '.' or '..' not allowed"
			return res
	res["ok"] = true
	res["rel"] = s
	res["folder"] = parts[0] if parts.size() == 2 else ""
	return res

func save_csv():
	var csv_file = get_base_dir().path_join("tables.csv")
	if not FileAccess.file_exists(csv_file) and FileAccess.file_exists("res://tables.csv"):
		csv_file = "res://tables.csv"

	# Same encoding as the file had, Windows line endings (Excel-friendly)
	var header := PackedStringArray(["Title", "Manufacturer", "Year", "Filename", "Stars", "VPX"])
	for h in csv_extra_headers:
		header.append(csv_field(h))
	var lines := PackedStringArray([";".join(header)])
	for t_item in all_tables:
		var line := "%s;%s;%d;%s;%d;%s" % [
			csv_field(t_item["title"]),
			csv_field(t_item["manufacturer"]),
			t_item["year"],
			csv_field(t_item["filename"]),
			t_item["stars"],
			csv_field(t_item.get("vpx", ""))
		]
		for x in t_item.get("extra", PackedStringArray()):
			line += ";" + csv_field(x)
		lines.append(line)
	var data := encode_text("\r\n".join(lines) + "\r\n", csv_encoding)

	var file = FileAccess.open(csv_file, FileAccess.WRITE)
	if not file:
		print("ERROR: tables.csv could not be opened for saving!")
		return
	file.store_buffer(data)
	file.close()

func change_selected_table_stars(delta: int):
	if displayed_tables.is_empty():
		return

	var table = displayed_tables[selected_index]
	var old_stars = table["stars"]
	var new_stars = clampi(old_stars + delta, 0, 5)

	if old_stars == new_stars:
		return

	table["stars"] = new_stars

	for t_item in all_tables:
		if is_same(t_item, table) or t_item["filename"] == table["filename"]:
			t_item["stars"] = new_stars
			break

	save_csv()
	update_display()

func save_state():
	var path = get_base_dir().path_join("last_state.txt")
	var f = FileAccess.open(path, FileAccess.WRITE)
	if f:
		var cur_fn = displayed_tables[selected_index]["file"] if not displayed_tables.is_empty() else ""
		f.store_line(str(active_filter_index))
		f.store_line(cur_fn)
		f.close()

func load_last_state():
	var path = get_base_dir().path_join("last_state.txt")
	if FileAccess.file_exists(path):
		var f = FileAccess.open(path, FileAccess.READ)
		if f:
			active_filter_index = int(f.get_line().strip_edges())
			if active_filter_index >= filters.size():
				active_filter_index = 0
			f.close()

func apply_filter():
	if filters.is_empty():
		displayed_tables.clear()
		for t_item in all_tables:
			if t_item["valid"]:
				displayed_tables.append(t_item)
	else:
		var current_filter = filters[active_filter_index]
		displayed_tables.clear()
		for t_item in all_tables:
			if not t_item["valid"]:
				continue
			if current_filter["stars"].to_lower() != "all":
				var allowed = current_filter["stars"].split(",")
				var match_star = false
				for s in allowed:
					if int(s.strip_edges()) == t_item["stars"]:
						match_star = true
						break
				if not match_star:
					continue

			if not manufacturer_matches(current_filter["manufacturer"], t_item["manufacturer"]):
				continue

			if t_item["year"] < current_filter["year_from"] or t_item["year"] > current_filter["year_to"]:
				continue

			displayed_tables.append(t_item)

	sort_tables()
	restore_selected_table_position()

# Manufacturer part of a filter:
#   all                -> every manufacturer
#   Bally              -> only Bally
#   Bally, Midway      -> Bally or Midway
#   !Bally, Midway     -> all except Bally and Midway ("not Bally, Midway" works too)
func manufacturer_matches(spec: String, manufacturer: String) -> bool:
	var s := spec.strip_edges()
	if s.is_empty() or s.to_lower() == "all":
		return true
	var negate := false
	if s.begins_with("!"):
		negate = true
		s = s.substr(1).strip_edges()
	elif s.to_lower().begins_with("not "):
		negate = true
		s = s.substr(4).strip_edges()
	var m := manufacturer.strip_edges().to_lower()
	var hit := false
	for entry in s.split(","):
		if entry.strip_edges().to_lower() == m:
			hit = true
			break
	return hit != negate

func restore_selected_table_position():
	selected_index = 0
	var path = get_base_dir().path_join("last_state.txt")
	if FileAccess.file_exists(path):
		var f = FileAccess.open(path, FileAccess.READ)
		if f:
			f.get_line()
			# file name without folder (older versions wrote the whole Filename field)
			var last_fn: String = f.get_line().strip_edges().replace("\\", "/").get_file().to_lower()
			f.close()
			for i in range(displayed_tables.size()):
				if displayed_tables[i]["file"].to_lower() == last_fn:
					selected_index = i
					break

func sort_tables():
	if view_details_mode:
		displayed_tables.sort_custom(func(a, b): return a["title"].naturalnocasecmp_to(b["title"]) < 0)
	else:
		displayed_tables.sort_custom(func(a, b): return a["file"].naturalnocasecmp_to(b["file"]) < 0)

func update_display():
	if not sub_viewport:
		return

	var total_count = displayed_tables.size()
	var current_pos = (selected_index + 1) if total_count > 0 else 0

	lbl_table_counter.text = t("header_tables", "TABLES: {current} / {total}").replace("{current}", str(current_pos)).replace("{total}", str(total_count))
	lbl_mode.text = t("header_view_details", "VIEW: [ Details ]") if view_details_mode else t("header_view_filename", "VIEW: [ Filename ]")

	col_header_box.visible = view_details_mode and total_count > 0

	# 1. Filter column (left): static if all filters fit. Otherwise
	#    endless_filters = true : rolling around the active one (wraps like a wheel)
	#    endless_filters = false: a window that follows the active filter and stops at both ends
	var f_count = filters.size()
	var f_slots = filter_containers.size()
	var f_scrolls = f_count > f_slots
	var f_center = int(f_slots / 2)
	var f_first = clampi(active_filter_index - f_center, 0, maxi(0, f_count - f_slots))
	for f_slot in range(f_slots):
		var f_idx = f_slot
		if f_scrolls:
			f_idx = posmod(active_filter_index + f_slot - f_center, f_count) if endless_filters else f_first + f_slot
		var p_cont = filter_containers[f_slot]
		var l_lbl = filter_labels[f_slot]
		l_lbl.text = "  " + filters[f_idx]["name"]
		var is_active = (f_idx == active_filter_index)

		var f_style = StyleBoxFlat.new()
		f_style.corner_radius_top_left = 6
		f_style.corner_radius_top_right = 6
		f_style.corner_radius_bottom_left = 6
		f_style.corner_radius_bottom_right = 6

		if is_active:
			f_style.bg_color = Color(0.12, 0.62, 0.25, 1.0)
			f_style.border_width_left = 3
			f_style.border_width_top = 3
			f_style.border_width_right = 3
			f_style.border_width_bottom = 3
			f_style.border_color = Color(0.85, 1.0, 0.85)
			l_lbl.add_theme_color_override("font_color", Color.WHITE)
		else:
			f_style.bg_color = Color(0.12, 0.14, 0.18, 0.7)
			l_lbl.add_theme_color_override("font_color", Color(0.75, 0.8, 0.85))

		p_cont.add_theme_stylebox_override("panel", f_style)

	# 2. Table column (right)
	var center_slot = int(visible_rows / 2)

	for slot in range(visible_rows):
		var p_cont = row_containers[slot]
		var offset = slot - center_slot
		var is_center = (slot == center_slot)

		var table_idx: int = -1
		if total_count > 0:
			if endless_scroll and total_count >= visible_rows:
				table_idx = posmod(selected_index + offset, total_count)
			else:
				var candidate = selected_index + offset
				if candidate >= 0 and candidate < total_count:
					table_idx = candidate

		if table_idx != -1 and table_idx < total_count:
			var t_row = displayed_tables[table_idx]
			var style = StyleBoxFlat.new()
			style.corner_radius_top_left = 6
			style.corner_radius_top_right = 6
			style.corner_radius_bottom_left = 6
			style.corner_radius_bottom_right = 6

			if is_center:
				style.bg_color = Color(0.85, 0.15, 0.15, 1.0)
				style.border_width_left = 3
				style.border_width_top = 3
				style.border_width_right = 3
				style.border_width_bottom = 3
				style.border_color = Color(1.0, 0.9, 0.9)
			else:
				style.bg_color = Color(0.12, 0.14, 0.18, 0.7) if (table_idx % 2 == 0) else Color(0.09, 0.11, 0.14, 0.7)

			p_cont.add_theme_stylebox_override("panel", style)

			if view_details_mode:
				row_titles[slot].text = "  " + t_row["title"]
				row_titles[slot].add_theme_color_override("font_color", Color.WHITE if is_center else Color(0.9, 0.9, 0.9))

				row_mfgs[slot].visible = true
				row_mfgs[slot].text = t_row["manufacturer"]
				row_mfgs[slot].add_theme_color_override("font_color", Color(1.0, 0.9, 0.6) if is_center else Color(0.65, 0.75, 0.85))

				row_years[slot].visible = true
				row_years[slot].text = str(t_row["year"]) if t_row["year"] > 0 else "-"
				row_years[slot].add_theme_color_override("font_color", Color.WHITE if is_center else Color(0.7, 0.75, 0.8))

				row_stars[slot].visible = true
				var star_str = ""
				for s in range(t_row["stars"]):
					star_str += "★"
				row_stars[slot].text = star_str
				row_stars[slot].add_theme_color_override("font_color", Color(1.0, 0.9, 0.2) if is_center else Color(0.8, 0.7, 0.3))
			else:
				row_titles[slot].text = "  " + t_row["file"]
				row_titles[slot].add_theme_color_override("font_color", Color.WHITE if is_center else Color(0.9, 0.9, 0.9))
				row_mfgs[slot].visible = false
				row_years[slot].visible = false
				row_stars[slot].visible = false
		else:
			var empty_style = StyleBoxFlat.new()
			empty_style.bg_color = Color.TRANSPARENT
			p_cont.add_theme_stylebox_override("panel", empty_style)

			if total_count == 0 and is_center:
				row_titles[slot].text = t("no_tables_found", "  No tables found for this filter.")
				row_titles[slot].add_theme_color_override("font_color", Color(0.8, 0.5, 0.5))
			else:
				row_titles[slot].text = ""

			row_mfgs[slot].text = ""
			row_years[slot].text = ""
			row_stars[slot].text = ""

	# 3. Preview image
	update_preview()

func _unhandled_input(event: InputEvent):
	wd_activity("input")
	if event is InputEventKey and event.pressed and focus_keys_logged < 5:
		focus_keys_logged += 1
		focus_log("key received: " + OS.get_keycode_string(event.keycode))

	if event is InputEventKey:
		# Hold ESC for 3 seconds to exit
		if event.keycode == KEY_ESCAPE:
			if event.pressed:
				if Time.get_ticks_msec() < ESC_IGNORE_MS:
					# probably still the ESC that ended the table in VPX
					if not event.echo:
						launcher_log("ESC ignored (first %.1f s after the start)" % (ESC_IGNORE_MS / 1000.0))
					return
				if not is_holding_esc:
					launcher_log("ESC pressed" + (" (key repeat)" if event.echo else ""))
					is_holding_esc = true
					esc_hold_time = 0.0
			else:
				if is_holding_esc:
					launcher_log("ESC released after %.1f s" % esc_hold_time)
				is_holding_esc = false
				esc_hold_time = 0.0
				if esc_exit_overlay:
					esc_exit_overlay.visible = false
			return

		# Releasing Shift / Ctrl ends the repeating (only the side that was held)
		if not event.pressed:
			if event.keycode == KEY_SHIFT and ((event.location == KEY_LOCATION_LEFT and shift_dir < 0) or (event.location == KEY_LOCATION_RIGHT and shift_dir > 0)):
				shift_dir = 0
			elif event.keycode == KEY_CTRL and ((event.location == KEY_LOCATION_LEFT and ctrl_dir < 0) or (event.location == KEY_LOCATION_RIGHT and ctrl_dir > 0)):
				ctrl_dir = 0
			return

		if event.pressed and not event.is_echo():
			# Change stars
			if event.keycode == KEY_KP_6:
				change_selected_table_stars(1)
				return
			if event.keycode == KEY_KP_4:
				change_selected_table_stars(-1)
				return

			# Change filter
			if event.keycode == KEY_KP_8:
				if not filters.is_empty():
					if endless_filters:
						active_filter_index = posmod(active_filter_index - 1, filters.size())
					elif active_filter_index > 0:
						active_filter_index -= 1
					else:
						return   # already at the first filter
					apply_filter()
					selected_index = 0
					update_display()
				return
			if event.keycode == KEY_KP_2:
				if not filters.is_empty():
					if endless_filters:
						active_filter_index = posmod(active_filter_index + 1, filters.size())
					elif active_filter_index < filters.size() - 1:
						active_filter_index += 1
					else:
						return   # already at the last filter
					apply_filter()
					selected_index = 0
					update_display()
				return

			# Start table
			if event.keycode == KEY_UP:
				launch_table()
				return

			# Toggle view
			if event.keycode == KEY_5:
				view_details_mode = not view_details_mode
				sort_tables()
				update_display()
				return

			# Quit immediately
			if event.keycode == KEY_Q:
				quit_launcher("Q key")
				return

			# Navigation
			if event.keycode == KEY_SHIFT:
				if event.location == KEY_LOCATION_LEFT:
					shift_dir = -1
				elif event.location == KEY_LOCATION_RIGHT:
					shift_dir = 1
				else:
					return
				move_selection(shift_dir)
				shift_timer = repeat_delay   # first repeat after the delay
				return
			elif event.keycode == KEY_DOWN:
				move_selection(1)
				return

			if event.keycode == KEY_CTRL:
				if event.location == KEY_LOCATION_LEFT:
					ctrl_dir = -1
				elif event.location == KEY_LOCATION_RIGHT:
					ctrl_dir = 1
				else:
					return
				jump_letter(ctrl_dir)
				ctrl_timer = repeat_delay
				return

# Repeats Shift / Ctrl steps while the key is held
func process_key_repeat(delta: float):
	if shift_dir != 0:
		if not Input.is_key_pressed(KEY_SHIFT):
			shift_dir = 0   # release got lost (e.g. focus change): stop
		elif shift_repeat > 0.0:
			shift_timer -= delta
			if shift_timer <= 0.0:
				move_selection(shift_dir)
				shift_timer = shift_repeat
	if ctrl_dir != 0:
		if not Input.is_key_pressed(KEY_CTRL):
			ctrl_dir = 0
		elif ctrl_repeat > 0.0:
			ctrl_timer -= delta
			if ctrl_timer <= 0.0:
				jump_letter(ctrl_dir)
				ctrl_timer = ctrl_repeat

func move_selection(dir: int):
	if displayed_tables.is_empty():
		return

	if endless_scroll and displayed_tables.size() >= visible_rows:
		selected_index = posmod(selected_index + dir, displayed_tables.size())
	else:
		selected_index = clampi(selected_index + dir, 0, displayed_tables.size() - 1)

	update_display()

func jump_letter(dir: int):
	if displayed_tables.is_empty():
		return
	var current_key = get_sort_key(displayed_tables[selected_index])
	var current_letter = current_key.substr(0, 1).to_upper()

	if dir > 0:
		for i in range(selected_index + 1, displayed_tables.size()):
			var next_letter = get_sort_key(displayed_tables[i]).substr(0, 1).to_upper()
			if next_letter != current_letter:
				selected_index = i
				update_display()
				return
		if endless_scroll and displayed_tables.size() >= visible_rows:
			selected_index = 0
		else:
			selected_index = displayed_tables.size() - 1
	else:
		for i in range(selected_index - 1, -1, -1):
			var prev_letter = get_sort_key(displayed_tables[i]).substr(0, 1).to_upper()
			if prev_letter != current_letter:
				var target_letter = prev_letter
				var target_idx = i
				while target_idx > 0 and get_sort_key(displayed_tables[target_idx - 1]).substr(0, 1).to_upper() == target_letter:
					target_idx -= 1
				selected_index = target_idx
				update_display()
				return
		if endless_scroll and displayed_tables.size() >= visible_rows:
			selected_index = displayed_tables.size() - 1
		else:
			selected_index = 0

	update_display()

func get_sort_key(table: Dictionary) -> String:
	return table["title"] if view_details_mode else table["file"]

func to_win_path(p: String) -> String:
	return p.replace("/", "\\").trim_suffix("\\")

# relaunch.ps1 sits next to the launcher. If it is missing there (e.g. fresh export),
# it is copied there from the project (res://).
func get_relaunch_script() -> String:
	var path = get_base_dir().path_join("relaunch.ps1")
	if FileAccess.file_exists(path):
		return path
	if FileAccess.file_exists("res://relaunch.ps1"):
		var src = FileAccess.get_file_as_bytes("res://relaunch.ps1")
		var f = FileAccess.open(path, FileAccess.WRITE)
		if f:
			f.store_buffer(src)
			f.close()
			return path
	return ""

# VPX variant of a table: its letter from tables.csv, empty = A
func table_variant(table: Dictionary) -> String:
	var v: String = str(table.get("vpx", "")).strip_edges().to_upper()
	return "A" if v.is_empty() else v


# Short message in the headset (e.g. a table that cannot be started), disappears by itself
var info_overlay: PanelContainer
var info_label: Label
var info_time := 0.0

func show_info(text: String) -> void:
	if info_overlay == null:
		info_overlay = PanelContainer.new()
		info_overlay.size = Vector2(1100, 240)
		info_overlay.position = Vector2(410, 420)
		var st := StyleBoxFlat.new()
		st.bg_color = Color(0.1, 0.08, 0.02, 0.95)
		st.set_border_width_all(4)
		st.border_color = Color(1.0, 0.75, 0.2)
		st.set_corner_radius_all(16)
		info_overlay.add_theme_stylebox_override("panel", st)
		info_label = Label.new()
		info_label.add_theme_font_size_override("font_size", 30)
		info_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		info_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		info_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		info_overlay.add_child(info_label)
		sub_viewport.add_child(info_overlay)
	info_label.text = text
	info_overlay.visible = true
	info_time = 5.0


# Start file: a .bat with the same name as the table, next to the .vpx
# (e.g. "X.bat" for "X.vpx", written by tools like Spike2Vpx). It has priority over VPX:
# the start file decides which VPX program and options are used. Returns "" if there is none.
func table_start_file(table: Dictionary) -> String:
	if not table.get("valid", false):
		return ""
	var rel: String = table["rel"]
	var bat_rel := rel.substr(0, rel.length() - 4) + ".bat"   # rel always ends with ".vpx"
	var bat := to_win_path(resolve_path(table_folder_path)).trim_suffix("\\") + "\\" + bat_rel
	return bat if FileAccess.file_exists(bat.replace("\\", "/")) else ""

func launch_table():
	if displayed_tables.is_empty():
		return
	var table = displayed_tables[selected_index]

	is_holding_esc = false
	esc_hold_time = 0.0

	var fn: String = table["file"]
	if not table["valid"]:
		return
	# Full path = tables folder + Filename (with its sub folder, if there is one)
	var table_path = to_win_path(resolve_path(table_folder_path)).trim_suffix("\\") + "\\" + table["rel"]
	var variant := table_variant(table)
	var vpx_exe := ""
	if vpx_variants.has(variant):
		vpx_exe = to_win_path(vpx_variants[variant]["exe"])
	var start_file := table_start_file(table)

	# Check first: better stay in the launcher than start into nothing
	# (with a start file the VPX program comes from the start file, the variant does not matter)
	if not start_file.is_empty():
		launcher_log("Start file found, it has priority over VPX: " + start_file)
	elif not vpx_variants.has(variant):
		show_info(t("vpx_variant_unknown", "Unknown VPX variant {variant} for this table.\nUse A, B, C or D in tables.csv (column VPX).").replace("{variant}", variant))
		launcher_log("NOT started: unknown VPX variant '%s' for %s" % [variant, fn])
		return
	elif vpx_exe.is_empty():
		show_info(t("vpx_variant_missing", "VPX variant {variant} is not set up.\nChoose its program in Setup (Paths).").replace("{variant}", variant))
		launcher_log("NOT started: VPX variant %s has no program, table %s" % [variant, fn])
		return
	elif not FileAccess.file_exists(vpx_exe.replace("\\", "/")):
		push_error("VPX not found: " + vpx_exe)
		show_info(t("vpx_exe_not_found", "VPX program of variant {variant} not found:\n{path}").replace("{variant}", variant).replace("{path}", vpx_exe))
		launcher_log("NOT started: VPX program of variant %s not found: %s" % [variant, vpx_exe])
		return
	if not FileAccess.file_exists(table_path.replace("\\", "/")):
		push_error("Table not found: " + table_path)
		show_info(t("table_not_found", "Table file not found:\n{path}").replace("{path}", table_path))
		launcher_log("NOT started: table file not found: " + table_path)
		return
	var script_path = get_relaunch_script()
	if script_path.is_empty():
		push_error("relaunch.ps1 not found")
		return

	save_state()

	# The script starts VPX itself, waits until it closes and starts the launcher again.
	var args = PackedStringArray([
		"-NoProfile",
		"-ExecutionPolicy", "Bypass",
		"-WindowStyle", "Hidden",
		"-File", to_win_path(ProjectSettings.globalize_path(script_path)),
		"-Variant", variant,
		"-Table", table_path,
		"-Launcher", to_win_path(OS.get_executable_path()),
	])
	# an empty argument could shift the following ones, so -VpxExe only when there is a program
	if not vpx_exe.is_empty():
		args.append_array(["-VpxExe", vpx_exe])
	if not start_file.is_empty():
		args.append_array(["-StartBat", start_file])
	if OS.has_feature("editor"):
		args.append_array(["-ProjDir", to_win_path(ProjectSettings.globalize_path("res://"))])

	if OS.create_process("powershell.exe", args) <= 0:
		push_error("PowerShell could not be started.")
		launcher_log("ERROR: PowerShell could not be started for " + table_path)
		return

	if start_file.is_empty():
		quit_launcher("table started with VPX variant %s: %s" % [variant, table_path])
	else:
		quit_launcher("table started with its start file: %s" % start_file)

func _process(delta):
	wd_activity("frame start")
	if info_time > 0.0:
		info_time -= delta
		if info_time <= 0.0 and info_overlay:
			info_overlay.visible = false
	wd_activity("focus check")
	watch_focus(delta)
	wd_activity("preview video")
	process_video(delta)
	wd_activity("keys")
	process_key_repeat(delta)
	wd_activity("frame logic")

	# ESC timer
	if is_holding_esc:
		esc_hold_time += delta
		if esc_exit_overlay and esc_exit_label:
			esc_exit_overlay.visible = true
			var remaining = maxf(0.0, 3.0 - esc_hold_time)
			esc_exit_label.text = t("esc_exit_overlay", "EXITING LAUNCHER...\n\nHold for {seconds} more seconds").replace("{seconds}", "%.1f" % remaining)

		if esc_hold_time >= 3.0:
			quit_launcher("ESC held for 3 s")
	else:
		if esc_exit_overlay and esc_exit_overlay.visible:
			esc_exit_overlay.visible = false
	wd_activity("frame done")
