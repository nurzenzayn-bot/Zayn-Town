extends Node2D
class_name IsoCityGame

## ZAYN TOWN — 2D Isometric Hand-Drawn Edition (Godot 4.3+)
## Lengkap dengan 28 sprite bangunan ilustrasi Nusantara, jalan auto-connect + zebra cross,
## lalu lintas 2 lajur kiri Indonesia + trotoar, KRL Commuter, HUD persis gambar konsep,
## dan integrasi GitHubUpdater OTA 100% utuh!

@export var camera_path: NodePath
@export var updater_path: NodePath

const SAVE_PATH := "user://zayn_town_2d_save.json"

const CATEGORIES: Array = [
	{"id": "all", "label": "Semua"},
	{"id": "local", "label": "Nusantara"},
	{"id": "pocket", "label": "Kota"},
	{"id": "public", "label": "Umum"},
	{"id": "food", "label": "Kuliner"},
	{"id": "rare", "label": "Ikonik"},
]

const CATALOG: Array = [
	{"id": "warteg", "name": "Warteg", "cat": "local", "w": 1, "h": 1, "cost": 20, "pop": 10, "pwr": -1, "wat": -1, "spr": "res://sprites/buildings/warteg.png"},
	{"id": "minimarket", "name": "Minimarket", "cat": "local", "w": 1, "h": 1, "cost": 20, "pop": 12, "pwr": -1, "wat": -1, "spr": "res://sprites/buildings/minimarket.png"},
	{"id": "masjid", "name": "Masjid", "cat": "local", "w": 2, "h": 2, "cost": 30, "pop": 45, "pwr": -1, "wat": -1, "spr": "res://sprites/buildings/masjid.png"},
	{"id": "spbu", "name": "SPBU", "cat": "local", "w": 2, "h": 1, "cost": 20, "pop": 18, "pwr": -2, "wat": -1, "spr": "res://sprites/buildings/spbu.png"},
	{"id": "pasar", "name": "Pasar", "cat": "local", "w": 2, "h": 2, "cost": 20, "pop": 42, "pwr": -2, "wat": -2, "spr": "res://sprites/buildings/pasar.png"},
	{"id": "zone_res", "name": "Rumah", "cat": "pocket", "w": 2, "h": 2, "cost": 25, "pop": 52, "pwr": -1, "wat": -1, "spr": "res://sprites/buildings/house.png"},
	{"id": "zone_com", "name": "Ruko Niaga", "cat": "pocket", "w": 2, "h": 2, "cost": 35, "pop": 44, "pwr": -2, "wat": -1, "spr": "res://sprites/buildings/ruko.png"},
	{"id": "zone_ind", "name": "Pabrik", "cat": "pocket", "w": 2, "h": 2, "cost": 40, "pop": 30, "pwr": -3, "wat": -2, "spr": "res://sprites/buildings/factory.png"},
	{"id": "powerplant", "name": "Panel Surya", "cat": "pocket", "w": 2, "h": 1, "cost": 35, "pop": 6, "pwr": 18, "wat": 0, "spr": "res://sprites/buildings/solar.png"},
	{"id": "watertower", "name": "Menara Air", "cat": "pocket", "w": 1, "h": 1, "cost": 25, "pop": 4, "pwr": -1, "wat": 18, "spr": "res://sprites/buildings/watertower.png"},
	{"id": "hospital", "name": "Rumah Sakit", "cat": "public", "w": 2, "h": 2, "cost": 60, "pop": 55, "pwr": -3, "wat": -3, "spr": "res://sprites/buildings/hospital.png"},
	{"id": "school", "name": "Sekolah SD", "cat": "public", "w": 2, "h": 2, "cost": 45, "pop": 48, "pwr": -2, "wat": -2, "spr": "res://sprites/buildings/school.png"},
	{"id": "policestation", "name": "Polsek", "cat": "public", "w": 2, "h": 1, "cost": 40, "pop": 22, "pwr": -2, "wat": -1, "spr": "res://sprites/buildings/police.png"},
	{"id": "firestation", "name": "Damkar", "cat": "public", "w": 2, "h": 1, "cost": 40, "pop": 22, "pwr": -2, "wat": -2, "spr": "res://sprites/buildings/firestation.png"},
	{"id": "park", "name": "Taman Kota", "cat": "public", "w": 2, "h": 2, "cost": 30, "pop": 32, "pwr": 0, "wat": -1, "spr": "res://sprites/buildings/park.png"},
	{"id": "library", "name": "Perpus", "cat": "public", "w": 2, "h": 1, "cost": 35, "pop": 28, "pwr": -1, "wat": -1, "spr": "res://sprites/buildings/library.png"},
	{"id": "angkringan", "name": "Angkringan", "cat": "food", "w": 1, "h": 1, "cost": 15, "pop": 14, "pwr": -1, "wat": -1, "spr": "res://sprites/buildings/angkringan.png"},
	{"id": "ramen", "name": "Mie Ayam", "cat": "food", "w": 1, "h": 1, "cost": 18, "pop": 16, "pwr": -1, "wat": -1, "spr": "res://sprites/buildings/mieayam.png"},
	{"id": "cafe", "name": "Kafe Kopi", "cat": "food", "w": 1, "h": 1, "cost": 22, "pop": 18, "pwr": -1, "wat": -1, "spr": "res://sprites/buildings/cafe.png"},
	{"id": "bakery", "name": "Toko Roti", "cat": "food", "w": 1, "h": 1, "cost": 22, "pop": 16, "pwr": -1, "wat": -1, "spr": "res://sprites/buildings/bakery.png"},
	{"id": "bookstore", "name": "Toko Buku", "cat": "food", "w": 1, "h": 1, "cost": 24, "pop": 18, "pwr": -1, "wat": -1, "spr": "res://sprites/buildings/bookstore.png"},
	{"id": "arcade", "name": "Game Center", "cat": "rare", "w": 1, "h": 1, "cost": 30, "pop": 26, "pwr": -2, "wat": -1, "spr": "res://sprites/buildings/arcade.png"},
	{"id": "substation", "name": "St. Cabang", "cat": "pocket", "w": 2, "h": 1, "cost": 45, "pop": 36, "pwr": -2, "wat": -1, "spr": "res://sprites/buildings/substation.png"},
	{"id": "skyscraper", "name": "Menara", "cat": "rare", "w": 2, "h": 2, "cost": 80, "pop": 110, "pwr": -4, "wat": -3, "spr": "res://sprites/buildings/skyscraper.png"},
	{"id": "clocktower", "name": "Monas", "cat": "rare", "w": 2, "h": 2, "cost": 90, "pop": 95, "pwr": -2, "wat": -1, "spr": "res://sprites/buildings/monas.png"},
	{"id": "temple", "name": "Candi", "cat": "rare", "w": 2, "h": 2, "cost": 85, "pop": 90, "pwr": -1, "wat": -1, "spr": "res://sprites/buildings/candi.png"},
	{"id": "stadium", "name": "Stadion GBK", "cat": "rare", "w": 2, "h": 2, "cost": 120, "pop": 145, "pwr": -4, "wat": -3, "spr": "res://sprites/buildings/stadium.png"},
]

const DOCK_TOOLS := [
	{"id": "build", "label": "Bangun", "col": Color("#30b553"), "icon": "res://ui/icons/icon_build.png"},
	{"id": "road", "label": "Jalan", "col": Color("#399be8"), "icon": "res://ui/icons/icon_road.png"},
	{"id": "pan", "label": "Geser", "col": Color("#f58d2c"), "icon": "res://ui/icons/icon_pan.png"},
	{"id": "info", "label": "Info", "col": Color("#f7c331"), "icon": "res://ui/icons/icon_info.png"},
	{"id": "erase", "label": "Hapus", "col": Color("#eb5449"), "icon": "res://ui/icons/icon_erase.png"},
]

@onready var world_root: Node2D = $WorldRoot
@onready var night_modulate: CanvasModulate = $NightModulate
@onready var sky_rect: ColorRect = $SkyBG/SkyRect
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

