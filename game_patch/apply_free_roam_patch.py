from pathlib import Path

ROOT = Path(__file__).resolve().parents[1] / "source" / "Cap_Haitien_Zone01_Godot48"

def edit(path, replacements):
    p = ROOT / path
    s = p.read_text(encoding="utf-8")
    for old, new in replacements:
        if old not in s:
            raise SystemExit(f"PATCH FAILED: marker absent in {path}: {old[:90]!r}")
        s = s.replace(old, new, 1)
    p.write_text(s, encoding="utf-8")

edit("scripts/player_controller.gd", [
    ("var is_eliminated: bool = false\n", "var is_eliminated: bool = false\nvar free_roam_mode: bool = false\n"),
    ("func _check_world_bounds() -> void:\n    if global_position.y", "func _check_world_bounds() -> void:\n    if free_roam_mode:\n        return\n    if global_position.y"),
    ("func take_damage(amount: float, _attacker: Node = null) -> void:\n    if is_eliminated or amount <= 0.0:", "func take_damage(amount: float, _attacker: Node = null) -> void:\n    if free_roam_mode or is_eliminated or amount <= 0.0:")
])

edit("scripts/player_controller.gd", [
    ("func _check_world_bounds() -> void:\\n    if free_roam_mode:\\n        return\\n", """func _check_world_bounds() -> void:
    if free_roam_mode:
        if global_position.y < -20.0 or global_position.x < 4.0 or global_position.x > 2996.0 or global_position.z < -2996.0 or global_position.z > -4.0:
            var safe_x := clampf(global_position.x, 6.0, 2994.0)
            var safe_z := clampf(global_position.z, -2994.0, -6.0)
            var query := PhysicsRayQueryParameters3D.create(Vector3(safe_x, 500.0, safe_z), Vector3(safe_x, -100.0, safe_z))
            query.exclude = [get_rid()]
            var hit := get_world_3d().direct_space_state.intersect_ray(query)
            global_position = hit.position + Vector3.UP * 1.5 if not hit.is_empty() else Vector3(safe_x, 160.0, safe_z)
            velocity = Vector3.ZERO
        return
""")
])

