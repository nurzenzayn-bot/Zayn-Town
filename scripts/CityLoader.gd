extends Node3D
class_name CityLoader

## Zayn Town — Memuat cetak biru JSON `moyori-godot4-v1` langsung menjadi kota 3D.
## Untuk memakai aset 3D kustom (.glb/.tscn), cukup daftarkan ID bangunan di CUSTOM_SCENES di bawah.

const TILE_SIZE: float = 1.6
const DEFAULT_BLUEPRINT_PATH: String = "res://data/sample_city_godot4.json"

## Contoh pemetaan aset 3D kustom:
## "warteg": "res://models/warteg.glb",
## "masjid": "res://models/masjid.glb",
const CUSTOM_SCENES: Dictionary = {}

@export var camera_rig_path: NodePath
@export var sun_light_path: NodePath
@export var world_env_path: NodePath
@export var updater_path: NodePath

@onready var city_root: Node3D = $CityRoot
@onready var hud_title: Label = $HUD/TopBar/HBox/TitleLabel
@onready var hud_stats: Label = $HUD/TopBar/HBox/StatsLabel
@onready var file_dialog: FileDialog = $HUD/FileDialog
@onready var btn_import: Button = $HUD/TopBar/HBox/ImportButton
@onready var btn_follow: Button = $HUD/TopBar/HBox/FollowButton
@onready var btn_night: Button = $HUD/TopBar/HBox/NightButton
@onready var btn_reset: Button = $HUD/TopBar/HBox/ResetButton
@onready var btn_update: Button = $HUD/TopBar/HBox/UpdateButton

@onready var update_overlay: ColorRect = $HUD/UpdateOverlay
@onready var update_info_label: Label = $HUD/UpdateOverlay/Center/Panel/Margin/VBox/InfoLabel
@onready var update_status_text: RichTextLabel = $HUD/UpdateOverlay/Center/Panel/Margin/VBox/StatusText
@onready var update_progress_bar: ProgressBar = $HUD/UpdateOverlay/Center/Panel/Margin/VBox/ProgressBar
@onready var update_progress_label: Label = $HUD/UpdateOverlay/Center/Panel/Margin/VBox/ProgressLabel
@onready var btn_download_update: Button = $HUD/UpdateOverlay/Center/Panel/Margin/VBox/ActionsRow/DownloadUpdateButton
@onready var btn_apply_update: Button = $HUD/UpdateOverlay/Center/Panel/Margin/VBox/ActionsRow/ApplyUpdateButton
@onready var btn_recheck_update: Button = $HUD/UpdateOverlay/Center/Panel/Margin/VBox/ActionsRow/RecheckButton
@onready var btn_open_folder: Button = $HUD/UpdateOverlay/Center/Panel/Margin/VBox/FooterRow/OpenFolderButton
@onready var btn_open_github: Button = $HUD/UpdateOverlay/Center/Panel/Margin/VBox/FooterRow/OpenGitHubButton
@onready var btn_close_update: Button = $HUD/UpdateOverlay/Center/Panel/Margin/VBox/FooterRow/CloseUpdateButton

var _camera_rig: CameraRig = null
var _sun_light: DirectionalLight3D = null
var _world_env: WorldEnvironment = null
var _updater: GitHubUpdater = null
var _active_train: TrainController = null
var _current_grid_size: int = 16
var _is_night: bool = false
var _update_downloaded_this_session: bool = false