var _cam: IsoCamera2D = null
var _updater: GitHubUpdater = null
var _sfx: SfxPlayer = null
var _renderer: IsoWorldRenderer = null
var _ysort_root: Node2D = null
var _traffic: IsoTraffic2D = null
var _ghost_sprite: Sprite2D = null

var _tex_cache: Dictionary = {}
var _city_data: Dictionary = {}
var _grid_size: int = 18
var _view_rot: int = 0
var _is_night: bool = false
var _auto_road: bool = true
var _build_flip: bool = false
var _active_tool: String = "build"
var _road_brush: String = "road"
var _active_category: String = "all"
var _selected_catalog_idx: int = 0
var _selected_building_idx: int = -1
var _ghost_gx: int = -1
var _ghost_gy: int = -1
var _ghost_valid: bool = false
var _tax_timer: float = 0.0
var _toast_timer: float = 0.0
var _update_downloaded_this_session: bool = false

# HUD Refs
var _lbl_station: Label
var _lbl_pop: Label
var _lbl_cash: Label
var _lbl_power: Label
var _lbl_water: Label
var _lbl_toast: Label
var _sub_build_panel: PanelContainer
var _pal_scroll: ScrollContainer
var _pal_hbox: HBoxContainer
var _sub_road_panel: PanelContainer
var _sub_world_panel: PanelContainer
var _ghost_panel: PanelContainer
var _lbl_ghost_info: Label
var _btn_ghost_confirm: Button
var _inspector_panel: PanelContainer
var _lbl_insp_title: Label
var _lbl_insp_meta: Label
var _btn_insp_upgrade: Button
var _btn_rot_bld: Button
var _btn_freebuild: Button
var _btn_mapsize: Button
var _btn_autoroad: Button
var _btn_follow: Button
var _btn_night: Button
var _btn_sfx: Button
var _btn_update: Button
var _dock_buttons: Dictionary = {}
var _cat_buttons: Dictionary = {}
var _road_brush_buttons: Dictionary = {}

func _load_tex(path: String) -> Texture2D:
	if _tex_cache.has(path):
		return _tex_cache[path]
	if ResourceLoader.exists(path):
		var t := load(path) as Texture2D
		if t != null:
			_tex_cache[path] = t
			return t
	return null

func _ready() -> void:
	if camera_path != NodePath():
		_cam = get_node_or_null(camera_path) as IsoCamera2D
	if _cam != null:
		_cam.map_tapped.connect(_on_map_tapped)
	if updater_path != NodePath():
		_updater = get_node_or_null(updater_path) as GitHubUpdater

	_sfx = SfxPlayer.new()
	add_child(_sfx)

	_renderer = IsoWorldRenderer.new()
	world_root.add_child(_renderer)

	_ysort_root = Node2D.new()
	_ysort_root.y_sort_enabled = true
	world_root.add_child(_ysort_root)

	_traffic = IsoTraffic2D.new()
	_traffic.station_arrived.connect(_on_train_arrived)
	world_root.add_child(_traffic)

	file_dialog.file_selected.connect(_on_json_file_selected)
	_build_hud()
	_wire_updater_ui()

	if FileAccess.file_exists(SAVE_PATH):
		load_city_from_file(SAVE_PATH)
	else:
		_city_data = _create_default_city()
		_recalc_stats()
		_rebuild_world(true)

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
			var income := maxi(10, int(stats.get("population", 0)) / 10)
			_city_data["cash"] = int(_city_data.get("cash", 0)) + income
			_update_hud_stats()

func _on_train_arrived() -> void:
	if not bool(_city_data.get("freeBuild", true)):
		var stats: Dictionary = _city_data.get("stats", {})
		var fare := maxi(15, int(stats.get("population", 0)) / 12)
		_city_data["cash"] = int(_city_data.get("cash", 0)) + fare
		_update_hud_stats()
		_show_toast("KRL tiba di stasiun! Tiket +$%d" % fare)

# ============================================================================
# DEFAULT KOTA NUSANTARA (Stasiun Bekasi Jaya + Masjid + Warteg + Pasar + Sungai)
# ============================================================================
func _create_default_city() -> Dictionary:
	var gs := 18
	var tc := 8
	var roads: Array = []
	for x in range(3, 15):
		roads.append([x, 7])
		roads.append([x, 11])
	for y in range(4, 15):
		roads.append([5, y])
		roads.append([11, y])
	var rivers: Array = []
	for y in range(0, gs):
		rivers.append([14, y])
	var trees: Array = [[2, 3], [2, 5], [3, 14], [12, 3], [13, 14], [16, 5], [16, 12], [1, 10], [4, 2]]
	return {
		"stationName": "Stasiun Bekasi Jaya",
		"gridSize": gs,
		"trackCol": tc,
		"freeBuild": true,
		"cash": 500,
		"stationRect": {"x": tc - 1, "y": 8, "w": 2, "h": 2},
		"roadTiles": roads,
		"riverTiles": rivers,
		"bridgeTiles": [[14, 7], [14, 11]],
		"customRailTiles": [],
		"customTreeTiles": trees,
		"buildings": [
			{"id": "masjid", "name": "Masjid", "x": 12, "y": 8, "w": 2, "h": 2, "upgradeLevel": 1, "flip": false},
			{"id": "warteg", "name": "Warteg", "x": 6, "y": 6, "w": 1, "h": 1, "upgradeLevel": 1, "flip": false},
			{"id": "minimarket", "name": "Minimarket", "x": 10, "y": 6, "w": 1, "h": 1, "upgradeLevel": 1, "flip": false},
			{"id": "zone_res", "name": "Rumah", "x": 3, "y": 8, "w": 2, "h": 2, "upgradeLevel": 1, "flip": false},
			{"id": "zone_com", "name": "Ruko Niaga", "x": 6, "y": 12, "w": 2, "h": 2, "upgradeLevel": 1, "flip": false},
			{"id": "powerplant", "name": "Panel Surya", "x": 9, "y": 12, "w": 2, "h": 1, "upgradeLevel": 1, "flip": false},
			{"id": "watertower", "name": "Menara Air", "x": 10, "y": 10, "w": 1, "h": 1, "upgradeLevel": 1, "flip": false},
			{"id": "hospital", "name": "Rumah Sakit", "x": 6, "y": 4, "w": 2, "h": 2, "upgradeLevel": 1, "flip": false},
		],
	}

# ============================================================================
# HUD PERSIS GAMBAR KONSEP (Badge ZAYN TOWN, Tombol Bulat, 5-6 Kartu Vertikal, Dock Glossy)
# ============================================================================
func _make_style(bg: Color, radius: int = 18, border_col: Color = Color("#5a3b24"), border_w: int = 3, bottom_lip: int = 4) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.corner_radius_top_left = radius
	sb.corner_radius_top_right = radius
	sb.corner_radius_bottom_left = radius
	sb.corner_radius_bottom_right = radius
	sb.border_width_left = border_w
	sb.border_width_top = border_w
	sb.border_width_right = border_w
	sb.border_width_bottom = border_w + bottom_lip
	sb.border_color = border_col
	sb.content_margin_left = 12
	sb.content_margin_right = 12
	sb.content_margin_top = 6
	sb.content_margin_bottom = 6
	sb.shadow_color = Color(0.22, 0.12, 0.05, 0.30)
	sb.shadow_size = 6
	sb.shadow_offset = Vector2(0, 3)
	return sb

