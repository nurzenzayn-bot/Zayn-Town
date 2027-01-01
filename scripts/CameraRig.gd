extends Node3D
class_name CameraRig

## Kamera isometrik/orbital 3D untuk PC (mouse + WASD) dan Android (sentuh & pinch).

@export var pan_speed: float = 0.035
@export var key_pan_speed: float = 18.0
@export var orbit_speed: float = 0.006
@export var min_zoom: float = 8.0
@export var max_zoom: float = 75.0
@export var zoom_step: float = 2.5

@onready var pivot: Node3D = $Pivot
@onready var camera: Camera3D = $Pivot/Camera3D

var _target_pos: Vector3 = Vector3.ZERO
var _target_zoom: float = 26.0
var _target_yaw: float = deg_to_rad(45.0)
var _target_pitch: float = deg_to_rad(-42.0)

var _dragging_pan: bool = false
var _dragging_orbit: bool = false
var _follow_node: Node3D = null

var _touch_points: Dictionary = {}
var _last_pinch_dist: float = 0.0

func _ready() -> void:
	rotation.y = _target_yaw
	pivot.rotation.x = _target_pitch
	camera.position = Vector3(0.0, 0.0, _target_zoom)

func focus_on_grid(grid_size: int, tile_size: float) -> void:
	_follow_node = null
	var center := Vector3(grid_size * tile_size * 0.5, 0.0, grid_size * tile_size * 0.5)
	_target_pos = center
	_target_zoom = clampf(grid_size * tile_size * 1.15, min_zoom, max_zoom)

func set_follow_target(node: Node3D) -> void:
	_follow_node = node
	if _follow_node != null:
		_target_zoom = 13.0

func is_following() -> bool:
	return _follow_node != null

func _process(delta: float) -> void:
	if _follow_node != null and is_instance_valid(_follow_node):
		_target_pos = _follow_node.global_position + Vector3(0.0, 0.6, 0.0)
	else:
		_handle_keyboard_pan(delta)

	global_position = global_position.lerp(_target_pos, minf(1.0, delta * 9.0))
	rotation.y = lerp_angle(rotation.y, _target_yaw, minf(1.0, delta * 10.0))
	pivot.rotation.x = lerpf(pivot.rotation.x, _target_pitch, minf(1.0, delta * 10.0))
	camera.position.z = lerpf(camera.position.z, _target_zoom, minf(1.0, delta * 10.0))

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
		var zoom_scale := clampf(_target_zoom / 22.0, 0.5, 2.5)
		_target_pos += move * key_pan_speed * zoom_scale * delta

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			_dragging_pan = event.pressed
		elif event.button_index == MOUSE_BUTTON_RIGHT or event.button_index == MOUSE_BUTTON_MIDDLE:
			_dragging_orbit = event.pressed
		elif event.button_index == MOUSE_BUTTON_WHEEL_UP and event.pressed:
			_target_zoom = clampf(_target_zoom - zoom_step, min_zoom, max_zoom)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN and event.pressed:
			_target_zoom = clampf(_target_zoom + zoom_step, min_zoom, max_zoom)
	elif event is InputEventMouseMotion:
		if _dragging_pan:
			_follow_node = null
			_pan_by_screen_delta(event.relative)
		elif _dragging_orbit:
			_target_yaw -= event.relative.x * orbit_speed
			_target_pitch = clampf(_target_pitch - event.relative.y * orbit_speed, deg_to_rad(-78.0), deg_to_rad(-18.0))
	elif event is InputEventScreenTouch:
		if event.pressed:
			_touch_points[event.index] = event.position
		else:
			_touch_points.erase(event.index)
			_last_pinch_dist = 0.0
	elif event is InputEventScreenDrag:
		_touch_points[event.index] = event.position
		if _touch_points.size() == 1:
			_follow_node = null
			_pan_by_screen_delta(event.relative)
		elif _touch_points.size() >= 2:
			var pts := _touch_points.values()
			var dist := (pts[0] as Vector2).distance_to(pts[1] as Vector2)
			if _last_pinch_dist > 0.0:
				var diff := _last_pinch_dist - dist
				_target_zoom = clampf(_target_zoom + diff * 0.05, min_zoom, max_zoom)
			_last_pinch_dist = dist

func _pan_by_screen_delta(delta_px: Vector2) -> void:
	var scale_factor := pan_speed * clampf(_target_zoom / 20.0, 0.4, 3.0)
	var basis_y := Basis(Vector3.UP, _target_yaw)
	var move := basis_y * Vector3(-delta_px.x * scale_factor, 0.0, -delta_px.y * scale_factor)
	_target_pos += move
