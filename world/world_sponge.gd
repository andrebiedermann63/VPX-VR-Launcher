extends Node3D
## The world around the launcher: you stand in the central chamber of a giant Menger sponge.
##
## - Geometry: world/menger_sponge.bin, generated offline by world/make_sponge.py
##   (level 4, 36 m edge, only the faces visible from the player area, shading baked in).
## - Colors: blue / violet walls, gold floors, deep blue void with stars, floating spheres.
## - The spheres drift slowly and randomly through the sponge (see "Drifting spheres" below).
##   Everything moves slowly and smoothly, so it stays comfortable in VR.

const MESH_PATH := "res://world/menger_sponge.bin"
# Godot only packs .bin files into the exe if the export filter includes "*.bin".
# As a fallback the file is also searched next to the exe:
#   <exe folder>/world/menger_sponge.bin   or   <exe folder>/menger_sponge.bin
const SPONGE_CENTER := Vector3(0, 1.6, 0)   # eye height: the tunnels line up with the horizon

const FOG_COLOR := Color(0.035, 0.04, 0.12)

# Floating spheres: position (world), radius, gold?
const SPHERES := [
	# a chain shrinking into the left tunnel
	[Vector3(-3.4, 3.1, -2.4), 0.42, false],
	[Vector3(-4.6, 3.35, -2.1), 0.34, false],
	[Vector3(-5.8, 3.55, -1.8), 0.27, false],
	[Vector3(-7.0, 3.7, -1.5), 0.21, false],
	[Vector3(-8.2, 3.8, -1.25), 0.165, false],
	[Vector3(-9.4, 3.87, -1.05), 0.13, false],
	[Vector3(-10.6, 3.92, -0.9), 0.1, false],
	[Vector3(-11.8, 3.95, -0.8), 0.08, false],
	# single spheres around the chamber, away from the panels
	[Vector3(4.6, 4.2, -4.8), 0.6, true],
	[Vector3(-4.8, -0.6, -4.2), 0.38, true],
	[Vector3(5.2, -1.4, -2.2), 0.32, false],
	[Vector3(2.8, 5.0, -2.6), 0.28, false],
	[Vector3(0.6, 3.6, 4.8), 0.7, true],
	[Vector3(-3.6, 4.4, 3.4), 0.36, false],
	[Vector3(4.2, 1.2, 4.0), 0.45, true],
]

# --- Drifting spheres ---------------------------------------------------------
# Each sphere glides along straight pieces from waypoint to waypoint (soft start and stop,
# then a short rest) and picks the next waypoint at random. A waypoint is only taken if the
# whole way there is allowed:
#   - inside the free space of the sponge: the big cross of the first level (central chamber +
#     the six tunnels, 12 m wide). It is completely empty, so no sphere ever touches a wall.
#   - never inside a vertical column around you (like the floor disc, only wider, endless up and
#     down). The table list, preview, captions and filters all stand inside this column, so a
#     sphere can never get between you and them: in front it only passes BEHIND the panels.
# If two spheres would touch, the moving one stops and chooses another way.
const COLUMN_CENTER := Vector2(0, -0.6)   # x, z: a bit forward, so the column hugs player + panels
const COLUMN_RADIUS := 3.0                # metres; the panel corners are ~2.4 m from the centre
const CROSS_HALF := 6.0                  # half width of the free cross (sponge edge 36 m / 3 / 2)
const SPONGE_HALF := 18.0
const WALL_MARGIN := 0.3
const SPEED_MIN := 0.2                   # m/s
const SPEED_MAX := 0.45
const REST_MAX := 4.0                    # seconds of rest at a waypoint (random 0 .. max)

var _spheres: Array = []   # dictionaries: node, r, from, to, t, dur, rest
var _rng := RandomNumberGenerator.new()
var _voxel_size := 0.444444
var _last_error := ""


