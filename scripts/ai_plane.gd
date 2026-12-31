extends CharacterBody3D
class_name AIEnemyAircraft

signal destroyed

var patrol_center := Vector3.ZERO
var patrol_radius := 52.0
var patrol_height := 28.0
var patrol_speed := 19.0
var health := 100.0
var orbit_angle := 0.0
var destroyed_state := false
var visual_root: Node3D

func _ready() -> void:
    collision_layer = 1
    collision_mask = 1
    _build_aircraft()
    var collision := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = Vector3(8.0, 2.0, 7.0)
    collision.shape = shape
    add_child(collision)

func set_patrol_center(center: Vector3) -> void:
    patrol_center = center

func _build_aircraft() -> void:
    visual_root = Node3D.new()
    add_child(visual_root)
    _box(Vector3(0,0,0), Vector3(0.9,0.8,6.8), Color(0.34,0.39,0.44))
    _box(Vector3(0,0.05,0.25), Vector3(13.0,0.22,1.45), Color(0.27,0.32,0.37))
    _box(Vector3(0,0.15,2.7), Vector3(4.0,0.18,0.8), Color(0.29,0.34,0.39))
    _box(Vector3(0,1.0,2.65), Vector3(0.18,1.8,1.0), Color(0.62,0.12,0.08))
    _box(Vector3(0,0.48,-0.65), Vector3(0.8,0.48,1.3), Color(0.08,0.18,0.25))
    var canopy := _mat(Color(0.08,0.28,0.38), 0.45)
    _box_material(Vector3(0,0.58,-1.0), Vector3(0.62,0.42,1.1), canopy)

func _mat(color: Color, metallic: float) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.metallic = metallic
    material.roughness = 0.32
    return material

func _box(pos: Vector3, size: Vector3, color: Color) -> void:
    _box_material(pos, size, _mat(color, 0.25))

func _box_material(pos: Vector3, size: Vector3, material: Material) -> void:
    var mesh_instance := MeshInstance3D.new()
    var mesh := BoxMesh.new()
    mesh.size = size
    mesh_instance.mesh = mesh
    mesh_instance.position = pos
    mesh_instance.material_override = material
    visual_root.add_child(mesh_instance)

func take_damage(amount: float) -> void:
    if destroyed_state:
        return
    health -= amount
    if health <= 0.0:
        destroyed_state = true
        set_meta("destroyed", true)
        destroyed.emit()
        queue_free()

func _physics_process(delta: float) -> void:
    if destroyed_state:
        return
    orbit_angle += delta * patrol_speed / max(patrol_radius, 1.0)
    var desired := patrol_center + Vector3(cos(orbit_angle) * patrol_radius, sin(orbit_angle * 0.55) * 5.0, sin(orbit_angle) * patrol_radius)
    var direction := (desired - global_position).normalized()
    velocity = direction * patrol_speed
    if velocity.length() > 0.1:
        var look_target := global_position + velocity
        look_at(look_target, Vector3.UP)
        rotation.z = clamp(-direction.y * 0.22, -0.35, 0.35)
    move_and_slide()
