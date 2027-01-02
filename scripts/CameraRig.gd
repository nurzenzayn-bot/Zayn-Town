extends Node3D
class_name CameraRig

## Kamera isometrik 3D dengan deteksi cerdas:
## - Tap singkat -> kirim sinyal `map_tapped(screen_pos)` untuk bangun/hapus/info
## - Geser 1 jari (atau drag mouse) -> geser kamera
## - Cubit 2 jari (atau scroll wheel) -> zoom in/out
## - Drag kanan/tengah (atau tombol Putar di HUD) -> putar sudut kamera

signal map_tapped(screen_pos: Vector2)

@export var pan_speed: float = 0.032
@export var key_pan_speed: float = 18.0
@export var orbit_speed: float = 0.006
@export var min_zoom: float = 7.5
@export var max_zoom: float = 175.0
@export var zoom_step: float = 2.5
@export var tap_drag_threshold_px: float = 16.0

@onready var pivot: Node3D = $Pivot
@onready var camera: Camera3D = $Pivot/Camera3D

var _target_pos: Vector3 = Vector3.ZERO
var _target_zoom: float = 22.0
var _target_yaw: float = deg_to_rad(45.0)
var _target_pitch: float = deg_to_rad(-35.264)

var _mouse_left_down: bool = false
var _mouse_left_start: Vector2 = Vector2.ZERO
var _mouse_left_dragged: bool = false
var _mouse_orbit_down: bool = false
var _follow_node: Node3D = null

var _touch_points: Dictionary = {}
var _touch_start_pos: Vector2 = Vector2.ZERO
var _touch_moved_dist: float = 0.0
var _had_multi_touch: bool = false
var _last_pinch_dist: float = 0.0
var _last_twist_angle: float = 0.0
var _has_twist_angle: bool = false

func _ready() -> void:
	rotation.y = _target_yaw
	pivot.rotation.x = _target_pitch
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.near = 0.5
	camera.far = 800.0
	camera.position = Vector3(0.0, 0.0, 140.0)
	camera.size = _target_zoom

func focus_on_grid(grid_size: int, tile_size: float) -> void:
	_follow_node = null
	var center := Vector3(grid_size * tile_size * 0.5, 0.0, grid_size * tile_size * 0.5)
	_target_pos = center
	_target_zoom = clampf(grid_size * tile_size * 0.72, min_zoom, max_zoom)

func rotate_step(degrees: float = 45.0) -> void:
	_target_yaw += deg_to_rad(degrees)

func set_follow_target(node: Node3D) -> void:
	_follow_node = node
	if _follow_node != null:
		_target_zoom = 12.5

func is_following() -> bool:
	return _follow_node != null

func get_camera() -> Camera3D:
	return camera

func _process(delta: float) -> void:
	if _follow_node != null and is_instance_valid(_follow_node):
		_target_pos = _follow_node.global_position + Vector3(0.0, 0.6, 0.0)
	else:
		_handle_keyboard_pan(delta)

	global_position = global_position.lerp(_target_pos, minf(1.0, delta * 9.0))
	rotation.y = lerp_angle(rotation.y, _target_yaw, minf(1.0, delta * 10.0))
	pivot.rotation.x = lerpf(pivot.rotation.x, _target_pitch, minf(1.0, delta * 10.0))
	camera.position.z = 140.0
	camera.size = lerpf(camera.size, _target_zoom, minf(1.0, delta * 10.0))

func _handle_keyboard_pan(delta: float) -> void:
	var dir := Vector2.ZERO
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		dir.y -= 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		dir.y += 1.0
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		dir.x -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		dir.x += 1.0
	if Input.is_key_pressed(KEY_Q):
		_target_yaw -= 1.4 * delta
	if Input.is_key_pressed(KEY_E):
		_target_yaw += 1.4 * delta
	if dir != Vector2.ZERO:
		dir = dir.normalized()
		var basis_y := Basis(Vector3.UP, _target_yaw)
		var move := basis_y * Vector3(dir.x, 0.0, dir.y)
		var zoom_scale := clampf(_target_zoom / 22.0, 0.5, 6.0)
		_target_pos += move * key_pan_speed * zoom_scale * delta

func _unhandled_input(event: InputEvent) -> void:
	# Sentuhan layar Android
	if event is InputEventScreenTouch:
		if event.pressed:
			_touch_points[event.index] = event.position
			if _touch_points.size() == 1:
				_touch_start_pos = event.position
				_touch_moved_dist = 0.0
				_had_multi_touch = false
			else:
				_had_multi_touch = true
		else:
			var was_single_tap := (_touch_points.size() == 1 and not _had_multi_touch and _touch_moved_dist < tap_drag_threshold_px)
			_touch_points.erase(event.index)
			_last_pinch_dist = 0.0
			_has_twist_angle = false
			if was_single_tap:
				map_tapped.emit(event.position)
		return

	if event is InputEventScreenDrag:
		_touch_points[event.index] = event.position
		if _touch_points.size() == 1:
			_touch_moved_dist += event.relative.length()
			if _touch_moved_dist >= tap_drag_threshold_px:
				_follow_node = null
				_pan_by_screen_delta(event.relative)
		elif _touch_points.size() >= 2:
			_had_multi_touch = true
			var pts := _touch_points.values()
			var p0: Vector2 = pts[0]
			var p1: Vector2 = pts[1]
			var dist := p0.distance_to(p1)
			if _last_pinch_dist > 0.0:
				var diff := _last_pinch_dist - dist
				_target_zoom = clampf(_target_zoom + diff * clampf(_target_zoom / 360.0, 0.045, 0.22), min_zoom, max_zoom)
			_last_pinch_dist = dist
			var ang := (p1 - p0).angle()
			if _has_twist_angle:
				var dang := wrapf(ang - _last_twist_angle, -PI, PI)
				_target_yaw -= dang * 1.1
			_last_twist_angle = ang
			_has_twist_angle = true
		return

	# Mouse PC (jangan dobel proses saat touch aktif)
	if not _touch_points.is_empty():
		return

	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				_mouse_left_down = true
				_mouse_left_start = event.position
				_mouse_left_dragged = false
			else:
				if _mouse_left_down and not _mouse_left_dragged:
					map_tapped.emit(event.position)
				_mouse_left_down = false
		elif event.button_index == MOUSE_BUTTON_RIGHT or event.button_index == MOUSE_BUTTON_MIDDLE:
			_mouse_orbit_down = event.pressed
		elif event.button_index == MOUSE_BUTTON_WHEEL_UP and event.pressed:
			_target_zoom = clampf(_target_zoom - zoom_step, min_zoom, max_zoom)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN and event.pressed:
			_target_zoom = clampf(_target_zoom + zoom_step, min_zoom, max_zoom)
	elif event is InputEventMouseMotion:
		if _mouse_left_down:
			if event.position.distance_to(_mouse_left_start) >= tap_drag_threshold_px:
				_mouse_left_dragged = true
			if _mouse_left_dragged:
				_follow_node = null
				_pan_by_screen_delta(event.relative)
		elif _mouse_orbit_down:
			_target_yaw -= event.relative.x * orbit_speed
			_target_pitch = clampf(_target_pitch - event.relative.y * orbit_speed, deg_to_rad(-78.0), deg_to_rad(-18.0))

func _pan_by_screen_delta(delta_px: Vector2) -> void:
	var scale_factor := pan_speed * clampf(_target_zoom / 20.0, 0.4, 6.5)
	var basis_y := Basis(Vector3.UP, _target_yaw)
	var move := basis_y * Vector3(-delta_px.x * scale_factor, 0.0, -delta_px.y * scale_factor)
	_target_pos += move