func _ready() -> void:
	if not camera_rig_path.is_empty():
		_camera_rig = get_node(camera_rig_path) as CameraRig
	if not sun_light_path.is_empty():
		_sun_light = get_node(sun_light_path) as DirectionalLight3D
	if not world_env_path.is_empty():
		_world_env = get_node(world_env_path) as WorldEnvironment
	if not updater_path.is_empty():
		_updater = get_node(updater_path) as GitHubUpdater

	btn_import.pressed.connect(_on_import_pressed)
	btn_follow.pressed.connect(_on_follow_pressed)
	btn_night.pressed.connect(_on_night_pressed)
	btn_reset.pressed.connect(_on_reset_pressed)
	btn_update.pressed.connect(_on_update_button_pressed)
	file_dialog.file_selected.connect(_on_json_file_selected)

	btn_download_update.pressed.connect(_on_download_update_pressed)
	btn_apply_update.pressed.connect(_on_apply_update_pressed)
	btn_recheck_update.pressed.connect(_on_recheck_update_pressed)
	btn_open_folder.pressed.connect(_on_open_folder_pressed)
	btn_open_github.pressed.connect(_on_open_github_pressed)
	btn_close_update.pressed.connect(_on_close_update_pressed)

	if _updater != null:
		_updater.check_started.connect(_on_updater_check_started)
		_updater.check_completed.connect(_on_updater_check_completed)
		_updater.check_failed.connect(_on_updater_check_failed)
		_updater.download_started.connect(_on_updater_download_started)
		_updater.download_progress.connect(_on_updater_download_progress)
		_updater.download_completed.connect(_on_updater_download_completed)
		_updater.download_failed.connect(_on_updater_download_failed)
		update_info_label.text = "Repo: %s (branch: %s)  |  v%s" % [
			_updater.get_repo_slug(),
			_updater.github_branch,
			_updater.get_app_version()
		]

	var blueprint_path: String = DEFAULT_BLUEPRINT_PATH
	if _updater != null:
		var updated_bp: String = _updater.get_extracted_file_path("data/sample_city_godot4.json")
		if not updated_bp.is_empty():
			blueprint_path = updated_bp
	load_city_from_file(blueprint_path)

func _on_import_pressed() -> void:
	file_dialog.popup_centered_ratio(0.65)

func _on_json_file_selected(path: String) -> void:
	load_city_from_file(path)

func _on_follow_pressed() -> void:
	if _camera_rig == null or _active_train == null:
		return
	if _camera_rig.is_following():
		_camera_rig.focus_on_grid(_current_grid_size, TILE_SIZE)
		btn_follow.text = "Tur Kereta"
	else:
		_camera_rig.set_follow_target(_active_train)
		btn_follow.text = "Lepas Kamera"

func _on_reset_pressed() -> void:
	if _camera_rig != null:
		_camera_rig.focus_on_grid(_current_grid_size, TILE_SIZE)
		btn_follow.text = "Tur Kereta"

func _on_night_pressed() -> void:
	_is_night = not _is_night
	btn_night.text = "Mode Siang" if _is_night else "Mode Malam"
	if _sun_light != null:
		_sun_light.light_energy = 0.28 if _is_night else 1.25
		_sun_light.light_color = Color("#7ea6ff") if _is_night else Color("#fff7e8")
	if _world_env != null and _world_env.environment != null:
		_world_env.environment.ambient_light_energy = 0.22 if _is_night else 0.55
		_world_env.environment.background_color = Color("#0f172a") if _is_night else Color("#cde3f5")

func load_city_from_file(path: String) -> void:
	if not FileAccess.file_exists(path):
		hud_stats.text = "File tidak ditemukan: " + path
		return
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		hud_stats.text = "Gagal membuka file JSON."
		return
	var parsed = JSON.parse_string(file.get_as_text())
	file.close()
	if typeof(parsed) != TYPE_DICTIONARY:
		hud_stats.text = "Format JSON tidak valid."
		return
	build_city(parsed as Dictionary)

