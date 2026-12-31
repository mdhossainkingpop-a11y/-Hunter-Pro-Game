extends Area3D
class_name GuidedMissile

var target: Node3D
var speed := 42.0
var lifetime := 8.0
var damage := 60.0
var inherited_velocity := Vector3.ZERO
var exploded := false

func _ready() -> void:
    collision_layer = 2
    collision_mask = 1
    monitoring = true
    var body := MeshInstance3D.new()
    var mesh := BoxMesh.new()
    mesh.size = Vector3(0.22, 0.22, 1.5)
    body.mesh = mesh
    var material := StandardMaterial3D.new()
    material.albedo_color = Color(0.82, 0.84, 0.87)
    material.metallic = 0.65
    body.material_override = material
    add_child(body)
    var collision := CollisionShape3D.new()
    var shape := SphereShape3D.new()
    shape.radius = 1.0
    collision.shape = shape
    add_child(collision)
    body_entered.connect(_on_body_entered)

func launch(start: Vector3, initial_velocity: Vector3, target_node: Node3D) -> void:
    global_position = start
    inherited_velocity = initial_velocity * 0.25
    target = target_node
    look_at(global_position + Vector3.FORWARD, Vector3.UP)

func _physics_process(delta: float) -> void:
    lifetime -= delta
    if lifetime <= 0.0 or not is_instance_valid(target):
        queue_free()
        return
    var direction := (target.global_position - global_position).normalized()
    var forward := -global_basis.z
    var blended := forward.lerp(direction, clamp(delta * 2.8, 0.0, 1.0)).normalized()
    look_at(global_position + blended, Vector3.UP)
    global_position += blended * speed * delta + inherited_velocity * delta

func _on_body_entered(body: Node3D) -> void:
    if exploded:
        return
    if body == target and body.has_method("take_damage"):
        exploded = true
        body.take_damage(damage)
        queue_free()
