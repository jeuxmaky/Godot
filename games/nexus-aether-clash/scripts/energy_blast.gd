extends Area3D

var direction: Vector3 = Vector3.FORWARD
var source: Node3D
var damage: float = 34.0
var speed: float = 19.0
var lifetime: float = 2.8

func _ready() -> void:
    add_to_group("projectiles")
    collision_layer = 0
    collision_mask = 2
    monitoring = true

    var shape_node := CollisionShape3D.new()
    var sphere_shape := SphereShape3D.new()
    sphere_shape.radius = 0.42
    shape_node.shape = sphere_shape
    add_child(shape_node)

    var orb := MeshInstance3D.new()
    var orb_mesh := SphereMesh.new()
    orb_mesh.radius = 0.34
    orb_mesh.height = 0.68
    orb.mesh = orb_mesh
    var orb_material := StandardMaterial3D.new()
    orb_material.albedo_color = Color("#b7eaff")
    orb_material.emission_enabled = true
    orb_material.emission = Color("#58baff")
    orb_material.emission_energy_multiplier = 3.0
    orb_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    orb.material_override = orb_material
    add_child(orb)

    body_entered.connect(_on_body_entered)

func launch(origin: Vector3, travel_direction: Vector3, owner: Node3D) -> void:
    global_position = origin
    direction = travel_direction.normalized()
    source = owner

func _physics_process(delta: float) -> void:
    global_position += direction * speed * delta
    rotate_y(delta * 5.0)
    lifetime -= delta
    if lifetime <= 0.0:
        queue_free()

func _on_body_entered(body: Node3D) -> void:
    if body == source:
        return
    if body.is_in_group("enemies"):
        body.call("take_damage", damage, direction * 5.5)
        queue_free()
