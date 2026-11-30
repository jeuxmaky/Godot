extends Node3D

const PLAYER_SCRIPT := preload("res://scripts/player.gd")
const ENEMY_SCRIPT := preload("res://scripts/enemy.gd")
const JOYSTICK_SCRIPT := preload("res://scripts/virtual_joystick.gd")

var player
var enemy
var wave: int = 1
var game_over: bool = false
var is_paused: bool = false

var player_health_bar: ProgressBar
var enemy_health_bar: ProgressBar
var objective_label: Label
var enemy_name_label: Label
var power_button: Button
var dash_button: Button
var ultimate_button: Button
var pause_button: Button
var end_overlay: ColorRect
var end_title: Label
var end_message: Label
var end_action_button: Button
var ui_layer: CanvasLayer

func _ready() -> void:
    _configure_input()
    _build_world()
    _spawn_player()
    _create_hud()
    _spawn_enemy()
    _update_player_health(player.get("health"), player.get("max_health"))

func _process(_delta: float) -> void:
    if player == null or not is_instance_valid(player) or game_over:
        return
    var cooldowns: Dictionary = player.call("get_cooldown_state")
    power_button.disabled = not cooldowns.get("power", true)
    dash_button.disabled = not cooldowns.get("dash", true)
    ultimate_button.disabled = not cooldowns.get("ultimate", true)
    power_button.modulate = Color(0.58, 0.58, 0.66, 1.0) if power_button.disabled else Color.WHITE
    dash_button.modulate = Color(0.58, 0.58, 0.66, 1.0) if dash_button.disabled else Color.WHITE
    ultimate_button.modulate = Color(0.58, 0.58, 0.66, 1.0) if ultimate_button.disabled else Color.WHITE

func _configure_input() -> void:
    _bind_key("move_forward", KEY_W)
    _bind_key("move_forward", KEY_UP)
    _bind_key("move_back", KEY_S)
    _bind_key("move_back", KEY_DOWN)
    _bind_key("move_left", KEY_A)
    _bind_key("move_left", KEY_LEFT)
    _bind_key("move_right", KEY_D)
    _bind_key("move_right", KEY_RIGHT)
    _bind_key("attack", KEY_J)
    _bind_key("power", KEY_K)
    _bind_key("dash", KEY_SHIFT)
    _bind_key("ultimate", KEY_L)

func _bind_key(action: String, key: Key) -> void:
    if not InputMap.has_action(action):
        InputMap.add_action(action)
    var key_event := InputEventKey.new()
    key_event.keycode = key
    if not InputMap.action_has_event(action, key_event):
        InputMap.action_add_event(action, key_event)

func _build_world() -> void:
    var world_environment := WorldEnvironment.new()
    var environment := Environment.new()
    environment.background_mode = Environment.BG_SKY
    var sky := Sky.new()
    var sky_material := ProceduralSkyMaterial.new()
    sky_material.sky_top_color = Color("#171334")
    sky_material.sky_horizon_color = Color("#51336e")
    sky_material.ground_bottom_color = Color("#080817")
    sky_material.ground_horizon_color = Color("#302047")
    sky.sky_material = sky_material
    environment.sky = sky
    environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    environment.ambient_light_color = Color("#9b8acb")
    environment.ambient_light_energy = 0.62
    environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    environment.glow_enabled = true
    world_environment.environment = environment
    add_child(world_environment)

    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-52, -28, 0)
    sun.light_color = Color("#c6b9ff")
    sun.light_energy = 1.35
    sun.shadow_enabled = true
    add_child(sun)

    var floor_body := StaticBody3D.new()
    floor_body.name = "ArenaFloor"
    floor_body.collision_layer = 1
    var floor_mesh := MeshInstance3D.new()
    var floor_box := BoxMesh.new()
    floor_box.size = Vector3(34, 1.0, 34)
    floor_mesh.mesh = floor_box
    floor_mesh.position.y = -0.5
    var floor_material := StandardMaterial3D.new()
    floor_material.albedo_color = Color("#19182f")
    floor_material.metallic = 0.3
    floor_material.roughness = 0.62
    floor_mesh.material_override = floor_material
    floor_body.add_child(floor_mesh)

    var floor_collision := CollisionShape3D.new()
    var floor_shape := BoxShape3D.new()
    floor_shape.size = Vector3(34, 1.0, 34)
    floor_collision.shape = floor_shape
    floor_collision.position.y = -0.5
    floor_body.add_child(floor_collision)
    add_child(floor_body)

    _add_arena_ring(8.3, 0.075, Color("#8d5dff"), Vector3(0, 0.035, 0))
    _add_arena_ring(13.8, 0.045, Color("#3965e8"), Vector3(0, 0.028, 0))
    _add_pillar(Vector3(-12.0, 0.0, -12.0), Color("#8a5cff"))
    _add_pillar(Vector3(12.0, 0.0, -12.0), Color("#4d9fff"))
    _add_pillar(Vector3(-12.0, 0.0, 12.0), Color("#4d9fff"))
    _add_pillar(Vector3(12.0, 0.0, 12.0), Color("#8a5cff"))

    var center_mark := MeshInstance3D.new()
    var mark_mesh := CylinderMesh.new()
    mark_mesh.top_radius = 2.2
    mark_mesh.bottom_radius = 2.2
    mark_mesh.height = 0.035
    center_mark.mesh = mark_mesh
    center_mark.position.y = 0.025
    var mark_material := StandardMaterial3D.new()
    mark_material.albedo_color = Color("#262347")
    mark_material.metallic = 0.52
    mark_material.roughness = 0.4
    center_mark.material_override = mark_material
    add_child(center_mark)

