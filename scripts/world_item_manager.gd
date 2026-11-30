class_name WorldItemManager
extends Node

@export_range(0.05, 1.0, 0.05) var update_interval: float = 0.2
@export_range(1.0, 63.0, 1.0) var deactivate_distance: float = 48.0
@export_range(1.0, 63.0, 1.0) var reactivate_distance: float = 40.0

var _time_until_update: float = 0.0


func _physics_process(delta: float) -> void:
    _time_until_update -= delta
    if _time_until_update > 0.0:
        return

    _time_until_update = update_interval
    _update_item_simulation()


func _update_item_simulation() -> void:
    var camera := get_viewport().get_camera_3d()
    if camera == null:
        return

    # Terrain3D динамически создаёт коллизии вокруг камеры, поэтому учитываем XZ.
    var camera_position := Vector2(camera.global_position.x, camera.global_position.z)
    var deactivate_distance_squared := deactivate_distance * deactivate_distance
    var reactivate_distance_squared := reactivate_distance * reactivate_distance

    for node in get_tree().get_nodes_in_group("world_item"):
        var item := node as WorldItem
        if item == null:
            continue

        var item_position := Vector2(item.global_position.x, item.global_position.z)
        var distance_squared := camera_position.distance_squared_to(item_position)

        if item.frozen_by_distance:
            if distance_squared <= reactivate_distance_squared:
                item.set_distance_frozen(false)
        elif distance_squared >= deactivate_distance_squared:
            item.set_distance_frozen(true)