func build(world_env: WorldEnvironment, old_light: Node3D) -> bool:
	print("World: building Menger sponge")
	# Sky first: even if something below fails you see that the world code ran
	if world_env:
		world_env.environment = _make_environment()
		print("World: environment set")
	else:
		push_warning("World: no WorldEnvironment node found")
	if old_light:
		old_light.visible = false

	var mesh := _load_sponge_mesh()
	if mesh == null:
		_show_error("Menger sponge could not be loaded:\n" + _last_error)
		return false
	print("World: sponge mesh loaded (", mesh.get_surface_count(), " surface)")

	var mat := ShaderMaterial.new()
	mat.shader = load("res://world/sponge.gdshader")
	mat.set_shader_parameter("fog_color", FOG_COLOR)
	mat.set_shader_parameter("voxel_size", _voxel_size)

	var sponge := MeshInstance3D.new()
	sponge.name = "MengerSponge"
	sponge.mesh = mesh
	sponge.material_override = mat
	sponge.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sponge.position = SPONGE_CENTER
	add_child(sponge)

	_build_platform()
	_build_spheres()
	_build_light()
	_build_reflection_probe()
	print("World: ready")
	return true


# Shows a red message in the room (visible in the headset too) and in the log
func _show_error(msg: String) -> void:
	push_error("World: " + msg.replace("\n", " "))
	var l := Label3D.new()
	l.text = msg
	l.modulate = Color(1, 0.35, 0.35)
	l.font_size = 48
	l.pixel_size = 0.002
	l.position = Vector3(0, 2.6, -1.9)
	add_child(l)


func _process(delta: float) -> void:
	delta = minf(delta, 0.1)   # no jumps after a hitch
	for s in _spheres:
		var node: Node3D = s.node
		if s.rest > 0.0:
			s.rest -= delta
			if s.rest <= 0.0:
				_pick_way(s)
			continue
		s.t = minf(1.0, s.t + delta / s.dur)
		var k: float = smoothstep(0.0, 1.0, s.t)   # soft start and stop
		var next: Vector3 = s.from.lerp(s.to, k)
		if _hits_other(s, next):
			# stop here and choose another way after a short break
			s.from = node.position
			s.to = node.position
			s.rest = 0.5 + _rng.randf() * 1.0
			continue
		node.position = next
		if s.t >= 1.0:
			s.from = s.to
			s.rest = _rng.randf() * REST_MAX


# True if a sphere with radius r at world position p is in an allowed place
func _sphere_allowed(p: Vector3, r: float) -> bool:
	# 1. free space of the sponge: at least two coordinates inside the middle third
	var q := (p - SPONGE_CENTER).abs()
	var lim := CROSS_HALF - r - WALL_MARGIN
	var inside := 0
	for v in [q.x, q.y, q.z]:
		if v > SPONGE_HALF - r - WALL_MARGIN:
			return false
		if v < lim:
			inside += 1
	if inside < 2:
		return false
	# 2. outside the column around the player and the panels
	if Vector2(p.x, p.z).distance_to(COLUMN_CENTER) < COLUMN_RADIUS + r:
		return false
	return true


func _way_allowed(a: Vector3, b: Vector3, r: float) -> bool:
	var steps := maxi(1, ceili(a.distance_to(b) / 0.05))
	for i in range(1, steps + 1):
		if not _sphere_allowed(a.lerp(b, float(i) / steps), r):
			return false
	return true


func _random_free_point() -> Vector3:
	# one of the seven parts of the cross: the chamber or one of the six tunnels
	var c := Vector3(_rng.randf_range(-1, 1), _rng.randf_range(-1, 1), _rng.randf_range(-1, 1)) * CROSS_HALF
	var axis := _rng.randi_range(-1, 2)   # -1 = chamber, 0/1/2 = tunnel along x/y/z
	if axis >= 0:
		c[axis] = _rng.randf_range(-SPONGE_HALF, SPONGE_HALF)
	return SPONGE_CENTER + c


