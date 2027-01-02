extends Node3D
class_name CityLoader

## Moyori Kota Stasiun 3D — Full Playable Mobile-First City Builder.
## Fix: Dock bawah & palet bangunan selalu tampil di dalam layar (FULL_RECT VBox layout)
## + 27 pilihan bangunan lengkap dengan tab kategori seperti versi HTML!

const TILE_SIZE: float = 1.6
const DEFAULT_BLUEPRINT_PATH: String = "res://data/sample_city_godot4.json"
const LOCAL_SAVE_PATH: String = "user://moyori_city_save.json"

## Untuk pakai model 3D kustom (.glb/.tscn), daftarkan ID bangunan di sini:
## "warteg": "res://models/warteg.glb",
const CUSTOM_SCENES: Dictionary = {
	"zone_res": "res://models/rumah_joglo.glb",
	"zone_com": "res://models/ruko_niaga.glb",
	"zone_ind": "res://models/pabrik_indo.glb",
	"powerplant": "res://models/pembangkit_surya.glb",
	"watertower": "res://models/menara_air.glb",
	"firestation": "res://models/damkar.glb",
	"policestation": "res://models/polsek.glb",
	"skyscraper": "res://models/pencakar_langit.glb",
	"substation": "res://models/stasiun_cabang.glb",
	"warteg": "res://models/warteg.glb",
	"minimarket": "res://models/minimarket.glb",
	"masjid": "res://models/masjid.glb",
	"pasar": "res://models/pasar.glb",
	"spbu": "res://models/spbu.glb",
	"angkringan": "res://models/angkringan.glb",
	"hospital": "res://models/rs_kota.glb",
	"school": "res://models/sekolah_sd.glb",
	"park": "res://models/taman_kota.glb",
	"library": "res://models/perpustakaan.glb",
	"bookstore": "res://models/toko_buku.glb",
	"cafe": "res://models/kafe_kopi.glb",
	"ramen": "res://models/mie_ayam.glb",
	"bakery": "res://models/toko_roti.glb",
	"clocktower": "res://models/monas_tugu.glb",
	"temple": "res://models/candi_nusantara.glb",
	"arcade": "res://models/game_center.glb",
	"stadium": "res://models/stadion_gbk.glb",
}

const CATEGORIES: Array = [
	{"id": "all", "label": "Semua"},
	{"id": "pocket", "label": "Pocket City"},
	{"id": "local", "label": "Lokal"},
	{"id": "public", "label": "Umum"},
	{"id": "food", "label": "Kuliner"},
	{"id": "rare", "label": "Langka"},
]

## 27 Bangunan lengkap (menyamai versi HTML Moyori Sandbox)
const CATALOG: Array = [
	# Pocket City
	{"id": "zone_res", "cat": "pocket", "name": "Perumahan", "w": 2, "h": 2, "cost": 220, "pop": 55, "heightZ": 22, "colorRoof": "#ea580c", "colorWall": "#fff7ed"},
	{"id": "zone_com", "cat": "pocket", "name": "Ruko Niaga", "w": 2, "h": 2, "cost": 280, "pop": 45, "heightZ": 26, "colorRoof": "#2563eb", "colorWall": "#e0f2fe"},
	{"id": "zone_ind", "cat": "pocket", "name": "Pabrik", "w": 2, "h": 2, "cost": 310, "pop": 30, "heightZ": 20, "colorRoof": "#64748b", "colorWall": "#f1f5f9"},
	{"id": "powerplant", "cat": "pocket", "name": "Surya", "w": 2, "h": 1, "cost": 300, "pop": 8, "heightZ": 14, "colorRoof": "#eab308", "colorWall": "#fef9c3"},
	{"id": "watertower", "cat": "pocket", "name": "Menara Air", "w": 1, "h": 1, "cost": 200, "pop": 6, "heightZ": 22, "colorRoof": "#0284c7", "colorWall": "#e2e8f0"},
	{"id": "firestation", "cat": "pocket", "name": "Damkar", "w": 2, "h": 1, "cost": 340, "pop": 12, "heightZ": 18, "colorRoof": "#b91c1c", "colorWall": "#fee2e2"},
	{"id": "policestation", "cat": "pocket", "name": "Polsek", "w": 2, "h": 1, "cost": 340, "pop": 12, "heightZ": 18, "colorRoof": "#1d4ed8", "colorWall": "#dbeafe"},
	{"id": "skyscraper", "cat": "pocket", "name": "Pencakar Langit", "w": 2, "h": 2, "cost": 650, "pop": 120, "heightZ": 54, "colorRoof": "#1e3a8a", "colorWall": "#cbd5e1"},
	{"id": "substation", "cat": "pocket", "name": "St. Cabang", "w": 2, "h": 1, "cost": 380, "pop": 35, "heightZ": 16, "colorRoof": "#b71c1c", "colorWall": "#f1f5f9"},
	# Lokal
	{"id": "warteg", "cat": "local", "name": "Warteg", "w": 1, "h": 1, "cost": 120, "pop": 14, "heightZ": 14, "colorRoof": "#0284c7", "colorWall": "#fef3c7"},
	{"id": "minimarket", "cat": "local", "name": "Indomaret", "w": 1, "h": 1, "cost": 160, "pop": 18, "heightZ": 15, "colorRoof": "#dc2626", "colorWall": "#eff6ff"},
	{"id": "masjid", "cat": "local", "name": "Masjid Agung", "w": 2, "h": 2, "cost": 320, "pop": 30, "heightZ": 24, "colorRoof": "#15803d", "colorWall": "#f8fafc"},
	{"id": "pasar", "cat": "local", "name": "Pasar", "w": 2, "h": 2, "cost": 260, "pop": 42, "heightZ": 16, "colorRoof": "#c2410c", "colorWall": "#ffedd5"},
	{"id": "spbu", "cat": "local", "name": "SPBU", "w": 2, "h": 1, "cost": 240, "pop": 10, "heightZ": 13, "colorRoof": "#dc2626", "colorWall": "#ffffff"},
	{"id": "angkringan", "cat": "local", "name": "Angkringan", "w": 1, "h": 1, "cost": 90, "pop": 12, "heightZ": 11, "colorRoof": "#d97706", "colorWall": "#fef3c7"},
	# Umum
	{"id": "hospital", "cat": "public", "name": "RS Kota", "w": 2, "h": 2, "cost": 450, "pop": 40, "heightZ": 28, "colorRoof": "#ef4444", "colorWall": "#ffffff"},
	{"id": "school", "cat": "public", "name": "Sekolah", "w": 2, "h": 2, "cost": 300, "pop": 35, "heightZ": 20, "colorRoof": "#0369a1", "colorWall": "#f0f9ff"},
	{"id": "park", "cat": "public", "name": "Taman Kota", "w": 1, "h": 1, "cost": 90, "pop": 10, "heightZ": 8, "colorRoof": "#22c55e", "colorWall": "#dcfce7"},
	{"id": "library", "cat": "public", "name": "Perpustakaan", "w": 2, "h": 1, "cost": 240, "pop": 20, "heightZ": 19, "colorRoof": "#7c3aed", "colorWall": "#f5f3ff"},
	{"id": "bookstore", "cat": "public", "name": "Toko Buku", "w": 1, "h": 1, "cost": 150, "pop": 14, "heightZ": 16, "colorRoof": "#15803d", "colorWall": "#ecfdf5"},
	# Kuliner
	{"id": "cafe", "cat": "food", "name": "Kafe Kopi", "w": 1, "h": 1, "cost": 170, "pop": 16, "heightZ": 15, "colorRoof": "#78350f", "colorWall": "#fef3c7"},
	{"id": "ramen", "cat": "food", "name": "Mie / Ramen", "w": 1, "h": 1, "cost": 160, "pop": 16, "heightZ": 14, "colorRoof": "#b91c1c", "colorWall": "#fffbeb"},
	{"id": "bakery", "cat": "food", "name": "Toko Roti", "w": 1, "h": 1, "cost": 150, "pop": 15, "heightZ": 14, "colorRoof": "#ea580c", "colorWall": "#fff7ed"},
	# Langka
	{"id": "clocktower", "cat": "rare", "name": "Menara Jam", "w": 1, "h": 1, "cost": 480, "pop": 25, "heightZ": 42, "colorRoof": "#9a3412", "colorWall": "#fef3c7"},
	{"id": "temple", "cat": "rare", "name": "Kuil / Candi", "w": 2, "h": 2, "cost": 520, "pop": 32, "heightZ": 30, "colorRoof": "#475569", "colorWall": "#e2e8f0"},
	{"id": "arcade", "cat": "rare", "name": "Arcade", "w": 2, "h": 1, "cost": 420, "pop": 36, "heightZ": 22, "colorRoof": "#7e22ce", "colorWall": "#f3e8ff"},
	{"id": "stadium", "cat": "rare", "name": "Stadion", "w": 3, "h": 2, "cost": 900, "pop": 150, "heightZ": 24, "colorRoof": "#0f766e", "colorWall": "#f8fafc"},
]

@export var camera_rig_path: NodePath
@export var sun_light_path: NodePath
@export var world_env_path: NodePath
@export var updater_path: NodePath

@onready var city_root: Node3D = $CityRoot
@onready var hud_layer: CanvasLayer = $HUD
@onready var file_dialog: FileDialog = $HUD/FileDialog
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
var _active_train: TrainController = null
var _traffic: CityTraffic = null
var _auto_road: bool = true
var _btn_mapsize: Button
var _btn_autoroad: Button
var _updater: GitHubUpdater = null
var _update_downloaded_this_session: bool = false
var _btn_world: Button
var _btn_update: Button
var _btn_sfx: Button
var _lbl_util: Label
var _lbl_power: Label
var _lbl_water: Label
var _sfx: SfxPlayer = null
var _tax_timer: float = 0.0
var _ghost_node: Node3D = null
var _ghost_gx: int = -1
var _ghost_gy: int = -1
var _ghost_valid: bool = false
var _ghost_panel: PanelContainer
var _lbl_ghost_info: Label
var _btn_ghost_confirm: Button
var _window_mats: Array = []

var _city_data: Dictionary = {}
var _grid_size: int = 18
var _is_night: bool = false

var _active_tool: String = "build"
var _road_brush: String = "road"
var _active_category: String = "all"
var _selected_catalog_idx: int = 0
var _selected_building_idx: int = -1
var _build_rotation_deg: int = 0
var _btn_rot_bld: Button

var _lbl_station: Label
var _lbl_pop: Label
var _lbl_cash: Label
var _lbl_toast: Label
var _toast_timer: float = 0.0

var _dock_buttons: Dictionary = {}
var _cat_buttons: Dictionary = {}
var _sub_build_panel: PanelContainer
var _pal_scroll: ScrollContainer
var _pal_hbox: HBoxContainer
var _sub_road_panel: PanelContainer
var _sub_world_panel: PanelContainer
var _inspector_panel: PanelContainer
var _lbl_insp_title: Label
var _lbl_insp_meta: Label
var _btn_insp_upgrade: Button
var _btn_follow: Button
var _btn_night: Button
var _btn_freebuild: Button
var _road_brush_buttons: Dictionary = {}

var _cursor_mesh: MeshInstance3D = null
var _tex_cache: Dictionary = {}
var _water_mat_ref: StandardMaterial3D = null

const DOCK_COLORS := {
	"build": Color("#22c55e"),
	"road": Color("#38bdf8"),
	"pan": Color("#fb923c"),
	"info": Color("#eab308"),
	"erase": Color("#ef4444"),
}
const DOCK_ICONS := {
	"build": "res://ui/icons/icon_build.png",
	"road": "res://ui/icons/icon_road.png",
	"pan": "res://ui/icons/icon_pan.png",
	"info": "res://ui/icons/icon_info.png",
	"erase": "res://ui/icons/icon_erase.png",
}

func _load_tex(res_path: String) -> Texture2D:
	if _tex_cache.has(res_path):
		return _tex_cache[res_path]
	if ResourceLoader.exists(res_path):
		var t := load(res_path) as Texture2D
		if t != null:
			_tex_cache[res_path] = t
			return t
	return null

var _toon_outline_mat: StandardMaterial3D = null

func _get_toon_outline_mat() -> StandardMaterial3D:
	if _toon_outline_mat == null:
		_toon_outline_mat = StandardMaterial3D.new()
		_toon_outline_mat.albedo_color = Color("#4a2e19")
		_toon_outline_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_toon_outline_mat.cull_mode = BaseMaterial3D.CULL_FRONT
		_toon_outline_mat.grow = true
		_toon_outline_mat.grow_amount = 0.026
	return _toon_outline_mat

func _enhance_glb_materials(node: Node) -> void:
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		if mi.mesh != null:
			var wall_tex := _load_tex("res://textures/wall_plaster.png")
			var roof_tex := _load_tex("res://textures/roof_terracotta.png")
			var outline := _get_toon_outline_mat()
			for s in range(mi.mesh.get_surface_count()):
				var orig := mi.get_active_material(s)
				if orig is StandardMaterial3D:
					var sm := orig.duplicate() as StandardMaterial3D
					sm.diffuse_mode = BaseMaterial3D.DIFFUSE_TOON
					sm.specular_mode = BaseMaterial3D.SPECULAR_TOON
					if sm.albedo_texture == null:
						var c := sm.albedo_color
						var is_roof := (c.r > 0.42 and c.r > c.g * 1.25 and c.b < 0.45)
						var tex := roof_tex if is_roof else wall_tex
						if tex != null and sm.metallic < 0.35 and sm.emission_energy_multiplier <= 0.05:
							sm.albedo_texture = tex
							sm.uv1_triplanar = true
							sm.uv1_scale = Vector3(1.15, 1.15, 1.15) if is_roof else Vector3(0.85, 0.85, 0.85)
							var lum := c.r * 0.299 + c.g * 0.587 + c.b * 0.114
							sm.albedo_color = c.darkened(0.06) if lum > 0.82 else c
							sm.roughness = clampf(sm.roughness, 0.65, 0.94)
					if sm.transparency == BaseMaterial3D.TRANSPARENCY_DISABLED:
						sm.next_pass = outline
					mi.set_surface_override_material(s, sm)
	for ch in node.get_children():
		_enhance_glb_materials(ch)