func _add_arena_ring(outer_radius: float, thickness: float, color: Color, ring_position: Vector3) -> void:
    var ring := MeshInstance3D.new()
    var torus := TorusMesh.new()
    torus.inner_radius = outer_radius - thickness
    torus.outer_radius = outer_radius
    ring.mesh = torus
    ring.position = ring_position
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.emission_enabled = true
    material.emission = color
    material.emission_energy_multiplier = 1.35
    ring.material_override = material
    add_child(ring)

func _add_pillar(pillar_position: Vector3, glow_color: Color) -> void:
    var pillar := StaticBody3D.new()
    pillar.position = pillar_position
    var mesh_instance := MeshInstance3D.new()
    var cylinder := CylinderMesh.new()
    cylinder.top_radius = 0.42
    cylinder.bottom_radius = 0.62
    cylinder.height = 5.2
    mesh_instance.mesh = cylinder
    mesh_instance.position.y = 2.6
    var material := StandardMaterial3D.new()
    material.albedo_color = Color("#292642")
    material.metallic = 0.35
    material.roughness = 0.42
    mesh_instance.material_override = material
    pillar.add_child(mesh_instance)

    var collision := CollisionShape3D.new()
    var shape := CylinderShape3D.new()
    shape.radius = 0.62
    shape.height = 5.2
    collision.shape = shape
    collision.position.y = 2.6
    pillar.add_child(collision)
    add_child(pillar)

    var light := OmniLight3D.new()
    light.position = pillar_position + Vector3(0, 3.4, 0)
    light.light_color = glow_color
    light.light_energy = 1.7
    light.omni_range = 8.0
    add_child(light)

    var cap := MeshInstance3D.new()
    var cap_mesh := SphereMesh.new()
    cap_mesh.radius = 0.53
    cap_mesh.height = 1.06
    cap.mesh = cap_mesh
    cap.position = pillar_position + Vector3(0, 5.25, 0)
    var cap_material := StandardMaterial3D.new()
    cap_material.albedo_color = glow_color
    cap_material.emission_enabled = true
    cap_material.emission = glow_color
    cap_material.emission_energy_multiplier = 1.5
    cap.material_override = cap_material
    add_child(cap)

func _spawn_player() -> void:
    player = CharacterBody3D.new()
    player.set_script(PLAYER_SCRIPT)
    player.set("fighter_name", "KAIRO")
    player.set("max_health", 160.0)
    player.set("body_color", Color("#202e52"))
    player.set("accent_color", Color("#54d8ff"))
    player.set("hair_color", Color("#d9f6ff"))
    player.position = Vector3(0, 0, 5.0)
    player.name = "Kairo_Player"
    add_child(player)
    player.connect("health_changed", Callable(self, "_update_player_health"))
    player.connect("defeated", Callable(self, "_on_player_defeated"))

func _spawn_enemy() -> void:
    if game_over:
        return
    enemy = CharacterBody3D.new()
    enemy.set_script(ENEMY_SCRIPT)
    enemy.set("player_target", player)
    enemy.set("fighter_name", ["KURO", "RAZEN", "NOX"][wave - 1])
    enemy.set("max_health", 92.0 + float(wave - 1) * 24.0)
    enemy.set("body_color", [Color("#402447"), Color("#34234d"), Color("#3b2538")][wave - 1])
    enemy.set("accent_color", [Color("#ff5f9e"), Color("#ff9f52"), Color("#ff4a64")][wave - 1])
    enemy.set("hair_color", [Color("#f6b4e0"), Color("#ffd39a"), Color("#ffb6a8")][wave - 1])
    enemy.position = Vector3(0, 0, -7.0)
    enemy.name = "Rival_Wave_%d" % wave
    add_child(enemy)
    enemy.connect("health_changed", Callable(self, "_update_enemy_health"))
    enemy.connect("defeated", Callable(self, "_on_enemy_defeated"))
    enemy_name_label.text = "%s  ·  VAGUE %d/3" % [enemy.get("fighter_name"), wave]
    _update_enemy_health(enemy.get("health"), enemy.get("max_health"))
    objective_label.text = "Vaincs les trois rivaux. Reste mobile et utilise tes pouvoirs."