func _pick_way(s: Dictionary) -> void:
	var pos: Vector3 = s.node.position
	for i in 40:
		var target := _random_free_point()
		var dist := pos.distance_to(target)
		if dist < 2.0 or dist > 12.0:
			continue
		if not _way_allowed(pos, target, s.r):
			continue
		s.from = pos
		s.to = target
		s.t = 0.0
		s.dur = dist / _rng.randf_range(SPEED_MIN, SPEED_MAX)
		s.rest = 0.0
		return
	s.rest = 1.0   # nothing found, try again in a second


func _touches_any(p: Vector3, r: float) -> bool:
	for o in _spheres:
		if p.distance_to(o.node.position) < r + o.r + 0.3:
			return true
	return false


func _hits_other(s: Dictionary, p: Vector3) -> bool:
	for o in _spheres:
		if is_same(o, s):
			continue
		var op: Vector3 = o.node.position
		var min_d: float = s.r + o.r + 0.15
		var now_d: float = s.node.position.distance_to(op)
		if p.distance_to(op) < min_d and p.distance_to(op) < now_d:
			return true   # would touch and is getting closer
	return false


# ---------------------------------------------------------------------------

func _load_sponge_mesh() -> ArrayMesh:
	var path := _find_mesh_file()
	if path.is_empty():
		_last_error = "menger_sponge.bin not found.\nPut it into the folder 'world' next to the exe\n(or export with the filter *.bin)."
		return null
	print("World: loading ", path)
	var data := FileAccess.get_file_as_bytes(path)
	if data.size() < 16 or data.slice(0, 4).get_string_from_ascii() != "MSP1":
		_last_error = path + " is damaged (" + str(data.size()) + " bytes)."
		return null
	_voxel_size = data.decode_float(12)

	var blocks: Array[PackedByteArray] = []
	var off := 16
	for i in 3:
		var n := data.decode_u32(off)
		off += 4
		blocks.append(data.slice(off, off + n))
		off += n

	# Positions: 8 byte header, then x, y, z as float32 (about 100'000 vertices, a few ms)
	var f := blocks[0].slice(8).to_float32_array()
	var verts := PackedVector3Array()
	verts.resize(f.size() / 3)
	for i in verts.size():
		verts[i] = Vector3(f[i * 3], f[i * 3 + 1], f[i * 3 + 2])
	var custom := blocks[1].to_float32_array()
	var indices := blocks[2].to_int32_array()
	if verts.is_empty() or custom.size() != verts.size() or indices.is_empty():
		_last_error = "unexpected sizes: %d vertices, %d shading values, %d indices" % [verts.size(), custom.size(), indices.size()]
		return null

	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_CUSTOM0] = custom
	arrays[Mesh.ARRAY_INDEX] = indices

	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {},
		Mesh.ARRAY_CUSTOM_R_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
	if mesh.get_surface_count() == 0:
		_last_error = "Godot rejected the mesh data."
		return null
	return mesh


func _find_mesh_file() -> String:
	var candidates := [MESH_PATH]
	var exe_dir := OS.get_executable_path().get_base_dir()
	candidates.append(exe_dir.path_join("world").path_join("menger_sponge.bin"))
	candidates.append(exe_dir.path_join("menger_sponge.bin"))
	for c in candidates:
		if FileAccess.file_exists(c):
			return c
	return ""


func _build_platform() -> void:
	# Dark disc under the player with a glowing gold ring, so you are not floating over the abyss
	var disc := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 1.4
	cyl.bottom_radius = 1.4
	cyl.height = 0.04
	cyl.radial_segments = 64
	disc.mesh = cyl
	var dm := StandardMaterial3D.new()
	dm.albedo_color = Color(0.06, 0.07, 0.17)
	dm.metallic = 0.6
	dm.roughness = 0.35
	disc.material_override = dm
	disc.position = Vector3(0, -0.02, 0)
	add_child(disc)

	var ring := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 1.37
	torus.outer_radius = 1.43
	torus.rings = 96
	torus.ring_segments = 8
	ring.mesh = torus
	var rm := StandardMaterial3D.new()
	rm.albedo_color = Color(0.0, 0.0, 0.0)
	rm.emission_enabled = true
	rm.emission = Color(0.95, 0.78, 0.35)
	rm.emission_energy_multiplier = 1.3   # a bit brighter than white -> soft glow
	ring.material_override = rm
	ring.position = Vector3(0, 0.0, 0)
	add_child(ring)