func _style_btn(btn: Button, active: bool, col: Color, font_sz: int = 14, radius: int = 16) -> void:
	var bg := col if active else Color("#fff4de")
	var bc := Color("#4a2e19") if active else Color("#734a28")
	btn.add_theme_stylebox_override("normal", _make_style(bg, radius, bc, 3 if active else 2, 4 if active else 2))
	btn.add_theme_stylebox_override("hover", _make_style(bg.lightened(0.08), radius, bc, 3, 4))
	btn.add_theme_stylebox_override("pressed", _make_style(bg.darkened(0.10), radius, bc, 2, 1))
	btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	btn.add_theme_font_size_override("font_size", font_sz)
	if active:
		btn.add_theme_color_override("font_color", Color.WHITE)
		btn.add_theme_color_override("font_hover_color", Color.WHITE)
		btn.add_theme_color_override("font_pressed_color", Color("#fef08a"))
		btn.add_theme_color_override("font_outline_color", Color("#3b210e"))
		btn.add_theme_constant_override("outline_size", 4)
	else:
		btn.add_theme_color_override("font_color", Color("#4a2e19"))
		btn.add_theme_color_override("font_hover_color", Color("#2d190b"))
		btn.add_theme_constant_override("outline_size", 0)

func _make_icon_rect(path: String, sz: int = 24) -> TextureRect:
	var tr := TextureRect.new()
	tr.texture = _load_tex(path)
	tr.custom_minimum_size = Vector2(sz, sz)
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	return tr

func _make_round_top_button(icon_path: String, caption: String, bg_col: Color, on_press: Callable) -> VBoxContainer:
	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 3)

	var b := Button.new()
	b.custom_minimum_size = Vector2(64, 64)
	b.icon = _load_tex(icon_path)
	b.expand_icon = true
	b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.add_theme_constant_override("icon_max_width", 38)
	var sb := _make_style(bg_col, 32, Color("#4a2e19"), 3, 4)
	sb.content_margin_left = 10
	sb.content_margin_right = 10
	sb.content_margin_top = 10
	sb.content_margin_bottom = 10
	b.add_theme_stylebox_override("normal", sb)
	b.add_theme_stylebox_override("hover", _make_style(bg_col.lightened(0.1), 32, Color("#4a2e19"), 3, 4))
	b.add_theme_stylebox_override("pressed", _make_style(bg_col.darkened(0.1), 32, Color("#4a2e19"), 3, 1))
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

