extends Node2D
class_name IsoTraffic2D

## Lalu Lintas 2D Isometric Hand-Drawn:
## - Pejalan kaki berjalan rapi di trotoar (ber-outline cokelat)
## - Mobil/Angkot 2 lajur kiri Indonesia + anti-tabrak + berhenti di perlintasan rel
## - KRL Commuter 2D melaju mulus dan berhenti di Stasiun Utama (signal station_arrived)

signal station_arrived()

var renderer: IsoWorldRenderer = null
var _road_map: Dictionary = {}
var _walkers: Array = []
var _cars: Array = []
var _rng := RandomNumberGenerator.new()

var _track_col: int = 8
var _grid_size: int = 18
var _station_gy: float = 8.0
var _train_gy: float = -1.5
var _train_dir: float = 1.0
var _train_dwell: float = 0.0
var _train_stopped_pass: bool = false
var _train_sprite: Sprite2D = null
var _train_tex: Texture2D = null

const CAR_COLORS := [
	Color("#60a5fa"), Color("#fb923c"), Color("#f8fafc"),
	Color("#4ade80"), Color("#facc15"), Color("#f87171")
]
const SHIRT_COLORS := [
	Color("#ef4444"), Color("#3b82f6"), Color("#10b981"),
	Color("#f59e0b"), Color("#a855f7"), Color("#ec4899")
]

func setup_traffic(p_renderer: IsoWorldRenderer, road_tiles: Array, p_track_col: int, p_grid_size: int, p_station_gy: float, krl_tex: Texture2D) -> void:
	renderer = p_renderer
	_track_col = p_track_col
	_grid_size = p_grid_size
	_station_gy = p_station_gy
	_train_tex = krl_tex

	for c in get_children():
		c.queue_free()
	_walkers.clear()
	_cars.clear()
	_road_map.clear()

	# Setup KRL Sprite
	_train_gy = -1.5
	_train_dir = 1.0
	_train_dwell = 0.0
	_train_stopped_pass = false
	if _train_tex != null:
		_train_sprite = Sprite2D.new()
		_train_sprite.texture = _train_tex
		_train_sprite.scale = Vector2(0.72, 0.72)
		_train_sprite.offset = Vector2(0, -28)
		add_child(_train_sprite)

	var valid: Array = []
	for pt in road_tiles:
		if pt is Array and pt.size() >= 2:
			var v := Vector2i(int(pt[0]), int(pt[1]))
			if not _road_map.has(v):
				_road_map[v] = true
				valid.append(v)

	if valid.size() < 2:
		return

	_rng.seed = valid.size() * 7919 + 42

	# Pejalan kaki di trotoar
	var n_walk := mini(42, maxi(8, valid.size() / 2))
	for i in range(n_walk):
		var st: Vector2i = valid[_rng.randi_range(0, valid.size() - 1)]
		var nb := _pick_neighbor(st, Vector2i(-999, -999))
		if nb == st: continue
		_walkers.append({
			"a": st, "b": nb, "t": _rng.randf(),
			"speed": _rng.randf_range(0.38, 0.65),
			"side": 1.0 if (i % 2 == 0) else -1.0,
			"phase": _rng.randf_range(0.0, TAU),
			"col": SHIRT_COLORS[i % SHIRT_COLORS.size()],
			"gpos": Vector2(st.x + 0.5, st.y + 0.5),
		})

	# Mobil / Angkot 2 lajur kiri
	var n_car := mini(18, maxi(3, valid.size() / 4))
	var used := {}
	for i in range(n_car):
		var st: Vector2i = valid[_rng.randi_range(0, valid.size() - 1)]
		var tries := 0
		while used.has(st) and tries < 14:
			st = valid[_rng.randi_range(0, valid.size() - 1)]
			tries += 1
		used[st] = true
		var nb := _pick_neighbor(st, Vector2i(-999, -999))
		if nb == st: continue
		var fwd := Vector2(nb - st).normalized()
		_cars.append({
			"a": st, "b": nb, "t": _rng.randf_range(0.1, 0.85),
			"base_spd": _rng.randf_range(0.95, 1.45),
			"cur_spd": 1.0,
			"fwd": fwd,
			"gpos": _lane_gpos(st, nb, 0.5),
			"col": CAR_COLORS[i % CAR_COLORS.size()],
			"wait": 0.0,
			"braking": false,
		})

func get_train_node() -> Node2D:
	return _train_sprite

