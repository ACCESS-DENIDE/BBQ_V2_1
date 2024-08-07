extends Node3D


func Emmit()->void:
	GetEmmition([], Networking.GetServerID())
	Networking.URPC(self, "GetEmmition", [])
	

func GetEmmition(arr:Array, caller:int)->void:
	if(Networking.GetServerID()!=caller):
		return
	
	$GPUParticles3D.emitting=true
	$AudioStreamPlayer3D.play()
	