func _build_hud() -> void:
	for c in hud_layer.get_children():
		if c != file_dialog and c != update_overlay:
			c.queue_free()

	var root := Control.new()
	root.name = "HUDRoot"
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_layer.add_child(root)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 16)
	margin.add_theme_constant_override("margin_right", 16)
	margin.add_theme_constant_override("margin_top", 10)
	margin.add_theme_constant_override("margin_bottom", 10)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(margin)

	var main_vbox := VBoxContainer.new()
	main_vbox.add_theme_constant_override("separation", 6)
	main_vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_child(main_vbox)

	# --- 1. TOP BAR (Persis Gambar: Badge ZAYN TOWN + Pil Krem + 2 Tombol Bulat Glossy) ---
	var top_row := HBoxContainer.new()
	top_row.add_theme_constant_override("separation", 12)
	top_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	main_vbox.add_child(top_row)

	var brand_vbox := VBoxContainer.new()
	brand_vbox.add_theme_constant_override("separation", -8)
	brand_vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_row.add_child(brand_vbox)

	# Badge kecil "ZAYN TOWN" di atas pil krem
	var badge_wrap := HBoxContainer.new()
	badge_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var badge_pad := Control.new()
	badge_pad.custom_minimum_size = Vector2(22, 0)
	badge_wrap.add_child(badge_pad)
	var badge_pill := PanelContainer.new()
	var bsb := _make_style(Color("#fff9ee"), 12, Color("#5a3b24"), 2, 1)
	bsb.content_margin_left = 10
	bsb.content_margin_right = 10
	bsb.content_margin_top = 2
	bsb.content_margin_bottom = 2
	badge_pill.add_theme_stylebox_override("panel", bsb)
	var lbl_brand := Label.new()
	lbl_brand.text = "ZAYN TOWN"
	lbl_brand.add_theme_font_size_override("font_size", 13)
	lbl_brand.add_theme_color_override("font_color", Color("#f59e0b"))
	lbl_brand.add_theme_color_override("font_outline_color", Color("#4a2e19"))
	lbl_brand.add_theme_constant_override("outline_size", 4)
	badge_pill.add_child(lbl_brand)
	badge_wrap.add_child(badge_pill)
	brand_vbox.add_child(badge_wrap)

	var info_pill := PanelContainer.new()
	var isb := _make_style(Color("#fff9ee"), 26, Color("#5a3b24"), 3, 4)
	isb.content_margin_left = 16
	isb.content_margin_right = 16
	isb.content_margin_top = 10
	isb.content_margin_bottom = 10
	info_pill.add_theme_stylebox_override("panel", isb)
	brand_vbox.add_child(info_pill)

	var info_hbox := HBoxContainer.new()
	info_hbox.add_theme_constant_override("separation", 10)
	info_pill.add_child(info_hbox)

	info_hbox.add_child(_make_icon_rect("res://ui/icons/icon_train.png", 28))
	_lbl_station = Label.new()
	_lbl_station.text = "Stasiun Bekasi Jaya"
	_lbl_station.add_theme_font_size_override("font_size", 16)
	_lbl_station.add_theme_color_override("font_color", Color("#4a2e19"))
	info_hbox.add_child(_lbl_station)

	info_hbox.add_child(_make_icon_rect("res://ui/icons/icon_people.png", 24))
	_lbl_pop = Label.new()
	_lbl_pop.text = "0"
	_lbl_pop.add_theme_font_size_override("font_size", 15)
	_lbl_pop.add_theme_color_override("font_color", Color("#4a2e19"))
	info_hbox.add_child(_lbl_pop)

	info_hbox.add_child(_make_icon_rect("res://ui/icons/icon_coin.png", 24))
	_lbl_cash = Label.new()
	_lbl_cash.text = "Gratis"
	_lbl_cash.add_theme_font_size_override("font_size", 15)
	_lbl_cash.add_theme_color_override("font_color", Color("#15803d"))
	info_hbox.add_child(_lbl_cash)

	info_hbox.add_child(_make_icon_rect("res://ui/icons/icon_power.png", 22))
	_lbl_power = Label.new()
	_lbl_power.text = "+0"
	_lbl_power.add_theme_font_size_override("font_size", 14)
	_lbl_power.add_theme_color_override("font_color", Color("#b45309"))
	info_hbox.add_child(_lbl_power)

	info_hbox.add_child(_make_icon_rect("res://ui/icons/icon_water.png", 22))
	_lbl_water = Label.new()
	_lbl_water.text = "+0"
	_lbl_water.add_theme_font_size_override("font_size", 14)
	_lbl_water.add_theme_color_override("font_color", Color("#0369a1"))
	info_hbox.add_child(_lbl_water)

	var top_spacer := Control.new()
	top_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_row.add_child(top_spacer)

	top_row.add_child(_make_round_top_button("res://ui/icons/icon_rotate.png", "Putar 90°", Color("#f59e0b"), _rotate_view_90))
	top_row.add_child(_make_round_top_button("res://ui/icons/icon_world.png", "Menu Dunia", Color("#22c55e"), _toggle_world_menu))

	# --- 2. MIDDLE EXPANDING MAP AREA ---
	var mid_spacer := Control.new()
	mid_spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	mid_spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	main_vbox.add_child(mid_spacer)

	# --- 3. BOTTOM PALETTE (5-6 Kartu Vertikal Persis Gambar Konsep!) ---
	_sub_build_panel = PanelContainer.new()
	_sub_build_panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var bpanel_sb := _make_style(Color(1.0, 0.98, 0.93, 0.92), 20, Color("#5a3b24"), 3, 3)
	bpanel_sb.content_margin_left = 10
	bpanel_sb.content_margin_right = 10
	bpanel_sb.content_margin_top = 8
	bpanel_sb.content_margin_bottom = 8
	_sub_build_panel.add_theme_stylebox_override("panel", bpanel_sb)
	main_vbox.add_child(_sub_build_panel)

	var build_vbox := VBoxContainer.new()
	build_vbox.add_theme_constant_override("separation", 6)
	_sub_build_panel.add_child(build_vbox)

	var cat_hbox := HBoxContainer.new()
	cat_hbox.add_theme_constant_override("separation", 6)
	build_vbox.add_child(cat_hbox)

	_cat_buttons.clear()
	for cat_def in CATEGORIES:
		var cb := Button.new()
		cb.text = cat_def["label"]
		cb.custom_minimum_size = Vector2(88, 32)
		var cid: String = cat_def["id"]
		cb.pressed.connect(func(): _set_category(cid))
		cat_hbox.add_child(cb)
		_cat_buttons[cid] = cb

	var c_sp := Control.new()
	c_sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cat_hbox.add_child(c_sp)

	_btn_rot_bld = Button.new()
	_btn_rot_bld.text = "Hadap: Kanan"
	_btn_rot_bld.custom_minimum_size = Vector2(126, 32)
	_style_btn(_btn_rot_bld, true, Color("#f59e0b"), 13, 12)
	_btn_rot_bld.pressed.connect(_toggle_build_flip)
	cat_hbox.add_child(_btn_rot_bld)

	var pal_row := HBoxContainer.new()
	pal_row.add_theme_constant_override("separation", 8)
	build_vbox.add_child(pal_row)

	var btn_l := Button.new()
	btn_l.text = "◀"
	btn_l.custom_minimum_size = Vector2(38, 108)
	_style_btn(btn_l, true, Color("#f59e0b"), 18, 14)
	btn_l.pressed.connect(func(): _pal_scroll.scroll_horizontal = maxi(0, _pal_scroll.scroll_horizontal - 280))
	pal_row.add_child(btn_l)

	_pal_scroll = ScrollContainer.new()
	_pal_scroll.custom_minimum_size = Vector2(740, 114)
	_pal_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_pal_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_pal_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	pal_row.add_child(_pal_scroll)

	_pal_hbox = HBoxContainer.new()
	_pal_hbox.add_theme_constant_override("separation", 10)
	_pal_scroll.add_child(_pal_hbox)

	var btn_r := Button.new()
	btn_r.text = "▶"
	btn_r.custom_minimum_size = Vector2(38, 108)
	_style_btn(btn_r, true, Color("#f59e0b"), 18, 14)
	btn_r.pressed.connect(func(): _pal_scroll.scroll_horizontal += 280)
	pal_row.add_child(btn_r)

	# Sub-drawer Jalan & Alam
	_sub_road_panel = PanelContainer.new()
	_sub_road_panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_sub_road_panel.add_theme_stylebox_override("panel", _make_style(Color("#fff9ee"), 18, Color("#5a3b24"), 3, 3))
	_sub_road_panel.visible = false
	main_vbox.add_child(_sub_road_panel)

	var road_hbox := HBoxContainer.new()
	road_hbox.add_theme_constant_override("separation", 8)
	_sub_road_panel.add_child(road_hbox)

	_road_brush_buttons.clear()
	for br in [
		{"id": "road", "label": "Jalan Aspal"},
		{"id": "rail", "label": "Rel Cabang"},
		{"id": "river", "label": "Sungai"},
		{"id": "tree", "label": "Pohon Tropis"},
	]:
		var rb := Button.new()
		rb.text = br["label"]
		rb.custom_minimum_size = Vector2(118, 42)
		var bid: String = br["id"]
		rb.pressed.connect(func(): _select_road_brush(bid))
		road_hbox.add_child(rb)
		_road_brush_buttons[bid] = rb

	# --- 4. MAIN BOTTOM DOCK (5 Tombol Besar Glossy Persis Gambar Konsep!) ---
	var dock_panel := PanelContainer.new()
	dock_panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var dsb := _make_style(Color("#fff9ee"), 24, Color("#5a3b24"), 3, 4)
	dsb.content_margin_left = 14
	dsb.content_margin_right = 14
	dsb.content_margin_top = 8
	dsb.content_margin_bottom = 8
	dock_panel.add_theme_stylebox_override("panel", dsb)
	main_vbox.add_child(dock_panel)

	var dock_hbox := HBoxContainer.new()
	dock_hbox.add_theme_constant_override("separation", 12)
	dock_panel.add_child(dock_hbox)

	_dock_buttons.clear()
	for td in DOCK_TOOLS:
		var tid: String = td["id"]
		var tb := Button.new()
		tb.text = td["label"]
		tb.icon = _load_tex(td["icon"])
		tb.expand_icon = true
		tb.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		tb.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		tb.add_theme_constant_override("icon_max_width", 30)
		tb.custom_minimum_size = Vector2(124, 62)
		tb.pressed.connect(func(): _set_active_tool(tid))
		dock_hbox.add_child(tb)
		_dock_buttons[tid] = tb

	# --- FLOATING OVERLAYS (Toast, Ghost Bar, Menu Dunia, Inspector) ---
	_lbl_toast = Label.new()
	_lbl_toast.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_lbl_toast.offset_top = 80
	_lbl_toast.offset_left = -220
	_lbl_toast.offset_right = 220
	_lbl_toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lbl_toast.add_theme_font_size_override("font_size", 14)
	_lbl_toast.add_theme_color_override("font_color", Color("#4a2e19"))
	_lbl_toast.add_theme_stylebox_override("normal", _make_style(Color("#fef08a"), 16, Color("#5a3b24"), 3, 2))
	_lbl_toast.visible = false
	_lbl_toast.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_lbl_toast)

	_ghost_panel = PanelContainer.new()
	_ghost_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_ghost_panel.offset_top = 80
	_ghost_panel.offset_left = -235
	_ghost_panel.offset_right = 235
	_ghost_panel.add_theme_stylebox_override("panel", _make_style(Color("#fff9ee"), 18, Color("#16a34a"), 3, 3))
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

	var b_gh_flip := Button.new()
	b_gh_flip.text = "Balik Hadap"
	_style_btn(b_gh_flip, true, Color("#f59e0b"), 13, 12)
	b_gh_flip.pressed.connect(_toggle_build_flip)
	gh_hbox.add_child(b_gh_flip)

	_btn_ghost_confirm = Button.new()
	_btn_ghost_confirm.text = "Bangun"
	_style_btn(_btn_ghost_confirm, true, Color("#22c55e"), 13, 12)
	_btn_ghost_confirm.pressed.connect(_confirm_ghost)
	gh_hbox.add_child(_btn_ghost_confirm)

	var b_gh_cancel := Button.new()
	b_gh_cancel.text = "Batal"
	_style_btn(b_gh_cancel, true, Color("#ef4444"), 13, 12)
	b_gh_cancel.pressed.connect(_clear_ghost)
	gh_hbox.add_child(b_gh_cancel)

	# Menu Dunia Dropdown
	_sub_world_panel = PanelContainer.new()
	_sub_world_panel.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	_sub_world_panel.offset_top = 98
	_sub_world_panel.offset_right = -16
	_sub_world_panel.offset_left = -238
	_sub_world_panel.add_theme_stylebox_override("panel", _make_style(Color("#fff9ee"), 18, Color("#5a3b24"), 3, 4))
	_sub_world_panel.visible = false
	root.add_child(_sub_world_panel)

	var wv := VBoxContainer.new()
	wv.add_theme_constant_override("separation", 6)
	_sub_world_panel.add_child(wv)

	var b_save := Button.new()
	b_save.text = "Simpan Kota"
	_style_btn(b_save, true, Color("#16a34a"), 14, 12)
	b_save.pressed.connect(_save_city)
	wv.add_child(b_save)

	var b_imp := Button.new()
	b_imp.text = "Impor JSON"
	_style_btn(b_imp, false, Color("#22c55e"), 14, 12)
	b_imp.pressed.connect(func():
		_sub_world_panel.visible = false
		file_dialog.popup_centered_ratio(0.75)
	)
	wv.add_child(b_imp)

	_btn_freebuild = Button.new()
	_btn_freebuild.text = "Mode: Gratis"
	_style_btn(_btn_freebuild, false, Color("#22c55e"), 14, 12)
	_btn_freebuild.pressed.connect(_toggle_freebuild)
	wv.add_child(_btn_freebuild)

	_btn_mapsize = Button.new()
	_btn_mapsize.text = "Peta: 18x18 (+Perbesar)"
	_style_btn(_btn_mapsize, true, Color("#0284c7"), 14, 12)
	_btn_mapsize.pressed.connect(_cycle_map_size)
	wv.add_child(_btn_mapsize)

	_btn_autoroad = Button.new()
	_btn_autoroad.text = "Auto-Jalan: AKTIF"
	_style_btn(_btn_autoroad, true, Color("#0f766e"), 14, 12)
	_btn_autoroad.pressed.connect(_toggle_auto_road)
	wv.add_child(_btn_autoroad)

	_btn_follow = Button.new()
	_btn_follow.text = "Tur Kereta"
	_style_btn(_btn_follow, false, Color("#0284c7"), 14, 12)
	_btn_follow.pressed.connect(_on_follow_pressed)
	wv.add_child(_btn_follow)

	_btn_night = Button.new()
	_btn_night.text = "Mode Malam"
	_style_btn(_btn_night, false, Color("#334155"), 14, 12)
	_btn_night.pressed.connect(_on_night_pressed)
	wv.add_child(_btn_night)

	var b_rst := Button.new()
	b_rst.text = "Reset Kamera"
	_style_btn(b_rst, false, Color("#22c55e"), 14, 12)
	b_rst.pressed.connect(func():
		_sub_world_panel.visible = false
		_focus_center()
	)
	wv.add_child(b_rst)

	_btn_sfx = Button.new()
	_btn_sfx.text = "Suara: AKTIF"
	_style_btn(_btn_sfx, false, Color("#22c55e"), 14, 12)
	_btn_sfx.pressed.connect(func():
		if _sfx != null:
			_sfx.enabled = not _sfx.enabled
			_btn_sfx.text = "Suara: AKTIF" if _sfx.enabled else "Suara: MATI"
	)
	wv.add_child(_btn_sfx)

	_btn_update = Button.new()
	_btn_update.text = "Cek Update"
	_style_btn(_btn_update, true, Color("#f59e0b"), 14, 12)
	_btn_update.pressed.connect(_on_update_button_pressed)
	wv.add_child(_btn_update)

	# Inspector Bangunan
	_inspector_panel = PanelContainer.new()
	_inspector_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_inspector_panel.offset_top = 82
	_inspector_panel.offset_left = -210
	_inspector_panel.offset_right = 210
	_inspector_panel.add_theme_stylebox_override("panel", _make_style(Color("#fff9ee"), 18, Color("#0284c7"), 3, 4))
	_inspector_panel.visible = false
	root.add_child(_inspector_panel)

	var iv := VBoxContainer.new()
	iv.add_theme_constant_override("separation", 6)
	_inspector_panel.add_child(iv)

	_lbl_insp_title = Label.new()
	_lbl_insp_title.add_theme_font_size_override("font_size", 16)
	_lbl_insp_title.add_theme_color_override("font_color", Color("#9a3412"))
	iv.add_child(_lbl_insp_title)

	_lbl_insp_meta = Label.new()
	_lbl_insp_meta.add_theme_font_size_override("font_size", 13)
	_lbl_insp_meta.add_theme_color_override("font_color", Color("#4a2e19"))
	iv.add_child(_lbl_insp_meta)

	var ib := HBoxContainer.new()
	ib.add_theme_constant_override("separation", 8)
	iv.add_child(ib)

	_btn_insp_upgrade = Button.new()
	_btn_insp_upgrade.text = "Upgrade"
	_btn_insp_upgrade.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_btn(_btn_insp_upgrade, true, Color("#2563eb"), 13, 12)
	_btn_insp_upgrade.pressed.connect(_upgrade_selected)
	ib.add_child(_btn_insp_upgrade)

	var b_iflip := Button.new()
	b_iflip.text = "Balik"
	_style_btn(b_iflip, true, Color("#f59e0b"), 13, 12)
	b_iflip.pressed.connect(_flip_selected)
	ib.add_child(b_iflip)

	var b_idel := Button.new()
	b_idel.text = "Hapus"
	_style_btn(b_idel, true, Color("#ef4444"), 13, 12)
	b_idel.pressed.connect(_delete_selected)
	ib.add_child(b_idel)

	var b_iclose := Button.new()
	b_iclose.text = "Tutup"
	_style_btn(b_iclose, false, Color("#22c55e"), 13, 12)
	b_iclose.pressed.connect(func(): _inspector_panel.visible = false)
	ib.add_child(b_iclose)

	_set_category("all")
	_set_active_tool("build")
	_select_road_brush("road")
	if update_overlay != null:
		hud_layer.move_child(update_overlay, hud_layer.get_child_count() - 1)

