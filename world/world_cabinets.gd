extends "res://world/world_sponge.gd"
## Third world "cabinets": small pinball cabinets with golden flapping wings fly around you in a
## starry void (homage to the "Flying Toasters" screensaver). Meant for stronger graphics cards.
##
## - Textures: one 1024 x 1024 picture per cabinet from cabinet_textures (Basti's layout:
##   top left the two cabinet sides, top middle the two backbox sides, top right the front with
##   the coin door, bottom left the backglass, bottom right the playfield). Each cabinet gets a
##   random one. They are loaded in the background; a cabinet appears when its texture is ready.
##   Without a folder (or without pictures) the cabinets get plain colors.
## - Flight: the cabinets fly in "lanes" (distance from you and height) and circle around you and
##   the panels, slowly drifting in and out and up and down within the lane. A lane holds up to
##   two cabinets on opposite sides of the circle, moving exactly alike, like a small flock. The
##   lanes are spaced from the cabinet size, so cabinets never fly through each other, and the
##   nearest lane is outside the column of the sponge world (COLUMN_CENTER / COLUMN_RADIUS), so in
##   front they only pass BEHIND the table list. The front of the cabinet (coin door) always points in the
##   flight direction, and they bank a little into the curve like birds.

var texture_folder := ""
var cabinet_count := 20
var cabinet_size := 3.0          # 1 = 0.56 m long (first version), 3 = default

const CAB_SCALE := 0.4                 # at cabinet_size 1: 1.4 m long cabinet -> 0.56 m
const HALF_WIDTH_1 := 0.52             # half the wing span at size 1 (m)
const HALF_HEIGHT_1 := 0.45            # half the height incl. flapping wings at size 1 (m)
const LANE_RHO_MAX := 26.0             # farthest lane (m from the column centre)
const LANE_Y_MIN := -6.0               # lowest and highest lane (m)
const LANE_Y_MAX := 12.0
const PER_LANE := 2                    # cabinets per lane (opposite sides of the circle)
const RHO_WOBBLE := 0.6                # drifting in and out within the lane
const Y_WOBBLE := 0.3                  # drifting up and down within the lane
const FLY_SPEED_MIN := 0.6                 # m/s
const FLY_SPEED_MAX := 1.1
const BANK := 1.5                      # how much they lean into the curve
const GROW_TIME := 1.5                 # seconds to grow from nothing when the texture is ready

# Cabinet size in metres (before CAB_SCALE), taken from the proportions of the texture layout
const CW := 0.70        # width
const CL := 1.40        # length of the body
const HF := 0.45        # body height at the front (coin door)
const HB := 0.68        # body height at the back
const BB_H := 0.55      # backbox height
const BB_TOP_D := 0.25  # backbox depth at the top
const BB_BOT_D := 0.164 # backbox depth at the bottom
const LEG := 0.55       # leg length

const TEX_EXT := ["png", "jpg", "jpeg", "webp"]

var _cabs: Array = []            # dictionaries, see _build_cabinets()
var _time := 0.0
var _cab_mesh: ArrayMesh
var _wing_mesh: ArrayMesh
var _dark_mat: StandardMaterial3D
var _gold_mat: StandardMaterial3D
var _chrome_mat: StandardMaterial3D

var _tasks: Array = []           # [task id, path]
var _results: Array = []         # [path, Image or null], filled by worker threads
var _mutex := Mutex.new()
var _by_file := {}               # path -> list of cabinet dictionaries waiting for it
var _files: Array = []           # all texture files in the folder
var _tex_cache := {}             # path -> texture already on the GPU