func _ready() -> void:
	if not camera_rig_path.is_empty():
		_camera_rig = get_node(camera_rig_path) as CameraRig
	if not sun_light_path.is_empty():
		_sun_light = get_node(sun_light_path) as DirectionalLight3D
	if not world_env_path.is_empty():
		_world_env = get_node(world_env_path) as WorldEnvironment

	if _camera_rig != null:
		_camera_rig.map_tapped.connect(_on_map_tapped)
	if file_dialog != null:
		file_dialog.file_selected.connect(_on_json_file_selected)

	if not updater_path.is_empty() and has_node(updater_path):
		_updater = get_node(updater_path) as GitHubUpdater
	_sfx = SfxPlayer.new()
	add_child(_sfx)
	_build_mobile_hud()
	_wire_updater_ui()
	_create_cursor_mesh()

	if FileAccess.file_exists(LOCAL_SAVE_PATH):
		load_city_from_file(LOCAL_SAVE_PATH)
	else:
		load_city_from_file(DEFAULT_BLUEPRINT_PATH)

func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_R:
		if _active_tool == "build":
			_cycle_build_rotation()

func _process(delta: float) -> void:
	if _toast_timer > 0.0:
		_toast_timer -= delta
		if _toast_timer <= 0.0 and _lbl_toast != null:
			_lbl_toast.visible = false
	if not bool(_city_data.get("freeBuild", true)):
		_tax_timer += delta
		if _tax_timer >= 8.0:
			_tax_timer = 0.0
			var stats: Dictionary = _city_data.get("stats", {})
			var income := maxi(10, int(stats.get("population", 0)) / 8)
			_city_data["cash"] = int(_city_data.get("cash", 0)) + income
			_update_hud_stats()
	if _water_mat_ref != null:
		_water_mat_ref.uv1_offset.y = fmod(_water_mat_ref.uv1_offset.y + delta * 0.16, 1.0)
		_water_mat_ref.uv1_offset.x = fmod(_water_mat_ref.uv1_offset.x + delta * 0.04, 1.0)

# ============================================================================
# TEMA 1: KARTUN NUSANTARA HUD (Ceria, Krim Hangat, Outline Cokelat & Ikon PNG)
# ============================================================================
func _make_pill_style(bg: Color, radius: int = 18, border_col: Color = Color("#5a3b24"), border_w: int = 3) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.corner_radius_top_left = radius
	sb.corner_radius_top_right = radius
	sb.corner_radius_bottom_left = radius
	sb.corner_radius_bottom_right = radius
	sb.border_width_left = border_w
	sb.border_width_top = border_w
	sb.border_width_right = border_w
	sb.border_width_bottom = border_w + 3
	sb.border_color = border_col
	sb.content_margin_left = 12
	sb.content_margin_right = 12
	sb.content_margin_top = 7
	sb.content_margin_bottom = 7
	sb.shadow_color = Color(0.22, 0.12, 0.05, 0.30)
	sb.shadow_size = 6
	sb.shadow_offset = Vector2(0, 3)
	return sb

func _style_button(btn: Button, active: bool = false, accent: Color = Color("#22c55e"), font_sz: int = 14) -> void:
	var normal_bg := accent if active else Color("#fff4de")
	var hover_bg := accent.lightened(0.12) if active else Color("#fffae8")
	var pressed_bg := accent.darkened(0.12) if active else Color("#f3dfb9")
	var border_c := Color("#4a2e19") if active else Color("#6b4423")
	btn.add_theme_stylebox_override("normal", _make_pill_style(normal_bg, 14, border_c, 3 if active else 2))
	btn.add_theme_stylebox_override("hover", _make_pill_style(hover_bg, 14, border_c, 3 if active else 2))
	btn.add_theme_stylebox_override("pressed", _make_pill_style(pressed_bg, 14, border_c, 2))
	btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	if active:
		btn.add_theme_color_override("font_color", Color.WHITE)
		btn.add_theme_color_override("font_hover_color", Color.WHITE)
		btn.add_theme_color_override("font_pressed_color", Color("#fef9c3"))
		btn.add_theme_color_override("font_outline_color", Color("#3b210e"))
		btn.add_theme_constant_override("outline_size", 3)
	else:
		btn.add_theme_color_override("font_color", Color("#4a2e19"))
		btn.add_theme_color_override("font_hover_color", Color("#2d190b"))
		btn.add_theme_color_override("font_pressed_color", Color("#2d190b"))
		btn.add_theme_constant_override("outline_size", 0)
	btn.add_theme_font_size_override("font_size", font_sz)

func _make_icon_rect(res_path: String, sz: int = 24) -> TextureRect:
	var tr := TextureRect.new()
	tr.texture = _load_tex(res_path)
	tr.custom_minimum_size = Vector2(sz, sz)
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	return tr

func _make_round_top_btn(icon_path: String, caption: String, bg_col: Color, on_press: Callable) -> VBoxContainer:
	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 3)
	var b := Button.new()
	b.custom_minimum_size = Vector2(62, 62)
	b.icon = _load_tex(icon_path)
	b.expand_icon = true
	b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.add_theme_constant_override("icon_max_width", 36)
	var sb := _make_pill_style(bg_col, 31, Color("#4a2e19"), 3)
	sb.content_margin_left = 10
	sb.content_margin_right = 10
	sb.content_margin_top = 10
	sb.content_margin_bottom = 10
	b.add_theme_stylebox_override("normal", sb)
	b.add_theme_stylebox_override("hover", _make_pill_style(bg_col.lightened(0.1), 31, Color("#4a2e19"), 3))
	b.add_theme_stylebox_override("pressed", _make_pill_style(bg_col.darkened(0.1), 31, Color("#4a2e19"), 2))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	b.pressed.connect(on_press)
	box.add_child(b)
	var lbl := Label.new()
	lbl.text = caption
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.add_theme_font_size_override("font_size", 13)
	lbl.add_theme_color_override("font_color", Color.WHITE)
	lbl.add_theme_color_override("font_outline_color", Color("#3b210e"))
	lbl.add_theme_constant_override("outline_size", 4)
	box.add_child(lbl)
	return box

