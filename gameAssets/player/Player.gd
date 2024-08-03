extends CharacterBody3D

class_name Player

enum PLAYER_MODE {master=0, puppet=1}

@onready var camera:Camera3D = $Camera
@onready var gun_holder:Node3D = $Gun_holder
@onready var view_vinette:Node3D = $ViewVinette

@export var mode:PLAYER_MODE

var is_special_gun:bool=false
@export var gun:Node3D
@export var special_gun:Node3D

@export var ability:Node3D
@export var recoil_dump:float=1
var ability_cd:int=0

var last_shoot:int=0
var is_shoot_hold:bool=false
var bulets_in_clip:int
var is_reloaded:bool=true

var is_shocked:bool=false
var is_poisoned:bool=false
var is_freezed:bool=false
var is_dead:bool=false

var base_speed:float = 5.0

var is_initiated:bool=false
var network_position:Vector3=Vector3.ZERO
var network_rotation:float=0
var owner_id:int
var recoil_force:Vector3

var is_shoot_btn:bool=false

var gun_animation_player:AnimationPlayer

var hp_max:int
var hp_cur:int

var shield_max:int
var shield_cur:int

var my_team:GameplayProcessor.TEAM

signal on_hp_change(hp:int, hp_max:int)
signal on_shield_change(shield:int, shield_max:int)
signal on_deats
signal on_bulet_change(cur:int, max:int)
signal on_abil_change(cur:int, max:int)

var OID:String=""

func Initialize(new_owner_id:int)->void:
	if(new_owner_id==Networking.GetNetworkID()):
		mode=PLAYER_MODE.master
	else:
		mode=PLAYER_MODE.puppet
	
	
	
	is_initiated=true
	owner_id=new_owner_id
	
	## TODO: Remove debug gun setter
	SetGun(0)
	
	if(mode==PLAYER_MODE.puppet):
		remove_child(camera)
		camera.queue_free()
		camera=null
		
		remove_child(view_vinette)
		view_vinette.queue_free()
		view_vinette=null
	else:
		Networking.AddToChangeReplication(self, "is_shoot_btn", Networking.REPLICATION_MODE.FromOwner)
		Networking.AddToFrameReplication(self, "position", Networking.REPLICATION_MODE.FromOwner)
		Networking.AddToFrameReplication(self, "rotation", Networking.REPLICATION_MODE.FromOwner)
	
	if(Networking.is_server):
		visible=false
		Networking.OneTimeSync(self, "visible")
		Spawn()
	




func Spawn()->void:
	var new_pos:Vector3=GameplayProcessor.RequestRespawn(self).position
	
	new_pos.y=0
	Teleport(new_pos)
	
	visible=true
	Networking.OneTimeSync(self, "visible")
	

func Teleport(new_pos:Vector3)->void:
	if(!Networking.is_server):
		return
	
	if(mode==PLAYER_MODE.master):
		position=new_pos
	else:
		Networking.URPC(self, "GetTeleporRequest", [new_pos])
	

func GetTeleporRequest(arr:Array, caller:int)->void:
	if(Networking.GetServerID()!=caller):
		return
	
	position=arr[0]
	

func Deats()->void:
	on_deats.emit()


func _process(delta:float)->void:
	if(Networking.is_server):
		if(is_shoot_btn):
			Shoot()
		else:
			is_shoot_hold=false
	if(mode==0):
		if(Input.is_action_just_pressed("Primary")):
			is_shoot_btn=true
		if(Input.is_action_just_released("Primary")):
			is_shoot_btn=false
		if(Input.is_action_just_pressed("Reload")):
			if(Networking.is_server):
				StartReload([], Networking.GetServerID())
			else:
				Networking.URPC(self, "StartReload", [])