func _set_category(cat_id: String) -> void:
	_active_category = cat_id
	for cid in _cat_buttons.keys():
		_style_btn(_cat_buttons[cid], cid == cat_id, Color("#16a34a"), 13, 12)
	_rebuild_palette_cards()

func _rebuild_palette_cards() -> void:
	for c in _pal_hbox.get_children():
		c.queue_free()
	var first_vis := -1
	var sel_vis := false
	var coin_tex := _load_tex("res://ui/icons/icon_coin.png")

	for i in range(CATALOG.size()):
		var item: Dictionary = CATALOG[i]
		if _active_category != "all" and str(item["cat"]) != _active_category:
			continue
		if first_vis == -1: first_vis = i
		if i == _selected_catalog_idx: sel_vis = true

		var idx := i
		var is_sel := (idx == _selected_catalog_idx)

		# Kartu Vertikal Persis Gambar Konsep (Badge koin kanan atas + Sprite besar tengah + Nama bawah)
		var card := Button.new()
		card.custom_minimum_size = Vector2(130, 108)
		var cbg := Color("#fef08a") if is_sel else Color("#fffdf7")
		var cbr := Color("#ea580c") if is_sel else Color("#6b4423")
		var csb := _make_style(cbg, 16, cbr, 3 if is_sel else 2, 4)
		csb.content_margin_left = 6
		csb.content_margin_right = 6
		csb.content_margin_top = 4
		csb.content_margin_bottom = 4
		card.add_theme_stylebox_override("normal", csb)
		card.add_theme_stylebox_override("hover", _make_style(cbg.lightened(0.05), 16, cbr, 3, 4))
		card.add_theme_stylebox_override("pressed", _make_style(cbg.darkened(0.07), 16, cbr, 2, 1))
		card.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		card.pressed.connect(func(): _select_catalog(idx))

		var cv := VBoxContainer.new()
		cv.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		cv.add_theme_constant_override("separation", 1)
		cv.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(cv)

		# Baris atas: Badge Koin + Harga di pojok kanan atas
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

		# Tengah: Sprite Ilustrasi Bangunan 2D
		var sp := TextureRect.new()
		sp.texture = _load_tex(str(item["spr"]))
		sp.size_flags_vertical = Control.SIZE_EXPAND_FILL
		sp.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		sp.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		sp.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cv.add_child(sp)

		# Bawah: Nama Bangunan Cokelat Tebal
		var nlbl := Label.new()
		nlbl.text = str(item["name"])
		nlbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		nlbl.add_theme_font_size_override("font_size", 13)
		nlbl.add_theme_color_override("font_color", Color("#4a2e19"))
		nlbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cv.add_child(nlbl)

		_pal_hbox.add_child(card)

	if not sel_vis and first_vis != -1:
		_selected_catalog_idx = first_vis
		_rebuild_palette_cards()

