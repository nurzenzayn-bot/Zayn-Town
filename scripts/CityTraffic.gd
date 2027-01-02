extends Node3D
class_name CityTraffic

## Simulasi lalu lintas realistis khas Indonesia:
## - Pejalan kaki berjalan rapi di atas trotoar (pinggir kiri/kanan jalan), bukan di aspal.
## - Mobil melaju di 2 lajur terpisah (lajur kiri Indonesia) agar berpapasan mulus.
## - Anti-tabrak: jaga jarak aman, antre di belakang mobil lain, mengalah di perempatan,
##   dan berhenti otomatis di perlintasan saat KRL sedang melintas.

var _tile_size: float = 1.6
var _road_map: Dictionary = {} # Vector2i -> true
var _walkers: Array = []
var _cars: Array = []
var _rng := RandomNumberGenerator.new()

var _rail_x: float = -9999.0
var _train_ref: Node3D = null

const LANE_RATIO: float = 0.175      # 0.28 unit dari tengah aspal (2 lajur lega)
const SIDEWALK_RATIO: float = 0.425  # 0.68 unit dari tengah jalan (pas di trotoar krem!)

const SHIRT_COLORS: Array = [
	Color("#ef4444"), Color("#3b82f6"), Color("#10b981"),
	Color("#f59e0b"), Color("#a855f7"), Color("#ec4899"), Color("#f8fafc")
]
const CAR_COLORS: Array = [
	Color("#0ea5e9"), Color("#f59e0b"), Color("#ef4444"),
	Color("#22c55e"), Color("#f8fafc"), Color("#6366f1"), Color("#fb7185")
]

func set_rail_crossing(rail_world_x: float, train_node: Node3D) -> void:
	_rail_x = rail_world_x
	_train_ref = train_node

func rebuild_traffic(road_tiles: Array, tile_size: float, max_people: int = 44, max_cars: int = 18) -> void:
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

	# --- 1. PEJALAN KAKI (Rapi di Trotoar) ---
	var people_count := mini(max_people, maxi(6, valid_cells.size() / 2))
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.075
	head_mesh.height = 0.15
	head_mesh.radial_segments = 8
	head_mesh.rings = 5

	var body_mesh := CapsuleMesh.new()
	body_mesh.radius = 0.07
	body_mesh.height = 0.25
	body_mesh.radial_segments = 8

	var skin_mat := StandardMaterial3D.new()
	skin_mat.albedo_color = Color("#f5c29b")

	for i in range(people_count):
		var start_cell: Vector2i = valid_cells[rng.randi_range(0, valid_cells.size() - 1)]
		var nb := _pick_neighbor(start_cell, Vector2i(-999, -999), rng)
		if nb == start_cell:
			continue
		var person := Node3D.new()

		var body := MeshInstance3D.new()
		body.mesh = body_mesh
		var smat := StandardMaterial3D.new()
		smat.albedo_color = SHIRT_COLORS[i % SHIRT_COLORS.size()]
		body.material_override = smat
		body.position = Vector3(0, 0.20, 0)
		person.add_child(body)

		var head := MeshInstance3D.new()
		head.mesh = head_mesh
		head.material_override = skin_mat
		head.position = Vector3(0, 0.40, 0)
		person.add_child(head)

		var side_sign: float = 1.0 if (i % 2 == 0) else -1.0
		var jitter: float = rng.randf_range(-0.045, 0.045)
		var t0: float = rng.randf()
		var init_pos := _calc_sidewalk_pos(start_cell, nb, t0, side_sign, jitter)
		person.position = init_pos
		add_child(person)

		_walkers.append({
			"node": person,
			"cell": start_cell,
			"next": nb,
			"t": t0,
			"speed": rng.randf_range(0.45, 0.78),
			"phase": rng.randf_range(0.0, TAU),
			"side_sign": side_sign,
			"jitter": jitter,
			"pos": init_pos,
		})

	# --- 2. MOBIL / ANGKOT (2 Lajur Kiri Indonesia + Anti-Tabrak) ---
	var car_count := mini(max_cars, maxi(2, valid_cells.size() / 4))
	var car_body_mesh := BoxMesh.new()
	car_body_mesh.size = Vector3(0.28, 0.17, 0.50)
	var car_top_mesh := BoxMesh.new()
	car_top_mesh.size = Vector3(0.24, 0.12, 0.28)
	var lamp_mesh := BoxMesh.new()
	lamp_mesh.size = Vector3(0.22, 0.05, 0.03)

	var glass_mat := StandardMaterial3D.new()
	glass_mat.albedo_color = Color("#1e293b")
	var head_lamp_mat := StandardMaterial3D.new()
	head_lamp_mat.albedo_color = Color("#fef08a")
	head_lamp_mat.emission_enabled = true
	head_lamp_mat.emission = Color("#fde047")
	head_lamp_mat.emission_energy_multiplier = 0.8

	var used_spawn := {}
	for i in range(car_count):
		var start_cell: Vector2i = valid_cells[rng.randi_range(0, valid_cells.size() - 1)]
		var tries := 0
		while used_spawn.has(start_cell) and tries < 16:
			start_cell = valid_cells[rng.randi_range(0, valid_cells.size() - 1)]
			tries += 1
		used_spawn[start_cell] = true
		var nb := _pick_neighbor(start_cell, Vector2i(-999, -999), rng)
		if nb == start_cell:
			continue

		var car := Node3D.new()

		var b := MeshInstance3D.new()
		b.mesh = car_body_mesh
		var cmat := StandardMaterial3D.new()
		cmat.albedo_color = CAR_COLORS[i % CAR_COLORS.size()]
		cmat.roughness = 0.36
		b.material_override = cmat
		b.position = Vector3(0, 0.16, 0)
		car.add_child(b)

		var top := MeshInstance3D.new()
		top.mesh = car_top_mesh
		top.material_override = glass_mat
		top.position = Vector3(0, 0.29, -0.02)
		car.add_child(top)

		var hl := MeshInstance3D.new()
		hl.mesh = lamp_mesh
		hl.material_override = head_lamp_mat
		hl.position = Vector3(0, 0.15, 0.255)
		car.add_child(hl)

		var brake_mat := StandardMaterial3D.new()
		brake_mat.albedo_color = Color("#991b1b")
		brake_mat.emission_enabled = false
		brake_mat.emission = Color("#ef4444")
		brake_mat.emission_energy_multiplier = 1.6
		var bl := MeshInstance3D.new()
		bl.mesh = lamp_mesh
		bl.material_override = brake_mat
		bl.position = Vector3(0, 0.15, -0.255)
		car.add_child(bl)

		var t0: float = rng.randf_range(0.1, 0.85)
		var init_pos := _calc_lane_pos(start_cell, nb, t0)
		var fwd := _seg_dir(start_cell, nb)
		car.position = init_pos
		car.rotation.y = atan2(fwd.x, fwd.z)
		add_child(car)

		_cars.append({
			"node": car,
			"brake_mat": brake_mat,
			"cell": start_cell,
			"next": nb,
			"t": t0,
			"base_speed": rng.randf_range(1.15, 1.75),
			"cur_speed": 1.2,
			"pos": init_pos,
			"fwd": fwd,
			"wait_time": 0.0,
		})

