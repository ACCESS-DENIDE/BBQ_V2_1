extends Node3D

@onready var spawner_mesh:MeshInstance3D=$Spawner_mesh

const mode:int=0

# Called when the node enters the scene tree for the first time.
func _ready()->void:
	remove_child(spawner_mesh)
	spawner_mesh.queue_free()
	spawner_mesh=null