edit("scripts/gameplay.gd", [
    ("const ZONE_DAMAGE_PER_SECOND := 5.0\n", "const ZONE_DAMAGE_PER_SECOND := 5.0\nconst FREE_ROAM_MODE := true\n"),
    ("var end_summary: Label\n", "var end_summary: Label\nvar exploration_vehicle: BRHExplorationVehicle\nvar exploration_interior: BRHExplorationInterior\n"),
    ("    _spawn_player()\n    _spawn_aircraft()\n    _create_safe_zone()\n    _create_hud()\n    _create_touch_controls()\n    call_deferred(\"_spawn_bots\")\n", "    _spawn_player()\n    if FREE_ROAM_MODE:\n        _setup_free_roam()\n    else:\n        _spawn_aircraft()\n        _create_safe_zone()\n        call_deferred(\"_spawn_bots\")\n    _create_hud()\n    _create_touch_controls()\n"),
    ("    match_elapsed += delta\n    aircraft_elapsed += delta\n    _update_aircraft(delta)\n    _update_safe_zone(delta)\n    _update_hud()\n    _check_match_end()\n", "    if not FREE_ROAM_MODE:\n        match_elapsed += delta\n        aircraft_elapsed += delta\n        _update_aircraft(delta)\n        _update_safe_zone(delta)\n        _check_match_end()\n    _update_hud()\n"),
    ("    if event.is_action_pressed(\"pause\") and not ending:\n        _toggle_pause()\n", "    if event.is_action_pressed(\"pause\") and not ending:\n        _toggle_pause()\n    elif FREE_ROAM_MODE and event.is_action_pressed(\"vehicle_interact\") and is_instance_valid(exploration_vehicle):\n        exploration_vehicle.interact(player)\n    elif FREE_ROAM_MODE and event.is_action_pressed(\"house_interact\") and is_instance_valid(exploration_interior):\n        exploration_interior.interact(player)\n"),
    ("    _add_key_action(\"pause\", [KEY_ESCAPE])\n", "    _add_key_action(\"pause\", [KEY_ESCAPE])\n    _add_key_action(\"vehicle_interact\", [KEY_H])\n    _add_key_action(\"house_interact\", [KEY_E])\n"),
    ("    player.name = \"MikaelPlayer\"\n", "    player.name = \"MikaelPlayer\"\n    player.free_roam_mode = FREE_ROAM_MODE\n"),
    ("    add_child(player)\n\nfunc _spawn_aircraft()", "    add_child(player)\n    if FREE_ROAM_MODE:\n        var ground_y := _ground_height_at(SPAWN_POSITION.x, SPAWN_POSITION.z)\n        player.position = Vector3(SPAWN_POSITION.x, ground_y + 1.25, SPAWN_POSITION.z)\n        player.has_landed = true\n        player.is_parachuting = false\n\nfunc _setup_free_roam() -> void:\n    exploration_vehicle = BRHExplorationVehicle.new()\n    exploration_vehicle.name = \"VehiculeExploration\"\n    var car_x := SPAWN_POSITION.x + 14.0\n    exploration_vehicle.position = Vector3(car_x, _ground_height_at(car_x, SPAWN_POSITION.z - 8.0), SPAWN_POSITION.z - 8.0)\n    add_child(exploration_vehicle)\n    exploration_vehicle.set_player(player)\n    exploration_interior = BRHExplorationInterior.new()\n    exploration_interior.name = \"InterieurMaisonVisitable\"\n    add_child(exploration_interior)\n\nfunc _spawn_aircraft()"),
    ("    _add_building_collisions(root)\n", "    _add_building_collisions(root)\n    _create_utility_cables()\n    _scatter_orthophoto_grass()\n"),
    ("func _find_mesh_named(root: Node, target_name: String) -> MeshInstance3D:\n", """func _scatter_orthophoto_grass() -> void:
    var image := Image.load_from_file("res://data/orthophoto/cap_haitien_orthophoto_1m.jpg")
    if image == null or image.is_empty():
        push_warning("Orthophoto indisponible : herbe non générée.")
        return
    var blade := QuadMesh.new()
    blade.size = Vector2(0.20, 0.58)
    var material := StandardMaterial3D.new()
    material.albedo_color = Color("#6d8f43")
    material.roughness = 1.0
    material.cull_mode = BaseMaterial3D.CULL_DISABLED
    var multimesh := MultiMesh.new()
    multimesh.transform_format = MultiMesh.TRANSFORM_3D
    multimesh.mesh = blade
    var transforms: Array[Transform3D] = []
    var rng := RandomNumberGenerator.new()
    rng.randomize()
    for py in range(5, image.get_height() - 5, 7):
        for px in range(5, image.get_width() - 5, 7):
            var pixel := image.get_pixel(px, py)
            if not (pixel.g > pixel.r * 1.12 and pixel.g > pixel.b * 1.06 and pixel.g > 0.13 and pixel.r < 0.48):
                continue
            if rng.randf() > 0.13:
                continue
            var wx := float(px)
            var wz := -3000.0 + float(py)
            var gy := _ground_height_at(wx, wz)
            transforms.append(Transform3D(Basis(Vector3.UP, rng.randf_range(0.0, TAU)), Vector3(wx, gy + 0.28, wz)))
            if transforms.size() >= 2600:
                break
        if transforms.size() >= 2600:
            break
    if transforms.is_empty():
        return
    multimesh.instance_count = transforms.size()
    for i in range(transforms.size()):
        multimesh.set_instance_transform(i, transforms[i])
    var grass := MultiMeshInstance3D.new()
    grass.name = "Herbe_Ortho_Verifiee"
    grass.multimesh = multimesh
    grass.material_override = material
    grass.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    add_child(grass)

func _find_mesh_named(root: Node, target_name: String) -> MeshInstance3D:
"""),
    ("    var zone_status := \"\"\n", "    if FREE_ROAM_MODE:\n        zone_label.visible = false\n    var zone_status := \"\"\n"),
    ("    zone_label.text = \"%s  %.0f m%s\" % [zone_status, safe_zone_radius, zone_countdown]\n", "    if not FREE_ROAM_MODE:\n        zone_label.visible = true\n        zone_label.text = \"%s  %.0f m%s\" % [zone_status, safe_zone_radius, zone_countdown]\n"),
    ("    if player.is_eliminated:\n        state_label.text = \"ÉLIMINÉ\"", "    if FREE_ROAM_MODE:\n        state_label.text = \"EXPLORATION LIBRE\"\n        hint_label.text = \"H : véhicule • E : entrer / sortir d’une maison visée • V : caméra • WASD : déplacement\"\n        return\n    if player.is_eliminated:\n        state_label.text = \"ÉLIMINÉ\""),
    ("    _add_action_button(\"ARME 1 / 2\", Vector2(-190.0, -338.0), Vector2(170.0, 48.0), \"weapon\")\n", "    _add_action_button(\"ARME 1 / 2\", Vector2(-190.0, -338.0), Vector2(170.0, 48.0), \"weapon\")\n    _add_action_button(\"VÉHICULE H\", Vector2(-190.0, -394.0), Vector2(170.0, 48.0), \"vehicle\")\n    _add_action_button(\"MAISON E\", Vector2(-190.0, -450.0), Vector2(170.0, 48.0), \"house\")\n"),
    ("    elif action == \"reload\":\n", "    elif action == \"vehicle\":\n        button.pressed.connect(func(): exploration_vehicle.interact(player) if is_instance_valid(exploration_vehicle) else null)\n    elif action == \"house\":\n        button.pressed.connect(func(): exploration_interior.interact(player) if is_instance_valid(exploration_interior) else null)\n    elif action == \"reload\":\n")
])

