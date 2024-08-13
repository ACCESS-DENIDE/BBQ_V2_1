@tool
extends Node3D


@onready var stand:Node3D = $stand


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta:float)->void:
	stand.rotation.y+=0.01
	if(stand.rotation.y>6.28319):
		stand.rotation.y-=6.28319
	pass