func build(world_env: WorldEnvironment, old_light: Node3D) -> bool:
	print("World: building flying cabinets")
	if world_env:
		var env := _make_environment()
		var sky_mat: ShaderMaterial = env.sky.sky_material
		sky_mat.set_shader_parameter("color_top", Color(0.012, 0.014, 0.04))
		sky_mat.set_shader_parameter("color_bottom", Color(0.0, 0.0, 0.008))
		sky_mat.set_shader_parameter("star_density", 0.02)
		sky_mat.set_shader_parameter("studio_reflections", true)
		env.sky.radiance_size = Sky.RADIANCE_SIZE_256
		env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
		env.ambient_light_color = Color(0.45, 0.45, 0.6)
		world_env.environment = env
	if old_light:
		old_light.visible = false
	_build_platform()
	# the platform disc must not mirror the bright reflection studio (it would turn light grey)
	for ch in get_children():
		if ch is MeshInstance3D and ch.mesh is CylinderMesh and ch.material_override is StandardMaterial3D:
			ch.material_override.metallic = 0.0
			ch.material_override.roughness = 0.8
			ch.material_override.metallic_specular = 0.1
	_build_light()
	var fill := DirectionalLight3D.new()   # second light from behind, so the gold shines from every side
	fill.light_color = Color(0.75, 0.8, 1.0)
	fill.light_energy = 0.7
	fill.rotation_degrees = Vector3(-20, 200, 0)
	add_child(fill)
	_build_cabinets()
	_start_texture_loading()
	print("World: ready (", _cabs.size(), " cabinets)")
	return true


# ---------------------------------------------------------------------------
# Flight

func _process(delta: float) -> void:
	_take_loaded_texture()
	delta = minf(delta, 0.1)
	_time += delta
	for c in _cabs:
		var node: Node3D = c.node
		if not node.visible:
			continue
		c.grow = minf(1.0, c.grow + delta / GROW_TIME)
		var t: float = _time
		var p := _flight_pos(c, t)
		var p0 := _flight_pos(c, t - 0.1)
		var p1 := _flight_pos(c, t + 0.1)
		var fwd := (p1 - p0).normalized()
		var acc := (p1 - 2.0 * p + p0) / 0.01
		var lat := acc - fwd * acc.dot(fwd)
		var up := (Vector3.UP + lat * BANK).normalized()
		var b := Basis.looking_at(fwd, up)   # -Z (coin door) points in the flight direction
		var s: float = CAB_SCALE * cabinet_size * smoothstep(0.0, 1.0, c.grow)
		node.transform = Transform3D(b.scaled(Vector3.ONE * s), p)

		# wings: up and down, the body rises a little on the down stroke
		var ph: float = t * c.flap_freq * TAU + c.flap_phase
		var a := deg_to_rad(12.0 + 34.0 * sin(ph))
		c.wing_r.rotation.z = a
		c.wing_l.rotation.z = -a
		c.body.position.y = -0.35 - 0.05 * sin(ph)


func _flight_pos(c: Dictionary, t: float) -> Vector3:
	var rho: float = c.rho + RHO_WOBBLE * sin(c.w1 * t + c.p1)
	var y: float = c.y + Y_WOBBLE * sin(c.w2 * t + c.p2)
	var th: float = c.th0 + c.dir * (c.speed / c.rho) * t + 0.25 * sin(c.w3 * t + c.p3)
	return Vector3(COLUMN_CENTER.x + rho * cos(th), y, COLUMN_CENTER.y + rho * sin(th))


# ---------------------------------------------------------------------------
# Cabinets