func _build_mobile_hud() -> void:
	for c in hud_layer.get_children():
		if c != file_dialog and c != update_overlay:
			c.queue_free()

	var root := Control.new()
	root.name = "HUDRoot"
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_layer.add_child(root)

	# Full-screen Safe Margin + VBox (Top Bar -> Expanding Map Spacer -> Bottom Dock)
	var screen_margin := MarginContainer.new()
	screen_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	screen_margin.add_theme_constant_override("margin_left", 16)
	screen_margin.add_theme_constant_override("margin_right", 16)
	screen_margin.add_theme_constant_override("margin_top", 12)
	screen_margin.add_theme_constant_override("margin_bottom", 12)
	screen_margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(screen_margin)

	var main_vbox := VBoxContainer.new()
	main_vbox.add_theme_constant_override("separation", 8)
	main_vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	screen_margin.add_child(main_vbox)

	# --- 1. TOP BAR (Tema 1: Kartun Nusantara) ---
	var top_row := HBoxContainer.new()
	top_row.add_theme_constant_override("separation", 10)
	top_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	main_vbox.add_child(top_row)

	var brand_vbox := VBoxContainer.new()
	brand_vbox.add_theme_constant_override("separation", -8)
	brand_vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_row.add_child(brand_vbox)
	var bwrap := HBoxContainer.new()
	bwrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bpad := Control.new()
	bpad.custom_minimum_size = Vector2(20, 0)
	bwrap.add_child(bpad)
	var bpill := PanelContainer.new()
	var bsb := _make_pill_style(Color("#fff9ee"), 12, Color("#5a3b24"), 2)
	bsb.content_margin_left = 10
	bsb.content_margin_right = 10
	bsb.content_margin_top = 2
	bsb.content_margin_bottom = 2
	bpill.add_theme_stylebox_override("panel", bsb)
	var lbl_brand := Label.new()
	lbl_brand.text = "ZAYN TOWN"
	lbl_brand.add_theme_font_size_override("font_size", 13)
	lbl_brand.add_theme_color_override("font_color", Color("#f59e0b"))
	lbl_brand.add_theme_color_override("font_outline_color", Color("#4a2e19"))
	lbl_brand.add_theme_constant_override("outline_size", 4)
	bpill.add_child(lbl_brand)
	bwrap.add_child(bpill)
	brand_vbox.add_child(bwrap)

	var info_pill := PanelContainer.new()
	info_pill.add_theme_stylebox_override("panel", _make_pill_style(Color("#fff9ee"), 24, Color("#5a3b24"), 3))
	brand_vbox.add_child(info_pill)

	var info_hbox := HBoxContainer.new()
	info_hbox.add_theme_constant_override("separation", 10)
	info_pill.add_child(info_hbox)

	info_hbox.add_child(_make_icon_rect("res://ui/icons/icon_train.png", 26))
	_lbl_station = Label.new()
	_lbl_station.text = "Stasiun Moyori"
	_lbl_station.add_theme_font_size_override("font_size", 15)
	_lbl_station.add_theme_color_override("font_color", Color("#9a3412"))
	info_hbox.add_child(_lbl_station)

	info_hbox.add_child(_make_icon_rect("res://ui/icons/icon_people.png", 22))
	_lbl_pop = Label.new()
	_lbl_pop.text = "Warga: 0"
	_lbl_pop.add_theme_font_size_override("font_size", 14)
	_lbl_pop.add_theme_color_override("font_color", Color("#4a2e19"))
	info_hbox.add_child(_lbl_pop)

	info_hbox.add_child(_make_icon_rect("res://ui/icons/icon_coin.png", 22))
	_lbl_cash = Label.new()
	_lbl_cash.text = "Gratis"
	_lbl_cash.add_theme_font_size_override("font_size", 14)
	_lbl_cash.add_theme_color_override("font_color", Color("#15803d"))
	info_hbox.add_child(_lbl_cash)

	info_hbox.add_child(_make_icon_rect("res://ui/icons/icon_power.png", 20))
	_lbl_power = Label.new()
	_lbl_power.text = "+0"
	_lbl_power.add_theme_font_size_override("font_size", 13)
	_lbl_power.add_theme_color_override("font_color", Color("#b45309"))
	info_hbox.add_child(_lbl_power)

	info_hbox.add_child(_make_icon_rect("res://ui/icons/icon_water.png", 20))
	_lbl_water = Label.new()
	_lbl_water.text = "+0"
	_lbl_water.add_theme_font_size_override("font_size", 13)
	_lbl_water.add_theme_color_override("font_color", Color("#0369a1"))
	info_hbox.add_child(_lbl_water)

	var top_spacer := Control.new()
	top_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_row.add_child(top_spacer)

	top_row.add_child(_make_round_top_btn("res://ui/icons/icon_rotate.png", "Putar 45°", Color("#f59e0b"), func():
		if _camera_rig != null:
			_camera_rig.rotate_step(45.0)
	))
	top_row.add_child(_make_round_top_btn("res://ui/icons/icon_world.png", "Menu Dunia", Color("#22c55e"), _toggle_world_menu))

	# --- 2. MIDDLE EXPANDING SPACER (Area sentuh bebas ke peta 3D) ---
	var mid_spacer := Control.new()
	mid_spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	mid_spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	main_vbox.add_child(mid_spacer)

	# --- 3. BOTTOM CONTEXTUAL DRAWERS + 1-LINE DOCK ---
	_sub_build_panel = PanelContainer.new()
	_sub_build_panel.add_theme_stylebox_override("panel", _make_pill_style(Color("#fff9ee"), 20, Color("#5a3b24"), 3))
	main_vbox.add_child(_sub_build_panel)

	var build_vbox := VBoxContainer.new()
	build_vbox.add_theme_constant_override("separation", 6)
	_sub_build_panel.add_child(build_vbox)

	# Baris Tab Kategori (Lebih lega & rapi)
	var cat_hbox := HBoxContainer.new()
	cat_hbox.add_theme_constant_override("separation", 8)
	build_vbox.add_child(cat_hbox)

	_cat_buttons.clear()
	for cat_def in CATEGORIES:
		var cb := Button.new()
		cb.text = cat_def["label"]
		cb.custom_minimum_size = Vector2(96, 38)
		var cid: String = cat_def["id"]
		cb.pressed.connect(func(): _set_category(cid))
		cat_hbox.add_child(cb)
		_cat_buttons[cid] = cb

	var cat_spacer := Control.new()
	cat_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cat_hbox.add_child(cat_spacer)

	_btn_rot_bld = Button.new()
	_btn_rot_bld.text = "Putar Gedung: 0°"
	_btn_rot_bld.custom_minimum_size = Vector2(168, 38)
	_style_button(_btn_rot_bld, true, Color("#f59e0b"), 14)
	_btn_rot_bld.pressed.connect(_cycle_build_rotation)
	cat_hbox.add_child(_btn_rot_bld)

	# Baris Palet Bangunan (Pas 6 kartu lega per layar + tombol geser cepat ◄ / ►)
	var pal_row := HBoxContainer.new()
	pal_row.add_theme_constant_override("separation", 8)
	build_vbox.add_child(pal_row)

	var btn_left := Button.new()
	btn_left.text = "◀"
	btn_left.custom_minimum_size = Vector2(44, 120)
	_style_button(btn_left, true, Color("#f59e0b"), 18)
	btn_left.pressed.connect(func(): _pal_scroll.scroll_horizontal = maxi(0, _pal_scroll.scroll_horizontal - 420))
	pal_row.add_child(btn_left)

	_pal_scroll = ScrollContainer.new()
	_pal_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_pal_scroll.custom_minimum_size = Vector2(0, 126)
	_pal_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_pal_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	pal_row.add_child(_pal_scroll)

	_pal_hbox = HBoxContainer.new()
	_pal_hbox.add_theme_constant_override("separation", 10)
	_pal_scroll.add_child(_pal_hbox)

	var btn_right := Button.new()
	btn_right.text = "▶"
	btn_right.custom_minimum_size = Vector2(44, 120)
	_style_button(btn_right, true, Color("#f59e0b"), 18)
	btn_right.pressed.connect(func(): _pal_scroll.scroll_horizontal += 420)
	pal_row.add_child(btn_right)

	# Sub-drawer Jalan & Alam
	_sub_road_panel = PanelContainer.new()
	_sub_road_panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_sub_road_panel.add_theme_stylebox_override("panel", _make_pill_style(Color("#fff9ee"), 18, Color("#5a3b24"), 3))
	_sub_road_panel.visible = false
	main_vbox.add_child(_sub_road_panel)

	var road_hbox := HBoxContainer.new()
	road_hbox.add_theme_constant_override("separation", 8)
	_sub_road_panel.add_child(road_hbox)

	_road_brush_buttons.clear()
	for brush_def in [
		{"id": "road", "label": "Jalan Aspal"},
		{"id": "rail", "label": "Rel Cabang"},
		{"id": "river", "label": "Sungai"},
		{"id": "tree", "label": "Pohon"},
	]:
		var rb := Button.new()
		rb.text = brush_def["label"]
		rb.custom_minimum_size = Vector2(110, 42)
		var bid: String = brush_def["id"]
		rb.pressed.connect(func(): _select_road_brush(bid))
		road_hbox.add_child(rb)
		_road_brush_buttons[bid] = rb

	# Main 1-Line Bottom Dock (Kartun Nusantara Rapi & Nyaman Disentuh)
	var dock_panel := PanelContainer.new()
	dock_panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var dock_style := _make_pill_style(Color("#fff9ee"), 24, Color("#5a3b24"), 3)
	dock_style.content_margin_left = 14
	dock_style.content_margin_right = 14
	dock_style.content_margin_top = 8
	dock_style.content_margin_bottom = 8
	dock_panel.add_theme_stylebox_override("panel", dock_style)
	main_vbox.add_child(dock_panel)

	var dock_hbox := HBoxContainer.new()
	dock_hbox.add_theme_constant_override("separation", 10)
	dock_panel.add_child(dock_hbox)

	_dock_buttons.clear()
	for tool_def in [
		{"id": "build", "label": "Bangun"},
		{"id": "road", "label": "Jalan"},
		{"id": "pan", "label": "Geser"},
		{"id": "info", "label": "Info"},
		{"id": "erase", "label": "Hapus"},
	]:
		var tb := Button.new()
		var tid: String = tool_def["id"]
		tb.text = tool_def["label"]
		if DOCK_ICONS.has(tid):
			tb.icon = _load_tex(str(DOCK_ICONS[tid]))
			tb.expand_icon = true
			tb.add_theme_constant_override("icon_max_width", 26)
			tb.add_theme_constant_override("h_separation", 8)
		tb.custom_minimum_size = Vector2(126, 50)
		tb.pressed.connect(func(): _set_active_tool(tid))
		dock_hbox.add_child(tb)
		_dock_buttons[tid] = tb

	# --- FLOATING OVERLAYS (Toast, Menu Dunia, Inspector) ---
	_lbl_toast = Label.new()
	_lbl_toast.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_lbl_toast.offset_top = 68
	_lbl_toast.offset_left = -210
	_lbl_toast.offset_right = 210
	_lbl_toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lbl_toast.add_theme_font_size_override("font_size", 14)
	_lbl_toast.add_theme_color_override("font_color", Color("#4a2e19"))
	_lbl_toast.add_theme_stylebox_override("normal", _make_pill_style(Color("#fef08a"), 16, Color("#5a3b24"), 3))
	_lbl_toast.visible = false
	_lbl_toast.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_lbl_toast)

	# --- GHOST PREVIEW CONFIRM BAR ---
	_ghost_panel = PanelContainer.new()
	_ghost_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_ghost_panel.offset_top = 68
	_ghost_panel.offset_left = -235
	_ghost_panel.offset_right = 235
	_ghost_panel.add_theme_stylebox_override("panel", _make_pill_style(Color("#fff9ee"), 18, Color("#16a34a"), 3))
	_ghost_panel.visible = false
	root.add_child(_ghost_panel)

	var gh_hbox := HBoxContainer.new()
	gh_hbox.add_theme_constant_override("separation", 8)
	_ghost_panel.add_child(gh_hbox)

	_lbl_ghost_info = Label.new()
	_lbl_ghost_info.text = "Pratinjau"
	_lbl_ghost_info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lbl_ghost_info.add_theme_font_size_override("font_size", 14)
	_lbl_ghost_info.add_theme_color_override("font_color", Color("#4a2e19"))
	gh_hbox.add_child(_lbl_ghost_info)

	var btn_gh_rot := Button.new()
	btn_gh_rot.text = "Putar 90°"
	_style_button(btn_gh_rot, true, Color("#f59e0b"), 13)
	btn_gh_rot.pressed.connect(_cycle_build_rotation)
	gh_hbox.add_child(btn_gh_rot)

	_btn_ghost_confirm = Button.new()
	_btn_ghost_confirm.text = "Bangun"
	_style_button(_btn_ghost_confirm, true, Color("#22c55e"), 13)
	_btn_ghost_confirm.pressed.connect(_confirm_ghost_placement)
	gh_hbox.add_child(_btn_ghost_confirm)

	var btn_gh_cancel := Button.new()
	btn_gh_cancel.text = "Batal"
	_style_button(btn_gh_cancel, true, Color("#ef4444"), 13)
	btn_gh_cancel.pressed.connect(_clear_ghost_preview)
	gh_hbox.add_child(btn_gh_cancel)

	_sub_world_panel = PanelContainer.new()
	_sub_world_panel.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	_sub_world_panel.offset_top = 64
	_sub_world_panel.offset_right = -16
	_sub_world_panel.offset_left = -232
	_sub_world_panel.add_theme_stylebox_override("panel", _make_pill_style(Color("#fff9ee"), 18, Color("#5a3b24"), 3))
	_sub_world_panel.visible = false
	root.add_child(_sub_world_panel)

	var world_vbox := VBoxContainer.new()
	world_vbox.add_theme_constant_override("separation", 6)
	_sub_world_panel.add_child(world_vbox)

	var btn_save := Button.new()
	btn_save.text = "Simpan Kota"
	_style_button(btn_save, true, Color("#16a34a"))
	btn_save.pressed.connect(_save_city_local)
	world_vbox.add_child(btn_save)

	var btn_import := Button.new()
	btn_import.text = "Impor JSON HTML"
	_style_button(btn_import)
	btn_import.pressed.connect(func():
		_sub_world_panel.visible = false
		file_dialog.popup_centered_ratio(0.75)
	)
	world_vbox.add_child(btn_import)

	_btn_freebuild = Button.new()
	_btn_freebuild.text = "Mode: Gratis"
	_style_button(_btn_freebuild)
	_btn_freebuild.pressed.connect(_toggle_freebuild)
	world_vbox.add_child(_btn_freebuild)

	_btn_mapsize = Button.new()
	_btn_mapsize.text = "Peta: 18x18 (+Perbesar)"
	_style_button(_btn_mapsize, true, Color("#0284c7"))
	_btn_mapsize.pressed.connect(_cycle_map_size)
	world_vbox.add_child(_btn_mapsize)

	_btn_autoroad = Button.new()
	_btn_autoroad.text = "Auto-Jalan: AKTIF"
	_style_button(_btn_autoroad, true, Color("#0f766e"))
	_btn_autoroad.pressed.connect(_toggle_auto_road)
	world_vbox.add_child(_btn_autoroad)

	_btn_follow = Button.new()
	_btn_follow.text = "Tur Kereta"
	_style_button(_btn_follow)
	_btn_follow.pressed.connect(_on_follow_pressed)
	world_vbox.add_child(_btn_follow)

	_btn_night = Button.new()
	_btn_night.text = "Mode Malam"
	_style_button(_btn_night)
	_btn_night.pressed.connect(_on_night_pressed)
	world_vbox.add_child(_btn_night)

	var btn_reset := Button.new()
	btn_reset.text = "Reset Kamera"
	_style_button(btn_reset)
	btn_reset.pressed.connect(func():
		_sub_world_panel.visible = false
		if _camera_rig != null:
			_camera_rig.focus_on_grid(_grid_size, TILE_SIZE)
			_btn_follow.text = "Tur Kereta"
	)
	world_vbox.add_child(btn_reset)

	_btn_sfx = Button.new()
	_btn_sfx.text = "Suara: AKTIF"
	_style_button(_btn_sfx)
	_btn_sfx.pressed.connect(func():
		if _sfx != null:
			_sfx.enabled = not _sfx.enabled
			_btn_sfx.text = "Suara: AKTIF" if _sfx.enabled else "Suara: MATI"
	)
	world_vbox.add_child(_btn_sfx)

	_btn_update = Button.new()
	_btn_update.text = "Cek Update"
	_style_button(_btn_update, true, Color("#f59e0b"))
	_btn_update.pressed.connect(_on_update_button_pressed)
	world_vbox.add_child(_btn_update)

	_inspector_panel = PanelContainer.new()
	_inspector_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_inspector_panel.offset_top = 72
	_inspector_panel.offset_left = -210
	_inspector_panel.offset_right = 210
	_inspector_panel.add_theme_stylebox_override("panel", _make_pill_style(Color("#fff9ee"), 18, Color("#0284c7"), 3))
	_inspector_panel.visible = false
	root.add_child(_inspector_panel)

	var insp_vbox := VBoxContainer.new()
	insp_vbox.add_theme_constant_override("separation", 8)
	_inspector_panel.add_child(insp_vbox)

	_lbl_insp_title = Label.new()
	_lbl_insp_title.text = "Bangunan"
	_lbl_insp_title.add_theme_font_size_override("font_size", 16)
	_lbl_insp_title.add_theme_color_override("font_color", Color("#9a3412"))
	insp_vbox.add_child(_lbl_insp_title)

	_lbl_insp_meta = Label.new()
	_lbl_insp_meta.text = "Lv.1"
	_lbl_insp_meta.add_theme_font_size_override("font_size", 13)
	_lbl_insp_meta.add_theme_color_override("font_color", Color("#4a2e19"))
	insp_vbox.add_child(_lbl_insp_meta)

	var insp_btns := HBoxContainer.new()
	insp_btns.add_theme_constant_override("separation", 8)
	insp_vbox.add_child(insp_btns)

	_btn_insp_upgrade = Button.new()
	_btn_insp_upgrade.text = "Upgrade (+Lv)"
	_btn_insp_upgrade.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_button(_btn_insp_upgrade, true, Color("#2563eb"))
	_btn_insp_upgrade.pressed.connect(_upgrade_selected_building)
	insp_btns.add_child(_btn_insp_upgrade)

	var btn_insp_rot := Button.new()
	btn_insp_rot.text = "Putar 90°"
	_style_button(btn_insp_rot, true, Color("#f59e0b"), 13)
	btn_insp_rot.pressed.connect(_rotate_selected_building)
	insp_btns.add_child(btn_insp_rot)

	var btn_insp_del := Button.new()
	btn_insp_del.text = "Hapus"
	_style_button(btn_insp_del, true, Color("#ef4444"))
	btn_insp_del.pressed.connect(_delete_selected_building)
	insp_btns.add_child(btn_insp_del)

	var btn_insp_close := Button.new()
	btn_insp_close.text = "Tutup"
	_style_button(btn_insp_close)
	btn_insp_close.pressed.connect(func(): _inspector_panel.visible = false)
	insp_btns.add_child(btn_insp_close)

	_set_category("all")
	_set_active_tool("build")
	_select_road_brush("road")
	if update_overlay != null:
		hud_layer.move_child(update_overlay, hud_layer.get_child_count() - 1)

func _set_category(cat_id: String) -> void:
	_active_category = cat_id
	for cid in _cat_buttons.keys():
		_style_button(_cat_buttons[cid], cid == cat_id, Color("#16a34a"), 14)
	_rebuild_palette_buttons()

