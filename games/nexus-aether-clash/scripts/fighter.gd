extends CharacterBody3D

signal health_changed(current: float, maximum: float)
signal defeated(fighter: Node)

@export var fighter_name: String = "Fighter"
@export var max_health: float = 120.0
@export var body_color: Color = Color("#222344")
@export var accent_color: Color = Color("#a56cff")
@export var hair_color: Color = Color("#e9e5ff")

var health: float = 120.0
var is_defeated: bool = false
var visual_root: Node3D
var left_arm_pivot: Node3D
var right_arm_pivot: Node3D
var _collision_shape: CollisionShape3D

func _ready() -> void:
    health = max_health
    _ensure_collision()
    _build_character()
    health_changed.emit(health, max_health)

func _ensure_collision() -> void:
    _collision_shape = CollisionShape3D.new()
    var capsule := CapsuleShape3D.new()
    capsule.radius = 0.36
    capsule.height = 1.86
    _collision_shape.shape = capsule
    _collision_shape.position.y = 0.93
    add_child(_collision_shape)

func _build_character() -> void:
    visual_root = Node3D.new()
    visual_root.name = "VisualRoot"
    add_child(visual_root)

    var body_mat := _material(body_color, 0.12)
    var accent_mat := _material(accent_color, 0.42)
    var hair_mat := _material(hair_color, 0.08)
    var dark_mat := _material(Color("#111323"), 0.0)
    var skin_mat := _material(Color("#dcae9b"), 0.0)

    var torso := CapsuleMesh.new()
    torso.radius = 0.34
    torso.height = 1.18
    _mesh_part(visual_root, "Torso", torso, Vector3(0, 1.17, 0), body_mat)

    var chest := BoxMesh.new()
    chest.size = Vector3(0.48, 0.34, 0.16)
    _mesh_part(visual_root, "ChestEmblem", chest, Vector3(0, 1.34, -0.27), accent_mat)

    var belt := BoxMesh.new()
    belt.size = Vector3(0.56, 0.13, 0.4)
    _mesh_part(visual_root, "WaistGuard", belt, Vector3(0, 0.77, 0), dark_mat)

    var head := SphereMesh.new()
    head.radius = 0.285
    head.height = 0.57
    _mesh_part(visual_root, "Head", head, Vector3(0, 2.03, 0), skin_mat)

    var hair := SphereMesh.new()
    hair.radius = 0.31
    hair.height = 0.48
    _mesh_part(visual_root, "HairCap", hair, Vector3(0, 2.24, 0.015), hair_mat, Vector3(1.05, 0.62, 1.0))

    for i in range(3):
        var spike := CylinderMesh.new()
        spike.bottom_radius = 0.17
        spike.top_radius = 0.015
        spike.height = 0.48 + (0.07 if i == 1 else 0.0)
        var x_offset := (i - 1) * 0.18
        _mesh_part(visual_root, "HairSpikes_%d" % i, spike, Vector3(x_offset, 2.48, 0.03), hair_mat, Vector3(0.8, 1.0, 0.8))

    left_arm_pivot = _make_arm(-1.0, body_mat, accent_mat)
    right_arm_pivot = _make_arm(1.0, body_mat, accent_mat)
    _make_leg(-1.0, body_mat, dark_mat)
    _make_leg(1.0, body_mat, dark_mat)

    var shoulder_ring := TorusMesh.new()
    shoulder_ring.inner_radius = 0.34
    shoulder_ring.outer_radius = 0.39
    var ring := _mesh_part(visual_root, "ShoulderAura", shoulder_ring, Vector3(0, 1.64, 0), accent_mat)
    ring.rotation.x = deg_to_rad(90)
    ring.scale = Vector3(1.0, 0.7, 1.0)

func _make_arm(side: float, main_mat: StandardMaterial3D, accent_mat: StandardMaterial3D) -> Node3D:
    var pivot := Node3D.new()
    pivot.position = Vector3(side * 0.47, 1.48, 0)
    visual_root.add_child(pivot)
    var arm := CapsuleMesh.new()
    arm.radius = 0.145
    arm.height = 0.83
    _mesh_part(pivot, "Arm", arm, Vector3(0, -0.37, 0), main_mat)
    var glove := SphereMesh.new()
    glove.radius = 0.18
    glove.height = 0.36
    _mesh_part(pivot, "Glove", glove, Vector3(0, -0.72, -0.015), accent_mat)
    return pivot

func _make_leg(side: float, main_mat: StandardMaterial3D, dark_mat: StandardMaterial3D) -> void:
    var pivot := Node3D.new()
    pivot.position = Vector3(side * 0.19, 0.67, 0)
    visual_root.add_child(pivot)
    var leg := CapsuleMesh.new()
    leg.radius = 0.17
    leg.height = 0.72
    _mesh_part(pivot, "Leg", leg, Vector3(0, -0.34, 0), main_mat)
    var boot := BoxMesh.new()
    boot.size = Vector3(0.31, 0.16, 0.43)
    _mesh_part(pivot, "Boot", boot, Vector3(0, -0.68, -0.08), dark_mat)

func _mesh_part(parent: Node3D, part_name: String, mesh: Mesh, part_position: Vector3, material: Material, part_scale: Vector3 = Vector3.ONE) -> MeshInstance3D:
    var instance := MeshInstance3D.new()
    instance.name = part_name
    instance.mesh = mesh
    instance.position = part_position
    instance.scale = part_scale
    instance.material_override = material
    parent.add_child(instance)
    return instance

func _material(color: Color, emission_energy: float) -> StandardMaterial3D:
    var mat := StandardMaterial3D.new()
    mat.albedo_color = color
    mat.metallic = 0.18
    mat.roughness = 0.48
    if emission_energy > 0.0:
        mat.emission_enabled = true
        mat.emission = color
        mat.emission_energy_multiplier = emission_energy
    return mat

func take_damage(amount: float, impulse: Vector3 = Vector3.ZERO) -> void:
    if is_defeated:
        return
    health = maxf(0.0, health - amount)
    velocity += impulse
    health_changed.emit(health, max_health)
    if health <= 0.0:
        _fall()

func _fall() -> void:
    is_defeated = true
    velocity = Vector3.ZERO
    if _collision_shape != null:
        _collision_shape.set_deferred("disabled", true)
    defeated.emit(self)
    if not is_in_group("player"):
        get_tree().create_timer(0.9).timeout.connect(queue_free)

func play_punch() -> void:
    if right_arm_pivot == null:
        return
    var swing := create_tween()
    swing.tween_property(right_arm_pivot, "rotation:x", -1.45, 0.09)
    swing.tween_property(right_arm_pivot, "rotation:x", 0.0, 0.2)

func play_cast() -> void:
    if left_arm_pivot == null or right_arm_pivot == null:
        return
    var cast_tween := create_tween()
    cast_tween.set_parallel(true)
    cast_tween.tween_property(left_arm_pivot, "rotation:x", -0.9, 0.13)
    cast_tween.tween_property(right_arm_pivot, "rotation:x", -0.9, 0.13)
    cast_tween.chain().tween_property(left_arm_pivot, "rotation:x", 0.0, 0.2)
    cast_tween.parallel().tween_property(right_arm_pivot, "rotation:x", 0.0, 0.2)
