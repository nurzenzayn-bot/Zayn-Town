extends Node3D
class_name TrainController

signal station_arrived()

## Kereta 3 gerbong (KRL / JP) yang melaju di jalur utama dan berhenti otomatis di stasiun.

var track_x: float = 0.0
var min_z: float = -4.0
var max_z: float = 36.0
var station_z: float = 14.0
var speed: float = 5.5
var dwell_duration: float = 2.2

var _direction: float = 1.0
var _dwell_timer: float = 0.0
var _stopped_this_pass: bool = false
var _window_mat: StandardMaterial3D = null

func setup_train(p_track_x: float, p_min_z: float, p_max_z: float, p_station_z: float, is_indo: bool) -> void:
	track_x = p_track_x
	min_z = p_min_z
	max_z = p_max_z
	station_z = p_station_z
	position = Vector3(track_x, 0.44, min_z)
	_build_cars(is_indo)

func set_night_mode(is_night: bool) -> void:
	if _window_mat != null:
		_window_mat.emission_enabled = is_night
		_window_mat.emission = Color("#ffe082")
		_window_mat.emission_energy_multiplier = 1.6 if is_night else 0.0

func _build_cars(is_indo: bool) -> void:
	for child in get_children():
		child.queue_free()

	var body_mat := StandardMaterial3D.new()
	body_mat.albedo_color = Color("#f4f5f7")
	body_mat.roughness = 0.45

	var stripe_mat := StandardMaterial3D.new()
	stripe_mat.albedo_color = Color("#c62828") if is_indo else Color("#2e7d32")
	stripe_mat.roughness = 0.4

	var roof_mat := StandardMaterial3D.new()
	roof_mat.albedo_color = Color("#455a64")
	roof_mat.roughness = 0.65

	_window_mat = StandardMaterial3D.new()
	_window_mat.albedo_color = Color("#1e293b")
	_window_mat.roughness = 0.15
	_window_mat.metallic = 0.3

	for i in range(3):
		var car := Node3D.new()
		car.position = Vector3(0.0, 0.0, (i - 1) * 2.12)
		add_child(car)

		var body := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(0.76, 0.62, 1.90)
		body.mesh = box
		body.material_override = body_mat
		car.add_child(body)

		var stripe := MeshInstance3D.new()
		var sbox := BoxMesh.new()
		sbox.size = Vector3(0.78, 0.15, 1.91)
		stripe.mesh = sbox
		stripe.position = Vector3(0.0, -0.06, 0.0)
		stripe.material_override = stripe_mat
		car.add_child(stripe)

		var win := MeshInstance3D.new()
		var wbox := BoxMesh.new()
		wbox.size = Vector3(0.78, 0.18, 1.62)
		win.mesh = wbox
		win.position = Vector3(0.0, 0.12, 0.0)
		win.material_override = _window_mat
		car.add_child(win)

		var roof := MeshInstance3D.new()
		var rbox := BoxMesh.new()
		rbox.size = Vector3(0.72, 0.09, 1.86)
		roof.mesh = rbox
		roof.position = Vector3(0.0, 0.34, 0.0)
		roof.material_override = roof_mat
		car.add_child(roof)

func _process(delta: float) -> void:
	if _dwell_timer > 0.0:
		_dwell_timer -= delta
		return

	var prev_z := position.z
	position.z += _direction * speed * delta

	if not _stopped_this_pass:
		var crossed := (prev_z <= station_z and position.z >= station_z) or (prev_z >= station_z and position.z <= station_z)
		if crossed:
			position.z = station_z
			_dwell_timer = dwell_duration
			_stopped_this_pass = true
			station_arrived.emit()
			return

	if position.z >= max_z:
		position.z = max_z
		_direction = -1.0
		_stopped_this_pass = false
	elif position.z <= min_z:
		position.z = min_z
		_direction = 1.0
		_stopped_this_pass = false
