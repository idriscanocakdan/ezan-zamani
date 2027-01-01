class_name AracFizik
extends Vehicle
# addons/gevp (MIT) üstüne oyunun ayarı: şehir arabası, dokunmatik sürüş, otomatik geri vites.
var tk: Array[Wheel] = [] # Araba.TEKER sırasında
var darbe := 0.0
var _tut := 1.0
var _once := Transform3D.IDENTITY
var _son := Transform3D.IDENTITY
var _canli := 0 # sürülmezse donar
func _init() -> void:
	var e := Curve.new(); e.add_point(Vector2(0, 0.55), 0, 1.6); e.add_point(Vector2(0.6, 1.0)); e.add_point(Vector2(1, 0.72), -1.3, 0); torque_curve = e
	vehicle_mass = 1250.0; max_torque = 340.0; clutch_out_rpm = 1700.0; max_rpm = 6200.0; idle_rpm = 850.0; motor_moment = 0.35; shift_time = 0.22
	gear_ratios = [3.6, 2.2, 1.5, 1.12, 0.88]; final_drive = 3.9
	variable_torque_split = true; front_variable_split = 0.5; front_weight_distribution = 0.53; center_of_gravity_height_offset = -0.18
	max_steering_angle = deg_to_rad(36.0); front_tire_radius = 0.31; rear_tire_radius = 0.31; front_tire_width = 205.0; rear_tire_width = 205.0
	front_spring_length = 0.20; rear_spring_length = 0.20; front_damping_ratio = 0.5; rear_damping_ratio = 0.5; braking_grip_multiplier = 2.0
	stability_yaw_ground_multiplier = 5.0
	coefficient_of_friction = {"Road": 2.0}; tire_stiffnesses = {"Road": 7.0}; rolling_resistance = {"Road": 1.0}; lateral_grip_assist = {"Road": 0.05}; longitudinal_grip_ratio = {"Road": 0.85}
	continuous_cd = true; collision_layer = 2; collision_mask = 1; contact_monitor = true; max_contacts_reported = 4; can_sleep = false
	freeze_mode = RigidBody3D.FREEZE_MODE_STATIC; freeze = true
	var m := PhysicsMaterial.new(); m.friction = 0.25; m.bounce = 0.12; physics_material_override = m
	var s := ConvexPolygonShape3D.new(); var n := PackedVector3Array() # köşesi kırık gövde duvarda takılmaz, sıyrılır
	for h: Array in [[0.34, 0.80, 2.10], [0.85, 0.82, 2.12], [1.38, 0.58, 0.9]]:
		for x: float in [-1.0, 1.0]:
			for z: float in [-1.0, 1.0]: n.append(Vector3(x * (h[1] - 0.24), h[0], z * h[2])); n.append(Vector3(x * h[1], h[0], z * (h[2] - 0.36)))
	s.points = n; var k := CollisionShape3D.new(); k.shape = s; add_child(k)
	for w: Vector3 in Araba.TEKER:
		var t := Wheel.new(); t.position = Vector3(-w.x, 0.41, -w.z); t.collision_mask = 1; t.enabled = false
		t.wheel_node = Node3D.new(); t.add_child(t.wheel_node); add_child(t); tk.append(t)
	front_right_wheel = tk[0]; front_left_wheel = tk[1]; rear_right_wheel = tk[2]; rear_left_wheel = tk[3]
func koy(t: Transform3D) -> void:
	freeze = true; global_transform = t; _once = t; _son = t; darbe = 0.0
	PhysicsServer3D.body_set_state(get_rid(), PhysicsServer3D.BODY_STATE_TRANSFORM, t); hizlan(Vector3.ZERO)
	current_gear = 0; is_shifting = false; motor_rpm = idle_rpm; steering_amount = 0.0; brake_amount = 0.0; throttle_amount = 0.0
var _ver := Vector3.ZERO # donukken verilen hız, çözülünce uygulanır
func hizlan(v: Vector3) -> void:
	_ver = v; _hv = v; linear_velocity = v; angular_velocity = Vector3.ZERO; local_velocity = v * global_basis; previous_global_position = global_position - v / Engine.physics_ticks_per_second
	for w in tk: w.spin = -local_velocity.z / 0.31; w.previous_global_position = w.global_position - v / Engine.physics_ticks_per_second; w.local_velocity = local_velocity; w.force_vector = Vector2.ZERO
	if v.length() > 2.0 and local_velocity.z < 0.0: # hıza uygun vites
		current_gear = 1; is_shifting = false
		while current_gear < gear_ratios.size() and v.length() / 0.31 * gear_ratios[current_gear - 1] * final_drive * ANGULAR_VELOCITY_TO_RPM > max_rpm * 0.8: current_gear += 1
		motor_rpm = clampf(v.length() / 0.31 * gear_ratios[current_gear - 1] * final_drive * ANGULAR_VELOCITY_TO_RPM, idle_rpm, max_rpm); need_clutch = false
func dur() -> void: _canli = 0
func sur(gaz: float, fren: float, yon: float, el: bool, kay: bool, tutus: float) -> void:
	_canli = 30; steering_input = yon; _tut = tutus; handbrake_input = 1.0 if el or (kay and speed > 4.0) else 0.0
	var geri := current_gear == -1 or (is_shifting and requested_gear == -1)
	throttle_input = fren if geri else gaz; brake_input = gaz if geri else fren
	if el and fren > 0.0 and speed < 1.0: throttle_input = 0.0; brake_input = 0.7 # el freninde geri vitese geçme
func ara() -> Transform3D: return _once.interpolate_with(_son, Engine.get_physics_interpolation_fraction())
func _physics_process(dt: float) -> void:
	_canli -= 1
	if _canli < 0:
		if not freeze: freeze = true; hizlan(Vector3.ZERO)
		return
	if freeze: freeze = false; hizlan(_ver)
	for w in tk:
		if w.surface_type != "": w.current_cof = coefficient_of_friction[w.surface_type] * _tut
	_once = _son; _son = global_transform; super(dt)
	var h := linear_velocity; var f := (h - _hv).length(); _hv = h
	if f > 0.35 and get_contact_count() > 0: darbe = maxf(darbe, f)
var _hv := Vector3.ZERO