func _build_cabinets() -> void:
	_rng.randomize()
	_cab_mesh = _make_cabinet_mesh()
	_wing_mesh = _make_wing_mesh()

	_dark_mat = StandardMaterial3D.new()
	_dark_mat.albedo_color = Color(0.05, 0.05, 0.06)
	_dark_mat.roughness = 0.5

	_chrome_mat = StandardMaterial3D.new()
	_chrome_mat.albedo_color = Color(0.62, 0.64, 0.7)
	_chrome_mat.metallic = 0.8
	_chrome_mat.roughness = 0.3

	_gold_mat = StandardMaterial3D.new()
	# Polished gold: fully metallic, low roughness. Metal shows what it reflects, so the sky gives
	# the reflections a bright "photo studio" (see studio_reflections in void_sky.gdshader);
	# you only see that in the reflections, the background stays the dark starry sky.
	_gold_mat.albedo_color = Color(1.0, 0.78, 0.34)
	_gold_mat.metallic = 1.0
	_gold_mat.roughness = 0.2
	_gold_mat.cull_mode = BaseMaterial3D.CULL_DISABLED

	var leg_mesh := BoxMesh.new()
	leg_mesh.size = Vector3(0.06, LEG, 0.06)

	# lanes spaced from the cabinet size, so they never fly through each other
	cabinet_size = clampf(cabinet_size, 0.5, 5.0)
	var hw := HALF_WIDTH_1 * cabinet_size
	var hh := HALF_HEIGHT_1 * cabinet_size
	var rho_step := 2.0 * hw + 2.0 * RHO_WOBBLE + 0.4
	var y_step := 2.0 * hh + 2.0 * Y_WOBBLE + 0.3
	var lanes: Array = []
	var r := COLUMN_RADIUS + hw + RHO_WOBBLE + 0.5
	while r <= LANE_RHO_MAX:
		var y := LANE_Y_MIN
		while y <= LANE_Y_MAX:
			lanes.append({"rho": r, "y": y, "dir": 1.0 if _rng.randf() < 0.5 else -1.0,
				"speed": _rng.randf_range(FLY_SPEED_MIN, FLY_SPEED_MAX), "th0": _rng.randf() * TAU,
				"w1": _rng.randf_range(0.04, 0.1), "p1": _rng.randf() * TAU,
				"w2": _rng.randf_range(0.05, 0.15), "p2": _rng.randf() * TAU,
				"w3": _rng.randf_range(0.03, 0.08), "p3": _rng.randf() * TAU})
			y += y_step
		r += rho_step
	# nearer lanes first (that is where you see them), then at random
	lanes.shuffle()
	lanes.sort_custom(func(la, lb): return la.rho < lb.rho)
	var n := clampi(cabinet_count, 1, lanes.size() * PER_LANE)
	var lane_count := ceili(float(n) / PER_LANE)
	var near_lanes := lanes.slice(0, mini(lanes.size(), lane_count * 2))
	near_lanes.shuffle()
	lanes = near_lanes.slice(0, lane_count)
	print("World: ", n, " cabinets in ", lanes.size(), " lanes, size ", cabinet_size)

	for i in n:
		var node := Node3D.new()
		node.visible = false   # until its texture is ready
		add_child(node)
		var body := Node3D.new()   # the cabinet, moved so the node origin is about in its middle
		body.position.y = -0.35
		node.add_child(body)

		var mi := MeshInstance3D.new()
		mi.mesh = _cab_mesh
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.set_surface_override_material(2, _dark_mat)
		body.add_child(mi)

		for lx in [-1, 1]:
			for lz in [-1, 1]:
				var leg := MeshInstance3D.new()
				leg.mesh = leg_mesh
				leg.material_override = _chrome_mat
				leg.position = Vector3(lx * (CW * 0.5 - 0.05), -LEG * 0.5, lz * (CL * 0.5 - 0.07))
				body.add_child(leg)

		var wings: Array = []
		for side in [1, -1]:
			var pivot := Node3D.new()
			pivot.position = Vector3(side * CW * 0.5, 0.52, -0.08)
			pivot.scale = Vector3(side, 1, 1)
			body.add_child(pivot)
			var w := MeshInstance3D.new()
			w.mesh = _wing_mesh
			w.material_override = _gold_mat
			w.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			pivot.add_child(w)
			wings.append(pivot)

		# lane i % lanes, slot i / lanes: the second cabinet of a lane flies on the opposite side
		var lane: Dictionary = lanes[i % lanes.size()]
		var c := lane.duplicate()
		c.th0 = lane.th0 + PI * floorf(float(i) / lanes.size())
		c.merge({"node": node, "body": body, "mi": mi, "wing_r": wings[0], "wing_l": wings[1],
			"flap_freq": _rng.randf_range(1.0, 1.6), "flap_phase": _rng.randf() * TAU,
			"grow": 0.0, "tries": 0})
		_cabs.append(c)