func _rebuild_palette_buttons() -> void:
	for c in _pal_hbox.get_children():
		c.queue_free()
	var vp_w := get_viewport().get_visible_rect().size.x
	var avail_w := maxf(960.0, vp_w - 172.0)
	var card_w := clampf((avail_w - 50.0) / 6.0, 138.0, 196.0)
	var coin_tex := _load_tex("res://ui/icons/icon_coin.png")
	var first_visible := -1
	var selected_still_visible := false
	for i in range(CATALOG.size()):
		var item: Dictionary = CATALOG[i]
		if _active_category != "all" and str(item["cat"]) != _active_category:
			continue
		if first_visible == -1:
			first_visible = i
		if i == _selected_catalog_idx:
			selected_still_visible = true
		var idx := i
		var cid := str(item["id"])
		var is_sel := (idx == _selected_catalog_idx)

		var card := Button.new()
		card.custom_minimum_size = Vector2(card_w, 120)
		var card_bg := Color("#fef08a") if is_sel else Color("#fffdf7")
		var card_border := Color("#ea580c") if is_sel else Color("#6b4423")
		card.add_theme_stylebox_override("normal", _make_pill_style(card_bg, 16, card_border, 3 if is_sel else 2))
		card.add_theme_stylebox_override("hover", _make_pill_style(card_bg.lightened(0.05), 16, card_border, 3))
		card.add_theme_stylebox_override("pressed", _make_pill_style(card_bg.darkened(0.07), 16, card_border, 2))
		card.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		card.pressed.connect(func(): _select_catalog_item(idx))

		var cm := MarginContainer.new()
		cm.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		cm.add_theme_constant_override("margin_left", 9)
		cm.add_theme_constant_override("margin_right", 9)
		cm.add_theme_constant_override("margin_top", 6)
		cm.add_theme_constant_override("margin_bottom", 9)
		cm.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(cm)

		var cv := VBoxContainer.new()
		cv.add_theme_constant_override("separation", 2)
		cv.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cm.add_child(cv)

		var top_c := HBoxContainer.new()
		top_c.alignment = BoxContainer.ALIGNMENT_END
		top_c.add_theme_constant_override("separation", 3)
		top_c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var ci := TextureRect.new()
		ci.texture = coin_tex
		ci.custom_minimum_size = Vector2(16, 16)
		ci.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ci.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ci.mouse_filter = Control.MOUSE_FILTER_IGNORE
		top_c.add_child(ci)
		var clbl := Label.new()
		clbl.text = str(item["cost"])
		clbl.add_theme_font_size_override("font_size", 12)
		clbl.add_theme_color_override("font_color", Color("#7c4a1d"))
		clbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		top_c.add_child(clbl)
		cv.add_child(top_c)

		var sp := TextureRect.new()
		sp.texture = _load_tex("res://ui/thumbs/%s.png" % cid)
		sp.size_flags_vertical = Control.SIZE_EXPAND_FILL
		sp.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		sp.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		sp.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cv.add_child(sp)

		var nlbl := Label.new()
		nlbl.text = str(item["name"])
		nlbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		nlbl.add_theme_font_size_override("font_size", 13)
		nlbl.add_theme_color_override("font_color", Color("#4a2e19"))
		nlbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cv.add_child(nlbl)

		_pal_hbox.add_child(card)
	if not selected_still_visible and first_visible != -1:
		_selected_catalog_idx = first_visible
		_rebuild_palette_buttons()
	_pal_scroll.scroll_horizontal = 0

func _set_active_tool(tool_id: String) -> void:
	_active_tool = tool_id
	_clear_ghost_preview()
	_inspector_panel.visible = false
	_sub_world_panel.visible = false
	_sub_build_panel.visible = (tool_id == "build")
	_sub_road_panel.visible = (tool_id == "road")
	for tid in _dock_buttons.keys():
		var base_col: Color = DOCK_COLORS.get(tid, Color("#22c55e"))
		var is_sel: bool = (tid == tool_id)
		var btn: Button = _dock_buttons[tid]
		var col := base_col if is_sel else base_col.lerp(Color("#fff4de"), 0.55)
		_style_button(btn, is_sel, base_col, 15)
		if not is_sel:
			btn.add_theme_stylebox_override("normal", _make_pill_style(col, 15, Color("#6b4423"), 2))

func _select_catalog_item(idx: int) -> void:
	_selected_catalog_idx = idx
	_rebuild_palette_buttons()
	if _ghost_gx >= 0:
		_show_ghost_preview(_ghost_gx, _ghost_gy)

func _select_road_brush(brush_id: String) -> void:
	_road_brush = brush_id
	for bid in _road_brush_buttons.keys():
		_style_button(_road_brush_buttons[bid], bid == brush_id, Color("#38bdf8"), 14)

func _toggle_world_menu() -> void:
	_sub_world_panel.visible = not _sub_world_panel.visible

func _toggle_freebuild() -> void:
	var fb := not bool(_city_data.get("freeBuild", true))
	_city_data["freeBuild"] = fb
	_update_hud_stats()
	_show_toast("Mode Gratis aktif!" if fb else "Mode Ekonomi aktif!")

func _show_toast(msg: String) -> void:
	if _lbl_toast == null:
		return
	_lbl_toast.text = msg
	_lbl_toast.visible = true
	_toast_timer = 2.2

# ============================================================================
# INTERAKSI TAP 3D RAYCAST (BANGUN, KUAS, INFO/UPGRADE, HAPUS)
# ============================================================================
func _create_cursor_mesh() -> void:
	_cursor_mesh = MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(TILE_SIZE * 0.96, 0.06, TILE_SIZE * 0.96)
	_cursor_mesh.mesh = box
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.22, 0.85, 0.45, 0.55)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.emission_enabled = true
	mat.emission = Color(0.22, 0.85, 0.45)
	_cursor_mesh.material_override = mat
	_cursor_mesh.visible = false
	add_child(_cursor_mesh)

func _on_map_tapped(screen_pos: Vector2) -> void:
	if _active_tool == "pan" or _camera_rig == null:
		return
	_sub_world_panel.visible = false

	var cam := _camera_rig.get_camera()
	var ray_origin := cam.project_ray_origin(screen_pos)
	var ray_dir := cam.project_ray_normal(screen_pos)
	var ground_plane := Plane(Vector3.UP, 0.0)
	var hit = ground_plane.intersects_ray(ray_origin, ray_dir)
	if hit == null:
		return

	var hit_pos: Vector3 = hit
	var gx := int(floor(hit_pos.x / TILE_SIZE))
	var gy := int(floor(hit_pos.z / TILE_SIZE))
	if gx < 0 or gy < 0 or gx >= _grid_size or gy >= _grid_size:
		return

	_flash_cursor(gx, gy)

	match _active_tool:
		"build":
			if _ghost_gx == gx and _ghost_gy == gy and _ghost_valid:
				_confirm_ghost_placement()
			else:
				_show_ghost_preview(gx, gy)
		"road":
			_try_paint_tile(gx, gy)
		"erase":
			_try_erase_at(gx, gy)
		"info":
			_try_inspect_at(gx, gy)

func _flash_cursor(gx: int, gy: int) -> void:
	if _cursor_mesh == null:
		return
	_cursor_mesh.position = Vector3((gx + 0.5) * TILE_SIZE, 0.16, (gy + 0.5) * TILE_SIZE)
	_cursor_mesh.visible = true
	var tw := create_tween()
	tw.tween_interval(0.35)
	tw.tween_callback(func(): _cursor_mesh.visible = false)

func _is_station_or_main_rail(gx: int, gy: int) -> bool:
	var track_col := int(_city_data.get("trackCol", _grid_size / 2))
	if gx == track_col:
		return true
	var sr: Dictionary = _city_data.get("stationRect", {})
	var sx := int(sr.get("x", -99))
	var sy := int(sr.get("y", -99))
	var sw := int(sr.get("w", 0))
	var sh := int(sr.get("h", 0))
	return gx >= sx and gx < sx + sw and gy >= sy and gy < sy + sh

func _find_building_at(gx: int, gy: int) -> int:
	var blds: Array = _city_data.get("buildings", [])
	for i in range(blds.size()):
		var b: Dictionary = blds[i]
		var bx := int(b.get("x", 0))
		var by := int(b.get("y", 0))
		var bw := int(b.get("w", 1))
		var bh := int(b.get("h", 1))
		if gx >= bx and gx < bx + bw and gy >= by and gy < by + bh:
			return i
	return -1

func _has_tile_in_list(key: String, gx: int, gy: int) -> bool:
	for pt in _city_data.get(key, []):
		if pt is Array and pt.size() >= 2 and int(pt[0]) == gx and int(pt[1]) == gy:
			return true
	return false

func _remove_tile_from_list(key: String, gx: int, gy: int) -> bool:
	var arr: Array = _city_data.get(key, [])
	for i in range(arr.size() - 1, -1, -1):
		var pt = arr[i]
		if pt is Array and pt.size() >= 2 and int(pt[0]) == gx and int(pt[1]) == gy:
			arr.remove_at(i)
			return true
	return false

func _try_place_building(gx: int, gy: int) -> void:
	var item: Dictionary = CATALOG[_selected_catalog_idx]
	var orig_w := int(item["w"])
	var orig_h := int(item["h"])
	var rotated_90 := (_build_rotation_deg == 90 or _build_rotation_deg == 270)
	var bw := orig_h if rotated_90 else orig_w
	var bh := orig_w if rotated_90 else orig_h
	var cost := int(item["cost"])
	var free_build := bool(_city_data.get("freeBuild", true))
	var cash := int(_city_data.get("cash", 0))

	if gx + bw > _grid_size or gy + bh > _grid_size:
		_show_toast("Melewati batas peta!")
		return
	if not free_build and cash < cost:
		_show_toast("Kas kurang! Butuh $%d" % cost)
		return

	for dx in range(bw):
		for dy in range(bh):
			var tx := gx + dx
			var ty := gy + dy
			if _is_station_or_main_rail(tx, ty):
				_show_toast("Tidak bisa menimpa rel/stasiun!")
				return
			if _find_building_at(tx, ty) != -1:
				_show_toast("Lahan sudah terisi bangunan!")
				return
			if _has_tile_in_list("riverTiles", tx, ty) or _has_tile_in_list("customRiverTiles", tx, ty):
				_show_toast("Tidak bisa membangun di atas sungai!")
				return

	for dx in range(bw):
		for dy in range(bh):
			_remove_tile_from_list("customTreeTiles", gx + dx, gy + dy)
			_remove_tile_from_list("roadTiles", gx + dx, gy + dy)

	if not free_build:
		_city_data["cash"] = cash - cost

	var new_b := {
		"id": item["id"],
		"name": item["name"],
		"x": gx,
		"y": gy,
		"w": bw,
		"h": bh,
		"origW": orig_w,
		"origH": orig_h,
		"rotY": _build_rotation_deg,
		"floor": 1,
		"upgradeLevel": 1,
		"zoneLevel": 1,
		"zoneType": "",
		"heightZ": item["heightZ"],
		"colorRoof": item["colorRoof"],
		"colorWall": item["colorWall"],
	}
	var blds: Array = _city_data.get("buildings", [])
	blds.append(new_b)
	_city_data["buildings"] = blds
	if _auto_road:
		_auto_connect_building_road(gx, gy, bw, bh)
	_recalc_stats()
	_rebuild_world_meshes(false)
	if _sfx != null:
		_sfx.play_sfx("build")
	_show_toast("%s dibangun + jalan otomatis!" % item["name"] if _auto_road else "%s dibangun!" % item["name"])

func _try_paint_tile(gx: int, gy: int) -> void:
	if _is_station_or_main_rail(gx, gy):
		_show_toast("Petak ini milik rel/stasiun utama!")
		return
	if _find_building_at(gx, gy) != -1:
		_show_toast("Hapus bangunan dulu di petak ini!")
		return

	match _road_brush:
		"road":
			if not _has_tile_in_list("roadTiles", gx, gy):
				var arr: Array = _city_data.get("roadTiles", [])
				arr.append([gx, gy])
				_city_data["roadTiles"] = arr
				_remove_tile_from_list("customTreeTiles", gx, gy)
				_rebuild_world_meshes(false)
		"rail":
			if not _has_tile_in_list("customRailTiles", gx, gy):
				var arr: Array = _city_data.get("customRailTiles", [])
				arr.append([gx, gy])
				_city_data["customRailTiles"] = arr
				_remove_tile_from_list("customTreeTiles", gx, gy)
				_rebuild_world_meshes(false)
		"river":
			if not _has_tile_in_list("customRiverTiles", gx, gy):
				var arr: Array = _city_data.get("customRiverTiles", [])
				arr.append([gx, gy])
				_city_data["customRiverTiles"] = arr
				_remove_tile_from_list("customTreeTiles", gx, gy)
				_rebuild_world_meshes(false)
		"tree":
			if not _has_tile_in_list("customTreeTiles", gx, gy) and not _has_tile_in_list("roadTiles", gx, gy):
				var arr: Array = _city_data.get("customTreeTiles", [])
				arr.append([gx, gy])
				_city_data["customTreeTiles"] = arr
				_rebuild_world_meshes(false)

func _try_erase_at(gx: int, gy: int) -> void:
	var b_idx := _find_building_at(gx, gy)
	if b_idx != -1:
		var blds: Array = _city_data.get("buildings", [])
		var bname := str(blds[b_idx].get("name", "Bangunan"))
		blds.remove_at(b_idx)
		_recalc_stats()
		_rebuild_world_meshes(false)
		if _sfx != null:
			_sfx.play_sfx("erase")
		_show_toast("%s dihapus" % bname)
		return

	var removed := false
	removed = _remove_tile_from_list("roadTiles", gx, gy) or removed
	removed = _remove_tile_from_list("customRailTiles", gx, gy) or removed
	removed = _remove_tile_from_list("customRiverTiles", gx, gy) or removed
	removed = _remove_tile_from_list("customTreeTiles", gx, gy) or removed
	if removed:
		_rebuild_world_meshes(false)
		_show_toast("Petak dibersihkan")

