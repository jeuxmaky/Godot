extends SceneTree

func _initialize() -> void:
    call_deferred("_run")

func _run() -> void:
    var packed := load("res://scenes/main.tscn") as PackedScene
    assert(packed != null, "Main scene could not be loaded")
    var game := packed.instantiate()
    root.add_child(game)
    await process_frame
    await physics_frame

    var players := get_nodes_in_group("player")
    var enemies := get_nodes_in_group("enemies")
    assert(players.size() == 1, "Expected exactly one player")
    assert(enemies.size() == 1, "Expected one initial rival")

    var player: Node = players[0]
    var initial_health: float = float(player.get("health"))
    player.call("take_damage", 10.0, Vector3.ZERO)
    await process_frame
    assert(float(player.get("health")) == initial_health - 10.0, "Player damage/health pipeline failed")

    player.call("cast_power")
    await process_frame
    assert(get_nodes_in_group("projectiles").size() >= 1, "Energy ability did not create a projectile")

    print("SMOKE TEST PASSED: scene loads, player and rival spawn, health changes, and energy projectile spawns.")
    paused = false
    game.queue_free()
    await process_frame
    quit(0)