func _show_cabinet(c: Dictionary, tex: Texture2D) -> void:
	var art := StandardMaterial3D.new()
	var lit := StandardMaterial3D.new()
	if tex:
		for m in [art, lit]:
			m.albedo_texture = tex
			m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		# Backglass and playfield: unshaded, i.e. exactly the colors of the picture, like a lit
		# screen. Shaded they were pale: the playfield faces up into the light, the bright colors
		# went over 1.0 and were clipped towards white.
		lit.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		lit.albedo_color = Color(0.95, 0.95, 0.95)
	else:
		var col := Color.from_hsv(_rng.randf(), 0.6, 0.8)
		art.albedo_color = col
		lit.albedo_color = col.lightened(0.3)
		lit.emission_enabled = true
		lit.emission = col * 0.4
	art.roughness = 0.75
	art.metallic_specular = 0.2   # no white sheen from the lights
	c.mi.set_surface_override_material(0, art)
	c.mi.set_surface_override_material(1, lit)
	c.grow = 0.0
	c.node.visible = true


# ---------------------------------------------------------------------------
# Textures (loaded by worker threads, handed over one per frame)

func _start_texture_loading() -> void:
	if not texture_folder.is_empty():
		var dir := DirAccess.open(texture_folder)
		if dir:
			for f in dir.get_files():
				if f.get_extension().to_lower() in TEX_EXT:
					_files.append(texture_folder.path_join(f))
	print("World: ", _files.size(), " cabinet textures in '", texture_folder, "'")
	if _files.is_empty():
		for c in _cabs:
			_show_cabinet(c, null)
		return
	_files.shuffle()
	for i in _cabs.size():
		_queue_texture(_cabs[i], _files[i % _files.size()])


func _queue_texture(c: Dictionary, path: String) -> void:
	if _tex_cache.has(path):   # already loaded for another cabinet
		_show_cabinet(c, _tex_cache[path])
		return
	if not _by_file.has(path):
		_by_file[path] = []
		var id := WorkerThreadPool.add_task(_load_image.bind(path), false, "cabinet texture")
		_tasks.append([id, path])
	_by_file[path].append(c)


func _load_image(path: String) -> void:
	# runs on a worker thread: no scene access here.
	# The kind of picture is taken from the file content, so a .png that really is a JPEG works too.
	var img: Image = null
	var data := FileAccess.get_file_as_bytes(path)
	if data.size() > 12:
		img = Image.new()
		var err := ERR_FILE_UNRECOGNIZED
		if data[0] == 0x89 and data[1] == 0x50:
			err = img.load_png_from_buffer(data)
		elif data[0] == 0xFF and data[1] == 0xD8:
			err = img.load_jpg_from_buffer(data)
		elif data.slice(0, 4).get_string_from_ascii() == "RIFF" and data.slice(8, 12).get_string_from_ascii() == "WEBP":
			err = img.load_webp_from_buffer(data)
		if err != OK or img.is_empty():
			img = null
	if img:
		if img.get_width() > 1024 or img.get_height() > 1024:
			img.resize(1024, 1024, Image.INTERPOLATE_LANCZOS)
		if img.get_format() != Image.FORMAT_RGB8:
			img.convert(Image.FORMAT_RGB8)
		img.generate_mipmaps()
	_mutex.lock()
	_results.append([path, img])
	_mutex.unlock()


func _take_loaded_texture() -> void:
	# finished tasks must be waited for once, then they are freed
	for i in range(_tasks.size() - 1, -1, -1):
		if WorkerThreadPool.is_task_completed(_tasks[i][0]):
			WorkerThreadPool.wait_for_task_completion(_tasks[i][0])
			_tasks.remove_at(i)
	_mutex.lock()
	var r: Array = [] if _results.is_empty() else _results.pop_front()
	_mutex.unlock()
	if r.is_empty():
		return
	var waiting: Array = _by_file.get(r[0], [])
	if r[1] == null:
		# not readable: these cabinets try another random picture (up to 3 times)
		print("World: could not read cabinet texture ", r[0])
		_by_file.erase(r[0])
		_files.erase(r[0])   # never pick this one again
		for c in waiting:
			c.tries += 1
			if c.tries <= 3 and not _files.is_empty():
				_queue_texture(c, _files[_rng.randi() % _files.size()])
			else:
				_show_cabinet(c, null)
		return
	var tex := ImageTexture.create_from_image(r[1])
	_tex_cache[r[0]] = tex
	_by_file.erase(r[0])
	for c in waiting:
		_show_cabinet(c, tex)


