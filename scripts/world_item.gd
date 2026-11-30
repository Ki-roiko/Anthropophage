@tool
extends RigidBody3D
class_name WorldItem

@export var item_name: String
@export var item_id: String
@export var item_properties: Dictionary
@export var item_database: InventoryDatabase

@export_file("*.glb") var item_mesh: String


func _ready() -> void:
    var visual: Node = get_node_or_null("ItemVisual")

    if visual == null:
        if item_mesh.is_empty():
            item_mesh = _get_dropped_mesh()

        if item_mesh.is_empty():
            return

        var packed_scene := load(item_mesh) as PackedScene

        if packed_scene == null:
            push_error("Не удалось загрузить модель: " + item_mesh)
            return

        visual = packed_scene.instantiate()
        visual.name = "ItemVisual"
        add_child(visual)

        if Engine.is_editor_hint():
            var edited_scene_root := get_tree().edited_scene_root
            if edited_scene_root != null:
                visual.owner = edited_scene_root

    _create_collision(visual)


func _get_dropped_mesh() -> String:
    if item_database == null or item_id.is_empty():
        return ""

    var definition: ItemDefinition = item_database.get_item(item_id)

    if definition == null:
        push_warning("Не найден предмет '%s' в базе данных." % item_id)
        return ""

    var mesh_path := str(definition.properties.get("dropped_mesh", ""))

    if mesh_path.is_empty():
        push_warning("У предмета '%s' не задано свойство dropped_mesh." % item_id)

    return mesh_path


func _create_collision(visual: Node) -> void:
    var mesh_nodes: Array[MeshInstance3D] = []

    if visual is MeshInstance3D:
        mesh_nodes.append(visual as MeshInstance3D)

    for node in visual.find_children("*", "MeshInstance3D", true, false):
        mesh_nodes.append(node as MeshInstance3D)

    for i in range(mesh_nodes.size()):
        var mesh_instance := mesh_nodes[i]
        var collision_name := "AutoCollision_%d" % i

        if mesh_instance.mesh == null or has_node(collision_name):
            continue

        var collision := CollisionShape3D.new()
        collision.name = collision_name
        collision.shape = mesh_instance.mesh.create_convex_shape()

        add_child(collision)

        collision.transform = (
            global_transform.affine_inverse()
            * mesh_instance.global_transform
        )

        if Engine.is_editor_hint():
            var edited_scene_root := get_tree().edited_scene_root
            if edited_scene_root != null:
                collision.owner = edited_scene_root