func _try_inspect_at(gx: int, gy: int) -> void:
	var b_idx := _find_building_at(gx, gy)
	if b_idx == -1:
		_inspector_panel.visible = false
		return
	_selected_building_idx = b_idx
	var b: Dictionary = _city_data["buildings"][b_idx]
	var lv := int(b.get("upgradeLevel", 1))
	_lbl_insp_title.text = "%s (Lv.%d)" % [str(b.get("name", "Bangunan")), lv]
	_lbl_insp_meta.text = "Ukuran %dx%d  |  Posisi (%d, %d)" % [int(b.get("w", 1)), int(b.get("h", 1)), int(b.get("x", 0)), int(b.get("y", 0))]
	_btn_insp_upgrade.disabled = (lv >= 5)
	_btn_insp_upgrade.text = "Level Maks" if lv >= 5 else "Upgrade Lv.%d" % (lv + 1)
	_inspector_panel.visible = true

func _upgrade_selected_building() -> void:
	if _selected_building_idx < 0 or _selected_building_idx >= (_city_data.get("buildings", []) as Array).size():
		return
	var b: Dictionary = _city_data["buildings"][_selected_building_idx]
	var lv := int(b.get("upgradeLevel", 1))
	if lv >= 5:
		return
	b["upgradeLevel"] = lv + 1
	_recalc_stats()
	_rebuild_world_meshes(false)
	_try_inspect_at(int(b["x"]), int(b["y"]))
	if _sfx != null:
		_sfx.play_sfx("upgrade")
	_show_toast("%s naik ke Lv.%d!" % [str(b.get("name", "Bangunan")), lv + 1])

func _delete_selected_building() -> void:
	if _selected_building_idx < 0 or _selected_building_idx >= (_city_data.get("buildings", []) as Array).size():
		return
	var blds: Array = _city_data["buildings"]
	var bname := str(blds[_selected_building_idx].get("name", "Bangunan"))
	blds.remove_at(_selected_building_idx)
	_selected_building_idx = -1
	_inspector_panel.visible = false
	_recalc_stats()
	_rebuild_world_meshes(false)
	if _sfx != null:
		_sfx.play_sfx("erase")
	_show_toast("%s dihapus" % bname)

# ============================================================================
# SIMPAN / MUAT / IMPOR JSON
# ============================================================================
func _save_city_local() -> void:
	var f := FileAccess.open(LOCAL_SAVE_PATH, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(_city_data, "  "))
		f.close()
		_sub_world_panel.visible = false
		_show_toast("Kota tersimpan di HP!")

func _on_json_file_selected(path: String) -> void:
	load_city_from_file(path)
	_show_toast("Cetak biru berhasil dimuat!")

func load_city_from_file(path: String) -> void:
	if not FileAccess.file_exists(path):
		return
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return
	var parsed = JSON.parse_string(file.get_as_text())
	file.close()
	if typeof(parsed) != TYPE_DICTIONARY:
		return
	_city_data = (parsed as Dictionary).duplicate(true)
	_recalc_stats()
	_rebuild_world_meshes(true)

func _recalc_stats() -> void:
	var total_pop := 40
	var power_net := 15
	var water_net := 15
	for b in _city_data.get("buildings", []):
		if b is Dictionary:
			var bid := str(b.get("id", ""))
			var lv := int(b.get("upgradeLevel", 1))
			var area := int(b.get("w", 1)) * int(b.get("h", 1))
			total_pop += area * 18 * lv
			if bid == "powerplant":
				power_net += 24 * lv
			elif bid == "watertower":
				water_net += 24 * lv
			else:
				power_net -= area * 2
				water_net -= area * 2
	var stats: Dictionary = _city_data.get("stats", {})
	stats["population"] = total_pop
	stats["powerNet"] = power_net
	stats["waterNet"] = water_net
	_city_data["stats"] = stats
	_update_hud_stats()

func _update_hud_stats() -> void:
	var station_name := str(_city_data.get("stationName", "Stasiun Moyori"))
	var stats: Dictionary = _city_data.get("stats", {})
	var pop := int(stats.get("population", 0))
	var free_build := bool(_city_data.get("freeBuild", true))
	var cash := int(_city_data.get("cash", 0))
	_lbl_station.text = station_name
	_lbl_pop.text = "Warga: %d" % pop
	_lbl_cash.text = "Gratis" if free_build else "$%d" % cash
	var pw := int(stats.get("powerNet", 0))
	var wt := int(stats.get("waterNet", 0))
	if _lbl_power != null:
		_lbl_power.text = "%s%d" % ["+" if pw >= 0 else "", pw]
		_lbl_power.add_theme_color_override("font_color", Color("#dc2626") if pw < 0 else Color("#b45309"))
	if _lbl_water != null:
		_lbl_water.text = "%s%d" % ["+" if wt >= 0 else "", wt]
		_lbl_water.add_theme_color_override("font_color", Color("#dc2626") if wt < 0 else Color("#0369a1"))
	if _btn_freebuild != null:
		_btn_freebuild.text = "Mode: Gratis" if free_build else "Mode: Ekonomi"
	if _btn_mapsize != null:
		_btn_mapsize.text = "Peta: %dx%d (+Perbesar)" % [_grid_size, _grid_size]

# ============================================================================
# SIANG / MALAM & TUR KERETA
# ============================================================================
func _on_follow_pressed() -> void:
	if _camera_rig == null or _active_train == null:
		return
	_sub_world_panel.visible = false
	if _camera_rig.is_following():
		_camera_rig.focus_on_grid(_grid_size, TILE_SIZE)
		_btn_follow.text = "Tur Kereta"
	else:
		_camera_rig.set_follow_target(_active_train)
		_btn_follow.text = "Lepas Kamera"

func _on_night_pressed() -> void:
	_is_night = not _is_night
	_btn_night.text = "Mode Siang" if _is_night else "Mode Malam"
	if _sun_light != null:
		_sun_light.light_energy = 0.24 if _is_night else 0.92
		_sun_light.light_color = Color("#7ea6ff") if _is_night else Color("#fff4e0")
	if _world_env != null and _world_env.environment != null:
		_world_env.environment.ambient_light_energy = 0.20 if _is_night else 0.42
		_world_env.environment.background_color = Color("#0c1425") if _is_night else Color("#a7d3f5")
	for wm in _window_mats:
		if wm != null:
			wm.emission_enabled = _is_night
			wm.emission = Color("#fde047")
			wm.emission_energy_multiplier = 1.4 if _is_night else 0.0
	if _active_train != null:
		_active_train.set_night_mode(_is_night)

# ============================================================================
# RENDER 3D DIORAMA KOTA
# ============================================================================
func _on_train_station_arrived() -> void:
	if not bool(_city_data.get("freeBuild", true)):
		var stats: Dictionary = _city_data.get("stats", {})
		var pop := int(stats.get("population", 0))
		var fare := maxi(15, pop / 10)
		_city_data["cash"] = int(_city_data.get("cash", 0)) + fare
		_update_hud_stats()
		_show_toast("KRL tiba di stasiun! Tiket +$%d" % fare)

func _rebuild_world_meshes(reset_cam: bool) -> void:
	for child in city_root.get_children():
		child.queue_free()
	_active_train = null
	_window_mats.clear()

	_grid_size = int(_city_data.get("gridSize", 18))
	var track_col := int(_city_data.get("trackCol", _grid_size / 2))
	var theme_str := str(_city_data.get("theme", "indo"))
	var station_rect: Dictionary = _city_data.get("stationRect", {"x": track_col - 1, "y": _grid_size / 2 - 1, "w": 2, "h": 2})

	_build_ground(_grid_size)

	var river_set: Dictionary = {}
	for pt in _city_data.get("riverTiles", []):
		if pt is Array and pt.size() >= 2:
			river_set["%d,%d" % [int(pt[0]), int(pt[1])]] = Vector2i(int(pt[0]), int(pt[1]))
	for pt in _city_data.get("customRiverTiles", []):
		if pt is Array and pt.size() >= 2:
			river_set["%d,%d" % [int(pt[0]), int(pt[1])]] = Vector2i(int(pt[0]), int(pt[1]))
	_build_river(river_set.values())

	var bridge_set: Dictionary = {}
	for pt in _city_data.get("bridgeTiles", []):
		if pt is Array and pt.size() >= 2:
			bridge_set["%d,%d" % [int(pt[0]), int(pt[1])]] = true
	_build_roads(_city_data.get("roadTiles", []), bridge_set, river_set)

	_build_main_railway(_grid_size, track_col)
	_build_custom_rails(_city_data.get("customRailTiles", []))
	_build_station(station_rect, theme_str == "indo")
	_build_trees(_city_data.get("customTreeTiles", []))

	for b in _city_data.get("buildings", []):
		if b is Dictionary:
			_build_building(b as Dictionary)

	var train := TrainController.new()
	city_root.add_child(train)
	var station_center_z := (float(station_rect.get("y", _grid_size / 2)) + float(station_rect.get("h", 2)) * 0.5) * TILE_SIZE
	train.setup_train((track_col + 0.5) * TILE_SIZE, -2.0 * TILE_SIZE, (_grid_size + 2.0) * TILE_SIZE, station_center_z, theme_str == "indo")
	train.set_night_mode(_is_night)
	_active_train = train
	train.station_arrived.connect(_on_train_station_arrived)

	# Warga 3D di trotoar + mobil 2 lajur kiri anti-tabrak + berhenti saat KRL lewat
	var traffic := CityTraffic.new()
	city_root.add_child(traffic)
	traffic.set_rail_crossing((track_col + 0.5) * TILE_SIZE, train)
	traffic.rebuild_traffic(_city_data.get("roadTiles", []), TILE_SIZE, 48, 20)
	_traffic = traffic

	if reset_cam and _camera_rig != null:
		_camera_rig.focus_on_grid(_grid_size, TILE_SIZE)
		if _btn_follow != null:
			_btn_follow.text = "Tur Kereta"

func _build_ground(grid_size: int) -> void:
	var size_world := grid_size * TILE_SIZE
	var base := MeshInstance3D.new()
	var base_box := BoxMesh.new()
	base_box.size = Vector3(size_world + 1.4, 1.2, size_world + 1.4)
	base.mesh = base_box
	base.position = Vector3(size_world * 0.5, -0.78, size_world * 0.5)
	var earth_mat := StandardMaterial3D.new()
	var earth_tex := _load_tex("res://textures/earth_cliff.png")
	if earth_tex != null:
		earth_mat.albedo_texture = earth_tex
		earth_mat.uv1_triplanar = true
		earth_mat.uv1_scale = Vector3(0.45, 0.45, 0.45)
		earth_mat.albedo_color = Color(0.92, 0.88, 0.82)
	else:
		earth_mat.albedo_color = Color("#7c5e44")
	earth_mat.roughness = 0.95
	base.material_override = earth_mat
	city_root.add_child(base)

	var grass := MeshInstance3D.new()
	var gbox := BoxMesh.new()
	gbox.size = Vector3(size_world + 1.6, 0.24, size_world + 1.6)
	grass.mesh = gbox
	grass.position = Vector3(size_world * 0.5, -0.12, size_world * 0.5)
	var grass_mat := StandardMaterial3D.new()
	var grass_tex := _load_tex("res://textures/grass_tile.png")
	if grass_tex != null:
		grass_mat.albedo_texture = grass_tex
		grass_mat.uv1_triplanar = true
		grass_mat.uv1_scale = Vector3(0.32, 0.32, 0.32)
		grass_mat.albedo_color = Color(0.86, 0.92, 0.82)
	else:
		grass_mat.albedo_color = Color("#5f9a4b")
	grass_mat.roughness = 0.94
	grass.material_override = grass_mat
	city_root.add_child(grass)

func _build_river(tiles: Array) -> void:
	_water_mat_ref = null
	if tiles.is_empty():
		return
	var river_lookup := {}
	for cell in tiles:
		var v: Vector2i = cell
		river_lookup["%d,%d" % [v.x, v.y]] = true

	var water_mat := StandardMaterial3D.new()
	var water_tex := _load_tex("res://textures/water_river.png")
	if water_tex != null:
		water_mat.albedo_texture = water_tex
		water_mat.uv1_triplanar = true
		water_mat.uv1_scale = Vector3(0.45, 0.45, 0.45)
		water_mat.albedo_color = Color(0.82, 0.94, 1.0, 0.94)
	else:
		water_mat.albedo_color = Color(0.14, 0.54, 0.82, 0.92)
	water_mat.roughness = 0.18
	water_mat.metallic = 0.12
	water_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_water_mat_ref = water_mat

	var bank_mat := StandardMaterial3D.new()
	bank_mat.albedo_color = Color("#c2ab84")
	bank_mat.roughness = 0.94

	var water_box := BoxMesh.new()
	water_box.size = Vector3(TILE_SIZE * 1.02, 0.07, TILE_SIZE * 1.02)
	var bank_edge_h := BoxMesh.new()
	bank_edge_h.size = Vector3(TILE_SIZE * 1.06, 0.06, 0.16)
	var bank_edge_v := BoxMesh.new()
	bank_edge_v.size = Vector3(0.16, 0.06, TILE_SIZE * 1.06)

	for cell in tiles:
		var v: Vector2i = cell
		var cx := (v.x + 0.5) * TILE_SIZE
		var cz := (v.y + 0.5) * TILE_SIZE
		var m := MeshInstance3D.new()
		m.mesh = water_box
		m.material_override = water_mat
		m.position = Vector3(cx, 0.032, cz)
		city_root.add_child(m)

		# Tepi tanah sungai HANYA di sisi luar (tidak memotong di dalam air!)
		var half := TILE_SIZE * 0.5
		if not river_lookup.has("%d,%d" % [v.x, v.y - 1]):
			var bn := MeshInstance3D.new()
			bn.mesh = bank_edge_h
			bn.material_override = bank_mat
			bn.position = Vector3(cx, 0.025, cz - half)
			city_root.add_child(bn)
		if not river_lookup.has("%d,%d" % [v.x, v.y + 1]):
			var bs := MeshInstance3D.new()
			bs.mesh = bank_edge_h
			bs.material_override = bank_mat
			bs.position = Vector3(cx, 0.025, cz + half)
			city_root.add_child(bs)
		if not river_lookup.has("%d,%d" % [v.x - 1, v.y]):
			var bw := MeshInstance3D.new()
			bw.mesh = bank_edge_v
			bw.material_override = bank_mat
			bw.position = Vector3(cx - half, 0.025, cz)
			city_root.add_child(bw)
		if not river_lookup.has("%d,%d" % [v.x + 1, v.y]):
			var be := MeshInstance3D.new()
			be.mesh = bank_edge_v
			be.material_override = bank_mat
			be.position = Vector3(cx + half, 0.025, cz)
			city_root.add_child(be)