func _set_active_tool(tid: String) -> void:
	_active_tool = tid
	_clear_ghost()
	_inspector_panel.visible = false
	_sub_world_panel.visible = false
	_sub_build_panel.visible = (tid == "build")
	_sub_road_panel.visible = (tid == "road")
	if _renderer != null:
		_renderer.show_grid = (tid == "build" or tid == "road")
	for td in DOCK_TOOLS:
		var id: String = td["id"]
		var col: Color = td["col"]
		var is_sel := (id == tid)
		var btn: Button = _dock_buttons[id]
		_style_btn(btn, true, col if is_sel else col.lerp(Color("#fff9ee"), 0.28), 14, 18)

func _select_catalog(idx: int) -> void:
	_selected_catalog_idx = idx
	_rebuild_palette_cards()
	if _ghost_gx >= 0:
		_show_ghost(_ghost_gx, _ghost_gy)

func _select_road_brush(bid: String) -> void:
	_road_brush = bid
	for k in _road_brush_buttons.keys():
		_style_btn(_road_brush_buttons[k], k == bid, Color("#399be8"), 14, 12)

func _toggle_world_menu() -> void:
	_sub_world_panel.visible = not _sub_world_panel.visible

func _rotate_view_90() -> void:
	_view_rot = (_view_rot + 1) % 4
	if _sfx != null: _sfx.play_sfx("rotate")
	_rebuild_world(false)
	_show_toast("Sudut pandang diputar %d°" % (_view_rot * 90))

func _toggle_build_flip() -> void:
	_build_flip = not _build_flip
	if _sfx != null: _sfx.play_sfx("rotate")
	if _btn_rot_bld != null:
		_btn_rot_bld.text = "Hadap: Kiri" if _build_flip else "Hadap: Kanan"
	if _ghost_gx >= 0:
		_show_ghost(_ghost_gx, _ghost_gy)

func _show_toast(msg: String) -> void:
	if _lbl_toast != null:
		_lbl_toast.text = msg
		_lbl_toast.visible = true
		_toast_timer = 2.4

# ============================================================================
# REBUILD 2D ISOMETRIC WORLD (Sprites Y-Sorted + Roads + Rails + Trees + Traffic)
# ============================================================================
func _focus_center() -> void:
	if _cam != null and _renderer != null:
		_cam.focus_on_point(_renderer.grid_to_iso(_grid_size * 0.5, _grid_size * 0.5), 0.78)

func _rebuild_world(reset_cam: bool) -> void:
	_grid_size = int(_city_data.get("gridSize", 18))
	var tc := int(_city_data.get("trackCol", _grid_size / 2))
	_renderer.grid_size = _grid_size
	_renderer.view_rot = _view_rot
	_renderer.track_col = tc

	_renderer.road_lookup.clear()
	for pt in _city_data.get("roadTiles", []):
		if pt is Array and pt.size() >= 2:
			_renderer.road_lookup["%d,%d" % [int(pt[0]), int(pt[1])]] = Vector2i(int(pt[0]), int(pt[1]))

	_renderer.river_lookup.clear()
	for pt in _city_data.get("riverTiles", []):
		if pt is Array and pt.size() >= 2:
			_renderer.river_lookup["%d,%d" % [int(pt[0]), int(pt[1])]] = Vector2i(int(pt[0]), int(pt[1]))

	_renderer.bridge_lookup.clear()
	for pt in _city_data.get("bridgeTiles", []):
		if pt is Array and pt.size() >= 2:
			_renderer.bridge_lookup["%d,%d" % [int(pt[0]), int(pt[1])]] = true

	_renderer.custom_rail_lookup.clear()
	for pt in _city_data.get("customRailTiles", []):
		if pt is Array and pt.size() >= 2:
			_renderer.custom_rail_lookup["%d,%d" % [int(pt[0]), int(pt[1])]] = Vector2i(int(pt[0]), int(pt[1]))

	for c in _ysort_root.get_children():
		c.queue_free()

	# 1. Stasiun Utama KRL
	var srect: Dictionary = _city_data.get("stationRect", {"x": tc - 1, "y": 8, "w": 2, "h": 2})
	_spawn_iso_sprite("res://sprites/buildings/stasiun_krl.png", float(srect.get("x", tc - 1)), float(srect.get("y", 8)), float(srect.get("w", 2)), float(srect.get("h", 2)), false, 1.25)

	# 2. Semua Bangunan
	for b in _city_data.get("buildings", []):
		if not (b is Dictionary): continue
		var bid := str(b.get("id", "warteg"))
		var spr_path := _get_catalog_sprite(bid)
		var upg := int(b.get("upgradeLevel", 1))
		var sc_boost := 1.0 + float(upg - 1) * 0.08
		_spawn_iso_sprite(spr_path, float(b.get("x", 0)), float(b.get("y", 0)), float(b.get("w", 1)), float(b.get("h", 1)), bool(b.get("flip", false)), sc_boost)

	# 3. Pohon Tropis Nusantara (Palem, Beringin, Bunga)
	var tree_sprs := ["res://sprites/props/tree_palm.png", "res://sprites/props/tree_banyan.png", "res://sprites/props/tree_flower.png"]
	for pt in _city_data.get("customTreeTiles", []):
		if pt is Array and pt.size() >= 2:
			var tx := int(pt[0])
			var ty := int(pt[1])
			var pick: String = tree_sprs[abs(tx * 7 + ty * 13) % tree_sprs.size()]
			_spawn_iso_sprite(pick, float(tx), float(ty), 1.0, 1.0, ((tx + ty) & 1) == 1, 0.92)

	# 4. Lalu Lintas 2D & KRL Commuter
	var st_gy := float(srect.get("y", 8)) + float(srect.get("h", 2)) * 0.5
	_traffic.setup_traffic(_renderer, _city_data.get("roadTiles", []), tc, _grid_size, st_gy, _load_tex("res://sprites/props/krl_train.png"))

	_renderer.queue_redraw()
	_update_hud_stats()
	if reset_cam:
		_focus_center()

func _spawn_iso_sprite(tex_path: String, gx: float, gy: float, gw: float, gh: float, flip_h: bool, boost: float = 1.0) -> Sprite2D:
	var tex := _load_tex(tex_path)
	if tex == null:
		return null
	var sp := Sprite2D.new()
	sp.texture = tex
	sp.flip_h = flip_h

	# Hitung 4 sudut footprint di layar agar selalu pas 100% di grid isometrik (bahkan setelah Putar 90°!)
	var p0 := _renderer.grid_to_iso(gx, gy)
	var p1 := _renderer.grid_to_iso(gx + gw, gy)
	var p2 := _renderer.grid_to_iso(gx + gw, gy + gh)
	var p3 := _renderer.grid_to_iso(gx, gy + gh)
	var min_x := minf(minf(p0.x, p1.x), minf(p2.x, p3.x))
	var max_x := maxf(maxf(p0.x, p1.x), maxf(p2.x, p3.x))
	var max_y := maxf(maxf(p0.y, p1.y), maxf(p2.y, p3.y))
	var foot_w := maxf(116.0, max_x - min_x)

	var tw := float(tex.get_width())
	var th := float(tex.get_height())
	var sc := (foot_w * 1.06 / maxf(1.0, tw)) * boost
	sp.scale = Vector2(sc, sc)
	sp.centered = true
	sp.offset = Vector2(0.0, -th * 0.5)
	sp.position = Vector2((min_x + max_x) * 0.5, max_y + 4.0)
	_ysort_root.add_child(sp)
	return sp

func _get_catalog_sprite(bid: String) -> String:
	for it in CATALOG:
		if str(it["id"]) == bid:
			return str(it["spr"])
	return "res://sprites/buildings/house.png"

# ============================================================================
# INTERAKSI TAP PETA, GHOST PREVIEW, BANGUN, JALAN, HAPUS, INSPECTOR
# ============================================================================
func _on_map_tapped(world_pos: Vector2) -> void:
	if _active_tool == "pan":
		return
	var cell := _renderer.iso_to_grid(world_pos)
	if cell.x < 0 or cell.y < 0 or cell.x >= _grid_size or cell.y >= _grid_size:
		return
	match _active_tool:
		"build":
			if _ghost_gx == cell.x and _ghost_gy == cell.y and _ghost_valid:
				_confirm_ghost()
			else:
				_show_ghost(cell.x, cell.y)
		"road":
			_paint_tile(cell.x, cell.y)
		"erase":
			_erase_at(cell.x, cell.y)
		"info":
			_inspect_at(cell.x, cell.y)

