extends CharacterBody3D

class_name Player

enum PLAYER_MODE {master=0, puppet=1}

@onready var camera:Camera3D = $Camera

@export var mode:PLAYER_MODE
var base_speed:float = 5.0

var is_initiated:bool=false
var network_position:Vector3=Vector3.ZERO
var network_rotation:float=0
var owner_id:int

func Initialize(ini_mode:PLAYER_MODE, new_owner_id:int):
	mode=ini_mode
	is_initiated=true
	owner_id=new_owner_id
	if(ini_mode==PLAYER_MODE.puppet):
		remove_child(camera)
		camera.queue_free()
		camera=null
	else:
		Networking.AddToFrameReplication(self, "position", Networking.REPLICATION_MODE.FromOwner)
		Networking.AddToFrameReplication(self, "rotation", Networking.REPLICATION_MODE.FromOwner)

func _physics_process(_delta):
	if(!is_initiated):
		return
	if(mode==0):
		var input_dir:Vector2 = Input.get_vector("MoveLeft", "MoveRight", "MoveUp", "MoveDown")
		var direction:Vector3 = ( Vector3(input_dir.x, 0, input_dir.y)).normalized()
		var calculated_speed:float
		calculated_speed=base_speed
		if direction:
			velocity.x = direction.x * calculated_speed
			velocity.z = direction.z * calculated_speed
		else:
			velocity.x = move_toward(velocity.x, 0, calculated_speed)
			velocity.z = move_toward(velocity.z, 0, calculated_speed)
		move_and_slide()
		
		var new_rot:Vector3=Vector3.ZERO
		var mouse_pos:Vector2=get_viewport().get_mouse_position()
		var view_rect:Vector2=get_viewport().get_visible_rect().size
		
		var calculated_mouse_pos:Vector2=mouse_pos-view_rect/2
		
		if(calculated_mouse_pos.x<0):
			new_rot.y=asin(calculated_mouse_pos.normalized().y)+(PI/2)
		else:
			new_rot.y=asin(0-calculated_mouse_pos.normalized().y)+(PI/2)-PI
		
		rotation=new_rot
		camera.rotation.y=0-new_rot.y
		

func Shoot():
	
	pass


