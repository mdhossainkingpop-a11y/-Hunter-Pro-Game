extends CharacterBody3D

var walk_speed := 6.0
var run_speed := 9.5
var acceleration := 26.0
var gravity := 22.0
var jump_velocity := 8.0
var camera: Camera3D
var vehicles: Array[Node3D] = []
var interactables: Array[Node3D] = []
var current_vehicle: Node3D
var in_vehicle := false
var yaw := 0.0
var camera_pitch := 0.34
var body_visual: Node3D
var left_arm: MeshInstance3D
var right_arm: MeshInstance3D
var left_leg: MeshInstance3D
var right_leg: MeshInstance3D
var walk_phase := 0.0

func _ready() -> void:
    floor_snap_length = 0.35
    floor_max_angle = deg_to_rad(48.0)

    # Lightweight articulated humanoid assembled from primitive meshes so the
    # project remains self-contained and Android-friendly.
    body_visual = Node3D.new()
    body_visual.name = "HumanoidVisual"
    add_child(body_visual)
    _make_capsule_part("Torso", Vector3(0, 1.12, 0), 0.34, 0.82, Color(0.055, 0.19, 0.34), body_visual)
    _make_sphere_part("Head", Vector3(0, 1.83, 0), Vector3(0.25, 0.29, 0.24), Color(0.76, 0.55, 0.39), body_visual)
    _make_sphere_part("Hair", Vector3(0, 2.04, 0.025), Vector3(0.255, 0.12, 0.25), Color(0.075, 0.045, 0.025), body_visual)
    _make_box_part("LeftEye", Vector3(-0.09, 1.87, -0.225), Vector3(0.045, 0.055, 0.025), Color(0.025, 0.02, 0.018), body_visual)
    _make_box_part("RightEye", Vector3(0.09, 1.87, -0.225), Vector3(0.045, 0.055, 0.025), Color(0.025, 0.02, 0.018), body_visual)
    left_arm = _make_capsule_part("LeftArm", Vector3(-0.43, 1.15, 0), 0.115, 0.66, Color(0.07, 0.23, 0.39), body_visual)
    right_arm = _make_capsule_part("RightArm", Vector3(0.43, 1.15, 0), 0.115, 0.66, Color(0.07, 0.23, 0.39), body_visual)
    left_leg = _make_capsule_part("LeftLeg", Vector3(-0.17, 0.48, 0), 0.15, 0.78, Color(0.075, 0.09, 0.13), body_visual)
    right_leg = _make_capsule_part("RightLeg", Vector3(0.17, 0.48, 0), 0.15, 0.78, Color(0.075, 0.09, 0.13), body_visual)
    _make_box_part("LeftShoe", Vector3(-0.17, 0.09, -0.07), Vector3(0.28, 0.16, 0.42), Color(0.035, 0.04, 0.05), body_visual)
    _make_box_part("RightShoe", Vector3(0.17, 0.09, -0.07), Vector3(0.28, 0.16, 0.42), Color(0.035, 0.04, 0.05), body_visual)

    var cs := CollisionShape3D.new()
    var shape := CapsuleShape3D.new()
    shape.radius = 0.4
    shape.height = 1.8
    cs.shape = shape
    cs.position.y = 0.9
    add_child(cs)

    camera = Camera3D.new()
    camera.name = "ThirdPersonCamera"
    camera.current = true
    camera.fov = 70.0
    add_child(camera)
    camera.position = Vector3(0, 4.5, 9.0)

func _make_capsule_part(part_name: String, pos: Vector3, radius: float, height: float, color: Color, parent: Node3D) -> MeshInstance3D:
    var mesh_instance := MeshInstance3D.new()
    mesh_instance.name = part_name
    var mesh := CapsuleMesh.new()
    mesh.radius = radius
    mesh.height = height
    mesh_instance.mesh = mesh
    mesh_instance.position = pos
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.roughness = 0.78
    mesh_instance.material_override = material
    parent.add_child(mesh_instance)
    return mesh_instance

func _make_sphere_part(part_name: String, pos: Vector3, scale_value: Vector3, color: Color, parent: Node3D) -> MeshInstance3D:
    var mesh_instance := MeshInstance3D.new()
    mesh_instance.name = part_name
    var mesh := SphereMesh.new()
    mesh.radius = 0.5
    mesh.height = 1.0
    mesh_instance.mesh = mesh
    mesh_instance.position = pos
    mesh_instance.scale = scale_value * 2.0
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.roughness = 0.85
    mesh_instance.material_override = material
    parent.add_child(mesh_instance)
    return mesh_instance

func _make_box_part(part_name: String, pos: Vector3, size: Vector3, color: Color, parent: Node3D) -> MeshInstance3D:
    var mesh_instance := MeshInstance3D.new()
    mesh_instance.name = part_name
    var mesh := BoxMesh.new()
    mesh.size = size
    mesh_instance.mesh = mesh
    mesh_instance.position = pos
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    mesh_instance.material_override = material
    parent.add_child(mesh_instance)
    return mesh_instance

func _unhandled_input(event: InputEvent) -> void:
    # Drag in the upper gameplay area to orbit the third-person camera.
    if event is InputEventScreenDrag:
        if event.position.y < get_viewport_rect().size.y * 0.58:
            yaw -= event.relative.x * 0.0045
            camera_pitch = clamp(camera_pitch - event.relative.y * 0.003, 0.12, 0.72)
    elif event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
        yaw -= event.relative.x * 0.004
        camera_pitch = clamp(camera_pitch - event.relative.y * 0.003, 0.12, 0.72)

func rotate_camera() -> void:
    yaw += PI * 0.5

func setup_vehicles(car: Node3D, plane: Node3D, ship: Node3D) -> void:
    vehicles = [car, plane, ship]