func build_city(data: Dictionary) -> void:
	for child in city_root.get_children():
		child.queue_free()
	_active_train = null

	var grid_size: int = int(data.get("gridSize", 16))
	_current_grid_size = grid_size
	var track_col: int = int(data.get("trackCol", grid_size / 2))
	var theme_str: String = str(data.get("theme", "indo"))
	var station_name: String = str(data.get("stationName", "Zayn Town"))
	var station_rect: Dictionary = data.get("stationRect", {"x": track_col - 1, "y": grid_size / 2 - 1, "w": 2, "h": 2})

	hud_title.text = station_name + (" [KRL]" if theme_str == "indo" else " [JP]")
	var stats: Dictionary = data.get("stats", {})
	var pop_val: int = int(stats.get("population", 0))
	var bld_count: int = (data.get("buildings", []) as Array).size()
	hud_stats.text = "Peta %dx%d  |  %d bangunan  |  Penduduk: %d" % [grid_size, grid_size, bld_count, pop_val]

	# 1. Dasar tanah hijau
	_build_ground(grid_size)

	# 2. Sungai (riverTiles + customRiverTiles)
	var river_set: Dictionary = {}
	for pt in data.get("riverTiles", []):
		if pt is Array and pt.size() >= 2:
			river_set["%d,%d" % [int(pt[0]), int(pt[1])]] = Vector2i(int(pt[0]), int(pt[1]))
	for pt in data.get("customRiverTiles", []):
		if pt is Array and pt.size() >= 2:
			river_set["%d,%d" % [int(pt[0]), int(pt[1])]] = Vector2i(int(pt[0]), int(pt[1]))
	_build_river(river_set.values())

	# 3. Jalan aspal & jembatan
	var bridge_set: Dictionary = {}
	for pt in data.get("bridgeTiles", []):
		if pt is Array and pt.size() >= 2:
			bridge_set["%d,%d" % [int(pt[0]), int(pt[1])]] = true
	_build_roads(data.get("roadTiles", []), bridge_set, river_set)

	# 4. Rel utama + rel cabang kustom
	_build_main_railway(grid_size, track_col, river_set)
	_build_custom_rails(data.get("customRailTiles", []))

	# 5. Stasiun utama (peron & kanopi)
	_build_station(station_rect, theme_str == "indo")

	# 6. Pohon hutan kustom
	_build_trees(data.get("customTreeTiles", []))

	# 7. Semua bangunan kota
	for b in data.get("buildings", []):
		if b is Dictionary:
			_build_building(b as Dictionary)

	# 8. Kereta 3 gerbong di jalur utama
	var train := TrainController.new()
	city_root.add_child(train)
	var station_center_z := (float(station_rect.get("y", grid_size / 2)) + float(station_rect.get("h", 2)) * 0.5) * TILE_SIZE
	train.setup_train((track_col + 0.5) * TILE_SIZE, -2.5 * TILE_SIZE, (grid_size + 2.5) * TILE_SIZE, station_center_z, theme_str == "indo")
	_active_train = train

	if _camera_rig != null:
		_camera_rig.focus_on_grid(grid_size, TILE_SIZE)
		btn_follow.text = "Tur Kereta"

func _build_ground(grid_size: int) -> void:
	var size_world := grid_size * TILE_SIZE
	var mesh_inst := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(size_world + 2.0, 0.5, size_world + 2.0)
	mesh_inst.mesh = box
	mesh_inst.position = Vector3(size_world * 0.5, -0.25, size_world * 0.5)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color("#8fb978")
	mat.roughness = 0.92
	mesh_inst.material_override = mat
	city_root.add_child(mesh_inst)

func _build_river(tiles: Array) -> void:
	if tiles.is_empty():
		return
	var water_mat := StandardMaterial3D.new()
	water_mat.albedo_color = Color(0.18, 0.58, 0.84, 0.9)
	water_mat.roughness = 0.14
	water_mat.metallic = 0.18
	water_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA

	var box := BoxMesh.new()
	box.size = Vector3(TILE_SIZE * 1.02, 0.08, TILE_SIZE * 1.02)

	for cell in tiles:
		var v: Vector2i = cell
		var m := MeshInstance3D.new()
		m.mesh = box
		m.material_override = water_mat
		m.position = Vector3((v.x + 0.5) * TILE_SIZE, 0.03, (v.y + 0.5) * TILE_SIZE)
		city_root.add_child(m)

