@tool
extends Node3D

var time:float=0

func _process(delta:float)->void:
	$".".rotation.x+=0.01
	$".".rotation.y+=0.01
	$".".rotation.z+=0.01
	
	if($".".rotation.y>6.28319):
		$".".rotation.y-=6.28319
		$".".rotation.x-=6.28319
		$".".rotation.z-=6.28319
	
	time+=delta
	$".".scale=Vector3(sin(time), sin(time), sin(time))
	