func _seg_dir(a: Vector2i, b: Vector2i) -> Vector3:
	var d := Vector3(float(b.x - a.x), 0.0, float(b.y - a.y))
	if d.length_squared() < 0.0001:
		return Vector3(0.0, 0.0, 1.0)
	return d.normalized()

func _left_vec(fwd: Vector3) -> Vector3:
	# Di koordinat Godot (+X Timur, +Z Selatan, +Y Atas), vektor KIRI dari fwd adalah (fwd.z, 0, -fwd.x)
	return Vector3(fwd.z, 0.0, -fwd.x)

func _calc_lane_pos(a: Vector2i, b: Vector2i, t: float) -> Vector3:
	var pa := Vector3((a.x + 0.5) * _tile_size, 0.075, (a.y + 0.5) * _tile_size)
	var pb := Vector3((b.x + 0.5) * _tile_size, 0.075, (b.y + 0.5) * _tile_size)
	var fwd := _seg_dir(a, b)
	var lane_off := _left_vec(fwd) * (_tile_size * LANE_RATIO)
	return pa.lerp(pb, t) + lane_off

func _calc_sidewalk_pos(a: Vector2i, b: Vector2i, t: float, side_sign: float, jitter: float) -> Vector3:
	var pa := Vector3((a.x + 0.5) * _tile_size, 0.065, (a.y + 0.5) * _tile_size)
	var pb := Vector3((b.x + 0.5) * _tile_size, 0.065, (b.y + 0.5) * _tile_size)
	var fwd := _seg_dir(a, b)
	var lat := _left_vec(fwd) * (side_sign * (_tile_size * SIDEWALK_RATIO + jitter))
	return pa.lerp(pb, t) + lat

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

func _is_blocked_by_train(pos: Vector3, fwd: Vector3) -> bool:
	if _train_ref == null or not is_instance_valid(_train_ref):
		return false
	if absf(_train_ref.position.z - pos.z) > 4.6:
		return false
	# Cek apakah sedang bergerak mendekati sumbu rel X (belum berada di atas rel)
	var dx := _rail_x - pos.x
	if absf(dx) > 0.65 and absf(dx) < 1.55 and (dx * fwd.x) > 0.0:
		return true
	return false