func _build_roads(road_tiles: Array, bridge_set: Dictionary, river_set: Dictionary) -> void:
	var asphalt_mat := StandardMaterial3D.new()
	asphalt_mat.albedo_color = Color("#3b424c")
	asphalt_mat.roughness = 0.88

	var bridge_mat := StandardMaterial3D.new()
	bridge_mat.albedo_color = Color("#7d8792")
	bridge_mat.roughness = 0.78

	var road_box := BoxMesh.new()
	road_box.size = Vector3(TILE_SIZE * 0.96, 0.07, TILE_SIZE * 0.96)

	var bridge_box := BoxMesh.new()
	bridge_box.size = Vector3(TILE_SIZE * 1.0, 0.16, TILE_SIZE * 1.0)

	for pt in road_tiles:
		if not (pt is Array and pt.size() >= 2):
			continue
		var gx := int(pt[0])
		var gy := int(pt[1])
		var key := "%d,%d" % [gx, gy]
		var is_bridge := bridge_set.has(key) or river_set.has(key)

		var m := MeshInstance3D.new()
		m.mesh = bridge_box if is_bridge else road_box
		m.material_override = bridge_mat if is_bridge else asphalt_mat
		m.position = Vector3((gx + 0.5) * TILE_SIZE, 0.12 if is_bridge else 0.04, (gy + 0.5) * TILE_SIZE)
		city_root.add_child(m)

func _build_main_railway(grid_size: int, track_col: int, river_set: Dictionary) -> void:
	var ballast_mat := StandardMaterial3D.new()
	ballast_mat.albedo_color = Color("#8d877f")
	ballast_mat.roughness = 0.95

	var steel_mat := StandardMaterial3D.new()
	steel_mat.albedo_color = Color("#cfd8dc")
	steel_mat.metallic = 0.75
	steel_mat.roughness = 0.3

	var length_world := grid_size * TILE_SIZE
	var cx := (track_col + 0.5) * TILE_SIZE

	var ballast := MeshInstance3D.new()
	var bbox := BoxMesh.new()
	bbox.size = Vector3(TILE_SIZE * 0.88, 0.12, length_world)
	ballast.mesh = bbox
	ballast.material_override = ballast_mat
	ballast.position = Vector3(cx, 0.06, length_world * 0.5)
	city_root.add_child(ballast)

	for side in [-0.22, 0.22]:
		var rail := MeshInstance3D.new()
		var rbox := BoxMesh.new()
		rbox.size = Vector3(0.06, 0.06, length_world)
		rail.mesh = rbox
		rail.material_override = steel_mat
		rail.position = Vector3(cx + side, 0.14, length_world * 0.5)
		city_root.add_child(rail)

func _build_custom_rails(rail_tiles: Array) -> void:
	if rail_tiles.is_empty():
		return
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color("#6d6a65")
	mat.roughness = 0.9
	var box := BoxMesh.new()
	box.size = Vector3(TILE_SIZE * 0.78, 0.1, TILE_SIZE * 0.78)
	for pt in rail_tiles:
		if pt is Array and pt.size() >= 2:
			var m := MeshInstance3D.new()
			m.mesh = box
			m.material_override = mat
			m.position = Vector3((int(pt[0]) + 0.5) * TILE_SIZE, 0.07, (int(pt[1]) + 0.5) * TILE_SIZE)
			city_root.add_child(m)

func _build_station(rect: Dictionary, is_indo: bool) -> void:
	var sx := float(rect.get("x", 6))
	var sy := float(rect.get("y", 6))
	var sw := float(rect.get("w", 2))
	var sh := float(rect.get("h", 2))

	var root := Node3D.new()
	root.position = Vector3((sx + sw * 0.5) * TILE_SIZE, 0.0, (sy + sh * 0.5) * TILE_SIZE)
	city_root.add_child(root)

	var plat_mat := StandardMaterial3D.new()
	plat_mat.albedo_color = Color("#d7d2cb")
	var plat := MeshInstance3D.new()
	var pbox := BoxMesh.new()
	pbox.size = Vector3(sw * TILE_SIZE * 0.94, 0.28, sh * TILE_SIZE * 0.94)
	plat.mesh = pbox
	plat.material_override = plat_mat
	plat.position = Vector3(0.0, 0.14, 0.0)
	root.add_child(plat)

	var roof_mat := StandardMaterial3D.new()
	roof_mat.albedo_color = Color("#b71c1c") if is_indo else Color("#1b5e20")
	var roof := MeshInstance3D.new()
	var rbox := BoxMesh.new()
	rbox.size = Vector3(sw * TILE_SIZE * 0.88, 0.18, sh * TILE_SIZE * 0.82)
	roof.mesh = rbox
	roof.material_override = roof_mat
	roof.position = Vector3(0.0, 1.35, 0.0)
	root.add_child(roof)