func _can_place(gx: int, gy: int, gw: int, gh: int) -> bool:
	if gx < 0 or gy < 0 or gx + gw > _grid_size or gy + gh > _grid_size:
		return false
	var tc := int(_city_data.get("trackCol", 8))
	var srect: Dictionary = _city_data.get("stationRect", {})
	var sx := int(srect.get("x", tc - 1))
	var sy := int(srect.get("y", 8))
	var sw := int(srect.get("w", 2))
	var sh := int(srect.get("h", 2))
	for x in range(gx, gx + gw):
		for y in range(gy, gy + gh):
			if x == tc: return false
			if x >= sx and x < sx + sw and y >= sy and y < sy + sh: return false
			if _renderer.river_lookup.has("%d,%d" % [x, y]): return false
			if _find_building_at(x, y) != -1: return false
	return true

func _clear_ghost() -> void:
	_ghost_gx = -1
	_ghost_gy = -1
	_renderer.ghost_gx = -1
	_renderer.ghost_gy = -1
	if _ghost_sprite != null and is_instance_valid(_ghost_sprite):
		_ghost_sprite.queue_free()
		_ghost_sprite = null
	if _ghost_panel != null:
		_ghost_panel.visible = false

func _show_ghost(gx: int, gy: int) -> void:
	_clear_ghost()
	var item: Dictionary = CATALOG[_selected_catalog_idx]
	var gw := int(item["w"])
	var gh := int(item["h"])
	_ghost_gx = gx
	_ghost_gy = gy
	_ghost_valid = _can_place(gx, gy, gw, gh)
	_renderer.ghost_gx = gx
	_renderer.ghost_gy = gy
	_renderer.ghost_w = gw
	_renderer.ghost_h = gh
	_renderer.ghost_valid = _ghost_valid

	_ghost_sprite = _spawn_iso_sprite(str(item["spr"]), float(gx), float(gy), float(gw), float(gh), _build_flip, 1.0)
	if _ghost_sprite != null:
		_ghost_sprite.modulate = Color(0.55, 1.0, 0.65, 0.72) if _ghost_valid else Color(1.0, 0.45, 0.45, 0.72)

	_lbl_ghost_info.text = "%s (%dx%d)" % [item["name"], gw, gh]
	_btn_ghost_confirm.disabled = not _ghost_valid
	_ghost_panel.visible = true

func _confirm_ghost() -> void:
	if _ghost_gx < 0 or not _ghost_valid:
		return
	var item: Dictionary = CATALOG[_selected_catalog_idx]
	var cost := int(item["cost"])
	var free_mode := bool(_city_data.get("freeBuild", true))
	if not free_mode and int(_city_data.get("cash", 0)) < cost:
		_show_toast("Uang tidak cukup! Butuh $%d" % cost)
		return
	if not free_mode:
		_city_data["cash"] = int(_city_data.get("cash", 0)) - cost

	var blds: Array = _city_data.get("buildings", [])
	blds.append({
		"id": item["id"], "name": item["name"],
		"x": _ghost_gx, "y": _ghost_gy, "w": int(item["w"]), "h": int(item["h"]),
		"upgradeLevel": 1, "flip": _build_flip,
	})
	_city_data["buildings"] = blds

	if _auto_road:
		_auto_connect_road(_ghost_gx, _ghost_gy, int(item["w"]), int(item["h"]))

	_clear_ghost()
	if _sfx != null: _sfx.play_sfx("build")
	_recalc_stats()
	_rebuild_world(false)
	_save_city(true)

func _auto_connect_road(gx: int, gy: int, bw: int, bh: int) -> void:
	var rlist: Array = _city_data.get("roadTiles", [])
	var rset := {}
	for pt in rlist:
		if pt is Array and pt.size() >= 2:
			rset["%d,%d" % [int(pt[0]), int(pt[1])]] = true
	# Cek apakah sudah menempel jalan
	var start_opts: Array = []
	for x in range(gx - 1, gx + bw + 1):
		for y in range(gy - 1, gy + bh + 1):
			var on_edge := (x == gx - 1 or x == gx + bw or y == gy - 1 or y == gy + bh)
			var corner := (x < gx or x >= gx + bw) and (y < gy or y >= gy + bh)
			if on_edge and not corner and x >= 0 and y >= 0 and x < _grid_size and y < _grid_size:
				if rset.has("%d,%d" % [x, y]):
					return
				if _find_building_at(x, y) == -1:
					start_opts.append(Vector2i(x, y))
	if start_opts.is_empty():
		return
	var q: Array = []
	var parent := {}
	for s in start_opts:
		q.append(s)
		parent[s] = Vector2i(-1, -1)
	var found := Vector2i(-1, -1)
	var head := 0
	while head < q.size() and head < 260:
		var cur: Vector2i = q[head]
		head += 1
		if rset.has("%d,%d" % [cur.x, cur.y]):
			found = cur
			break
		for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var nxt: Vector2i = cur + d
			if nxt.x < 0 or nxt.y < 0 or nxt.x >= _grid_size or nxt.y >= _grid_size: continue
			if parent.has(nxt): continue
			if not rset.has("%d,%d" % [nxt.x, nxt.y]) and _find_building_at(nxt.x, nxt.y) != -1: continue
			parent[nxt] = cur
			q.append(nxt)
	if found.x != -1:
		var cur := found
		while cur.x != -1:
			var k := "%d,%d" % [cur.x, cur.y]
			if not rset.has(k):
				rset[k] = true
				rlist.append([cur.x, cur.y])
			cur = parent.get(cur, Vector2i(-1, -1))
		_city_data["roadTiles"] = rlist

func _paint_tile(gx: int, gy: int) -> void:
	var key_map := {"road": "roadTiles", "rail": "customRailTiles", "river": "riverTiles", "tree": "customTreeTiles"}
	var k: String = key_map.get(_road_brush, "roadTiles")
	var arr: Array = _city_data.get(k, [])
	for pt in arr:
		if pt is Array and pt.size() >= 2 and int(pt[0]) == gx and int(pt[1]) == gy:
			return
	arr.append([gx, gy])
	_city_data[k] = arr
	if _sfx != null: _sfx.play_sfx("road")
	_rebuild_world(false)
	_save_city(true)

func _erase_at(gx: int, gy: int) -> void:
	var idx := _find_building_at(gx, gy)
	if idx != -1:
		var blds: Array = _city_data.get("buildings", [])
		blds.remove_at(idx)
		_city_data["buildings"] = blds
		if _sfx != null: _sfx.play_sfx("erase")
		_recalc_stats()
		_rebuild_world(false)
		_save_city(true)
		return
	for k in ["roadTiles", "customRailTiles", "riverTiles", "customTreeTiles"]:
		var arr: Array = _city_data.get(k, [])
		for i in range(arr.size() - 1, -1, -1):
			var pt = arr[i]
			if pt is Array and pt.size() >= 2 and int(pt[0]) == gx and int(pt[1]) == gy:
				arr.remove_at(i)
				_city_data[k] = arr
				if _sfx != null: _sfx.play_sfx("erase")
				_rebuild_world(false)
				_save_city(true)
				return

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

func _inspect_at(gx: int, gy: int) -> void:
	var idx := _find_building_at(gx, gy)
	if idx == -1:
		_inspector_panel.visible = false
		return
	_selected_building_idx = idx
	var b: Dictionary = _city_data["buildings"][idx]
	var lv := int(b.get("upgradeLevel", 1))
	_lbl_insp_title.text = "%s (Lv.%d)" % [str(b.get("name", "Bangunan")), lv]
	_lbl_insp_meta.text = "Ukuran: %dx%d • Posisi: (%d, %d)" % [int(b.get("w", 1)), int(b.get("h", 1)), int(b.get("x", 0)), int(b.get("y", 0))]
	_inspector_panel.visible = true

