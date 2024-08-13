extends Node3D

class_name Tracer

var OID:String
var time:float=0
var immediate_mesh:ImmediateMesh
func Initiate(pos1:Vector3, pos2:Vector3)->void:
	GetInitiation([pos1, pos2], Networking.GetServerID())
	Networking.URPC(self, "GetInitiation", [pos1, pos2])


func GetInitiation(arr:Array, caller:int)->void:
	if(Networking.GetServerID()!=caller):
		return
	
	var mesh_inst:MeshInstance3D=$MeshInstance3D
	immediate_mesh=ImmediateMesh.new()
	
	mesh_inst.mesh=immediate_mesh
	
	immediate_mesh.surface_begin(Mesh.PRIMITIVE_LINES)
	immediate_mesh.surface_add_vertex(arr[0])
	immediate_mesh.surface_add_vertex(arr[1])
	immediate_mesh.surface_end()
	
	immediate_mesh.surface_set_material(0, preload("res://effects/tracer/TracerLightMaterial.tres"))
	immediate_mesh.surface_get_material(0).set_shader_parameter("time_delay", Time.get_ticks_msec())
	


func _process(delta:float)->void:
	time+=delta
	if(immediate_mesh!=null):
		immediate_mesh.surface_get_material(0).set_shader_parameter("lifetime", time)

func OnTimerEnd()->void:
	get_parent().remove_child(self)
	queue_free()
