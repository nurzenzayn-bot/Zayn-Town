extends RefCounted
class_name BuildingBuilder

## Pembangun arsitektur 3D beragam & realistis untuk semua 27 tipe bangunan Moyori.

static func _box(parent: Node3D, size: Vector3, pos: Vector3, mat: Material, rot_deg: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = size
	m.mesh = b
	m.material_override = mat
	m.position = pos
	if rot_deg != Vector3.ZERO:
		m.rotation_degrees = rot_deg
	parent.add_child(m)
	return m

static func _cyl(parent: Node3D, r_top: float, r_bot: float, h: float, pos: Vector3, mat: Material, segs: int = 12) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.top_radius = r_top
	c.bottom_radius = r_bot
	c.height = h
	c.radial_segments = segs
	m.mesh = c
	m.material_override = mat
	m.position = pos
	parent.add_child(m)
	return m

static func _prism(parent: Node3D, size: Vector3, pos: Vector3, mat: Material, rot_deg: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	var p := PrismMesh.new()
	p.size = size
	m.mesh = p
	m.material_override = mat
	m.position = pos
	if rot_deg != Vector3.ZERO:
		m.rotation_degrees = rot_deg
	parent.add_child(m)
	return m

static func _sphere(parent: Node3D, radius: float, height: float, pos: Vector3, mat: Material) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	var s := SphereMesh.new()
	s.radius = radius
	s.height = height
	s.radial_segments = 14
	s.rings = 8
	m.mesh = s
	m.material_override = mat
	m.position = pos
	parent.add_child(m)
	return m

static func _mat(col: Color, rough: float = 0.72, metal: float = 0.0, emit: bool = false, emit_col: Color = Color.BLACK, emit_energy: float = 0.0) -> StandardMaterial3D:
	var mt := StandardMaterial3D.new()
	mt.albedo_color = col
	mt.roughness = rough
	mt.metallic = metal
	if emit:
		mt.emission_enabled = true
		mt.emission = emit_col
		mt.emission_energy_multiplier = emit_energy
	return mt

static func build(holder: Node3D, b: Dictionary, tile_size: float, is_night: bool, window_mats: Array) -> void:
	var bid := str(b.get("id", "building"))
	var gw := float(b.get("origW", b.get("w", 1)))
	var gh := float(b.get("origH", b.get("h", 1)))
	var upg := int(b.get("upgradeLevel", 1))
	var zlv := int(b.get("zoneLevel", 1))
	var height_z := float(b.get("heightZ", 16.0))

	var bw := gw * tile_size * 0.86
	var bh := gh * tile_size * 0.86
	var world_h := clampf((height_z / 13.0) + (upg - 1) * 0.55 + (zlv - 1) * 0.30, 0.75, 8.4)

	var wall_col := Color(str(b.get("colorWall", "#f1f5f9")))
	var roof_col := Color(str(b.get("colorRoof", "#475569")))

	var wall_mat := _mat(wall_col, 0.80)
	var roof_mat := _mat(roof_col, 0.58)
	var concrete_mat := _mat(Color("#cbd5e1"), 0.88)
	var dark_mat := _mat(Color("#334155"), 0.65)
	var metal_mat := _mat(Color("#94a3b8"), 0.35, 0.65)
	var glass_mat := _mat(Color("#1e3a5f"), 0.16, 0.35, is_night, Color("#fde047"), 1.35 if is_night else 0.0)
	window_mats.append(glass_mat)

	# Alas beton/halaman tipis untuk setiap bangunan agar tampak menapak realistis
	_box(holder, Vector3(gw * tile_size * 0.94, 0.08, gh * tile_size * 0.94), Vector3(0, 0.04, 0), concrete_mat)

	match bid:
		"masjid":
			# Masjid Agung: dasar bertingkat + kubah utama + 4 menara sudut
			var base_h := 1.15 + (upg - 1) * 0.35
			_box(holder, Vector3(bw, base_h, bh), Vector3(0, base_h * 0.5 + 0.08, 0), _mat(Color("#f8fafc"), 0.75))
			_box(holder, Vector3(bw * 0.72, 0.32, bh * 0.72), Vector3(0, base_h + 0.22, 0), roof_mat)
			_box(holder, Vector3(bw + 0.05, 0.22, bh + 0.05), Vector3(0, base_h * 0.55, 0), glass_mat)
			var dome_r := minf(bw, bh) * 0.30
			_sphere(holder, dome_r, dome_r * 1.75, Vector3(0, base_h + 0.35 + dome_r * 0.55, 0), _mat(Color("#15803d"), 0.42, 0.15))
			_cyl(holder, 0.02, 0.04, 0.35, Vector3(0, base_h + 0.35 + dome_r * 1.45, 0), _mat(Color("#facc15"), 0.3, 0.8))
			# 4 Menara sudut
			var mx := bw * 0.44
			var mz := bh * 0.44
			var min_h := base_h + 1.05
			for sx in [-mx, mx]:
				for sz in [-mz, mz]:
					_cyl(holder, 0.13, 0.16, min_h, Vector3(sx, min_h * 0.5 + 0.08, sz), _mat(Color("#f1f5f9"), 0.7))
					_sphere(holder, 0.15, 0.24, Vector3(sx, min_h + 0.16, sz), _mat(Color("#16a34a"), 0.4))

		"zone_res":
			# Perumahan: atap genteng limas/pelana + teras + halaman hijau
			_box(holder, Vector3(gw * tile_size * 0.92, 0.09, gh * tile_size * 0.92), Vector3(0, 0.045, 0), _mat(Color("#65a30d"), 0.9))
			var house_h := 0.95 + (upg - 1) * 0.42
			_box(holder, Vector3(bw * 0.80, house_h, bh * 0.76), Vector3(0, house_h * 0.5 + 0.08, -0.08), wall_mat)
			_prism(holder, Vector3(bw * 0.88, 0.72, bh * 0.84), Vector3(0, house_h + 0.44, -0.08), roof_mat)
			# Jendela & teras depan
			_box(holder, Vector3(bw * 0.58, 0.28, bh * 0.78), Vector3(0, house_h * 0.55 + 0.08, -0.08), glass_mat)
			_box(holder, Vector3(bw * 0.45, 0.08, 0.36), Vector3(0, 0.72, bh * 0.42), roof_mat)

		"warteg", "angkringan", "cafe", "bakery", "ramen":
			# Kuliner / Ruko kecil: kanopi tenda miring + papan nama + jendela etalase
			var sh := 0.88 + (upg - 1) * 0.38
			_box(holder, Vector3(bw * 0.88, sh, bh * 0.82), Vector3(0, sh * 0.5 + 0.08, -0.06), wall_mat)
			_box(holder, Vector3(bw * 0.92, 0.14, bh * 0.86), Vector3(0, sh + 0.14, -0.06), roof_mat)
			# Kanopi depan miring
			_box(holder, Vector3(bw * 0.88, 0.07, 0.42), Vector3(0, 0.62, bh * 0.44), roof_mat, Vector3(18, 0, 0))
			# Papan nama di atap
			_box(holder, Vector3(bw * 0.76, 0.26, 0.08), Vector3(0, sh + 0.34, bh * 0.34), _mat(roof_col.lightened(0.15), 0.4, 0.0, is_night, roof_col, 1.0 if is_night else 0.0))
			# Etalase kaca
			_box(holder, Vector3(bw * 0.68, 0.34, 0.06), Vector3(0, 0.36, bh * 0.35), glass_mat)

		"minimarket":
			# Indomaret: lis tri-warna merah-biru-kuning + etalase terang
			var mh := 0.95 + (upg - 1) * 0.35
			_box(holder, Vector3(bw * 0.90, mh, bh * 0.84), Vector3(0, mh * 0.5 + 0.08, 0), _mat(Color("#f8fafc"), 0.7))
			_box(holder, Vector3(bw * 0.94, 0.11, bh * 0.88), Vector3(0, mh + 0.02, 0), _mat(Color("#dc2626"), 0.45))
			_box(holder, Vector3(bw * 0.94, 0.09, bh * 0.88), Vector3(0, mh - 0.08, 0), _mat(Color("#2563eb"), 0.45))
			_box(holder, Vector3(bw * 0.94, 0.07, bh * 0.88), Vector3(0, mh - 0.16, 0), _mat(Color("#facc15"), 0.45))
			_box(holder, Vector3(bw * 0.72, 0.42, bh * 0.86), Vector3(0, 0.36, 0), glass_mat)

		"spbu":
			# SPBU realistis: 4 tiang penyangga + kanopi lebar merah-putih + pompa bensin
			var ch := 1.15
			_box(holder, Vector3(bw * 0.94, 0.22, bh * 0.86), Vector3(0, ch, 0), _mat(Color("#dc2626"), 0.4))
			_box(holder, Vector3(bw * 0.96, 0.07, bh * 0.88), Vector3(0, ch - 0.12, 0), _mat(Color("#f8fafc"), 0.5))
			for px in [-bw * 0.34, bw * 0.34]:
				for pz in [-bh * 0.22, bh * 0.22]:
					_cyl(holder, 0.07, 0.08, ch, Vector3(px, ch * 0.5 + 0.04, pz), _mat(Color("#e2e8f0"), 0.4, 0.4))
			# 2 Pompa bensin
			_box(holder, Vector3(0.24, 0.46, 0.18), Vector3(-0.35, 0.31, 0), _mat(Color("#ef4444"), 0.5))
			_box(holder, Vector3(0.24, 0.46, 0.18), Vector3(0.35, 0.31, 0), _mat(Color("#ef4444"), 0.5))

		"hospital":
			# RS Kota: gedung bertingkat putih + palang merah 3D + landasan helipad
			var hh := 1.9 + (upg - 1) * 0.55
			_box(holder, Vector3(bw * 0.90, hh, bh * 0.86), Vector3(0, hh * 0.5 + 0.08, 0), _mat(Color("#ffffff"), 0.72))
			_box(holder, Vector3(bw * 0.94, 0.14, bh * 0.90), Vector3(0, hh + 0.12, 0), _mat(Color("#e2e8f0"), 0.7))
			for fl in range(maxi(2, int(hh / 0.72))):
				var wy := 0.42 + fl * 0.68
				if wy < hh - 0.25:
					_box(holder, Vector3(bw * 0.92, 0.22, bh * 0.88), Vector3(0, wy, 0), glass_mat)
			# Palang Merah 3D di atap & depan
			var red_m := _mat(Color("#dc2626"), 0.4, 0.0, is_night, Color("#ef4444"), 1.2 if is_night else 0.0)
			_box(holder, Vector3(0.85, 0.08, 0.24), Vector3(0, hh + 0.22, 0), red_m)
			_box(holder, Vector3(0.24, 0.08, 0.85), Vector3(0, hh + 0.22, 0), red_m)
			_box(holder, Vector3(0.46, 0.14, 0.08), Vector3(0, hh - 0.22, bh * 0.45), red_m)
			_box(holder, Vector3(0.14, 0.46, 0.08), Vector3(0, hh - 0.22, bh * 0.45), red_m)

		"powerplant":
			# Pembangkit Surya: 6 panel surya miring biru tua + gardu trafo
			_box(holder, Vector3(bw * 0.30, 0.62, bh * 0.68), Vector3(-bw * 0.30, 0.39, 0), _mat(Color("#eab308"), 0.6))
			var solar_mat := _mat(Color("#1d4ed8"), 0.22, 0.55)
			for ix in range(3):
				for iz in range(2):
					var sx := -0.05 + ix * 0.46
					var sz := -0.26 + iz * 0.52
					_box(holder, Vector3(0.38, 0.05, 0.40), Vector3(sx, 0.36, sz), solar_mat, Vector3(26, 0, 0))
					_cyl(holder, 0.03, 0.04, 0.28, Vector3(sx, 0.18, sz), metal_mat)

		"watertower":
			# Menara Air: 4 kaki baja miring + tangki silinder biru + atap kerucut
			var leg_h := 1.15
			for lx in [-0.28, 0.28]:
				for lz in [-0.28, 0.28]:
					_cyl(holder, 0.045, 0.055, leg_h, Vector3(lx, leg_h * 0.5 + 0.06, lz), metal_mat, 8)
			_cyl(holder, 0.46, 0.46, 0.72, Vector3(0, leg_h + 0.40, 0), _mat(Color("#0284c7"), 0.4, 0.2), 16)
			_cyl(holder, 0.04, 0.50, 0.32, Vector3(0, leg_h + 0.92, 0), _mat(Color("#0369a1"), 0.45), 16)

		"skyscraper":
			# Pencakar Langit: menara kaca bertingkat (setback) + antena berkedip
			var h1 := world_h * 0.66
			var h2 := world_h * 0.34
			var tower_glass := _mat(Color("#1e3a5f"), 0.18, 0.55, is_night, Color("#93c5fd"), 0.9 if is_night else 0.0)
			window_mats.append(tower_glass)
			_box(holder, Vector3(bw * 0.90, h1, bh * 0.90), Vector3(0, h1 * 0.5 + 0.08, 0), tower_glass)
			# Rangka kolom vertikal
			for sx in [-bw * 0.45, 0.0, bw * 0.45]:
				_box(holder, Vector3(0.10, h1 + 0.04, bh * 0.92), Vector3(sx, h1 * 0.5 + 0.08, 0), concrete_mat)
			_box(holder, Vector3(bw * 0.66, h2, bh * 0.66), Vector3(0, h1 + h2 * 0.5 + 0.08, 0), tower_glass)
			_box(holder, Vector3(bw * 0.70, 0.12, bh * 0.70), Vector3(0, h1 + h2 + 0.12, 0), roof_mat)
			_cyl(holder, 0.02, 0.10, 1.4, Vector3(0, h1 + h2 + 0.85, 0), metal_mat)
			_sphere(holder, 0.09, 0.18, Vector3(0, h1 + h2 + 1.56, 0), _mat(Color("#ef4444"), 0.2, 0.0, true, Color("#ef4444"), 2.0))

		"zone_ind":
			# Pabrik: gudang industri + 2 cerobong asap belang merah-putih
			var fh := 1.15 + (upg - 1) * 0.25
			_box(holder, Vector3(bw * 0.90, fh, bh * 0.82), Vector3(0, fh * 0.5 + 0.08, 0.12), _mat(Color("#cbd5e1"), 0.85))
			_prism(holder, Vector3(bw * 0.92, 0.42, bh * 0.40), Vector3(0, fh + 0.28, -0.18), dark_mat)
			_prism(holder, Vector3(bw * 0.92, 0.42, bh * 0.40), Vector3(0, fh + 0.28, 0.42), dark_mat)
			for cx in [-0.45, 0.45]:
				_cyl(holder, 0.12, 0.18, 2.35, Vector3(cx, 1.25, -bh * 0.34), _mat(Color("#94a3b8"), 0.7))
				_cyl(holder, 0.13, 0.14, 0.24, Vector3(cx, 2.15, -bh * 0.34), _mat(Color("#dc2626"), 0.5))

		"pasar":
			# Pasar Tradisional: atap hanggar kembar oranye + tenda kios warna-warni
			var ph := 0.95
			_box(holder, Vector3(bw * 0.88, ph, bh * 0.84), Vector3(0, ph * 0.5 + 0.08, 0), wall_mat)
			_prism(holder, Vector3(bw * 0.94, 0.58, bh * 0.44), Vector3(0, ph + 0.35, -bh * 0.22), roof_mat)
			_prism(holder, Vector3(bw * 0.94, 0.58, bh * 0.44), Vector3(0, ph + 0.35, bh * 0.22), roof_mat)
			_box(holder, Vector3(bw * 0.96, 0.10, 0.28), Vector3(0, 0.58, bh * 0.46), _mat(Color("#2563eb"), 0.6), Vector3(16, 0, 0))

		"firestation", "policestation":
			# Damkar / Polsek: gedung garasi + pintu besar + lampu sirine atap
			var sh := 1.15 + (upg - 1) * 0.32
			_box(holder, Vector3(bw * 0.90, sh, bh * 0.84), Vector3(0, sh * 0.5 + 0.08, 0), wall_mat)
			_box(holder, Vector3(bw * 0.94, 0.16, bh * 0.88), Vector3(0, sh + 0.14, 0), roof_mat)
			# 2 pintu garasi
			var door_col := Color("#b91c1c") if bid == "firestation" else Color("#1d4ed8")
			_box(holder, Vector3(bw * 0.34, 0.58, 0.08), Vector3(-bw * 0.22, 0.38, bh * 0.43), _mat(door_col, 0.5))
			_box(holder, Vector3(bw * 0.34, 0.58, 0.08), Vector3(bw * 0.22, 0.38, bh * 0.43), _mat(door_col, 0.5))
			# Lampu sirine
			_box(holder, Vector3(0.45, 0.14, 0.16), Vector3(0, sh + 0.28, 0), _mat(door_col, 0.2, 0.0, true, door_col, 1.8))

		"clocktower":
			# Menara Jam: menara ramping + 4 sisi jam putih + atap runcing
			var ch := 3.1 + (upg - 1) * 0.45
			_box(holder, Vector3(bw * 0.68, ch, bh * 0.68), Vector3(0, ch * 0.5 + 0.08, 0), _mat(Color("#b45309"), 0.78))
			_box(holder, Vector3(bw * 0.74, 0.55, bh * 0.74), Vector3(0, ch - 0.35, 0), _mat(Color("#fef3c7"), 0.5, 0.0, is_night, Color("#fde047"), 1.1 if is_night else 0.0))
			_cyl(holder, 0.02, bw * 0.46, 0.95, Vector3(0, ch + 0.52, 0), _mat(Color("#7c2d12"), 0.55), 4)

		"temple":
			# Kuil / Candi berundak 3 tingkat
			var th := 0.75
			_box(holder, Vector3(bw * 0.92, th, bh * 0.92), Vector3(0, th * 0.5 + 0.08, 0), _mat(Color("#64748b"), 0.85))
			_box(holder, Vector3(bw * 0.68, th, bh * 0.68), Vector3(0, th * 1.5 + 0.08, 0), _mat(Color("#475569"), 0.85))
			_box(holder, Vector3(bw * 0.44, th, bh * 0.44), Vector3(0, th * 2.5 + 0.08, 0), _mat(Color("#334155"), 0.85))
			_cyl(holder, 0.04, 0.36, 0.75, Vector3(0, th * 3.0 + 0.42, 0), _mat(Color("#1e293b"), 0.7), 6)

		"stadium":
			# Stadion Mini: dinding melingkar/kotak + lapangan hijau + 4 lampu sorot
			_box(holder, Vector3(bw * 0.96, 0.95, bh * 0.94), Vector3(0, 0.52, 0), _mat(Color("#e2e8f0"), 0.7))
			_box(holder, Vector3(bw * 0.74, 0.98, bh * 0.68), Vector3(0, 0.54, 0), _mat(Color("#16a34a"), 0.88))
			for lx in [-bw * 0.44, bw * 0.44]:
				for lz in [-bh * 0.42, bh * 0.42]:
					_cyl(holder, 0.05, 0.06, 1.9, Vector3(lx, 1.0, lz), metal_mat, 6)
					_box(holder, Vector3(0.28, 0.16, 0.12), Vector3(lx, 1.98, lz), _mat(Color("#fef9c3"), 0.2, 0.0, true, Color("#fef08a"), 2.0))

		"park":
			# Taman Kota: rumput rapi + air mancur tengah + 2 pohon rindang
			_box(holder, Vector3(bw * 0.94, 0.12, bh * 0.94), Vector3(0, 0.09, 0), _mat(Color("#4ade80"), 0.9))
			_cyl(holder, 0.26, 0.30, 0.16, Vector3(0, 0.20, 0), _mat(Color("#38bdf8"), 0.2))
			for tp in [Vector2(-0.34, -0.32), Vector2(0.32, 0.30)]:
				_cyl(holder, 0.06, 0.08, 0.42, Vector3(tp.x, 0.32, tp.y), _mat(Color("#78350f"), 0.9), 6)
				_sphere(holder, 0.30, 0.58, Vector3(tp.x, 0.68, tp.y), _mat(Color("#15803d"), 0.85))

		_:
			# Ruko Niaga / Sekolah / Perpustakaan / Arcade / Stasiun Cabang: fasad bertingkat + atap pelana/rim
			_box(holder, Vector3(bw, world_h, bh), Vector3(0, world_h * 0.5 + 0.08, 0), wall_mat)
			var floors := maxi(1, int(world_h / 0.78))
			for fl in range(floors):
				var wy := 0.44 + fl * 0.74
				if wy < world_h - 0.16:
					_box(holder, Vector3(bw + 0.04, 0.22, bh + 0.04), Vector3(0, wy, 0), glass_mat)
			_box(holder, Vector3(bw + 0.10, 0.16, bh + 0.10), Vector3(0, world_h + 0.12, 0), roof_mat)
			# Unit AC / detail atap
			_box(holder, Vector3(0.32, 0.22, 0.28), Vector3(bw * 0.22, world_h + 0.30, -bh * 0.18), concrete_mat)