func _build_trees(tree_tiles: Array) -> void:
	if tree_tiles.is_empty():
		return
	var trunk_mat := StandardMaterial3D.new()
	trunk_mat.albedo_color = Color("#6d4c41")
	var leaf_mat := StandardMaterial3D.new()
	leaf_mat.albedo_color = Color("#2e7d32")
	leaf_mat.roughness = 0.85

	var trunk_mesh := CylinderMesh.new()
	trunk_mesh.top_radius = 0.08
	trunk_mesh.bottom_radius = 0.11
	trunk_mesh.height = 0.55

	var crown_mesh := SphereMesh.new()
	crown_mesh.radius = 0.42
	crown_mesh.height = 0.84

	for pt in tree_tiles:
		if pt is Array and pt.size() >= 2:
			var cx := (int(pt[0]) + 0.5) * TILE_SIZE
			var cz := (int(pt[1]) + 0.5) * TILE_SIZE
			var t := MeshInstance3D.new()
			t.mesh = trunk_mesh
			t.material_override = trunk_mat
			t.position = Vector3(cx, 0.27, cz)
			city_root.add_child(t)

			var c := MeshInstance3D.new()
			c.mesh = crown_mesh
			c.material_override = leaf_mat
			c.position = Vector3(cx, 0.78, cz)
			city_root.add_child(c)

func _build_building(b: Dictionary) -> void:
	var bid := str(b.get("id", "building"))
	var gx := float(b.get("x", 0))
	var gy := float(b.get("y", 0))
	var gw := float(b.get("w", 1))
	var gh := float(b.get("h", 1))
	var upg := int(b.get("upgradeLevel", 1))
	var zlv := int(b.get("zoneLevel", 1))
	var height_z := float(b.get("heightZ", 16.0))

	var pos := Vector3((gx + gw * 0.5) * TILE_SIZE, 0.0, (gy + gh * 0.5) * TILE_SIZE)

	# Jika user sudah mendaftarkan model .glb/.tscn kustom di CUSTOM_SCENES:
	if CUSTOM_SCENES.has(bid) and ResourceLoader.exists(str(CUSTOM_SCENES[bid])):
		var packed := load(str(CUSTOM_SCENES[bid])) as PackedScene
		if packed != null:
			var inst := packed.instantiate() as Node3D
			inst.position = pos
			city_root.add_child(inst)
			return

	var world_h := clampf((height_z / 12.0) + (upg - 1) * 0.45 + (zlv - 1) * 0.35, 0.8, 7.5)
	var wall_col := Color(str(b.get("colorWall", "#e5e7eb")))
	var roof_col := Color(str(b.get("colorRoof", "#4b5563")))

	var holder := Node3D.new()
	holder.position = pos
	city_root.add_child(holder)

	var wall_mat := StandardMaterial3D.new()
	wall_mat.albedo_color = wall_col
	wall_mat.roughness = 0.75

	var roof_mat := StandardMaterial3D.new()
	roof_mat.albedo_color = roof_col
	roof_mat.roughness = 0.55

	var body := MeshInstance3D.new()
	var bbox := BoxMesh.new()
	bbox.size = Vector3(gw * TILE_SIZE * 0.84, world_h, gh * TILE_SIZE * 0.84)
	body.mesh = bbox
	body.material_override = wall_mat
	body.position = Vector3(0.0, world_h * 0.5, 0.0)
	holder.add_child(body)

	var roof := MeshInstance3D.new()
	var rbox := BoxMesh.new()
	rbox.size = Vector3(gw * TILE_SIZE * 0.88, 0.16, gh * TILE_SIZE * 0.88)
	roof.mesh = rbox
	roof.material_override = roof_mat
	roof.position = Vector3(0.0, world_h + 0.08, 0.0)
	holder.add_child(roof)

	# Detail siluet khusus untuk ikon kota
	if bid == "masjid":
		var dome := MeshInstance3D.new()
		var sp := SphereMesh.new()
		sp.radius = minf(gw, gh) * TILE_SIZE * 0.32
		sp.height = sp.radius * 1.8
		dome.mesh = sp
		dome.material_override = roof_mat
		dome.position = Vector3(0.0, world_h + sp.radius * 0.65, 0.0)
		holder.add_child(dome)
	elif bid == "skyscraper" or bid == "clocktower":
		var spire := MeshInstance3D.new()
		var cyl := CylinderMesh.new()
		cyl.top_radius = 0.04
		cyl.bottom_radius = 0.16
		cyl.height = 1.2
		spire.mesh = cyl
		spire.material_override = roof_mat
		spire.position = Vector3(0.0, world_h + 0.72, 0.0)
		holder.add_child(spire)
	elif bid == "watertower":
		var tank := MeshInstance3D.new()
		var cyl := CylinderMesh.new()
		cyl.top_radius = 0.48
		cyl.bottom_radius = 0.48
		cyl.height = 0.75
		tank.mesh = cyl
		tank.material_override = roof_mat
		tank.position = Vector3(0.0, world_h + 0.48, 0.0)
		holder.add_child(tank)

