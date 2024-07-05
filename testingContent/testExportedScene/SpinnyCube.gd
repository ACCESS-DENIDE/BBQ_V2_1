
extends Node3D


# Called when the node enters the scene tree for the first time.
func _ready():
	var new_cube=preload("res://SpinnyCubeTest.gltf").instantiate()
	
	var script := GDScript.new()
	script.source_code = """
extends Node3D
func _process(delta):
	$MeshInstance3D.rotate(Vector3(0, 1, 0), 0.1)
	"""
	script.reload()
	
	new_cube.set_script(script)
	
	add_child(new_cube)
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta):
	$MeshInstance3D.rotate(Vector3(0, 0, 1), 0.1)
	pass
