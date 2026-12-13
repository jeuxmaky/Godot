extends CharacterBody3D
class_name BRHExplorationVehicle

@export var max_speed := 29.0
@export var reverse_speed := 10.0
var driver: BRHPlayerController
var driving := false
var speed := 0.0
var vehicle_camera: Camera3D
var wheels: Array[MeshInstance3D] = []
var speed_label: Label

func _ready() -> void:
    var collision := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = Vector3(2.0, 1.35, 4.2)
    collision.shape = shape
    collision.position.y = 0.68
    add_child(collision)
    _build_visual()
    var pivot := Node3D.new()
    pivot.position = Vector3(0, 2.8, 0.4)
    add_child(pivot)
    var arm := SpringArm3D.new()
    arm.spring_length = 8.0
    arm.rotation.x = deg_to_rad(-12.0)
    pivot.add_child(arm)
    vehicle_camera = Camera3D.new()
    vehicle_camera.fov = 78.0
    arm.add_child(vehicle_camera)
    var hud := CanvasLayer.new()
    hud.layer = 12
    add_child(hud)
    speed_label = Label.new()
    speed_label.anchor_left = 1.0
    speed_label.anchor_right = 1.0
    speed_label.anchor_top = 1.0
    speed_label.anchor_bottom = 1.0
    speed_label.offset_left = -250.0
    speed_label.offset_right = -24.0
    speed_label.offset_top = -112.0
    speed_label.offset_bottom = -32.0
    speed_label.add_theme_font_size_override("font_size", 24)
    speed_label.add_theme_color_override("font_color", Color("#f4efe2"))
    speed_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
    speed_label.visible = false
    hud.add_child(speed_label)

func _mat(color: Color, metallic := 0.0) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.metallic = metallic
    material.roughness = 0.7
    return material

func _box(parent: Node3D, size: Vector3, pos: Vector3, material: Material) -> void:
    var node := MeshInstance3D.new()
    var mesh := BoxMesh.new()
    mesh.size = size
    node.mesh = mesh
    node.position = pos
    node.material_override = material
    parent.add_child(node)

func _build_visual() -> void:
    var model := Node3D.new()
    add_child(model)
    var paint := _mat(Color("#d94a35"), 0.25)
    var dark := _mat(Color("#20272b"), 0.12)
    var glass := _mat(Color("#31565a"), 0.25)
    var yellow := _mat(Color("#e8c45c"), 0.2)
    _box(model, Vector3(2, 0.62, 4), Vector3(0, 0.82, 0), paint)
    _box(model, Vector3(1.78, 0.78, 1.85), Vector3(0, 1.48, -0.25), paint)
    _box(model, Vector3(1.56, 0.48, 1.72), Vector3(0, 1.53, -0.25), glass)
    _box(model, Vector3(1.82, 0.12, 1.95), Vector3(0, 1.93, -0.25), dark)
    _box(model, Vector3(2.02, 0.16, 0.28), Vector3(0, 0.58, -1.95), yellow)
    for side in [-1.0, 1.0]:
        for z in [-1.35, 1.35]:
            var wheel := MeshInstance3D.new()
            var cylinder := CylinderMesh.new()
            cylinder.top_radius = 0.48
            cylinder.bottom_radius = 0.48
            cylinder.height = 0.30
            wheel.mesh = cylinder
            wheel.position = Vector3(side * 1.02, 0.48, z)
            wheel.rotation.z = PI * 0.5
            wheel.material_override = dark
            model.add_child(wheel)
            wheels.append(wheel)
        _box(model, Vector3(0.12, 0.22, 0.12), Vector3(side * 0.68, 0.9, -2.02), yellow)

func set_player(value: BRHPlayerController) -> void:
    driver = value

func interact(player: BRHPlayerController) -> void:
    if not is_instance_valid(player):
        return
    if not driving:
        if global_position.distance_to(player.global_position) > 7.0:
            return
        driver = player
        player.visible = false
        player.set_physics_process(false)
        player.set_process_unhandled_input(false)
        player.collision_layer = 0
        player.collision_mask = 0
        player.camera.current = false
        vehicle_camera.current = true
        driving = true
    else:
        driving = false
        speed = 0.0
        velocity = Vector3.ZERO
        vehicle_camera.current = false
        driver.visible = true
        driver.set_physics_process(true)
        driver.set_process_unhandled_input(true)
        driver.collision_layer = 1
        driver.collision_mask = 1
        driver.global_position = global_position + global_basis.x * 2.2 + Vector3.UP * 0.8
        driver.velocity = Vector3.ZERO
        driver.camera.current = true

func _process(_delta: float) -> void:
    if is_instance_valid(speed_label):
        speed_label.visible = driving
        if driving:
            speed_label.text = "KM/H %03d\\nH : SORTIR" % roundi(absf(speed) * 3.6)

func _physics_process(delta: float) -> void:
    if not driving:
        if not is_on_floor():
            velocity.y -= 22.0 * delta
        move_and_slide()
        return
    var throttle := Input.get_action_strength("move_forward") - Input.get_action_strength("move_back")
    var steer := Input.get_action_strength("move_right") - Input.get_action_strength("move_left")
    var target := max_speed if throttle > 0.0 else -reverse_speed
    if absf(throttle) < 0.05:
        target = 0.0
    speed = move_toward(speed, target, (16.0 if throttle != 0.0 else 24.0) * delta)
    if absf(speed) > 0.4:
        rotation.y -= steer * 1.55 * delta * signf(speed) * clampf(absf(speed) / 8.0, 0.25, 1.0)
    var forward := -global_basis.z
    velocity.x = forward.x * speed
    velocity.z = forward.z * speed
    velocity.y = -0.5 if is_on_floor() else velocity.y - 22.0 * delta
    move_and_slide()
    global_position.x = clampf(global_position.x, 4.0, 2996.0)
    global_position.z = clampf(global_position.z, -2996.0, -4.0)
    for wheel in wheels:
        wheel.rotate_x(speed * delta / 0.48)