func setup_interactables(items: Array[Node3D]) -> void:
    interactables = items

func _physics_process(delta: float) -> void:
    var ui = get_node_or_null("/root/Main/MobileUI")
    if in_vehicle and is_instance_valid(current_vehicle):
        global_position = current_vehicle.global_position + Vector3.UP * 1.5
        velocity = Vector3.ZERO
        _follow_camera(delta, true)
        return

    var input_vector := Vector2(
        float(Input.is_action_pressed("move_right")) - float(Input.is_action_pressed("move_left")),
        float(Input.is_action_pressed("move_forward")) - float(Input.is_action_pressed("move_back"))
    )
    if ui:
        input_vector += ui.get_move_vector()
    input_vector = input_vector.limit_length()

    var forward := Vector3(-sin(yaw), 0.0, -cos(yaw))
    var right := Vector3(-forward.z, 0.0, forward.x)
    var direction := (right * input_vector.x + forward * input_vector.y).normalized()
    var sprinting := Input.is_action_pressed("sprint")
    if ui:
        sprinting = sprinting or ui.is_sprinting()
    var target_speed := run_speed if sprinting else walk_speed
    var horizontal_speed := Vector2(velocity.x, velocity.z).length()
    if body_visual:
        if horizontal_speed > 0.35 and is_on_floor():
            walk_phase += delta * (9.0 if sprinting else 6.5)
            body_visual.position.y = abs(sin(walk_phase)) * 0.055
            body_visual.rotation.z = sin(walk_phase * 0.5) * 0.035
            var swing := sin(walk_phase) * 0.42
            left_arm.rotation.x = swing
            right_arm.rotation.x = -swing
            left_leg.rotation.x = -swing
            right_leg.rotation.x = swing
        else:
            body_visual.position.y = move_toward(body_visual.position.y, 0.0, delta * 0.3)
            body_visual.rotation.z = move_toward(body_visual.rotation.z, 0.0, delta * 0.2)
            for limb in [left_arm, right_arm, left_leg, right_leg]:
                limb.rotation.x = move_toward(limb.rotation.x, 0.0, delta * 2.0)

    if direction.length() > 0.05:
        velocity.x = move_toward(velocity.x, direction.x * target_speed, acceleration * delta)
        velocity.z = move_toward(velocity.z, direction.z * target_speed, acceleration * delta)
        rotation.y = atan2(-direction.x, -direction.z)
    else:
        velocity.x = move_toward(velocity.x, 0.0, acceleration * delta)
        velocity.z = move_toward(velocity.z, 0.0, acceleration * delta)

    var jump_requested := Input.is_action_just_pressed("jump")
    if ui:
        jump_requested = jump_requested or ui.consume_jump()
    if not is_on_floor():
        velocity.y -= gravity * delta
    else:
        if velocity.y < 0.0:
            velocity.y = -0.1
        if jump_requested:
            velocity.y = jump_velocity

    if Input.is_action_just_pressed("interact"):
        try_interact()

    move_and_slide()
    _follow_camera(delta, false)

func _follow_camera(delta: float, driving: bool) -> void:
    var target := global_position + Vector3(0.0, 1.25, 0.0)
    var distance := 10.0 if not driving else 13.0
    var horizontal_distance := distance * cos(camera_pitch)
    var desired := target + Vector3(sin(yaw) * horizontal_distance, 1.2 + distance * sin(camera_pitch), cos(yaw) * horizontal_distance)

    # Raycast from the player focus to the desired camera position so walls and cliffs
    # move the camera forward instead of allowing it to clip through the world.
    var query := PhysicsRayQueryParameters3D.create(target, desired)
    query.exclude = [get_rid()]
    query.collision_mask = 1
    var hit := get_world_3d().direct_space_state.intersect_ray(query)
    if not hit.is_empty():
        var away_from_wall: Vector3 = (target - hit.position).normalized()
        desired = hit.position + away_from_wall * 0.35

    camera.global_position = camera.global_position.lerp(desired, min(1.0, delta * 8.0))
    camera.look_at(target, Vector3.UP)

func try_interact() -> void:
    if in_vehicle:
        toggle_vehicle()
        return

    var nearest: Node3D
    var nearest_distance := 3.6
    for item in interactables:
        if not is_instance_valid(item):
            continue
        var distance := global_position.distance_to(item.global_position)
        if distance < nearest_distance:
            nearest_distance = distance
            nearest = item

    if nearest:
        var message := "Interaction complete"
        if nearest.has_method("interact"):
            message = str(nearest.call("interact", self))
        if nearest.is_queued_for_deletion():
            interactables.erase(nearest)
        var ui = get_node_or_null("/root/Main/MobileUI")
        if ui:
            ui.set_status(message)
        return

    toggle_vehicle()

func toggle_vehicle() -> void:
    if in_vehicle:
        if is_instance_valid(current_vehicle):
            current_vehicle.call("set_control", false)
            var old_vehicle := current_vehicle
            current_vehicle = null
            in_vehicle = false
            visible = true
            global_position = old_vehicle.global_position + old_vehicle.global_basis.x * 3.2 + Vector3.UP * 1.1
            velocity = Vector3.ZERO
            # Explicitly restore the on-foot camera after a vehicle camera is disabled.
            camera.current = true
        return

    var nearest: Node3D
    var best_distance := 9999.0
    for vehicle in vehicles:
        if not is_instance_valid(vehicle):
            continue
        var distance := global_position.distance_to(vehicle.global_position)
        if distance < best_distance:
            best_distance = distance
            nearest = vehicle
    if nearest and best_distance < 8.0:
        current_vehicle = nearest
        in_vehicle = true
        visible = false
        camera.current = false
        current_vehicle.call("set_control", true)