func _create_hud() -> void:
    ui_layer = CanvasLayer.new()
    ui_layer.layer = 10
    ui_layer.process_mode = Node.PROCESS_MODE_ALWAYS
    add_child(ui_layer)

    var root := Control.new()
    root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    root.mouse_filter = Control.MOUSE_FILTER_IGNORE
    ui_layer.add_child(root)

    var game_title := _make_label("NEXUS  /  AETHER CLASH", Vector2(28, 18), Vector2(360, 34), 22, Color("#f0eaff"))
    root.add_child(game_title)
    objective_label = _make_label("ÉLIMINE LES RIVAUX", Vector2(390, 24), Vector2(500, 40), 18, Color("#d7c6ff"))
    objective_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    root.add_child(objective_label)

    var player_label := _make_label("KAIRO  ·  PV", Vector2(28, 56), Vector2(290, 24), 16, Color("#91eaff"))
    root.add_child(player_label)
    player_health_bar = _make_bar(Vector2(28, 84), Vector2(290, 20), Color("#28c9e8"))
    root.add_child(player_health_bar)

    enemy_name_label = _make_label("RIVAL  ·  VAGUE 1/3", Vector2(940, 18), Vector2(310, 26), 16, Color("#ff9dc5"))
    enemy_name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
    root.add_child(enemy_name_label)
    enemy_health_bar = _make_bar(Vector2(950, 50), Vector2(300, 18), Color("#ef548c"))
    root.add_child(enemy_health_bar)

    var joystick := Control.new()
    joystick.set_script(JOYSTICK_SCRIPT)
    joystick.position = Vector2(28, 510)
    joystick.size = Vector2(178, 178)
    root.add_child(joystick)
    joystick.connect("vector_changed", Callable(self, "_on_joystick_changed"))

    var attack_button := _make_button("ATTAQUE", Vector2(1102, 542), Vector2(142, 118), Color("#7a42c7"), 19)
    root.add_child(attack_button)
    attack_button.pressed.connect(Callable(player, "attack"))

    power_button = _make_button("ÉNERGIE", Vector2(970, 570), Vector2(116, 88), Color("#2876ae"), 16)
    root.add_child(power_button)
    power_button.pressed.connect(Callable(player, "cast_power"))

    dash_button = _make_button("DASH", Vector2(1150, 424), Vector2(94, 78), Color("#266b74"), 16)
    root.add_child(dash_button)
    dash_button.pressed.connect(Callable(player, "dash"))

    ultimate_button = _make_button("ULTIME", Vector2(1015, 445), Vector2(112, 88), Color("#a54c83"), 16)
    root.add_child(ultimate_button)
    ultimate_button.pressed.connect(Callable(player, "ultimate"))

    pause_button = _make_button("Ⅱ", Vector2(1190, 104), Vector2(58, 52), Color("#38334f"), 22)
    root.add_child(pause_button)
    pause_button.pressed.connect(_toggle_pause)

    _create_end_overlay(root)

func _make_label(text_value: String, position_value: Vector2, size_value: Vector2, font_size: int, color: Color) -> Label:
    var label := Label.new()
    label.text = text_value
    label.position = position_value
    label.size = size_value
    label.add_theme_font_size_override("font_size", font_size)
    label.add_theme_color_override("font_color", color)
    label.add_theme_color_override("font_shadow_color", Color(0.02, 0.01, 0.06, 0.9))
    label.add_theme_constant_override("shadow_offset_x", 1)
    label.add_theme_constant_override("shadow_offset_y", 2)
    label.mouse_filter = Control.MOUSE_FILTER_IGNORE
    return label

func _make_bar(position_value: Vector2, size_value: Vector2, fill_color: Color) -> ProgressBar:
    var bar := ProgressBar.new()
    bar.position = position_value
    bar.size = size_value
    bar.show_percentage = false
    bar.min_value = 0.0
    bar.max_value = 100.0
    bar.value = 100.0
    var background := StyleBoxFlat.new()
    background.bg_color = Color("#161426")
    background.corner_radius_top_left = 7
    background.corner_radius_top_right = 7
    background.corner_radius_bottom_left = 7
    background.corner_radius_bottom_right = 7
    var fill := StyleBoxFlat.new()
    fill.bg_color = fill_color
    fill.corner_radius_top_left = 7
    fill.corner_radius_top_right = 7
    fill.corner_radius_bottom_left = 7
    fill.corner_radius_bottom_right = 7
    bar.add_theme_stylebox_override("background", background)
    bar.add_theme_stylebox_override("fill", fill)
    bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
    return bar