# --- In-App Update (GitHub) ---

func _on_update_button_pressed() -> void:
	update_overlay.visible = true
	if _updater == null:
		update_status_text.text = "[color=#f87171]Modul GitHubUpdater tidak terpasang.[/color]"
		return
	var info: Dictionary = _updater.get_last_commit_info()
	if info.is_empty() and not _updater.is_busy():
		_updater.check_for_updates(false)
	elif not info.is_empty():
		_render_commit_info(bool(info.get("has_update", false)), info)

func _on_close_update_pressed() -> void:
	update_overlay.visible = false

func _on_recheck_update_pressed() -> void:
	if _updater == null or _updater.is_busy():
		return
	update_progress_bar.visible = false
	update_progress_label.visible = false
	_updater.check_for_updates(false)

func _on_download_update_pressed() -> void:
	if _updater == null or _updater.is_busy():
		return
	btn_download_update.disabled = true
	btn_recheck_update.disabled = true
	btn_apply_update.visible = false
	update_progress_bar.visible = true
	update_progress_bar.value = 0.0
	update_progress_label.visible = true
	update_progress_label.text = "Memulai unduhan..."
	_updater.download_latest_commit()

func _on_apply_update_pressed() -> void:
	if _updater == null or not _updater.can_apply_to_project():
		return
	var copied: int = _updater.apply_to_project()
	if copied > 0:
		update_status_text.text = "[color=#4ade80]Berhasil menerapkan %d file ke proyek lokal![/color]\nMuat ulang scene atau jalankan ulang proyek di Godot 4 untuk melihat perubahan skrip/scene terbaru." % copied
		btn_apply_update.disabled = true
	else:
		update_status_text.text = "[color=#f87171]Gagal menerapkan file ke proyek.[/color]"

func _on_open_folder_pressed() -> void:
	if _updater != null:
		_updater.open_updates_folder()

func _on_open_github_pressed() -> void:
	if _updater != null:
		_updater.open_github_commit_url()

func _on_updater_check_started() -> void:
	btn_recheck_update.disabled = true
	btn_download_update.disabled = true
	btn_apply_update.visible = false
	update_status_text.text = "Mengecek commit terbaru dari GitHub..."

func _on_updater_check_completed(has_update: bool, info: Dictionary) -> void:
	btn_recheck_update.disabled = false
	if has_update:
		btn_update.text = "Update Baru!"
		btn_download_update.disabled = false
		btn_download_update.text = "Download Update"
	else:
		btn_update.text = "Cek Update"
		btn_download_update.disabled = false
		btn_download_update.text = "Unduh Ulang"
	_render_commit_info(has_update, info)

func _on_updater_check_failed(error_message: String) -> void:
	btn_recheck_update.disabled = false
	btn_download_update.disabled = true
	update_status_text.text = "[color=#f87171]Gagal mengecek update:[/color]\n%s" % error_message