func _upgrade_selected() -> void:
	if _selected_building_idx < 0: return
	var b: Dictionary = _city_data["buildings"][_selected_building_idx]
	var lv := int(b.get("upgradeLevel", 1))
	if lv >= 3:
		_show_toast("Sudah level maksimal (Lv.3)!")
		return
	b["upgradeLevel"] = lv + 1
	if _sfx != null: _sfx.play_sfx("upgrade")
	_recalc_stats()
	_rebuild_world(false)
	_inspect_at(int(b["x"]), int(b["y"]))
	_save_city(true)

func _flip_selected() -> void:
	if _selected_building_idx < 0: return
	var b: Dictionary = _city_data["buildings"][_selected_building_idx]
	b["flip"] = not bool(b.get("flip", false))
	if _sfx != null: _sfx.play_sfx("rotate")
	_rebuild_world(false)
	_save_city(true)

func _delete_selected() -> void:
	if _selected_building_idx < 0: return
	_city_data["buildings"].remove_at(_selected_building_idx)
	_selected_building_idx = -1
	_inspector_panel.visible = false
	if _sfx != null: _sfx.play_sfx("erase")
	_recalc_stats()
	_rebuild_world(false)
	_save_city(true)

# ============================================================================
# STATS, SAVE/LOAD, MENU DUNIA CONTROLS
# ============================================================================
func _recalc_stats() -> void:
	var pop := 120
	var pwr := 8
	var wat := 8
	var cat_map := {}
	for it in CATALOG:
		cat_map[str(it["id"])] = it
	for b in _city_data.get("buildings", []):
		if not (b is Dictionary): continue
		var lv := int(b.get("upgradeLevel", 1))
		var it: Dictionary = cat_map.get(str(b.get("id", "")), {})
		pop += int(it.get("pop", 15)) * lv
		pwr += int(it.get("pwr", -1))
		wat += int(it.get("wat", -1))
	_city_data["stats"] = {"population": pop, "powerNet": pwr, "waterNet": wat}

func _update_hud_stats() -> void:
	var stats: Dictionary = _city_data.get("stats", {})
	var pop := int(stats.get("population", 0))
	var pw := int(stats.get("powerNet", 0))
	var wt := int(stats.get("waterNet", 0))
	if _lbl_station != null:
		_lbl_station.text = str(_city_data.get("stationName", "Stasiun Bekasi Jaya"))
	if _lbl_pop != null:
		_lbl_pop.text = str(pop)
	if _lbl_cash != null:
		var free_m := bool(_city_data.get("freeBuild", true))
		_lbl_cash.text = "Gratis" if free_m else "$%d" % int(_city_data.get("cash", 0))
	if _lbl_power != null:
		_lbl_power.text = "%s%d" % ["+" if pw >= 0 else "", pw]
		_lbl_power.add_theme_color_override("font_color", Color("#dc2626") if pw < 0 else Color("#b45309"))
	if _lbl_water != null:
		_lbl_water.text = "%s%d" % ["+" if wt >= 0 else "", wt]
		_lbl_water.add_theme_color_override("font_color", Color("#dc2626") if wt < 0 else Color("#0369a1"))
	if _btn_mapsize != null:
		_btn_mapsize.text = "Peta: %dx%d (+Perbesar)" % [_grid_size, _grid_size]

func _toggle_freebuild() -> void:
	var nv := not bool(_city_data.get("freeBuild", true))
	_city_data["freeBuild"] = nv
	_btn_freebuild.text = "Mode: Gratis" if nv else "Mode: Ekonomi"
	_update_hud_stats()

func _toggle_auto_road() -> void:
	_auto_road = not _auto_road
	_btn_autoroad.text = "Auto-Jalan: AKTIF" if _auto_road else "Auto-Jalan: MATI"

func _cycle_map_size() -> void:
	var sizes := [18, 26, 36, 50]
	var nxt := 18
	for s in sizes:
		if s > _grid_size:
			nxt = s
			break
	_city_data["gridSize"] = nxt
	_rebuild_world(true)
	_show_toast("Peta diubah ke %dx%d!" % [nxt, nxt])

func _on_follow_pressed() -> void:
	_sub_world_panel.visible = false
	if _cam != null and _traffic != null and _traffic.get_train_node() != null:
		_cam.set_follow_target(_traffic.get_train_node())
		_show_toast("Mengikuti KRL Commuter!")

func _on_night_pressed() -> void:
	_is_night = not _is_night
	_btn_night.text = "Mode Siang" if _is_night else "Mode Malam"
	night_modulate.color = Color(0.56, 0.64, 0.85, 1.0) if _is_night else Color(1, 1, 1, 1)
	sky_rect.color = Color("#1e293b") if _is_night else Color("#c0e4f7")

func _save_city(silent: bool = false) -> void:
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(_city_data))
		f.close()
		if not silent:
			_show_toast("Kota berhasil disimpan!")

func _on_json_file_selected(path: String) -> void:
	load_city_from_file(path)

func load_city_from_file(path: String) -> void:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null: return
	var parsed = JSON.parse_string(f.get_as_text())
	f.close()
	if parsed is Dictionary:
		_city_data = parsed
		_recalc_stats()
		_rebuild_world(true)

# ============================================================================
# GITHUB UPDATER INTEGRATION (100% PRESERVED!)
# ============================================================================
func _wire_updater_ui() -> void:
	if btn_close_update != null: btn_close_update.pressed.connect(func(): update_overlay.visible = false)
	if btn_recheck_update != null: btn_recheck_update.pressed.connect(_on_recheck_update_pressed)
	if btn_download_update != null: btn_download_update.pressed.connect(_on_download_update_pressed)
	if btn_apply_update != null: btn_apply_update.pressed.connect(func(): if _updater != null: _updater.open_downloaded_update())
	if btn_open_folder != null: btn_open_folder.pressed.connect(func(): if _updater != null: _updater.open_updates_folder())
	if btn_open_github != null: btn_open_github.pressed.connect(func(): if _updater != null: _updater.open_repo_in_browser())
	if _updater == null: return
	_updater.check_started.connect(func():
		update_status_text.text = "Memeriksa pembaruan di GitHub..."
		btn_download_update.disabled = true
	)
	_updater.check_completed.connect(func(has_update: bool, info: Dictionary):
		btn_download_update.disabled = not has_update
		update_status_text.text = "Update tersedia: [b]%s[/b]" % str(info.get("tag_name", "Terbaru")) if has_update else "Zayn Town sudah versi terbaru!"
	)
	_updater.check_failed.connect(func(err: String): update_status_text.text = "Gagal cek update: %s" % err)
	_updater.download_started.connect(func():
		update_progress_bar.visible = true
		update_progress_label.visible = true
		update_progress_bar.value = 0.0
	)
	_updater.download_progress.connect(func(dl: int, tot: int):
		if tot > 0:
			update_progress_bar.value = float(dl) / float(tot) * 100.0
			update_progress_label.text = "Mengunduh... %d%%" % int(update_progress_bar.value)
	)
	_updater.download_completed.connect(func(_fp: String, _ed: String, _info: Dictionary):
		_update_downloaded_this_session = true
		btn_apply_update.visible = true
		update_status_text.text = "Unduhan selesai! Klik 'Pasang Update'."
	)
	_updater.download_failed.connect(func(err: String): update_status_text.text = "Unduhan gagal: %s" % err)

func _on_update_button_pressed() -> void:
	_sub_world_panel.visible = false
	update_overlay.visible = true
	_on_recheck_update_pressed()

func _on_recheck_update_pressed() -> void:
	if _updater != null:
		_updater.check_for_updates()

func _on_download_update_pressed() -> void:
	if _updater != null:
		_updater.download_latest_update()