func _make_button(button_text: String, position_value: Vector2, size_value: Vector2, button_color: Color, font_size: int) -> Button:
    var button := Button.new()
    button.text = button_text
    button.position = position_value
    button.size = size_value
    button.focus_mode = Control.FOCUS_NONE
    button.add_theme_font_size_override("font_size", font_size)
    button.add_theme_color_override("font_color", Color("#ffffff"))
    button.add_theme_color_override("font_hover_color", Color("#ffffff"))
    button.add_theme_color_override("font_pressed_color", Color("#ffffff"))
    var normal := StyleBoxFlat.new()
    normal.bg_color = button_color
    normal.border_color = Color(0.83, 0.72, 1.0, 0.78)
    normal.set_border_width_all(2)
    normal.corner_radius_top_left = 18
    normal.corner_radius_top_right = 18
    normal.corner_radius_bottom_left = 18
    normal.corner_radius_bottom_right = 18
    normal.shadow_color = Color(0.02, 0.01, 0.08, 0.55)
    normal.shadow_size = 7
    var pressed := normal.duplicate() as StyleBoxFlat
    pressed.bg_color = button_color.lightened(0.2)
    button.add_theme_stylebox_override("normal", normal)
    button.add_theme_stylebox_override("hover", pressed)
    button.add_theme_stylebox_override("pressed", pressed)
    return button

func _create_end_overlay(parent: Control) -> void:
    end_overlay = ColorRect.new()
    end_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    end_overlay.color = Color(0.015, 0.01, 0.04, 0.86)
    end_overlay.visible = false
    end_overlay.process_mode = Node.PROCESS_MODE_ALWAYS
    parent.add_child(end_overlay)

    var center := CenterContainer.new()
    center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    end_overlay.add_child(center)

    var column := VBoxContainer.new()
    column.alignment = BoxContainer.ALIGNMENT_CENTER
    column.add_theme_constant_override("separation", 14)
    center.add_child(column)

    end_title = Label.new()
    end_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    end_title.add_theme_font_size_override("font_size", 48)
    end_title.add_theme_color_override("font_color", Color("#f2dcff"))
    column.add_child(end_title)

    end_message = Label.new()
    end_message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    end_message.add_theme_font_size_override("font_size", 20)
    end_message.add_theme_color_override("font_color", Color("#c7b8e6"))
    column.add_child(end_message)

    end_action_button = _make_button("RECOMMENCER", Vector2.ZERO, Vector2(230, 68), Color("#7542bd"), 19)
    column.add_child(end_action_button)
    end_action_button.pressed.connect(_on_end_action_pressed)
    end_action_button.process_mode = Node.PROCESS_MODE_ALWAYS

func _on_joystick_changed(value: Vector2) -> void:
    if player != null and is_instance_valid(player):
        player.set("mobile_move", value)

func _update_player_health(current: float, maximum: float) -> void:
    if player_health_bar == null:
        return
    player_health_bar.max_value = maximum
    player_health_bar.value = current

func _update_enemy_health(current: float, maximum: float) -> void:
    if enemy_health_bar == null:
        return
    enemy_health_bar.max_value = maximum
    enemy_health_bar.value = current

func _on_player_defeated(_fighter: Node) -> void:
    _finish_game(false)

func _on_enemy_defeated(_fighter: Node) -> void:
    if game_over:
        return
    if wave >= 3:
        _finish_game(true)
        return
    wave += 1
    objective_label.text = "PROCHAINE VAGUE…  %d/3" % wave
    await get_tree().create_timer(1.25).timeout
    if not game_over:
        _spawn_enemy()

func _finish_game(victory: bool) -> void:
    if game_over:
        return
    game_over = true
    is_paused = true
    get_tree().paused = true
    end_title.text = "VICTOIRE" if victory else "DÉFAITE"
    end_message.text = "Tu as vaincu les trois rivaux." if victory else "Kairo est tombé. Entraîne-toi et retente le duel."
    end_action_button.text = "RECOMMENCER"
    end_overlay.visible = true

func _toggle_pause() -> void:
    if game_over:
        return
    is_paused = not is_paused
    get_tree().paused = is_paused
    if is_paused:
        end_title.text = "PAUSE"
        end_message.text = "Reprends le combat quand tu es prêt."
        end_action_button.text = "REPRENDRE"
        end_overlay.visible = true
    else:
        end_overlay.visible = false

func _on_end_action_pressed() -> void:
    if is_paused and not game_over:
        is_paused = false
        get_tree().paused = false
        end_overlay.visible = false
    else:
        _restart_game()

func _restart_game() -> void:
    get_tree().paused = false
    get_tree().reload_current_scene()
