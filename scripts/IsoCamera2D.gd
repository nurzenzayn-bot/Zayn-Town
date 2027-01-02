extends Camera2D
class_name IsoCamera2D

## Kamera 2D Isometric untuk Android & PC:
## - 1 jari drag: geser peta (pan)
## - 2 jari pinch: zoom in/out halus
## - Tap singkat: kirim posisi world ke IsoCityGame

signal map_tapped(world_pos: Vector2)

var min_zoom: float = 0.35
var max_zoom: float = 2.25
var _target_pos: Vector2 = Vector2.ZERO
var _target_zoom: float = 0.85
var _follow_target: Node2D = null

var _touches: Dictionary = {}
var _drag_active: bool = false
var _drag_moved: float = 0.0
var _press_screen_pos: Vector2 = Vector2.ZERO
var _last_pinch_dist: float = 0.0

func _ready() -> void:
	_target_pos = position
	_target_zoom = zoom.x

func focus_on_point(p: Vector2, z: float = 0.85) -> void:
	_follow_target = null
	_target_pos = p
	position = p
	_target_zoom = clampf(z, min_zoom, max_zoom)
	zoom = Vector2(_target_zoom, _target_zoom)

func set_follow_target(node: Node2D) -> void:
	_follow_target = node

func _process(delta: float) -> void:
	if _follow_target != null and is_instance_valid(_follow_target):
		_target_pos = _follow_target.global_position
	position = position.lerp(_target_pos, clampf(delta * 12.0, 0.0, 1.0))
	var z := lerpf(zoom.x, _target_zoom, clampf(delta * 12.0, 0.0, 1.0))
	zoom = Vector2(z, z)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var st := event as InputEventScreenTouch
		if st.pressed:
			_touches[st.index] = st.position
			if _touches.size() == 1:
				_drag_active = true
				_drag_moved = 0.0
				_press_screen_pos = st.position
			else:
				_drag_active = false
				_last_pinch_dist = _get_pinch_dist()
		else:
			var was_single := (_touches.size() == 1)
			_touches.erase(st.index)
			if was_single and _drag_moved < 18.0:
				map_tapped.emit(get_canvas_transform().affine_inverse() * st.position)
			if _touches.size() < 2:
				_last_pinch_dist = 0.0
			_drag_active = (_touches.size() == 1)

	elif event is InputEventScreenDrag:
		var sd := event as InputEventScreenDrag
		_touches[sd.index] = sd.position
		if _touches.size() == 1 and _drag_active:
			_drag_moved += sd.relative.length()
			if _drag_moved > 8.0:
				_follow_target = null
				_target_pos -= sd.relative / maxf(zoom.x, 0.1)
		elif _touches.size() >= 2:
			var dist := _get_pinch_dist()
			if _last_pinch_dist > 10.0 and dist > 10.0:
				var ratio := dist / _last_pinch_dist
				_target_zoom = clampf(_target_zoom * ratio, min_zoom, max_zoom)
			_last_pinch_dist = dist

	elif event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_WHEEL_UP and mb.pressed:
			_target_zoom = clampf(_target_zoom * 1.12, min_zoom, max_zoom)
		elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN and mb.pressed:
			_target_zoom = clampf(_target_zoom / 1.12, min_zoom, max_zoom)
		elif mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				_drag_active = true
				_drag_moved = 0.0
				_press_screen_pos = mb.position
			else:
				if _drag_active and _drag_moved < 10.0:
					map_tapped.emit(get_canvas_transform().affine_inverse() * mb.position)
				_drag_active = false

	elif event is InputEventMouseMotion and _drag_active:
		var mm := event as InputEventMouseMotion
		_drag_moved += mm.relative.length()
		if _drag_moved > 6.0:
			_follow_target = null
			_target_pos -= mm.relative / maxf(zoom.x, 0.1)

func _get_pinch_dist() -> float:
	var vals := _touches.values()
	if vals.size() < 2:
		return 0.0
	return (vals[0] as Vector2).distance_to(vals[1] as Vector2)