edit("scripts/main_menu.gd", [
    ("LA SURVIE COMMENCE AU-DESSUS D’HAÏTI", "EXPLORE CAP-HAÏTIEN LIBREMENT, SANS ZONE NI ÉLIMINATION"),
    ("play.text = \"JOUER\"", "play.text = \"EXPLORER CAP-HAÏTIEN\""),
    ("SOLO • 20 COMBATTANTS • GODOT 4.8", "MODE LIBRE • CONDUITE • INTÉRIEURS • GODOT 4.8"),
    ("Échap : pause\\nMobile : pavé + boutons à droite", "H : monter / descendre du véhicule\\nE : entrer dans une maison visée / sortir\\nÉchap : pause\\nMobile : pavé + boutons à droite")
])

edit("scripts/gameplay.gd", [
    ("    _add_building_collisions(root)\\n    _scatter_orthophoto_grass()\\n", "    _add_building_collisions(root)\\n    _create_utility_cables()\\n    _scatter_orthophoto_grass()\\n"),
    ("func _scatter_orthophoto_grass() -> void:\\n", """func _create_utility_cables() -> void:
    # Coordinates are taken from the 11 utility-pole meshes in the Cap-Haïtien environment GLB.
    var poles := [
        Vector2(207.46, -1125.13), Vector2(410.79, -1256.25),
        Vector2(288.22, -2048.33), Vector2(342.33, -1912.43),
        Vector2(525.38, -2152.10), Vector2(651.33, -2391.30),
        Vector2(611.61, -2491.41), Vector2(515.32, -2532.57),
        Vector2(1485.02, -325.10), Vector2(1746.88, -799.14),
        Vector2(2396.19, -1052.30)
    ]
    var edges := [[0, 1], [2, 3], [3, 4], [4, 5], [5, 6], [6, 7], [8, 9], [9, 10]]
    var wire_material := StandardMaterial3D.new()
    wire_material.albedo_color = Color("#24282a")
    wire_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    var cable_mesh := ImmediateMesh.new()
    cable_mesh.surface_begin(Mesh.PRIMITIVE_LINES, wire_material)
    for edge in edges:
        var a: Vector2 = poles[edge[0]]
        var b: Vector2 = poles[edge[1]]
        var start := Vector3(a.x, _ground_height_at(a.x, a.y) + 8.2, a.y)
        var finish := Vector3(b.x, _ground_height_at(b.x, b.y) + 8.2, b.y)
        for side in [-0.72, 0.0, 0.72]:
            var p0 := start + Vector3(side, 0, 0)
            var p1 := (start + finish) * 0.5 + Vector3(side, -0.75, 0)
            var p2 := finish + Vector3(side, 0, 0)
            cable_mesh.surface_add_vertex(p0)
            cable_mesh.surface_add_vertex(p1)
            cable_mesh.surface_add_vertex(p1)
            cable_mesh.surface_add_vertex(p2)
    cable_mesh.surface_end()
    var cables := MeshInstance3D.new()
    cables.name = "Cables_Electriques_Cap_Haitien"
    cables.mesh = cable_mesh
    cables.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    add_child(cables)

func _scatter_orthophoto_grass() -> void:
""")
])
print("FREE ROAM PATCH: APPLIED")
