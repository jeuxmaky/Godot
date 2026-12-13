from pathlib import Path
root = Path(__file__).resolve().parents[2] / "source" / "Cap_Haitien_Zone01_Godot48"
game = (root / "scripts/gameplay.gd").read_text(encoding="utf-8")
player = (root / "scripts/player_controller.gd").read_text(encoding="utf-8")
vehicle = (root / "scripts/exploration_vehicle.gd").read_text(encoding="utf-8")
interior = (root / "scripts/exploration_interior.gd").read_text(encoding="utf-8")
checks = {
    "free_roam_is_default": "const FREE_ROAM_MODE := true" in game and "if FREE_ROAM_MODE:" in game,
    "no_zone_or_bot_spawn_in_free_roam": "if not FREE_ROAM_MODE:" in game and "call_deferred(\"_spawn_bots\")" in game,
    "player_is_invulnerable": "free_roam_mode or is_eliminated" in player and "if free_roam_mode:" in player,
    "drivable_vehicle": "class_name BRHExplorationVehicle" in vehicle and "max_speed := 29.0" in vehicle and "move_and_slide()" in vehicle,
    "vehicle_enter_exit": "func interact(player: BRHPlayerController)" in vehicle and "driver.camera.current = true" in vehicle,
    "visitable_house_interior": "class_name BRHExplorationInterior" in interior and "func _leave_house()" in interior,
    "building_target_required": "begins_with(\"buildings_\")" in interior and "intersect_ray(query)" in interior,
    "haitian_interior_assets": "bed_single.glb" in interior and "plastic_chair.glb" in interior and "water_gallon.glb" in interior,
    "orthophoto_grass_scatter": "cap_haitien_orthophoto_1m.jpg" in game and "Herbe_Ortho_Verifiee" in game,
    "utility_pole_overhead_cables": "Cables_Electriques_Cap_Haitien" in game and "_create_utility_cables()" in game,
    "mobile_interaction_buttons": "\"VÉHICULE H\"" in game and "\"MAISON E\"" in game,
}
failed = [name for name, ok in checks.items() if not ok]
for name, ok in checks.items():
    print(f"{name}: {'PASS' if ok else 'FAIL'}")
if failed:
    raise SystemExit("FREE ROAM QA FAILED: " + ", ".join(failed))
print("FREE ROAM QA: PASS")
