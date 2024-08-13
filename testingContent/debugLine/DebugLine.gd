extends Node3D

class_name DebugLine

func Initiate(pos1:Vector3, pos2:Vector3)->void:
	var mesh_inst:MeshInstance3D=$MeshInstance3D
	var immediate_mesh:ImmediateMesh=ImmediateMesh.new()
	
	mesh_inst.mesh=immediate_mesh
	
	immediate_mesh.surface_begin(Mesh.PRIMITIVE_LINES)
	immediate_mesh.surface_add_vertex(pos1)
	immediate_mesh.surface_add_vertex(pos2)
	immediate_mesh.surface_end()
	


func OnTimerEnd()->void:
	get_parent().remove_child(self)
	queue_free()
