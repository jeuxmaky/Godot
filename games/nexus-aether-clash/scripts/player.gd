extends "res://scripts/fighter.gd"

const ENERGY_BLAST := preload("res://scripts/energy_blast.gd")

@export var move_speed: float = 7.2
@export var dash_speed: float = 18.0

var mobile_move: Vector2 = Vector2.ZERO
var camera_pivot: Node3D
var spring_arm: SpringArm3D
var camera: Camera3D
var _dash_time: float = 0.0
var _dash_direction: Vector3 = Vector3.ZERO
var _melee_cooldown: float = 0.0
var _power_cooldown: float = 0.0
var _dash_cooldown: float = 0.0
var _ultimate_cooldown: float = 0.0

func _ready() -> void:
    add_to_group("player")
    collision_layer = 1
    collision_mask = 1
    super._ready()
    _create_camera()

func _create_camera() -> void:
    camera_pivot = Node3D.new()
    camera_pivot.name = "CameraPivot"
    camera_pivot.position = Vector3(0, 1.35, 0)
    add_child(camera_pivot)

    spring_arm = SpringArm3D.new()
    spring_arm.spring_length = 5.7
    spring_arm.margin = 0.18
    spring_arm.collision_mask = 1
    spring_arm.rotation.x = deg_to_rad(-8.0)
    camera_pivot.add_child(spring_arm)

    camera = Camera3D.new()
    camera.current = true
    camera.fov = 72.0
    spring_arm.add_child(camera)

func _physics_process(delta: float) -> void:
    if is_defeated:
        return
    _melee_cooldown = maxf(0.0, _melee_cooldown - delta)
    _power_cooldown = maxf(0.0, _power_cooldown - delta)
    _dash_cooldown = maxf(0.0, _dash_cooldown - delta)
    _ultimate_cooldown = maxf(0.0, _ultimate_cooldown - delta)
    _dash_time = maxf(0.0, _dash_time - delta)

    var axis := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
    if mobile_move.length() > 0.08:
        axis = mobile_move

    var cam_forward := -camera_pivot.global_basis.z
    cam_forward.y = 0.0
    cam_forward = cam_forward.normalized()
    var cam_right := camera_pivot.global_basis.x
    cam_right.y = 0.0
    cam_right = cam_right.normalized()
    var direction := (cam_right * axis.x + cam_forward * -axis.y).normalized()

    if _dash_time > 0.0:
        velocity.x = _dash_direction.x * dash_speed
        velocity.z = _dash_direction.z * dash_speed
    else:
        velocity.x = move_toward(velocity.x, direction.x * move_speed, 28.0 * delta)
        velocity.z = move_toward(velocity.z, direction.z * move_speed, 28.0 * delta)

    if direction.length() > 0.12 and _dash_time <= 0.0:
        var target_yaw := atan2(-direction.x, -direction.z)
        rotation.y = lerp_angle(rotation.y, target_yaw, 12.0 * delta)

    if not is_on_floor():
        velocity.y -= float(ProjectSettings.get_setting("physics/3d/default_gravity")) * delta
    else:
        velocity.y = 0.0
    move_and_slide()

    if Input.is_action_just_pressed("attack"):
        attack()
    if Input.is_action_just_pressed("power"):
        cast_power()
    if Input.is_action_just_pressed("dash"):
        dash()
    if Input.is_action_just_pressed("ultimate"):
        ultimate()

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
        _rotate_camera(event.relative)
    elif event is InputEventScreenDrag:
        var screen_width := get_viewport().get_visible_rect().size.x
        if event.position.x > screen_width * 0.34:
            _rotate_camera(event.relative)

func _rotate_camera(relative: Vector2) -> void:
    if camera_pivot == null:
        return
    camera_pivot.rotation.y -= relative.x * 0.004
    spring_arm.rotation.x = clampf(spring_arm.rotation.x - relative.y * 0.003, deg_to_rad(-24.0), deg_to_rad(12.0))

func attack() -> void:
    if is_defeated or _melee_cooldown > 0.0:
        return
    _melee_cooldown = 0.52
    play_punch()
    var forward := -global_basis.z
    for rival in get_tree().get_nodes_in_group("enemies"):
        if not is_instance_valid(rival) or bool(rival.get("is_defeated")):
            continue
        var offset: Vector3 = rival.global_position - global_position
        offset.y = 0.0
        var distance := offset.length()
        if distance <= 2.35 and distance > 0.05:
            var facing := forward.dot(offset.normalized())
            if facing > -0.05:
                rival.call("take_damage", 26.0, offset.normalized() * 4.2)

func cast_power() -> void:
    if is_defeated or _power_cooldown > 0.0:
        return
    _power_cooldown = 1.05
    play_cast()
    var blast := Area3D.new()
    blast.set_script(ENERGY_BLAST)
    var scene_root: Node = get_tree().current_scene
    if scene_root == null:
        scene_root = get_parent()
    scene_root.add_child(blast)
    var direction := -global_basis.z
    blast.call("launch", global_position + Vector3.UP * 1.25 + direction * 0.9, direction, self)

func dash() -> void:
    if is_defeated or _dash_cooldown > 0.0:
        return
    _dash_cooldown = 1.25
    _dash_time = 0.22
    var axis := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
    if mobile_move.length() > 0.08:
        axis = mobile_move
    var forward := -camera_pivot.global_basis.z
    forward.y = 0.0
    var right := camera_pivot.global_basis.x
    right.y = 0.0
    var direction := (right * axis.x + forward * -axis.y).normalized()
    _dash_direction = direction if direction.length() > 0.1 else -global_basis.z

func ultimate() -> void:
    if is_defeated or _ultimate_cooldown > 0.0:
        return
    _ultimate_cooldown = 10.0
    _create_shockwave()
    for rival in get_tree().get_nodes_in_group("enemies"):
        if not is_instance_valid(rival) or bool(rival.get("is_defeated")):
            continue
        var offset: Vector3 = rival.global_position - global_position
        offset.y = 0.0
        if offset.length() <= 7.0:
            rival.call("take_damage", 62.0, offset.normalized() * 7.5)

func _create_shockwave() -> void:
    var effect := MeshInstance3D.new()
    var torus := TorusMesh.new()
    torus.inner_radius = 2.8
    torus.outer_radius = 3.2
    effect.mesh = torus
    effect.position = global_position + Vector3.UP * 0.12
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color("#c28cff")
    mat.emission_enabled = true
    mat.emission = Color("#9b55ff")
    mat.emission_energy_multiplier = 2.7
    mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    effect.material_override = mat
    var scene_root: Node = get_tree().current_scene
    if scene_root == null:
        scene_root = get_parent()
    scene_root.add_child(effect)
    var tween := create_tween()
    tween.tween_property(effect, "scale", Vector3(2.3, 1.0, 2.3), 0.42)
    tween.parallel().tween_property(mat, "albedo_color:a", 0.0, 0.42)
    tween.tween_callback(effect.queue_free)

func get_cooldown_state() -> Dictionary:
    return {
        "power": _power_cooldown <= 0.0,
        "dash": _dash_cooldown <= 0.0,
        "ultimate": _ultimate_cooldown <= 0.0
    }