func _build_roads(road_tiles: Array, bridge_set: Dictionary, river_set: Dictionary) -> void:
	if road_tiles.is_empty():
		return
	var road_lookup := {}
	for pt in road_tiles:
		if pt is Array and pt.size() >= 2:
			road_lookup["%d,%d" % [int(pt[0]), int(pt[1])]] = true

	var asphalt_mat := StandardMaterial3D.new()
	var asphalt_tex := _load_tex("res://textures/asphalt_road.png")
	if asphalt_tex != null:
		asphalt_mat.albedo_texture = asphalt_tex
		asphalt_mat.uv1_triplanar = true
		asphalt_mat.uv1_scale = Vector3(0.5, 0.5, 0.5)
		asphalt_mat.albedo_color = Color(0.92, 0.94, 0.98)
	else:
		asphalt_mat.albedo_color = Color("#374151")
	asphalt_mat.roughness = 0.88

	var curb_mat := StandardMaterial3D.new()
	curb_mat.albedo_color = Color("#d8d0c2")
	curb_mat.roughness = 0.90

	var bridge_mat := StandardMaterial3D.new()
	bridge_mat.albedo_color = Color("#b8c2ce")
	bridge_mat.roughness = 0.78

	var rail_guard_mat := StandardMaterial3D.new()
	rail_guard_mat.albedo_color = Color("#e2e8f0")
	rail_guard_mat.roughness = 0.65

	var mk_mat := StandardMaterial3D.new()
	mk_mat.albedo_color = Color("#fde047")
	mk_mat.roughness = 0.6

	var w_asphalt := TILE_SIZE * 0.72
	var arm_len := (TILE_SIZE - w_asphalt) * 0.5 + 0.04
	var arm_off := (w_asphalt + arm_len) * 0.5 - 0.02

	var curb_box := BoxMesh.new()
	curb_box.size = Vector3(TILE_SIZE * 1.0, 0.045, TILE_SIZE * 1.0)
	var center_box := BoxMesh.new()
	center_box.size = Vector3(w_asphalt, 0.072, w_asphalt)
	var arm_ns_box := BoxMesh.new()
	arm_ns_box.size = Vector3(w_asphalt, 0.072, arm_len)
	var arm_ew_box := BoxMesh.new()
	arm_ew_box.size = Vector3(arm_len, 0.072, w_asphalt)

	var bridge_deck := BoxMesh.new()
	bridge_deck.size = Vector3(TILE_SIZE * 1.02, 0.14, TILE_SIZE * 1.02)
	var bridge_asphalt := BoxMesh.new()
	bridge_asphalt.size = Vector3(TILE_SIZE * 1.02, 0.03, w_asphalt)
	var bridge_asphalt_v := BoxMesh.new()
	bridge_asphalt_v.size = Vector3(w_asphalt, 0.03, TILE_SIZE * 1.02)
	var guard_h := BoxMesh.new()
	guard_h.size = Vector3(TILE_SIZE * 1.02, 0.18, 0.09)
	var guard_v := BoxMesh.new()
	guard_v.size = Vector3(0.09, 0.18, TILE_SIZE * 1.02)

	var dash_ns := BoxMesh.new()
	dash_ns.size = Vector3(0.08, 0.014, 0.42)
	var dash_ew := BoxMesh.new()
	dash_ew.size = Vector3(0.42, 0.014, 0.08)

	for pt in road_tiles:
		if not (pt is Array and pt.size() >= 2):
			continue
		var gx := int(pt[0])
		var gy := int(pt[1])
		var key := "%d,%d" % [gx, gy]
		var is_bridge := bridge_set.has(key) or river_set.has(key)
		var cx := (gx + 0.5) * TILE_SIZE
		var cz := (gy + 0.5) * TILE_SIZE

		var has_n := road_lookup.has("%d,%d" % [gx, gy - 1])
		var has_s := road_lookup.has("%d,%d" % [gx, gy + 1])
		var has_w := road_lookup.has("%d,%d" % [gx - 1, gy])
		var has_e := road_lookup.has("%d,%d" % [gx + 1, gy])
		var deg := int(has_n) + int(has_s) + int(has_w) + int(has_e)

		if is_bridge:
			var deck := MeshInstance3D.new()
			deck.mesh = bridge_deck
			deck.material_override = bridge_mat
			deck.position = Vector3(cx, 0.10, cz)
			city_root.add_child(deck)
			var is_ew := (has_w or has_e) and not (has_n or has_s)
			var ba := MeshInstance3D.new()
			ba.mesh = bridge_asphalt if is_ew else bridge_asphalt_v
			ba.material_override = asphalt_mat
			ba.position = Vector3(cx, 0.175, cz)
			city_root.add_child(ba)
			# Pagar kiri-kanan jembatan
			var goff := TILE_SIZE * 0.44
			for side in [-goff, goff]:
				var gd := MeshInstance3D.new()
				gd.mesh = guard_h if is_ew else guard_v
				gd.material_override = rail_guard_mat
				gd.position = Vector3(cx, 0.24, cz + side) if is_ew else Vector3(cx + side, 0.24, cz)
				city_root.add_child(gd)
			var mk := MeshInstance3D.new()
			mk.mesh = dash_ew if is_ew else dash_ns
			mk.material_override = mk_mat
			mk.position = Vector3(cx, 0.195, cz)
			city_root.add_child(mk)
		else:
			# Trotoar luar + Aspal menyambung mulus ke semua tetangga jalan!
			var curb := MeshInstance3D.new()
			curb.mesh = curb_box
			curb.material_override = curb_mat
			curb.position = Vector3(cx, 0.022, cz)
			city_root.add_child(curb)

			var mid := MeshInstance3D.new()
			mid.mesh = center_box
			mid.material_override = asphalt_mat
			mid.position = Vector3(cx, 0.044, cz)
			city_root.add_child(mid)

			if has_n:
				var an := MeshInstance3D.new()
				an.mesh = arm_ns_box
				an.material_override = asphalt_mat
				an.position = Vector3(cx, 0.044, cz - arm_off)
				city_root.add_child(an)
			if has_s:
				var as_m := MeshInstance3D.new()
				as_m.mesh = arm_ns_box
				as_m.material_override = asphalt_mat
				as_m.position = Vector3(cx, 0.044, cz + arm_off)
				city_root.add_child(as_m)
			if has_w:
				var aw := MeshInstance3D.new()
				aw.mesh = arm_ew_box
				aw.material_override = asphalt_mat
				aw.position = Vector3(cx - arm_off, 0.044, cz)
				city_root.add_child(aw)
			if has_e:
				var ae := MeshInstance3D.new()
				ae.mesh = arm_ew_box
				ae.material_override = asphalt_mat
				ae.position = Vector3(cx + arm_off, 0.044, cz)
				city_root.add_child(ae)

			# Marka garis putus-putus hanya di ruas lurus (bersih di perempatan/tikungan)
			if (has_n or has_s) and not (has_w or has_e):
				var mk := MeshInstance3D.new()
				mk.mesh = dash_ns
				mk.material_override = mk_mat
				mk.position = Vector3(cx, 0.084, cz)
				city_root.add_child(mk)
			elif (has_w or has_e) and not (has_n or has_s):
				var mk := MeshInstance3D.new()
				mk.mesh = dash_ew
				mk.material_override = mk_mat
				mk.position = Vector3(cx, 0.084, cz)
				city_root.add_child(mk)
			elif deg == 0:
				var mk := MeshInstance3D.new()
				mk.mesh = dash_ns
				mk.material_override = mk_mat
				mk.position = Vector3(cx, 0.084, cz)
				city_root.add_child(mk)
			elif deg >= 3:
				# Zebra Cross 3D otomatis di mulut perempatan & pertigaan!
				var z_mat := StandardMaterial3D.new()
				z_mat.albedo_color = Color("#f8fafc")
				var zb_ns := BoxMesh.new()
				zb_ns.size = Vector3(0.10, 0.014, 0.24)
				var zb_ew := BoxMesh.new()
				zb_ew.size = Vector3(0.24, 0.014, 0.10)
				for off in [-0.34, -0.17, 0.0, 0.17, 0.34]:
					if has_n:
						var zn := MeshInstance3D.new()
						zn.mesh = zb_ns
						zn.material_override = z_mat
						zn.position = Vector3(cx + off, 0.084, cz - 0.54)
						city_root.add_child(zn)
					if has_s:
						var zs := MeshInstance3D.new()
						zs.mesh = zb_ns
						zs.material_override = z_mat
						zs.position = Vector3(cx + off, 0.084, cz + 0.54)
						city_root.add_child(zs)
					if has_w:
						var zw := MeshInstance3D.new()
						zw.mesh = zb_ew
						zw.material_override = z_mat
						zw.position = Vector3(cx - 0.54, 0.084, cz + off)
						city_root.add_child(zw)
					if has_e:
						var ze := MeshInstance3D.new()
						ze.mesh = zb_ew
						ze.material_override = z_mat
						ze.position = Vector3(cx + 0.54, 0.084, cz + off)
						city_root.add_child(ze)

func _build_main_railway(grid_size: int, track_col: int) -> void:
	var ballast_mat := StandardMaterial3D.new()
	var bal_tex := _load_tex("res://textures/rail_ballast.png")
	if bal_tex != null:
		ballast_mat.albedo_texture = bal_tex
		ballast_mat.uv1_triplanar = true
		ballast_mat.uv1_scale = Vector3(0.7, 0.7, 0.7)
		ballast_mat.albedo_color = Color(0.92, 0.90, 0.86)
	else:
		ballast_mat.albedo_color = Color("#8d877f")
	ballast_mat.roughness = 0.95

	var tie_mat := StandardMaterial3D.new()
	tie_mat.albedo_color = Color("#6d4c41")
	tie_mat.roughness = 0.90

	var steel_mat := StandardMaterial3D.new()
	steel_mat.albedo_color = Color("#cbd5e1")
	steel_mat.metallic = 0.72
	steel_mat.roughness = 0.28

	var length_world := grid_size * TILE_SIZE
	var cx := (track_col + 0.5) * TILE_SIZE

	var ballast := MeshInstance3D.new()
	var bbox := BoxMesh.new()
	bbox.size = Vector3(TILE_SIZE * 0.76, 0.08, length_world)
	ballast.mesh = bbox
	ballast.material_override = ballast_mat
	ballast.position = Vector3(cx, 0.04, length_world * 0.5)
	city_root.add_child(ballast)

	# Bantalan kayu 3D melintang rapi untuk 1 jalur rel tunggal
	var tie_box := BoxMesh.new()
	tie_box.size = Vector3(0.72, 0.04, 0.14)
	var z_pos := 0.22
	while z_pos < length_world:
		var tie := MeshInstance3D.new()
		tie.mesh = tie_box
		tie.material_override = tie_mat
		tie.position = Vector3(cx, 0.095, z_pos)
		city_root.add_child(tie)
		z_pos += 0.42

	# 2 batang rel baja (= 1 jalur rel kereta tunggal!)
	for side in [-0.23, 0.23]:
		var rail := MeshInstance3D.new()
		var rbox := BoxMesh.new()
		rbox.size = Vector3(0.06, 0.055, length_world)
		rail.mesh = rbox
		rail.material_override = steel_mat
		rail.position = Vector3(cx + side, 0.135, length_world * 0.5)
		city_root.add_child(rail)

