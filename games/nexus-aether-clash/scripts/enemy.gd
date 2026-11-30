extends "res://scripts/fighter.gd"

@export var move_speed: float = 4.3
var player_target: CharacterBody3D
var _attack_cooldown: float = 0.0

func _ready() -> void:
    add_to_group("enemies")
    collision_layer = 2
    collision_mask = 1
    super._ready()

func _physics_process(delta: float) -> void:
    if is_defeated or not is_instance_valid(player_target) or bool(player_target.get("is_defeated")):
        velocity.x = move_toward(velocity.x, 0.0, 12.0 * delta)
        velocity.z = move_toward(velocity.z, 0.0, 12.0 * delta)
        return

    _attack_cooldown = maxf(0.0, _attack_cooldown - delta)
    var offset: Vector3 = player_target.global_position - global_position
    offset.y = 0.0
    var distance := offset.length()
    var direction := offset.normalized() if distance > 0.05 else Vector3.ZERO

    if distance > 1.9:
        velocity.x = direction.x * move_speed
        velocity.z = direction.z * move_speed
        if direction.length() > 0.1:
            look_at(global_position + direction, Vector3.UP)
    else:
        velocity.x = move_toward(velocity.x, 0.0, 18.0 * delta)
        velocity.z = move_toward(velocity.z, 0.0, 18.0 * delta)
        if _attack_cooldown <= 0.0:
            _attack_cooldown = 1.35
            play_punch()
            player_target.call("take_damage", 9.0, -direction * 2.0)

    if not is_on_floor():
        velocity.y -= float(ProjectSettings.get_setting("physics/3d/default_gravity")) * delta
    else:
        velocity.y = 0.0
    move_and_slide()
