extends Node2D
class_name IsoWorldRenderer

## Renderer 2D Isometric Hand-Drawn Nusantara:
## - Pulau rumput pastel hangat ber-outline cokelat + tebing diorama
## - Jalan aspal menyambung 4 arah + trotoar krem + marka putus-putus + ZEBRA CROSS di perempatan!
## - Rel KRL tunggal rapi (ballast + bantalan kayu + rel baja)
## - Sungai biru animasi riak + jembatan berpagar

const TILE_W: float = 128.0
const TILE_H: float = 64.0
const OUTLINE_COL := Color("#5a3b24")

var grid_size: int = 18
var view_rot: int = 0 # 0, 1, 2, 3 (kelipatan 90 derajat)
var track_col: int = 8
var show_grid: bool = false

var road_lookup: Dictionary = {}
var river_lookup: Dictionary = {}
var bridge_lookup: Dictionary = {}
var custom_rail_lookup: Dictionary = {}

var ghost_gx: int = -1
var ghost_gy: int = -1
var ghost_w: int = 1
var ghost_h: int = 1
var ghost_valid: bool = true

var _wave_t: float = 0.0

func _process(delta: float) -> void:
	_wave_t += delta
	queue_redraw()

func rot_coord(gx: float, gy: float) -> Vector2:
	var n := float(grid_size - 1)
	match view_rot % 4:
		1: return Vector2(n - gy, gx)
		2: return Vector2(n - gx, n - gy)
		3: return Vector2(gy, n - gx)
		_: return Vector2(gx, gy)

func unrot_coord(rx: int, ry: int) -> Vector2i:
	var n := grid_size - 1
	match view_rot % 4:
		1: return Vector2i(ry, n - rx)
		2: return Vector2i(n - rx, n - ry)
		3: return Vector2i(n - ry, rx)
		_: return Vector2i(rx, ry)

func grid_to_iso(gx: float, gy: float) -> Vector2:
	var r := rot_coord(gx, gy)
	return Vector2((r.x - r.y) * (TILE_W * 0.5), (r.x + r.y) * (TILE_H * 0.5))

func iso_to_grid(world_pos: Vector2) -> Vector2i:
	var half_w := TILE_W * 0.5
	var half_h := TILE_H * 0.5
	var rx := int(floor((world_pos.x / half_w + world_pos.y / half_h) * 0.5))
	var ry := int(floor((world_pos.y / half_h - world_pos.x / half_w) * 0.5))
	return unrot_coord(rx, ry)

func _tile_poly(gx: float, gy: float, inset: float = 0.0) -> PackedVector2Array:
	var p0 := grid_to_iso(gx + inset, gy + inset)
	var p1 := grid_to_iso(gx + 1.0 - inset, gy + inset)
	var p2 := grid_to_iso(gx + 1.0 - inset, gy + 1.0 - inset)
	var p3 := grid_to_iso(gx + inset, gy + 1.0 - inset)
	return PackedVector2Array([p0, p1, p2, p3])

