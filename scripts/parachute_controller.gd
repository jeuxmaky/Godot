extends Node3D
class_name BattleRoyaleParachuteController

## Contrôleur du parachute Battle Royale Haïti — Godot 4.8.

signal opened
signal closed
signal steering_changed(direction: Vector2)

@export_group("Déploiement")
@export_range(0.1, 5.0, 0.1) var opening_duration := 1.25
@export_range(0.1, 5.0, 0.1) var closing_duration := 0.65
@export var start_deployed := false

@export_group("Vol")
@export_range(0.0, 2.0, 0.05) var sway_strength := 0.42
@export_range(0.0, 1.0, 0.02) var wind_response := 0.22
@export_range(0.0, 1.0, 0.02) var steering_response := 0.55
@export_range(0.0, 5.0, 0.1) var descent_speed := 3.8
@export_range(0.0, 2.0, 0.05) var forward_glide_speed := 1.25

@onready var model: Node3D = $Model

var is_deployed := false
var steering_input := Vector2.ZERO
var wind_velocity := Vector3.ZERO
var _time := 0.0
var _deployment_tween: Tween
var _base_rotation := Vector3.ZERO
var _base_scale := Vector3.ONE
var _deployment_amount := 0.08

func _ready() -> void:
    _base_rotation = model.rotation
    _base_scale = model.scale
    if start_deployed:
        _deployment_amount = 1.0
        model.scale = _base_scale
        is_deployed = true
    else:
        _deployment_amount = 0.08
        model.scale = _base_scale * _deployment_amount
        is_deployed = false

func deploy() -> void:
    if is_deployed:
        return
    is_deployed = true
    _animate_deployment(1.0, opening_duration)
    opened.emit()

func fold() -> void:
    if not is_deployed:
        return
    is_deployed = false
    _animate_deployment(0.08, closing_duration)
    closed.emit()

func _animate_deployment(target_amount: float, duration: float) -> void:
    if _deployment_tween and _deployment_tween.is_running():
        _deployment_tween.kill()
    _deployment_tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
    _deployment_tween.tween_property(self, "_deployment_amount", target_amount, duration)

## Direction de joystick normalisée : x = gauche/droite, y = avant/arrière.
func steer(direction: Vector2) -> void:
    steering_input = direction.limit_length(1.0)
    steering_changed.emit(steering_input)

## Vecteur de vent en m/s dans l'espace monde.
func set_wind(velocity: Vector3) -> void:
    wind_velocity = velocity.limit_length(30.0)

## Vitesse indicative à intégrer au CharacterBody3D du joueur.
func get_glide_velocity() -> Vector3:
    var lateral := global_basis.x * steering_input.x * forward_glide_speed * steering_response
    var forward := -global_basis.z * (forward_glide_speed + maxf(0.0, -steering_input.y) * forward_glide_speed * 0.35)
    var drift := Vector3(wind_velocity.x, 0.0, wind_velocity.z) * wind_response
    return lateral + forward + drift + Vector3.DOWN * descent_speed

func _process(delta: float) -> void:
    if is_deployed:
        _time += delta
        var wind_roll := clampf(-wind_velocity.x * 0.018, -0.22, 0.22)
        var wind_pitch := clampf(wind_velocity.z * 0.012, -0.12, 0.12)
        var steer_roll := -steering_input.x * steering_response * 0.32
        var target_roll := wind_roll + steer_roll + sin(_time * 1.7) * sway_strength * 0.10
        var target_pitch := wind_pitch + steering_input.y * 0.12 + sin(_time * 1.1) * 0.035
        model.rotation = _base_rotation + Vector3(target_pitch, steering_input.x * 0.12, target_roll)
    var breathing := 1.0 + sin(_time * 2.4) * 0.012 if is_deployed else 1.0
    model.scale = _base_scale * Vector3(_deployment_amount, breathing * _deployment_amount, _deployment_amount)

func _unhandled_input(event: InputEvent) -> void:
    if event.is_action_pressed("parachute_deploy"):
        deploy()
    elif event.is_action_pressed("parachute_fold"):
        fold()