func _build_custom_rails(rail_tiles: Array) -> void:
	if rail_tiles.is_empty():
		return
	var track_col := int(_city_data.get("trackCol", 8))
	var rail_lookup := {}
	for pt in rail_tiles:
		if pt is Array and pt.size() >= 2:
			rail_lookup["%d,%d" % [int(pt[0]), int(pt[1])]] = true

	var bal_mat := StandardMaterial3D.new()
	var bal_tex := _load_tex("res://textures/rail_ballast.png")
	if bal_tex != null:
		bal_mat.albedo_texture = bal_tex
		bal_mat.uv1_triplanar = true
		bal_mat.uv1_scale = Vector3(0.7, 0.7, 0.7)
		bal_mat.albedo_color = Color(0.92, 0.90, 0.86)
	else:
		bal_mat.albedo_color = Color("#8d877f")
	bal_mat.roughness = 0.95

	var tie_mat := StandardMaterial3D.new()
	tie_mat.albedo_color = Color("#6d4c41")
	tie_mat.roughness = 0.90

	var steel_mat := StandardMaterial3D.new()
	steel_mat.albedo_color = Color("#cbd5e1")
	steel_mat.metallic = 0.72
	steel_mat.roughness = 0.28

	var bal_box := BoxMesh.new()
	bal_box.size = Vector3(TILE_SIZE * 0.76, 0.08, TILE_SIZE * 1.02)
	var bal_box_ew := BoxMesh.new()
	bal_box_ew.size = Vector3(TILE_SIZE * 1.02, 0.08, TILE_SIZE * 0.76)
	var tie_ns := BoxMesh.new()
	tie_ns.size = Vector3(0.72, 0.04, 0.14)
	var tie_ew := BoxMesh.new()
	tie_ew.size = Vector3(0.14, 0.04, 0.72)
	var rail_ns := BoxMesh.new()
	rail_ns.size = Vector3(0.06, 0.055, TILE_SIZE * 1.02)
	var rail_ew := BoxMesh.new()
	rail_ew.size = Vector3(TILE_SIZE * 1.02, 0.055, 0.06)

	for pt in rail_tiles:
		if not (pt is Array and pt.size() >= 2):
			continue
		var gx := int(pt[0])
		var gy := int(pt[1])
		var cx := (gx + 0.5) * TILE_SIZE
		var cz := (gy + 0.5) * TILE_SIZE
		var has_w := rail_lookup.has("%d,%d" % [gx - 1, gy]) or (gx - 1 == track_col)
		var has_e := rail_lookup.has("%d,%d" % [gx + 1, gy]) or (gx + 1 == track_col)
		var has_n := rail_lookup.has("%d,%d" % [gx, gy - 1])
		var has_s := rail_lookup.has("%d,%d" % [gx, gy + 1])
		var is_ew := (has_w or has_e) and not (has_n or has_s)

		var b := MeshInstance3D.new()
		b.mesh = bal_box_ew if is_ew else bal_box
		b.material_override = bal_mat
		b.position = Vector3(cx, 0.04, cz)
		city_root.add_child(b)

		for off in [-0.62, -0.20, 0.20, 0.62]:
			var t := MeshInstance3D.new()
			t.mesh = tie_ew if is_ew else tie_ns
			t.material_override = tie_mat
			t.position = Vector3(cx + off, 0.095, cz) if is_ew else Vector3(cx, 0.095, cz + off)
			city_root.add_child(t)

		for side in [-0.23, 0.23]:
			var r := MeshInstance3D.new()
			r.mesh = rail_ew if is_ew else rail_ns
			r.material_override = steel_mat
			r.position = Vector3(cx, 0.135, cz + side) if is_ew else Vector3(cx + side, 0.135, cz)
			city_root.add_child(r)

func _build_station(rect: Dictionary, is_indo: bool) -> void:
	var sx := float(rect.get("x", 6))
	var sy := float(rect.get("y", 6))
	var sw := float(rect.get("w", 2))
	var sh := float(rect.get("h", 2))

	var root := Node3D.new()
	root.position = Vector3((sx + sw * 0.5) * TILE_SIZE, 0.0, (sy + sh * 0.5) * TILE_SIZE)
	city_root.add_child(root)
	if ResourceLoader.exists("res://models/stasiun_krl.glb"):
		var spacked := load("res://models/stasiun_krl.glb") as PackedScene
		if spacked != null:
			var sinst := spacked.instantiate()
			_enhance_glb_materials(sinst)
			root.add_child(sinst)
			return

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
	roof.position = Vector3(0.0, 1.38, 0.0)
	root.add_child(roof)

func _build_trees(tree_tiles: Array) -> void:
	if tree_tiles.is_empty():
		return
	var trunk_mat := StandardMaterial3D.new()
	trunk_mat.albedo_color = Color("#795548")
	trunk_mat.roughness = 0.92
	var leaf_mat := StandardMaterial3D.new()
	leaf_mat.albedo_color = Color("#43a047")
	leaf_mat.roughness = 0.82
	var top_leaf_mat := StandardMaterial3D.new()
	top_leaf_mat.albedo_color = Color("#66bb6a")
	top_leaf_mat.roughness = 0.78

	var trunk_mesh := CylinderMesh.new()
	trunk_mesh.top_radius = 0.08
	trunk_mesh.bottom_radius = 0.12
	trunk_mesh.height = 0.56

	var crown_mesh := SphereMesh.new()
	crown_mesh.radius = 0.44
	crown_mesh.height = 0.82
	var puff_mesh := SphereMesh.new()
	puff_mesh.radius = 0.30
	puff_mesh.height = 0.56

	for pt in tree_tiles:
		if pt is Array and pt.size() >= 2:
			var gx := int(pt[0])
			var gy := int(pt[1])
			var cx := (gx + 0.5) * TILE_SIZE
			var cz := (gy + 0.5) * TILE_SIZE
			var sc := 0.90 + float((gx * 7 + gy * 13) % 5) * 0.06
			var t := MeshInstance3D.new()
			t.mesh = trunk_mesh
			t.material_override = trunk_mat
			t.position = Vector3(cx, 0.28 * sc, cz)
			t.scale = Vector3.ONE * sc
			city_root.add_child(t)

			var c := MeshInstance3D.new()
			c.mesh = crown_mesh
			c.material_override = leaf_mat
			c.position = Vector3(cx, 0.78 * sc, cz)
			c.scale = Vector3.ONE * sc
			city_root.add_child(c)

			var p := MeshInstance3D.new()
			p.mesh = puff_mesh
			p.material_override = top_leaf_mat
			p.position = Vector3(cx + 0.10 * sc, 1.04 * sc, cz - 0.08 * sc)
			p.scale = Vector3.ONE * sc
			city_root.add_child(p)

func _toggle_auto_road() -> void:
	_auto_road = not _auto_road
	if _btn_autoroad != null:
		_btn_autoroad.text = "Auto-Jalan: AKTIF" if _auto_road else "Auto-Jalan: MATI"
		_style_button(_btn_autoroad, _auto_road, Color("#0f766e"))
	_show_toast("Auto-Jalan aktif!" if _auto_road else "Auto-Jalan dimatikan")

func _cycle_map_size() -> void:
	var presets := [18, 28, 48, 72, 100]
	var next_sz := 28
	for p in presets:
		if p > _grid_size:
			next_sz = p
			break
		elif p == presets[-1]:
			next_sz = presets[0]
	var delta_shift := (next_sz - _grid_size) / 2
	_city_data["gridSize"] = next_sz
	_city_data["trackCol"] = clampi(int(_city_data.get("trackCol", _grid_size / 2)) + delta_shift, 2, next_sz - 3)
	var sr: Dictionary = _city_data.get("stationRect", {"x": 8, "y": 7, "w": 2, "h": 2})
	sr["x"] = clampi(int(sr.get("x", 8)) + delta_shift, 1, next_sz - 3)
	sr["y"] = clampi(int(sr.get("y", 7)) + delta_shift, 1, next_sz - 3)
	_city_data["stationRect"] = sr

	# Geser semua bangunan agar tetap di tengah peta baru
	var kept_blds: Array = []
	for b in _city_data.get("buildings", []):
		if b is Dictionary:
			var nx := int(b.get("x", 0)) + delta_shift
			var ny := int(b.get("y", 0)) + delta_shift
			var bw := int(b.get("w", 1))
			var bh := int(b.get("h", 1))
			if nx >= 0 and ny >= 0 and nx + bw <= next_sz and ny + bh <= next_sz:
				b["x"] = nx
				b["y"] = ny
				kept_blds.append(b)
	_city_data["buildings"] = kept_blds

	# Geser jalan, rel cabang, pohon, sungai kustom
	for list_key in ["roadTiles", "customRailTiles", "customRiverTiles", "customTreeTiles", "bridgeTiles"]:
		var new_list: Array = []
		for pt in _city_data.get(list_key, []):
			if pt is Array and pt.size() >= 2:
				var nx := int(pt[0]) + delta_shift
				var ny := int(pt[1]) + delta_shift
				if nx >= 0 and ny >= 0 and nx < next_sz and ny < next_sz:
					new_list.append([nx, ny])
		_city_data[list_key] = new_list

	# Perpanjang sungai utama melintasi seluruh lebar peta baru
	var river_y := clampi(int(sr["y"]) + 6, 2, next_sz - 2)
	var new_river: Array = []
	for rx in range(next_sz):
		new_river.append([rx, river_y])
	_city_data["riverTiles"] = new_river

	_grid_size = next_sz
	_update_hud_stats()
	_rebuild_world_meshes(true)
	_sub_world_panel.visible = false
	_show_toast("Peta diperluas jadi %dx%d!" % [next_sz, next_sz])