func _process(delta: float) -> void:
	var dt := minf(delta, 0.05)

	# --- UPDATE PEJALAN KAKI (Selalu di Trotoar) ---
	for w in _walkers:
		var a: Vector2i = w["cell"]
		var b: Vector2i = w["next"]
		var fwd := _seg_dir(a, b)
		var cur_pos: Vector3 = w["pos"]
		var blocked := _is_blocked_by_train(cur_pos, fwd)
		if not blocked:
			w["t"] = float(w["t"]) + dt * float(w["speed"])
			w["phase"] = float(w["phase"]) + dt * 10.5
			if float(w["t"]) >= 1.0:
				w["t"] = 0.0
				var next_c := _pick_neighbor(b, a, _rng)
				w["cell"] = b
				w["next"] = next_c
				a = b
				b = next_c
				fwd = _seg_dir(a, b)

		var target_pos := _calc_sidewalk_pos(a, b, float(w["t"]), float(w["side_sign"]), float(w["jitter"]))
		cur_pos = cur_pos.lerp(target_pos, clampf(dt * 12.0, 0.0, 1.0))
		w["pos"] = cur_pos
		var node: Node3D = w["node"]
		var bob := 0.0 if blocked else absf(sin(float(w["phase"]))) * 0.045
		node.position = Vector3(cur_pos.x, 0.065 + bob, cur_pos.z)
		var target_yaw := atan2(fwd.x, fwd.z)
		node.rotation.y = lerp_angle(node.rotation.y, target_yaw, clampf(dt * 10.0, 0.0, 1.0))

	# --- UPDATE MOBIL (2 Lajur Kiri + Anti-Tabrak + Antre + Perlintasan KRL) ---
	var n_cars := _cars.size()
	for i in range(n_cars):
		var c: Dictionary = _cars[i]
		var my_pos: Vector3 = c["pos"]
		var my_fwd: Vector3 = c["fwd"]
		var my_left := _left_vec(my_fwd)

		var speed_mult := 1.0
		if _is_blocked_by_train(my_pos, my_fwd):
			speed_mult = 0.0
		else:
			for j in range(n_cars):
				if i == j:
					continue
				var o: Dictionary = _cars[j]
				var diff: Vector3 = o["pos"] - my_pos
				var dist_sq := diff.x * diff.x + diff.z * diff.z
				if dist_sq > 2.1 or dist_sq < 0.00001:
					continue
				var dist := sqrt(dist_sq)
				var dir_to := Vector3(diff.x / dist, 0.0, diff.z / dist)
				var ahead := dir_to.dot(my_fwd)
				if ahead <= 0.30:
					continue
				var lat_dist := absf(diff.dot(my_left))
				var same_dir := my_fwd.dot(o["fwd"]) > 0.55

				if same_dir and lat_dist < 0.34:
					# Mobil di depan pada lajur yang sama -> jaga jarak & antre!
					if dist < 0.72:
						speed_mult = 0.0
						break
					elif dist < 1.25:
						speed_mult = minf(speed_mult, (dist - 0.72) / 0.53)
				elif not same_dir and lat_dist < 0.44 and dist < 0.88:
					# Mobil memotong di persimpangan -> mengalah (tie-breaker anti-deadlock)
					var other_stopped: bool = float(o["cur_speed"]) < 0.15
					if (not other_stopped) or (j < i):
						speed_mult = 0.0
						break

		# Anti-deadlock kalau macet ekstrem di perempatan padat
		if speed_mult < 0.1:
			c["wait_time"] = float(c["wait_time"]) + dt
			if float(c["wait_time"]) > 3.2 and not _is_blocked_by_train(my_pos, my_fwd):
				speed_mult = 0.38
		else:
			c["wait_time"] = 0.0

		var target_spd := float(c["base_speed"]) * speed_mult
		var cur_spd := lerpf(float(c["cur_speed"]), target_spd, clampf(dt * 8.0, 0.0, 1.0))
		c["cur_speed"] = cur_spd

		# Lampu rem menyala merah saat mengerem/berhenti!
		var brake_mat: StandardMaterial3D = c["brake_mat"]
		brake_mat.emission_enabled = (speed_mult < 0.35)

		var a: Vector2i = c["cell"]
		var b: Vector2i = c["next"]
		c["t"] = float(c["t"]) + dt * cur_spd
		if float(c["t"]) >= 1.0:
			c["t"] = 0.0
			var next_c := _pick_neighbor(b, a, _rng)
			c["cell"] = b
			c["next"] = next_c
			a = b
			b = next_c

		var new_fwd := _seg_dir(a, b)
		c["fwd"] = new_fwd
		var target_pos := _calc_lane_pos(a, b, float(c["t"]))
		# Interpolasi halus agar belokan di persimpangan tidak patah/teleport
		my_pos = my_pos.lerp(target_pos, clampf(dt * 11.0, 0.0, 1.0))
		c["pos"] = my_pos

		var node: Node3D = c["node"]
		node.position = my_pos
		var target_yaw := atan2(new_fwd.x, new_fwd.z)
		node.rotation.y = lerp_angle(node.rotation.y, target_yaw, clampf(dt * 10.0, 0.0, 1.0))
