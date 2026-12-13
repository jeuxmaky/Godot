extends Node3D
class_name BRHExplorationInterior

var visitor: BRHPlayerController
var inside := false
var return_transform := Transform3D.IDENTITY
var room_node: Node3D
const ROOM_ORIGIN := Vector3(1500.0, 520.0, -1500.0)

func _ready() -> void:
    _build_room()

func _box(parent: Node3D, name: String, size: Vector3, pos: Vector3, color: Color, collision := true) -> void:
    var visual := MeshInstance3D.new()
    visual.name = name
    var mesh := BoxMesh.new()
    mesh.size = size
    visual.mesh = mesh
    visual.position = pos
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.roughness = 0.9
    visual.material_override = material
    parent.add_child(visual)
    if collision:
        var body := StaticBody3D.new()
        body.position = pos
        var shape := CollisionShape3D.new()
        var box := BoxShape3D.new()
        box.size = size
        shape.shape = box
        body.add_child(shape)
        parent.add_child(body)

func _build_room() -> void:
    var room := Node3D.new()
    room.name = "MaisonHaitienneInterieur"
    room.position = ROOM_ORIGIN
    room_node = room
    add_child(room)
    var plaster := Color("#d7c6a4")
    var wood := Color("#65452f")
    _box(room, "Sol_Beton", Vector3(12, 0.3, 9), Vector3(0, -0.15, 0), Color("#9c7957"))
    _box(room, "Mur_Fond", Vector3(12, 3.2, 0.25), Vector3(0, 1.6, -4.5), plaster)
    _box(room, "Mur_Gauche", Vector3(0.25, 3.2, 9), Vector3(-6, 1.6, 0), plaster)
    _box(room, "Mur_Droit", Vector3(0.25, 3.2, 9), Vector3(6, 1.6, 0), plaster)
    _box(room, "Facade_Gauche", Vector3(4, 3.2, 0.25), Vector3(-4, 1.6, 4.5), plaster)
    _box(room, "Facade_Droite", Vector3(4, 3.2, 0.25), Vector3(4, 1.6, 4.5), plaster)
    _box(room, "Tole", Vector3(12.3, 0.18, 9.3), Vector3(0, 3.25, 0), Color("#77736a"))
    _box(room, "Table", Vector3(1.8, 0.14, 1.1), Vector3(-2.6, 0.95, -1), wood)
    _box(room, "Comptoir", Vector3(2, 0.9, 0.55), Vector3(3.7, 0.45, -2.7), wood)
    _add_asset(room, "res://assets/interiors/bed_single.glb", Vector3(-3.8, 0, -3), Vector3(0.9, 0.9, 0.9))
    _add_asset(room, "res://assets/interiors/plastic_chair.glb", Vector3(1.6, 0, 0.8), Vector3.ONE)
    _add_asset(room, "res://assets/interiors/standing_fan.glb", Vector3(4.7, 0, 1.4), Vector3.ONE)
    _add_asset(room, "res://assets/interiors/water_gallon.glb", Vector3(4.8, 0, -3.4), Vector3.ONE)
    _add_asset(room, "res://assets/interiors/television.glb", Vector3(2.8, 0, -4), Vector3.ONE)
    room.visible = false

func _add_asset(parent: Node3D, path: String, pos: Vector3, scale_value: Vector3) -> void:
    var packed := load(path) as PackedScene
    if packed == null:
        return
    var node := packed.instantiate()
    node.position = pos
    node.scale = scale_value
    parent.add_child(node)

func interact(player: BRHPlayerController) -> void:
    if inside:
        _leave_house()
        return
    var origin := player.camera.global_position
    var query := PhysicsRayQueryParameters3D.create(origin, origin - player.camera.global_basis.z * 7.0)
    query.exclude = [player.get_rid()]
    query.collision_mask = 1
    var hit := get_world_3d().direct_space_state.intersect_ray(query)
    if hit.is_empty():
        return
    var node := hit.collider as Node
    var building := false
    while node != null:
        if String(node.name).to_lower().begins_with("buildings_"):
            building = true
            break
        node = node.get_parent()
    if not building:
        return
    visitor = player
    return_transform = player.global_transform
    inside = true
    room_node.visible = true
    player.global_position = ROOM_ORIGIN + Vector3(0, 0.95, 2.7)
    player.velocity = Vector3.ZERO

func _leave_house() -> void:
    if is_instance_valid(visitor):
        visitor.global_transform = return_transform
        visitor.velocity = Vector3.ZERO
    inside = false
    room_node.visible = false