func _physics_process(delta:float)->void:
	if(!is_initiated):
		return
	if(mode==0):
		var input_dir:Vector2 = Input.get_vector("MoveLeft", "MoveRight", "MoveUp", "MoveDown")
		var direction:Vector3 = ( Vector3(input_dir.x, 0, input_dir.y)).normalized()
		var calculated_speed:float
		calculated_speed=base_speed
		recoil_force.x=move_toward(recoil_force.x, 0, recoil_dump)
		recoil_force.z=move_toward(recoil_force.z, 0, recoil_dump)
		if direction:
			velocity.x = direction.x * calculated_speed
			velocity.z = direction.z * calculated_speed
		else:
			velocity.x = move_toward(velocity.x, 0, calculated_speed)
			velocity.z = move_toward(velocity.z, 0, calculated_speed)
		velocity+=recoil_force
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

func Shoot()->void:
	if(is_freezed):
		return
	if(is_shocked):
		return
	if(is_dead):
		return
	if(is_special_gun):
		special_gun.Shoot(self)
	else:
		if(gun==null):
			##TODO: Add send error to server
			pass
		else:
			var dist:float=gun.effective_distance
			var damage:float=gun.damage
			var spread:float=gun.spread
			var rps:float=gun.rounds_per_second
			var traces_per_shot:int=gun.traces_per_shot
			var recoil:float=gun.recoil
			var is_auto:bool=gun.is_auto
			var is_penetrating:bool=gun.is_penetrating
			
			if(!is_reloaded):
				return
			rps=(1/float(rps))*1000
			if(Time.get_ticks_msec()-last_shoot<rps):
				return
			
			if(is_shoot_hold):
				if(!is_auto):
					return
			else:
				is_shoot_hold=true
			
			if(bulets_in_clip==0):
				StartReload([], owner_id)
				
				gun.EmptyClip()
				return
			
			bulets_in_clip-=1
			
			var rng:RandomNumberGenerator=RandomNumberGenerator.new()
			for i in range(0, traces_per_shot):
				var generated_angle:float=randf_range(-spread, spread)
				var spread_angle:float=generated_angle*PI/180
				var hited:Array=WorldInterraction.Raycast(position, rotation.y+spread_angle, dist, $".", GameplayProcessor.TEAM.NO_TEAM, 1, true, false, true)
				if(hited!=[]):
					for g:Dictionary in hited:
						if(g["collider"].has_method("DealDamage")):
							g["collider"].DealDamage()
			gun.Shoot()
			print(bulets_in_clip)
			if(name==str(Networking.GetServerID())):
				ApplyForce([rotation, recoil], Networking.GetServerID())
			else:
				Networking.URPC(self, "ApplyForce", [rotation, recoil], [owner_id])

func ApplyForce(args:Array, caller:int)->void:
	if(caller!=Networking.GetServerID()):
		return
	recoil_force.x=sin(args[0].y)*args[1]
	recoil_force.z=cos(args[0].y)*args[1]

func SetGun(new_gun_id:int)->void:
	for i in gun_holder.get_children():
		gun_holder.remove_child(i)
		i.queue_free()
	
	var new_gun_node:Node3D=ModdingApi.gun_mods[new_gun_id].instantiate()
	
	gun=new_gun_node
	gun_holder.add_child(new_gun_node)
	var clip_size:int=gun.clip_size
	bulets_in_clip=clip_size
	

func DealDamage()->void:
	print("HIT")


func StartReload(args:Array, caller:int)->void:
	if(caller!=owner_id):
		return
	if(!is_reloaded):
		return
	print("Start Reload")
	is_reloaded=false
	bulets_in_clip=0
	$Timer_folder/Reload_timer.start(gun.reload_time)
	gun.ReloadStart()



func ReloadDone()->void:
	var clip_size:int=gun.clip_size
	bulets_in_clip=clip_size
	is_reloaded=true
	gun.Reloaded()
	print("EndReload")

func AbilityUse()->void:
	if(ability_cd!=0):
		return
	
	ability_cd=ability.reload_base
	## TODO: Guess...
	#ability.Use(self)


