extends MeshInstance3D

@onready var core: StaticBody3D = $".."


var new_rot:Vector3
var time:float=0
var spin_speed:Vector3

const rot_angle:float=0.1
const time_min:float=2
const time_max:float=3
const speed:float=0.05

func _process(delta: float) -> void:
	if(core.is_enabled):
		if(time<=0):
			new_rot.x=randf_range(-rot_angle, rot_angle)
			new_rot.y=randf_range(-rot_angle, rot_angle)
			new_rot.z=randf_range(-rot_angle, rot_angle)
			time=new_rot.length()/speed
			spin_speed=new_rot/time
		
		rotation+=spin_speed
		time-=delta
	