func _pick_neighbor(cell: Vector2i, avoid: Vector2i) -> Vector2i:
	var dirs := [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
	var opts: Array = []
	var fb: Array = []
	for d in dirs:
		var n: Vector2i = cell + d
		if _road_map.has(n):
			fb.append(n)
			if n != avoid:
				opts.append(n)
	if not opts.is_empty():
		return opts[_rng.randi_range(0, opts.size() - 1)]
	if not fb.is_empty():
		return fb[_rng.randi_range(0, fb.size() - 1)]
	return cell

func _left_2d(fwd: Vector2) -> Vector2:
	# Lajur kiri Indonesia dalam grid (x Timur, y Selatan): kiri = (fwd.y, -fwd.x)
	return Vector2(fwd.y, -fwd.x)

func _lane_gpos(a: Vector2i, b: Vector2i, t: float) -> Vector2:
	var pa := Vector2(a.x + 0.5, a.y + 0.5)
	var pb := Vector2(b.x + 0.5, b.y + 0.5)
	var fwd := (pb - pa).normalized()
	return pa.lerp(pb, t) + _left_2d(fwd) * 0.19

func _sidewalk_gpos(a: Vector2i, b: Vector2i, t: float, side: float) -> Vector2:
	var pa := Vector2(a.x + 0.5, a.y + 0.5)
	var pb := Vector2(b.x + 0.5, b.y + 0.5)
	var fwd := (pb - pa).normalized()
	return pa.lerp(pb, t) + _left_2d(fwd) * (side * 0.43)

func _blocked_by_train(gpos: Vector2, fwd: Vector2) -> bool:
	if absf(_train_gy - gpos.y) > 2.8:
		return false
	var dx := (float(_track_col) + 0.5) - gpos.x
	return absf(dx) > 0.45 and absf(dx) < 1.15 and (dx * fwd.x) > 0.0

func _process(delta: float) -> void:
	if renderer == null:
		return
	var dt := minf(delta, 0.05)

	# 1. Update KRL
	if _train_dwell > 0.0:
		_train_dwell -= dt
	else:
		var prev_y := _train_gy
		_train_gy += _train_dir * 3.1 * dt
		if not _train_stopped_pass:
			if (prev_y <= _station_gy and _train_gy >= _station_gy) or (prev_y >= _station_gy and _train_gy <= _station_gy):
				_train_gy = _station_gy
				_train_dwell = 2.4
				_train_stopped_pass = true
				station_arrived.emit()
		if _train_gy > float(_grid_size) + 1.5:
			_train_dir = -1.0
			_train_stopped_pass = false
		elif _train_gy < -1.5:
			_train_dir = 1.0
			_train_stopped_pass = false

	if _train_sprite != null:
		_train_sprite.position = renderer.grid_to_iso(float(_track_col) + 0.5, _train_gy)
		var p_now := renderer.grid_to_iso(float(_track_col) + 0.5, _train_gy)
		var p_nxt := renderer.grid_to_iso(float(_track_col) + 0.5, _train_gy + _train_dir * 0.2)
		_train_sprite.flip_h = (p_nxt.x < p_now.x)
		_train_sprite.z_index = int(p_now.y)

	# 2. Update Pejalan Kaki (Trotoar)
	for w in _walkers:
		var a: Vector2i = w["a"]
		var b: Vector2i = w["b"]
		var fwd := Vector2(b - a).normalized()
		if not _blocked_by_train(w["gpos"], fwd):
			w["t"] = float(w["t"]) + dt * float(w["speed"])
			w["phase"] = float(w["phase"]) + dt * 10.0
			if float(w["t"]) >= 1.0:
				w["t"] = 0.0
				var nc := _pick_neighbor(b, a)
				w["a"] = b
				w["b"] = nc
				a = b
				b = nc
		var tgt := _sidewalk_gpos(a, b, float(w["t"]), float(w["side"]))
		w["gpos"] = (w["gpos"] as Vector2).lerp(tgt, clampf(dt * 12.0, 0.0, 1.0))

	# 3. Update Mobil 2 Lajur Anti-Tabrak
	var nc_cars := _cars.size()
	for i in range(nc_cars):
		var c: Dictionary = _cars[i]
		var gp: Vector2 = c["gpos"]
		var fwd: Vector2 = c["fwd"]
		var left := _left_2d(fwd)
		var mult := 1.0
		if _blocked_by_train(gp, fwd):
			mult = 0.0
		else:
			for j in range(nc_cars):
				if i == j: continue
				var o: Dictionary = _cars[j]
				var diff: Vector2 = o["gpos"] - gp
				var d := diff.length()
				if d > 0.95 or d < 0.001: continue
				var ahead := (diff / d).dot(fwd)
				if ahead <= 0.30: continue
				var lat := absf(diff.dot(left))
				var same := fwd.dot(o["fwd"]) > 0.55
				if same and lat < 0.24:
					if d < 0.48:
						mult = 0.0
						break
					elif d < 0.85:
						mult = minf(mult, (d - 0.48) / 0.37)
				elif not same and lat < 0.32 and d < 0.62:
					if float(o["cur_spd"]) > 0.15 or j < i:
						mult = 0.0
						break

		if mult < 0.1:
			c["wait"] = float(c["wait"]) + dt
			if float(c["wait"]) > 3.0 and not _blocked_by_train(gp, fwd):
				mult = 0.35
		else:
			c["wait"] = 0.0

		c["braking"] = (mult < 0.35)
		c["cur_spd"] = lerpf(float(c["cur_spd"]), float(c["base_spd"]) * mult, clampf(dt * 8.0, 0.0, 1.0))

		var a: Vector2i = c["a"]
		var b: Vector2i = c["b"]
		c["t"] = float(c["t"]) + dt * float(c["cur_spd"])
		if float(c["t"]) >= 1.0:
			c["t"] = 0.0
			var nc := _pick_neighbor(b, a)
			c["a"] = b
			c["b"] = nc
			a = b
			b = nc
		c["fwd"] = Vector2(b - a).normalized()
		var tgt := _lane_gpos(a, b, float(c["t"]))
		c["gpos"] = gp.lerp(tgt, clampf(dt * 11.0, 0.0, 1.0))

	queue_redraw()

func _draw() -> void:
	if renderer == null:
		return
	# Gambar pejalan kaki 2D kartun ber-outline
	for w in _walkers:
		var gp: Vector2 = w["gpos"]
		var p := renderer.grid_to_iso(gp.x, gp.y)
		var bob := absf(sin(float(w["phase"]))) * 2.5
		draw_circle(p + Vector2(0, 1), 3.2, Color(0, 0, 0, 0.22))
		draw_circle(p + Vector2(0, -5 - bob), 3.8, Color("#4a2e19"))
		draw_circle(p + Vector2(0, -5 - bob), 2.8, w["col"])
		draw_circle(p + Vector2(0, -10.5 - bob), 3.2, Color("#4a2e19"))
		draw_circle(p + Vector2(0, -10.5 - bob), 2.2, Color("#f5c29b"))

	# Gambar mobil / angkot 2D isometrik ber-outline cokelat
	for c in _cars:
		var gp: Vector2 = c["gpos"]
		var fwd: Vector2 = c["fwd"]
		var p := renderer.grid_to_iso(gp.x, gp.y)
		var p2 := renderer.grid_to_iso(gp.x + fwd.x * 0.2, gp.y + fwd.y * 0.2)
		var dir2 := (p2 - p).normalized()
		var perp := Vector2(-dir2.y, dir2.x)

		var L := 11.0
		var W := 6.0
		var H := Vector2(0, -7.0)
		var fl := p + dir2 * L + perp * W
		var fr := p + dir2 * L - perp * W
		var br := p - dir2 * L - perp * W
		var bl := p - dir2 * L + perp * W

		# Bayangan lembut
		draw_colored_polygon(PackedVector2Array([fl + Vector2(0, 2), fr + Vector2(0, 2), br + Vector2(0, 2), bl + Vector2(0, 2)]), Color(0, 0, 0, 0.24))
		# Badan mobil
		var col: Color = c["col"]
		draw_colored_polygon(PackedVector2Array([fl, fr, br, bl]), col.darkened(0.18))
		draw_colored_polygon(PackedVector2Array([fl + H, fr + H, br + H, bl + H]), col)
		# Kaca atap
		var roof := PackedVector2Array([
			p + dir2 * 4.5 + perp * 4.2 + H + Vector2(0, -3.5),
			p + dir2 * 4.5 - perp * 4.2 + H + Vector2(0, -3.5),
			p - dir2 * 5.5 - perp * 4.2 + H + Vector2(0, -3.5),
			p - dir2 * 5.5 + perp * 4.2 + H + Vector2(0, -3.5),
		])
		draw_colored_polygon(roof, Color("#334155"))
		draw_polyline(PackedVector2Array([fl + H, fr + H, br + H, bl + H, fl + H]), Color("#4a2e19"), 1.6)
		# Lampu rem merah saat mengerem
		if bool(c["braking"]):
			draw_circle(p - dir2 * L + Vector2(0, -4), 2.5, Color("#ef4444"))
