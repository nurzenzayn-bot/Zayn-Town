extends Node3D
class_name CityTraffic

## Simulasi kota hidup: warga berjalan kaki (orang 3D) dan mobil/angkot melaju di atas jalan aspal.

var _tile_size: float = 1.6
var _road_map: Dictionary = {} # Vector2i -> true
var _walkers: Array = [] # [{node, cell, next_cell, t, speed, phase, side_offset}]
var _cars: Array = []
var _rng := RandomNumberGenerator.new()    # [{node, cell, next_cell, t, speed}]

const SHIRT_COLORS: Array = [
	Color("#ef4444"), Color("#3b82f6"), Color("#10b981"),
	Color("#f59e0b"), Color("#a855f7"), Color("#ec4899"), Color("#f8fafc")
]
const CAR_COLORS: Array = [
	Color("#0ea5e9"), Color("#f59e0b"), Color("#ef4444"),
	Color("#22c55e"), Color("#e2e8f0"), Color("#6366f1")
]

func rebuild_traffic(road_tiles: Array, tile_size: float, max_people: int = 34, max_cars: int = 12) -> void:
	for c in get_children():
		c.queue_free()
	_walkers.clear()
	_cars.clear()
	_road_map.clear()
	_tile_size = tile_size

	var valid_cells: Array = []
	for pt in road_tiles:
		if pt is Array and pt.size() >= 2:
			var v := Vector2i(int(pt[0]), int(pt[1]))
			if not _road_map.has(v):
				_road_map[v] = true
				valid_cells.append(v)

	if valid_cells.size() < 2:
		return

	var rng := RandomNumberGenerator.new()
	rng.seed = valid_cells.size() * 7919 + 42

	var people_count := mini(max_people, maxi(6, valid_cells.size() / 2))
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.085
	head_mesh.height = 0.17
	head_mesh.radial_segments = 8
	head_mesh.rings = 5

	var body_mesh := CapsuleMesh.new()
	body_mesh.radius = 0.08
	body_mesh.height = 0.28
	body_mesh.radial_segments = 8

	var skin_mat := StandardMaterial3D.new()
	skin_mat.albedo_color = Color("#f5c29b")

	for i in range(people_count):
		var start_cell: Vector2i = valid_cells[rng.randi_range(0, valid_cells.size() - 1)]
		var nb := _pick_neighbor(start_cell, Vector2i(-999, -999), rng)
		var person := Node3D.new()

		var body := MeshInstance3D.new()
		body.mesh = body_mesh
		var smat := StandardMaterial3D.new()
		smat.albedo_color = SHIRT_COLORS[i % SHIRT_COLORS.size()]
		body.material_override = smat
		body.position = Vector3(0, 0.22, 0)
		person.add_child(body)

		var head := MeshInstance3D.new()
		head.mesh = head_mesh
		head.material_override = skin_mat
		head.position = Vector3(0, 0.44, 0)
		person.add_child(head)

		add_child(person)
		_walkers.append({
			"node": person,
			"prev": start_cell,
			"cell": start_cell,
			"next": nb,
			"t": rng.randf(),
			"speed": rng.randf_range(0.55, 0.95),
			"phase": rng.randf_range(0.0, TAU),
			"side": rng.randf_range(-0.48, 0.48),
		})

	# Mobil / Angkot
	var car_count := mini(max_cars, maxi(2, valid_cells.size() / 6))
	var car_body_mesh := BoxMesh.new()
	car_body_mesh.size = Vector3(0.36, 0.20, 0.62)
	var car_top_mesh := BoxMesh.new()
	car_top_mesh.size = Vector3(0.32, 0.14, 0.34)
	var glass_mat := StandardMaterial3D.new()
	glass_mat.albedo_color = Color("#1e293b")

	for i in range(car_count):
		var start_cell: Vector2i = valid_cells[rng.randi_range(0, valid_cells.size() - 1)]
		var nb := _pick_neighbor(start_cell, Vector2i(-999, -999), rng)
		var car := Node3D.new()

		var b := MeshInstance3D.new()
		b.mesh = car_body_mesh
		var cmat := StandardMaterial3D.new()
		cmat.albedo_color = CAR_COLORS[i % CAR_COLORS.size()]
		cmat.roughness = 0.38
		b.material_override = cmat
		b.position = Vector3(0, 0.19, 0)
		car.add_child(b)

		var top := MeshInstance3D.new()
		top.mesh = car_top_mesh
		top.material_override = glass_mat
		top.position = Vector3(0, 0.34, -0.02)
		car.add_child(top)

		add_child(car)
		_cars.append({
			"node": car,
			"prev": start_cell,
			"cell": start_cell,
			"next": nb,
			"t": rng.randf(),
			"speed": rng.randf_range(1.4, 2.2),
		})

func _pick_neighbor(cell: Vector2i, avoid: Vector2i, rng: RandomNumberGenerator) -> Vector2i:
	var dirs := [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
	var opts: Array = []
	var fallback: Array = []
	for d in dirs:
		var n: Vector2i = cell + d
		if _road_map.has(n):
			fallback.append(n)
			if n != avoid:
				opts.append(n)
	if not opts.is_empty():
		return opts[rng.randi_range(0, opts.size() - 1)]
	if not fallback.is_empty():
		return fallback[rng.randi_range(0, fallback.size() - 1)]
	return cell

func _process(delta: float) -> void:

	for w in _walkers:
		w["t"] = float(w["t"]) + delta * float(w["speed"])
		w["phase"] = float(w["phase"]) + delta * 11.0
		if float(w["t"]) >= 1.0:
			w["t"] = 0.0
			var cur: Vector2i = w["next"]
			var old: Vector2i = w["cell"]
			w["prev"] = old
			w["cell"] = cur
			w["next"] = _pick_neighbor(cur, old, _rng)
		var a: Vector2i = w["cell"]
		var b: Vector2i = w["next"]
		var pa := Vector3((a.x + 0.5) * _tile_size, 0.08, (a.y + 0.5) * _tile_size)
		var pb := Vector3((b.x + 0.5) * _tile_size, 0.08, (b.y + 0.5) * _tile_size)
		var pos := pa.lerp(pb, float(w["t"]))
		var side := float(w["side"])
		pos.x += side * 0.65
		pos.z += side * 0.45
		pos.y += absf(sin(float(w["phase"]))) * 0.055
		var node: Node3D = w["node"]
		node.position = pos

	for c in _cars:
		c["t"] = float(c["t"]) + delta * float(c["speed"])
		if float(c["t"]) >= 1.0:
			c["t"] = 0.0
			var cur: Vector2i = c["next"]
			var old: Vector2i = c["cell"]
			c["prev"] = old
			c["cell"] = cur
			c["next"] = _pick_neighbor(cur, old, _rng)
		var a: Vector2i = c["cell"]
		var b: Vector2i = c["next"]
		var pa := Vector3((a.x + 0.5) * _tile_size, 0.07, (a.y + 0.5) * _tile_size)
		var pb := Vector3((b.x + 0.5) * _tile_size, 0.07, (b.y + 0.5) * _tile_size)
		var node: Node3D = c["node"]
		node.position = pa.lerp(pb, float(c["t"]))
		var dir := pb - pa
		if dir.length_squared() > 0.001:
			node.rotation.y = atan2(dir.x, dir.z)