func _on_updater_download_started() -> void:
	update_progress_bar.visible = true
	update_progress_bar.value = 0.0
	update_progress_label.visible = true
	update_progress_label.text = "Menghubungkan ke GitHub..."

func _on_updater_download_progress(downloaded_bytes: int, total_bytes: int) -> void:
	if total_bytes > 0:
		var pct: float = clampf((float(downloaded_bytes) / float(total_bytes)) * 100.0, 0.0, 100.0)
		update_progress_bar.value = pct
		update_progress_label.text = "Mengunduh: %s / %s (%.0f%%)" % [
			_format_bytes(downloaded_bytes),
			_format_bytes(total_bytes),
			pct
		]
	else:
		update_progress_bar.value = 50.0
		update_progress_label.text = "Mengunduh: %s..." % _format_bytes(downloaded_bytes)

func _on_updater_download_completed(zip_path: String, extract_dir: String, info: Dictionary) -> void:
	_update_downloaded_this_session = true
	btn_recheck_update.disabled = false
	btn_download_update.disabled = false
	btn_download_update.text = "Unduh Ulang"
	btn_update.text = "Cek Update"
	update_progress_bar.value = 100.0
	update_progress_label.text = "Selesai! Paket update berhasil diekstrak."

	var short_sha: String = str(info.get("short_sha", ""))
	var file_count: int = int(info.get("extracted_files", 0))
	var msg: String = "[color=#4ade80]Update commit %s berhasil diunduh![/color]\n" % short_sha
	msg += "Jumlah file diekstrak: %d\n" % file_count
	msg += "File ZIP: [code]%s[/code]\n" % zip_path
	msg += "Folder ekstrak: [code]%s[/code]\n" % extract_dir

	var updated_bp: String = _updater.get_extracted_file_path("data/sample_city_godot4.json") if _updater != null else ""
	if not updated_bp.is_empty():
		load_city_from_file(updated_bp)
		msg += "\n[color=#93c5fd]Data kota default telah dimuat ulang otomatis dari update terbaru.[/color]"

	if _updater != null and _updater.can_apply_to_project():
		btn_apply_update.visible = true
		btn_apply_update.disabled = false
		msg += "\nKlik [b]Terapkan ke Proyek[/b] untuk menyalin semua perubahan ke folder proyek Godot ini."

	update_status_text.text = msg

func _on_updater_download_failed(error_message: String) -> void:
	btn_recheck_update.disabled = false
	btn_download_update.disabled = false
	update_progress_label.text = "Unduhan gagal."
	update_status_text.text = "[color=#f87171]Unduhan update gagal:[/color]\n%s" % error_message

func _render_commit_info(has_update: bool, info: Dictionary) -> void:
	var short_sha: String = str(info.get("short_sha", "-"))
	var local_short: String = str(info.get("local_short_sha", ""))
	var commit_msg: String = str(info.get("message", "-"))
	var author: String = str(info.get("author", "-"))
	var commit_date: String = str(info.get("date", "-"))

	var header: String = ""
	if has_update:
		header = "[color=#facc15][b]Commit baru tersedia di GitHub![/b][/color]\n"
	else:
		header = "[color=#4ade80][b]Game sudah menggunakan commit terbaru.[/b][/color]\n"

	var local_line: String = local_short if not local_short.is_empty() else "(belum tercatat)"
	var text: String = header
	text += "\nVersi lokal: [code]%s[/code]" % local_line
	text += "\nCommit terbaru: [code]%s[/code]" % short_sha
	text += "\nPesan: %s" % commit_msg
	text += "\nAuthor: %s" % author
	text += "\nTanggal: %s" % commit_date

	if _update_downloaded_this_session and _updater != null and _updater.can_apply_to_project():
		btn_apply_update.visible = true
		text += "\n\n[color=#93c5fd]Update sudah diekstrak. Klik 'Terapkan ke Proyek' jika belum diterapkan.[/color]"

	update_status_text.text = text

func _format_bytes(bytes: int) -> String:
	if bytes < 1024:
		return "%d B" % bytes
	var kb: float = float(bytes) / 1024.0
	if kb < 1024.0:
		return "%.1f KB" % kb
	return "%.2f MB" % (kb / 1024.0)