func _auto_connect_building_road(gx: int, gy: int, bw: int, bh: int) -> void:
	# Cari petak kosong di tepi bangunan, lalu sambungkan via BFS ke jalan terdekat (atau sekitar stasiun)
	var road_set: Dictionary = {}
	for pt in _city_data.get("roadTiles", []):
		if pt is Array and pt.size() >= 2:
			road_set[Vector2i(int(pt[0]), int(pt[1]))] = true

	# Kumpulkan petak pintu masuk (keliling bangunan)
	var starts: Array = []
	for dx in range(-1, bw + 1):
		for dy in range(-1, bh + 1):
			var is_edge := (dx == -1 or dx == bw or dy == -1 or dy == bh)
			var is_corner := ((dx == -1 or dx == bw) and (dy == -1 or dy == bh))
			if not is_edge or is_corner:
				continue
			var tx := gx + dx
			var ty := gy + dy
			if tx < 0 or ty < 0 or tx >= _grid_size or ty >= _grid_size:
				continue
			var v := Vector2i(tx, ty)
			if road_set.has(v):
				return # Sudah nempel jalan!
			if _find_building_at(tx, ty) == -1 and not _is_station_or_main_rail(tx, ty):
				starts.append(v)

	if starts.is_empty():
		return

	# Target tujuan: semua petak jalan yang sudah ada; jika belum ada jalan, targetkan tepi stasiun
	var targets: Dictionary = road_set.duplicate()
	if targets.is_empty():
		var sr: Dictionary = _city_data.get("stationRect", {"x": _grid_size / 2 - 1, "y": _grid_size / 2 - 1, "w": 2, "h": 2})
		targets[Vector2i(maxi(0, int(sr["x"]) - 1), int(sr["y"]))] = true

	# BFS jalur terpendek (boleh menyeberangi sungai jadi jembatan!)
	var queue: Array = []
	var parent_map: Dictionary = {}
	for s in starts:
		queue.append(s)
		parent_map[s] = Vector2i(-1, -1)

	var found := Vector2i(-1, -1)
	var head := 0
	var dirs := [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
	while head < queue.size() and head < 10500:
		var cur: Vector2i = queue[head]
		head += 1
		if targets.has(cur):
			found = cur
			break
		for d in dirs:
			var nxt: Vector2i = cur + d
			if nxt.x < 0 or nxt.y < 0 or nxt.x >= _grid_size or nxt.y >= _grid_size:
				continue
			if parent_map.has(nxt):
				continue
			# Boleh lewat petak jalan target, atau petak kosong / sungai / rel utama (perlintasan)
			if not targets.has(nxt) and _find_building_at(nxt.x, nxt.y) != -1:
				continue
			parent_map[nxt] = cur
			queue.append(nxt)

	if found == Vector2i(-1, -1):
		return

	# Rekonstruksi jalur & tambahkan ke roadTiles
	var road_arr: Array = _city_data.get("roadTiles", [])
	var step := found
	while step != Vector2i(-1, -1):
		if not road_set.has(step) and not _is_station_or_main_rail(step.x, step.y):
			road_arr.append([step.x, step.y])
			road_set[step] = true
			_remove_tile_from_list("customTreeTiles", step.x, step.y)
		step = parent_map.get(step, Vector2i(-1, -1))
	_city_data["roadTiles"] = road_arr

func _build_building(b: Dictionary) -> void:
	var bid := str(b.get("id", "building"))
	var gx := float(b.get("x", 0))
	var gy := float(b.get("y", 0))
	var gw := float(b.get("w", 1))
	var gh := float(b.get("h", 1))
	var pos := Vector3((gx + gw * 0.5) * TILE_SIZE, 0.0, (gy + gh * 0.5) * TILE_SIZE)

	if CUSTOM_SCENES.has(bid) and ResourceLoader.exists(str(CUSTOM_SCENES[bid])):
		var packed := load(str(CUSTOM_SCENES[bid])) as PackedScene
		if packed != null:
			var inst := packed.instantiate() as Node3D
			inst.position = pos
			inst.rotation_degrees.y = float(b.get("rotY", 0))
			var upg_lv := int(b.get("upgradeLevel", 1))
			if upg_lv > 1:
				inst.scale = Vector3(1.0, 1.0 + (upg_lv - 1) * 0.14, 1.0)
			_enhance_glb_materials(inst)
			city_root.add_child(inst)
			return

	var holder := Node3D.new()
	holder.position = pos
	holder.rotation_degrees.y = float(b.get("rotY", 0))
	city_root.add_child(holder)
	BuildingBuilder.build(holder, b, TILE_SIZE, _is_night, _window_mats)

func _cycle_build_rotation() -> void:
	_build_rotation_deg = (_build_rotation_deg + 90) % 360
	if _sfx != null:
		_sfx.play_sfx("rotate")
	if _btn_rot_bld != null:
		_btn_rot_bld.text = "Putar Gedung: %d°" % _build_rotation_deg
	if _ghost_gx >= 0:
		_show_ghost_preview(_ghost_gx, _ghost_gy)
	else:
		var item: Dictionary = CATALOG[_selected_catalog_idx]
		var r90 := (_build_rotation_deg == 90 or _build_rotation_deg == 270)
		var ew := int(item["h"]) if r90 else int(item["w"])
		var eh := int(item["w"]) if r90 else int(item["h"])
		_show_toast("Arah %s: %d° (%dx%d)" % [item["name"], _build_rotation_deg, ew, eh])

func _rotate_selected_building() -> void:
	if _selected_building_idx < 0 or _selected_building_idx >= (_city_data.get("buildings", []) as Array).size():
		return
	var b: Dictionary = _city_data["buildings"][_selected_building_idx]
	var orig_w := int(b.get("origW", b.get("w", 1)))
	var orig_h := int(b.get("origH", b.get("h", 1)))
	var step := 90 if orig_w == orig_h else 180
	var new_rot := (int(b.get("rotY", 0)) + step) % 360
	b["rotY"] = new_rot
	_rebuild_world_meshes(false)
	_show_toast("%s diputar ke %d°" % [str(b.get("name", "Bangunan")), new_rot])


# ============================================================================
# 3D GHOST PREVIEW (PRATINJAU TRANSPARAN SEBELUM MEMBANGUN)
# ============================================================================
func _can_place_building_at(gx: int, gy: int) -> Dictionary:
	var item: Dictionary = CATALOG[_selected_catalog_idx]
	var orig_w := int(item["w"])
	var orig_h := int(item["h"])
	var r90 := (_build_rotation_deg == 90 or _build_rotation_deg == 270)
	var bw := orig_h if r90 else orig_w
	var bh := orig_w if r90 else orig_h
	if gx + bw > _grid_size or gy + bh > _grid_size:
		return {"ok": false, "reason": "Melewati batas peta"}
	for dx in range(bw):
		for dy in range(bh):
			var tx := gx + dx
			var ty := gy + dy
			if _is_station_or_main_rail(tx, ty):
				return {"ok": false, "reason": "Terhalang rel/stasiun"}
			if _find_building_at(tx, ty) != -1:
				return {"ok": false, "reason": "Lahan sudah terisi"}
			if _has_tile_in_list("riverTiles", tx, ty) or _has_tile_in_list("customRiverTiles", tx, ty):
				return {"ok": false, "reason": "Di atas sungai"}
	return {"ok": true, "reason": "", "bw": bw, "bh": bh, "origW": orig_w, "origH": orig_h}

func _clear_ghost_preview() -> void:
	if _ghost_node != null and is_instance_valid(_ghost_node):
		_ghost_node.queue_free()
	_ghost_node = null
	_ghost_gx = -1
	_ghost_gy = -1
	_ghost_valid = false
	if _ghost_panel != null:
		_ghost_panel.visible = false

func _apply_ghost_tint(node: Node, tint: Color) -> void:
	if node is MeshInstance3D:
		var gmat := StandardMaterial3D.new()
		gmat.albedo_color = tint
		gmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		gmat.emission_enabled = true
		gmat.emission = Color(tint.r, tint.g, tint.b)
		gmat.emission_energy_multiplier = 0.55
		(node as MeshInstance3D).material_override = gmat
	for c in node.get_children():
		_apply_ghost_tint(c, tint)

func _show_ghost_preview(gx: int, gy: int) -> void:
	_clear_ghost_preview()
	var item: Dictionary = CATALOG[_selected_catalog_idx]
	var check := _can_place_building_at(gx, gy)
	_ghost_gx = gx
	_ghost_gy = gy
	_ghost_valid = bool(check["ok"])

	var orig_w := int(item["w"])
	var orig_h := int(item["h"])
	var r90 := (_build_rotation_deg == 90 or _build_rotation_deg == 270)
	var bw := orig_h if r90 else orig_w
	var bh := orig_w if r90 else orig_h

	_ghost_node = Node3D.new()
	_ghost_node.position = Vector3((gx + bw * 0.5) * TILE_SIZE, 0.08, (gy + bh * 0.5) * TILE_SIZE)
	_ghost_node.rotation_degrees.y = float(_build_rotation_deg)
	add_child(_ghost_node)

	var dummy_mats: Array = []
	var ghost_dict := {
		"id": item["id"], "origW": orig_w, "origH": orig_h, "w": bw, "h": bh,
		"upgradeLevel": 1, "zoneLevel": 1, "heightZ": item["heightZ"],
		"colorRoof": item["colorRoof"], "colorWall": item["colorWall"]
	}
	var gbid := str(item["id"])
	if CUSTOM_SCENES.has(gbid) and ResourceLoader.exists(str(CUSTOM_SCENES[gbid])):
		var gpacked := load(str(CUSTOM_SCENES[gbid])) as PackedScene
		if gpacked != null:
			_ghost_node.add_child(gpacked.instantiate())
		else:
			BuildingBuilder.build(_ghost_node, ghost_dict, TILE_SIZE, false, dummy_mats)
	else:
		BuildingBuilder.build(_ghost_node, ghost_dict, TILE_SIZE, false, dummy_mats)
	var tint := Color(0.18, 0.88, 0.44, 0.62) if _ghost_valid else Color(0.95, 0.25, 0.25, 0.65)
	_apply_ghost_tint(_ghost_node, tint)

	if _ghost_panel != null:
		_ghost_panel.visible = true
		if _ghost_valid:
			_lbl_ghost_info.text = "%s (%dx%d · %d°)" % [item["name"], bw, bh, _build_rotation_deg]
			_btn_ghost_confirm.disabled = false
		else:
			_lbl_ghost_info.text = "%s — %s" % [item["name"], str(check["reason"])]
			_btn_ghost_confirm.disabled = true
			if _sfx != null:
				_sfx.play_sfx("error")

func _confirm_ghost_placement() -> void:
	if _ghost_gx < 0 or not _ghost_valid:
		return
	var gx := _ghost_gx
	var gy := _ghost_gy
	_clear_ghost_preview()
	_try_place_building(gx, gy)

# ============================================================================
# IN-APP UPDATE (GITHUB RELEASES APK — PRESERVED FROM ZAYN-TOWN)
# ============================================================================
func _wire_updater_ui() -> void:
	if btn_download_update != null:
		btn_download_update.pressed.connect(_on_download_update_pressed)
	if btn_apply_update != null:
		btn_apply_update.pressed.connect(_on_apply_update_pressed)
	if btn_recheck_update != null:
		btn_recheck_update.pressed.connect(_on_recheck_update_pressed)
	if btn_open_folder != null:
		btn_open_folder.pressed.connect(_on_open_folder_pressed)
	if btn_open_github != null:
		btn_open_github.pressed.connect(_on_open_github_pressed)
	if btn_close_update != null:
		btn_close_update.pressed.connect(_on_close_update_pressed)

	if _updater != null:
		_updater.check_started.connect(_on_updater_check_started)
		_updater.check_completed.connect(_on_updater_check_completed)
		_updater.check_failed.connect(_on_updater_check_failed)
		_updater.download_started.connect(_on_updater_download_started)
		_updater.download_progress.connect(_on_updater_download_progress)
		_updater.download_completed.connect(_on_updater_download_completed)
		_updater.download_failed.connect(_on_updater_download_failed)
		if update_info_label != null:
			update_info_label.text = "Repo: %s (branch: %s)  |  v%s" % [
				_updater.get_repo_slug(),
				_updater.github_branch,
				_updater.get_app_version()
			]

func _on_update_button_pressed() -> void:
	if _sub_world_panel != null:
		_sub_world_panel.visible = false
	if update_overlay == null:
		return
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
	if update_overlay != null:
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
	if _updater != null:
		_updater.open_downloaded_file()

func _on_open_folder_pressed() -> void:
	if _updater != null:
		_updater.open_updates_folder()

func _on_open_github_pressed() -> void:
	if _updater != null:
		_updater.open_browser_download()

func _on_updater_check_started() -> void:
	btn_recheck_update.disabled = true
	btn_download_update.disabled = true
	btn_apply_update.visible = false
	update_status_text.text = "Mengecek rilis APK/installer terbaru di GitHub..."

func _on_updater_check_completed(has_update: bool, info: Dictionary) -> void:
	btn_recheck_update.disabled = false
	var is_apk: bool = bool(info.get("is_apk", false))
	var dl_label: String = "Download APK" if is_apk else "Download Update"
	if has_update:
		if _btn_world != null:
			_btn_world.text = "Menu Dunia •"
		if _btn_update != null:
			_btn_update.text = "Update Baru!"
		btn_download_update.disabled = false
		btn_download_update.text = dl_label
		_show_toast("Update baru tersedia! Buka Menu Dunia → Update Baru!")
	else:
		if _btn_world != null:
			_btn_world.text = "Menu Dunia"
		if _btn_update != null:
			_btn_update.text = "Cek Update"
		btn_download_update.disabled = false
		btn_download_update.text = "Unduh Ulang APK" if is_apk else "Unduh Ulang"
	_render_commit_info(has_update, info)

func _on_updater_check_failed(error_message: String) -> void:
	btn_recheck_update.disabled = false
	btn_download_update.disabled = true
	update_status_text.text = "[color=#f87171]Gagal mengecek update:[/color]\n%s" % error_message

func _on_updater_download_started() -> void:
	update_progress_bar.visible = true
	update_progress_bar.value = 0.0
	update_progress_label.visible = true
	update_progress_label.text = "Menghubungkan ke GitHub Releases..."

func _on_updater_download_progress(downloaded_bytes: int, total_bytes: int) -> void:
	if total_bytes > 0:
		var pct: float = clampf((float(downloaded_bytes) / float(total_bytes)) * 100.0, 0.0, 100.0)
		update_progress_bar.value = pct
		update_progress_label.text = "Mengunduh: %s / %s (%.0f%%)" % [_format_bytes(downloaded_bytes), _format_bytes(total_bytes), pct]
	else:
		update_progress_bar.value = 50.0
		update_progress_label.text = "Mengunduh: %s..." % _format_bytes(downloaded_bytes)

func _on_updater_download_completed(file_path: String, _extract_dir: String, info: Dictionary) -> void:
	_update_downloaded_this_session = true
	var is_apk: bool = bool(info.get("is_apk", false))
	var asset_name: String = str(info.get("asset_name", "update"))
	var release_name: String = str(info.get("name", "Latest"))
	btn_recheck_update.disabled = false
	btn_download_update.disabled = false
	btn_download_update.text = "Unduh Ulang APK" if is_apk else "Unduh Ulang"
	if _btn_world != null:
		_btn_world.text = "Menu Dunia"
	if _btn_update != null:
		_btn_update.text = "Cek Update"
	btn_apply_update.visible = true
	btn_apply_update.disabled = false
	btn_apply_update.text = "Install APK" if is_apk else "Buka File"
	update_progress_bar.value = 100.0
	update_progress_label.text = "Selesai! %s siap dipasang." % asset_name

	var msg: String = "[color=#4ade80]%s berhasil diunduh![/color]\n" % asset_name
	msg += "Rilis: [b]%s[/b]\n" % release_name
	msg += "Lokasi: [code]%s[/code]\n" % file_path
	if is_apk:
		msg += "\n[color=#93c5fd]Klik [b]Install APK[/b] untuk membuka installer, atau klik [b]Unduh di Browser[/b] jika Android memblokir pembukaan file langsung.[/color]"
	else:
		msg += "\n[color=#93c5fd]Klik [b]Buka File[/b] atau [b]Buka Folder[/b] untuk melihat file update terbaru.[/color]"
	update_status_text.text = msg

func _on_updater_download_failed(error_message: String) -> void:
	btn_recheck_update.disabled = false
	btn_download_update.disabled = false
	update_progress_label.text = "Unduhan gagal."
	update_status_text.text = "[color=#f87171]Unduhan update gagal:[/color]\n%s\n\n[color=#93c5fd]Anda juga bisa menekan 'Unduh di Browser'.[/color]" % error_message

func _render_commit_info(has_update: bool, info: Dictionary) -> void:
	var release_name: String = str(info.get("name", "-"))
	var local_name: String = str(info.get("local_name", ""))
	var asset_name: String = str(info.get("asset_name", "-"))
	var asset_size: int = int(info.get("asset_size", 0))
	var updated_date: String = str(info.get("asset_updated", "-"))

	var header: String = "[color=#facc15][b]Rilis baru tersedia di GitHub![/b][/color]\n" if has_update else "[color=#4ade80][b]Sudah menggunakan rilis terbaru.[/b][/color]\n"
	var local_line: String = local_name if not local_name.is_empty() else "(belum tercatat)"
	var text: String = header
	text += "\nTerpasang/tercatat: %s" % local_line
	text += "\nRilis terbaru: [b]%s[/b]" % release_name
	text += "\nFile: [code]%s[/code] (%s)" % [asset_name, _format_bytes(asset_size)]
	text += "\nDiperbarui: %s" % updated_date
	if _update_downloaded_this_session:
		btn_apply_update.visible = true
		text += "\n\n[color=#93c5fd]File sudah diunduh. Klik tombol Install APK / Buka File di bawah.[/color]"
	update_status_text.text = text

func _format_bytes(bytes: int) -> String:
	if bytes < 1024:
		return "%d B" % bytes
	var kb: float = float(bytes) / 1024.0
	if kb < 1024.0:
		return "%.1f KB" % kb
	return "%.2f MB" % (kb / 1024.0)