func _draw() -> void:
	var n := float(grid_size)
	# 1. Alas Diorama Pulau (Tebing Tanah + Rumput Pastel Hangat)
	var c_top := grid_to_iso(0.0, 0.0)
	var c_right := grid_to_iso(n, 0.0)
	var c_bot := grid_to_iso(n, n)
	var c_left := grid_to_iso(0.0, n)
	var cliff_h := Vector2(0, 34)

	# Tebing kiri-bawah & kanan-bawah
	draw_colored_polygon(PackedVector2Array([c_left, c_bot, c_bot + cliff_h, c_left + cliff_h]), Color("#a8825b"))
	draw_colored_polygon(PackedVector2Array([c_bot, c_right, c_right + cliff_h, c_bot + cliff_h]), Color("#8c6844"))
	draw_colored_polygon(PackedVector2Array([c_top, c_right, c_bot, c_left]), Color("#93c462"))

	# Variasi petak rumput halus bergaya ilustrasi
	for gx in range(grid_size):
		for gy in range(grid_size):
			if ((gx + gy) & 1) == 0:
				draw_colored_polygon(_tile_poly(gx, gy), Color(0.55, 0.76, 0.36, 0.32))
			if show_grid:
				var tp := _tile_poly(gx, gy)
				draw_polyline(PackedVector2Array([tp[0], tp[1], tp[2], tp[3], tp[0]]), Color(0.35, 0.23, 0.14, 0.18), 1.0)

	# Outline diorama pulau
	draw_polyline(PackedVector2Array([c_top, c_right, c_bot, c_left, c_top]), OUTLINE_COL, 3.0)
	draw_line(c_left, c_left + cliff_h, OUTLINE_COL, 3.0)
	draw_line(c_bot, c_bot + cliff_h, OUTLINE_COL, 3.0)
	draw_line(c_right, c_right + cliff_h, OUTLINE_COL, 3.0)
	draw_polyline(PackedVector2Array([c_left + cliff_h, c_bot + cliff_h, c_right + cliff_h]), OUTLINE_COL, 3.0)

	# 2. Sungai Biru + Riak Animasi
	for key in river_lookup.keys():
		var v: Vector2i = river_lookup[key]
		var wp := _tile_poly(v.x, v.y)
		draw_colored_polygon(wp, Color("#56b8e6"))
		# Garis riak air halus
		var cen := grid_to_iso(v.x + 0.5, v.y + 0.5)
		var shift := sin(_wave_t * 2.4 + float(v.x + v.y)) * 6.0
		draw_line(cen + Vector2(-18 + shift, -4), cen + Vector2(6 + shift, -4), Color("#a8e4fc"), 2.0)
		draw_line(cen + Vector2(-8 - shift, 6), cen + Vector2(16 - shift, 6), Color("#89d4f7"), 2.0)
		# Tepi sungai ber-outline hanya di sisi luar air
		if not river_lookup.has("%d,%d" % [v.x, v.y - 1]):
			draw_line(wp[0], wp[1], Color("#5a3b24"), 2.5)
		if not river_lookup.has("%d,%d" % [v.x + 1, v.y]):
			draw_line(wp[1], wp[2], Color("#5a3b24"), 2.5)
		if not river_lookup.has("%d,%d" % [v.x, v.y + 1]):
			draw_line(wp[2], wp[3], Color("#5a3b24"), 2.5)
		if not river_lookup.has("%d,%d" % [v.x - 1, v.y]):
			draw_line(wp[3], wp[0], Color("#5a3b24"), 2.5)

	# 3. Jalan Aspal Auto-Connect + Trotoar Krem + Marka Putih + Zebra Cross!
	for key in road_lookup.keys():
		var v: Vector2i = road_lookup[key]
		var is_br := bridge_lookup.has(key) or river_lookup.has(key)
		_draw_road_tile(v.x, v.y, is_br)

	# 4. Rel KRL Utama (1 Jalur Tunggal Rapi!)
	for gy in range(grid_size):
		_draw_rail_tile(track_col, gy, false)

	# 5. Rel Cabang
	for key in custom_rail_lookup.keys():
		var v: Vector2i = custom_rail_lookup[key]
		var has_ew := custom_rail_lookup.has("%d,%d" % [v.x - 1, v.y]) or custom_rail_lookup.has("%d,%d" % [v.x + 1, v.y]) or (v.x - 1 == track_col) or (v.x + 1 == track_col)
		var has_ns := custom_rail_lookup.has("%d,%d" % [v.x, v.y - 1]) or custom_rail_lookup.has("%d,%d" % [v.x, v.y + 1])
		_draw_rail_tile(v.x, v.y, has_ew and not has_ns)

	# 6. Ghost Preview Footprint
	if ghost_gx >= 0 and ghost_gy >= 0:
		var gcol := Color(0.22, 0.85, 0.38, 0.42) if ghost_valid else Color(0.95, 0.25, 0.25, 0.45)
		var bcol := Color("#16a34a") if ghost_valid else Color("#dc2626")
		var p0 := grid_to_iso(ghost_gx, ghost_gy)
		var p1 := grid_to_iso(ghost_gx + ghost_w, ghost_gy)
		var p2 := grid_to_iso(ghost_gx + ghost_w, ghost_gy + ghost_h)
		var p3 := grid_to_iso(ghost_gx, ghost_gy + ghost_h)
		draw_colored_polygon(PackedVector2Array([p0, p1, p2, p3]), gcol)
		draw_polyline(PackedVector2Array([p0, p1, p2, p3, p0]), bcol, 3.5)