func _build_spheres() -> void:
	var sphere_mesh := SphereMesh.new()
	sphere_mesh.radius = 1.0
	sphere_mesh.height = 2.0
	sphere_mesh.radial_segments = 48
	sphere_mesh.rings = 24

	# Polished steel like a real pinball, and a few polished gold balls. They mirror the sponge
	# around them (reflection probe, see _build_reflection_probe()).
	var cream := StandardMaterial3D.new()   # (name kept: these were cream colored before)
	cream.albedo_color = Color(0.92, 0.93, 0.95)
	cream.metallic = 1.0
	cream.roughness = 0.06

	var gold := StandardMaterial3D.new()
	gold.albedo_color = Color(1.0, 0.78, 0.34)
	gold.metallic = 1.0
	gold.roughness = 0.1

	_rng.randomize()
	var i := 0
	for s in SPHERES:
		var m := MeshInstance3D.new()
		m.mesh = sphere_mesh
		m.material_override = gold if s[2] else cream
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		m.layers = 2   # not captured by the reflection probe (they move)
		m.position = s[0]
		m.scale = Vector3.ONE * s[1]
		add_child(m)
		var sp := {"node": m, "r": float(s[1]), "from": s[0], "to": s[0], "t": 1.0, "dur": 1.0,
			"rest": 0.5 + i * 0.7}   # start one after the other
		if not _sphere_allowed(s[0], s[1]):
			# start position in front of the panels: start somewhere else in the free space
			for k in 300:
				var p := _random_free_point()
				if _sphere_allowed(p, s[1]) and not _touches_any(p, s[1]):
					m.position = p
					sp.from = p
					sp.to = p
					break
		_spheres.append(sp)
		i += 1


# Takes one 360 degree picture of the sponge from the player's place at the start; metal
# surfaces (the balls) mirror it. Costs one extra render at the start, nothing afterwards.
func _build_reflection_probe() -> void:
	var probe := ReflectionProbe.new()
	probe.name = "SpongeReflections"
	probe.update_mode = ReflectionProbe.UPDATE_ONCE
	probe.size = Vector3(80, 80, 80)        # covers every place a ball can go
	probe.position = Vector3(0, 1.6, 0)     # eye height in the middle of the chamber
	probe.max_distance = 60.0
	probe.intensity = 1.0
	probe.cull_mask = 0xFFFFF & ~2           # without the balls themselves
	add_child(probe)


func _build_light() -> void:
	var sun := DirectionalLight3D.new()
	sun.light_color = Color(1.0, 0.93, 0.8)
	sun.light_energy = 1.3
	sun.shadow_enabled = false
	sun.rotation_degrees = Vector3(-55, 35, 0)
	add_child(sun)


func _make_environment() -> Environment:
	var sky_mat := ShaderMaterial.new()
	sky_mat.shader = load("res://world/void_sky.gdshader")
	var sky := Sky.new()
	sky.sky_material = sky_mat
	sky.radiance_size = Sky.RADIANCE_SIZE_32

	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.35, 0.4, 0.8)
	env.ambient_light_energy = 0.6
	env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR   # keeps the panel colors exact
	env.glow_enabled = true
	env.glow_intensity = 0.6
	env.glow_strength = 1.0
	env.glow_bloom = 0.0
	env.glow_hdr_threshold = 1.05   # only things brighter than white glow (ring, highlights)
	return env