func _exit_tree() -> void:
	for t in _tasks:
		WorkerThreadPool.wait_for_task_completion(t[0])
	_tasks.clear()


# ---------------------------------------------------------------------------
# Meshes

# Pixel position in the 1024 x 1024 texture -> UV
static func _uv(x: float, y: float) -> Vector2:
	return Vector2(x / 1024.0, y / 1024.0)


# Adds a quad a-b-c-d (in order around the edge) facing "outward"
static func _quad(st: SurfaceTool, v: Array, uv: Array, outward: Vector3) -> void:
	var n: Vector3 = (v[1] - v[0]).cross(v[2] - v[0]).normalized()
	var n_out := n if n.dot(outward) > 0.0 else -n
	if n.dot(outward) > 0.0:
		# Godot draws clockwise faces as front faces: turn the order around
		v = [v[0], v[3], v[2], v[1]]
		if not uv.is_empty():
			uv = [uv[0], uv[3], uv[2], uv[1]]
	for idx in [0, 1, 2, 0, 2, 3]:
		st.set_normal(n_out)
		if not uv.is_empty():
			st.set_uv(uv[idx])
		st.add_vertex(v[idx])


func _make_cabinet_mesh() -> ArrayMesh:
	var art := SurfaceTool.new()    # surface 0: sides, front, backbox sides
	var lit := SurfaceTool.new()    # surface 1: backglass, playfield
	var dark := SurfaceTool.new()   # surface 2: back, bottom, backbox top and back
	for st in [art, lit, dark]:
		st.begin(Mesh.PRIMITIVE_TRIANGLES)

	var x := CW * 0.5
	var zf := -CL * 0.5               # front (coin door), points in the flight direction (-Z)
	var zb := CL * 0.5                # back
	var zbb := zb - BB_BOT_D          # front plane of the backbox (backglass)
	var y0 := HF + (HB - HF) * (zbb - zf) / CL   # playfield height under the backglass
	var y1 := y0 + BB_H
	var xb := x + 0.005               # backbox a hair wider than the body

	# cabinet sides: the texture's left end is the back on the right side, and the other way round
	_quad(art, [Vector3(x, HB, zb), Vector3(x, HF, zf), Vector3(x, 0, zf), Vector3(x, 0, zb)],
		[_uv(10, 8), _uv(544, 98), _uv(544, 269), _uv(10, 269)], Vector3.RIGHT)
	_quad(art, [Vector3(-x, HB, zb), Vector3(-x, HF, zf), Vector3(-x, 0, zf), Vector3(-x, 0, zb)],
		[_uv(542, 275), _uv(13, 366), _uv(13, 532), _uv(542, 532)], Vector3.LEFT)
	# front with the coin door
	_quad(art, [Vector3(x, HF, zf), Vector3(-x, HF, zf), Vector3(-x, 0, zf), Vector3(x, 0, zf)],
		[_uv(689, 11), _uv(1012, 11), _uv(1012, 238), _uv(689, 238)], Vector3.FORWARD)
	# backbox sides
	_quad(art, [Vector3(xb, y1, zbb + BB_TOP_D), Vector3(xb, y1, zbb), Vector3(xb, y0, zbb), Vector3(xb, y0, zb)],
		[_uv(563, 18), _uv(673, 18), _uv(673, 260), _uv(601, 260)], Vector3.RIGHT)
	_quad(art, [Vector3(-xb, y1, zbb), Vector3(-xb, y1, zbb + BB_TOP_D), Vector3(-xb, y0, zb), Vector3(-xb, y0, zbb)],
		[_uv(567, 289), _uv(675, 289), _uv(638, 528), _uv(567, 528)], Vector3.LEFT)

	# playfield: flippers at the front
	_quad(lit, [Vector3(x, HF, zf), Vector3(-x, HF, zf), Vector3(-x, y0, zbb), Vector3(x, y0, zbb)],
		[_uv(685, 1014), _uv(1014, 1014), _uv(1014, 316), _uv(685, 316)], Vector3.UP)
	# backglass
	_quad(lit, [Vector3(x, y1, zbb), Vector3(-x, y1, zbb), Vector3(-x, y0, zbb), Vector3(x, y0, zbb)],
		[_uv(9, 540), _uv(659, 540), _uv(659, 1016), _uv(9, 1016)], Vector3.FORWARD)

	# dark parts
	_quad(dark, [Vector3(x, HB, zb), Vector3(-x, HB, zb), Vector3(-x, 0, zb), Vector3(x, 0, zb)], [], Vector3.BACK)
	_quad(dark, [Vector3(x, 0, zf), Vector3(-x, 0, zf), Vector3(-x, 0, zb), Vector3(x, 0, zb)], [], Vector3.DOWN)
	_quad(dark, [Vector3(xb, y1, zbb), Vector3(-xb, y1, zbb), Vector3(-xb, y1, zbb + BB_TOP_D), Vector3(xb, y1, zbb + BB_TOP_D)], [], Vector3.UP)
	_quad(dark, [Vector3(xb, y1, zbb + BB_TOP_D), Vector3(-xb, y1, zbb + BB_TOP_D), Vector3(-xb, y0, zb), Vector3(xb, y0, zb)], [], Vector3.BACK)

	var mesh := ArrayMesh.new()
	art.commit(mesh)
	lit.commit(mesh)
	dark.commit(mesh)
	return mesh