func _draw_road_tile(gx: int, gy: int, is_bridge: bool) -> void:
	var has_n := road_lookup.has("%d,%d" % [gx, gy - 1])
	var has_s := road_lookup.has("%d,%d" % [gx, gy + 1])
	var has_w := road_lookup.has("%d,%d" % [gx - 1, gy])
	var has_e := road_lookup.has("%d,%d" % [gx + 1, gy])
	var deg := int(has_n) + int(has_s) + int(has_w) + int(has_e)

	# Alas Trotoar Krem (atau beton jembatan)
	var full_poly := _tile_poly(gx, gy)
	draw_colored_polygon(full_poly, Color("#cbd5e1") if is_bridge else Color("#dfd5c3"))

	# Aspal menyambung mulus ke setiap tetangga
	var asp_col := Color("#666e78")
	var ins := 0.14
	var mid_poly := _tile_poly(gx, gy, ins)
	draw_colored_polygon(mid_poly, asp_col)

	if has_n:
		draw_colored_polygon(PackedVector2Array([
			grid_to_iso(gx + ins, gy), grid_to_iso(gx + 1.0 - ins, gy),
			grid_to_iso(gx + 1.0 - ins, gy + ins + 0.02), grid_to_iso(gx + ins, gy + ins + 0.02)
		]), asp_col)
	if has_s:
		draw_colored_polygon(PackedVector2Array([
			grid_to_iso(gx + ins, gy + 1.0 - ins - 0.02), grid_to_iso(gx + 1.0 - ins, gy + 1.0 - ins - 0.02),
			grid_to_iso(gx + 1.0 - ins, gy + 1.0), grid_to_iso(gx + ins, gy + 1.0)
		]), asp_col)
	if has_w:
		draw_colored_polygon(PackedVector2Array([
			grid_to_iso(gx, gy + ins), grid_to_iso(gx + ins + 0.02, gy + ins),
			grid_to_iso(gx + ins + 0.02, gy + 1.0 - ins), grid_to_iso(gx, gy + 1.0 - ins)
		]), asp_col)
	if has_e:
		draw_colored_polygon(PackedVector2Array([
			grid_to_iso(gx + 1.0 - ins - 0.02, gy + ins), grid_to_iso(gx + 1.0, gy + ins),
			grid_to_iso(gx + 1.0, gy + 1.0 - ins), grid_to_iso(gx + 1.0 - ins - 0.02, gy + 1.0 - ins)
		]), asp_col)

	# Outline trotoar / pagar jembatan di sisi yang tidak menyambung jalan
	var edge_col := Color("#475569") if is_bridge else Color("#8a6d52")
	var ew := 3.5 if is_bridge else 1.8
	if not has_n: draw_line(full_poly[0], full_poly[1], edge_col, ew)
	if not has_e: draw_line(full_poly[1], full_poly[2], edge_col, ew)
	if not has_s: draw_line(full_poly[2], full_poly[3], edge_col, ew)
	if not has_w: draw_line(full_poly[3], full_poly[0], edge_col, ew)

	# Marka garis putih putus-putus di ruas lurus
	var mk_col := Color("#f1f5f9")
	if (has_n or has_s) and not (has_w or has_e):
		draw_line(grid_to_iso(gx + 0.5, gy + 0.22), grid_to_iso(gx + 0.5, gy + 0.78), mk_col, 2.5)
	elif (has_w or has_e) and not (has_n or has_s):
		draw_line(grid_to_iso(gx + 0.22, gy + 0.5), grid_to_iso(gx + 0.78, gy + 0.5), mk_col, 2.5)
	elif deg >= 3:
		# ZEBRA CROSS otomatis di setiap mulut pertigaan / perempatan persis gambar konsep!
		for k in [0.24, 0.37, 0.50, 0.63, 0.76]:
			if has_n:
				draw_line(grid_to_iso(gx + k, gy + 0.03), grid_to_iso(gx + k, gy + 0.14), mk_col, 2.6)
			if has_s:
				draw_line(grid_to_iso(gx + k, gy + 0.86), grid_to_iso(gx + k, gy + 0.97), mk_col, 2.6)
			if has_w:
				draw_line(grid_to_iso(gx + 0.03, gy + k), grid_to_iso(gx + 0.14, gy + k), mk_col, 2.6)
			if has_e:
				draw_line(grid_to_iso(gx + 0.86, gy + k), grid_to_iso(gx + 0.97, gy + k), mk_col, 2.6)

func _draw_rail_tile(gx: int, gy: int, is_ew: bool) -> void:
	# Ballast kerikil hangat
	var b_ins := 0.16
	if is_ew:
		draw_colored_polygon(PackedVector2Array([
			grid_to_iso(gx, gy + b_ins), grid_to_iso(gx + 1.0, gy + b_ins),
			grid_to_iso(gx + 1.0, gy + 1.0 - b_ins), grid_to_iso(gx, gy + 1.0 - b_ins)
		]), Color("#b8ab96"))
		for t in [0.12, 0.31, 0.50, 0.69, 0.88]:
			draw_line(grid_to_iso(gx + t, gy + 0.24), grid_to_iso(gx + t, gy + 0.76), Color("#6e4c34"), 4.0)
		for s in [0.34, 0.66]:
			draw_line(grid_to_iso(gx, gy + s), grid_to_iso(gx + 1.0, gy + s), Color("#475569"), 3.2)
			draw_line(grid_to_iso(gx, gy + s), grid_to_iso(gx + 1.0, gy + s), Color("#e2e8f0"), 1.5)
	else:
		draw_colored_polygon(PackedVector2Array([
			grid_to_iso(gx + b_ins, gy), grid_to_iso(gx + 1.0 - b_ins, gy),
			grid_to_iso(gx + 1.0 - b_ins, gy + 1.0), grid_to_iso(gx + b_ins, gy + 1.0)
		]), Color("#b8ab96"))
		for t in [0.12, 0.31, 0.50, 0.69, 0.88]:
			draw_line(grid_to_iso(gx + 0.24, gy + t), grid_to_iso(gx + 0.76, gy + t), Color("#6e4c34"), 4.0)
		for s in [0.34, 0.66]:
			draw_line(grid_to_iso(gx + s, gy), grid_to_iso(gx + s, gy + 1.0), Color("#475569"), 3.2)
			draw_line(grid_to_iso(gx + s, gy), grid_to_iso(gx + s, gy + 1.0), Color("#e2e8f0"), 1.5)