# Golden wing like on the flying toaster: seven rounded feathers lying side by side, almost parallel, the front
# one longest (it forms the pointed wing tip), the ones behind shorter, every tip curling up.
# Root at the origin, the wing reaches out along +X (the left wing is mirrored).
func _make_wing_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for k in 7:
		var length := 1.0 - 0.12 * k
		var ang := deg_to_rad(2.0 + 2.5 * k)            # the back feathers a little more swept
		var dir := Vector3(cos(ang), 0, sin(ang))
		var root := Vector3(0.0, -0.016 * k, 0.05 * k - 0.12)
		var path: Array = []
		for i in 19:
			var t := i / 18.0
			path.append(root + dir * (1.15 * length * t) + Vector3(0, 0.10 * length * t + 0.30 * length * pow(t, 4.0), 0))
		_add_tube(st, path, 0.072, 0.012, 0.034, 0.008)   # wide enough to close into one wing
	st.index()
	st.generate_normals()
	return st.commit()


# Tapered tube along a path: half width (sideways) and half height go from w0/h0 at the start
# to w1/h1 at the end, 8 sides
func _add_tube(st: SurfaceTool, path: Array, w0: float, w1: float, h0: float, h1: float) -> void:
	var sides := 8
	var rings: Array = []
	var n := path.size()
	for i in n:
		var t := float(i) / (n - 1)
		var c: Vector3 = path[i]
		var tg: Vector3 = (path[mini(i + 1, n - 1)] - path[maxi(i - 1, 0)]).normalized()
		var side := Vector3.UP.cross(tg).normalized()
		var up := tg.cross(side)
		var k := pow(1.0 - t, 0.35)
		var w := w1 + (w0 - w1) * k
		var h := h1 + (h0 - h1) * k
		var ring: Array = []
		for j in sides:
			var a := TAU * j / sides
			ring.append(c + side * (w * cos(a)) + up * (h * sin(a)))
		rings.append(ring)
	for i in n - 1:
		for j in sides:
			var a: Vector3 = rings[i][j]
			var b: Vector3 = rings[i][(j + 1) % sides]
			var c: Vector3 = rings[i + 1][(j + 1) % sides]
			var d: Vector3 = rings[i + 1][j]
			for v in [a, c, b, a, d, c]:
				st.add_vertex(v)
