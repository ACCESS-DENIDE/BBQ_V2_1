extends CharacterBody3D

class_name Player

enum PLAYER_MODE {master=0, puppet=1}

@onready var camera:Camera3D = $Camera
@onready var gun_holder:Node3D = $Gun_holder
@onready var view_vinette:Node3D = $ViewVinette
@onready var shieldbreak:Node3D = $Shieldbreak
@onready var ability_holder:Node3D = $Ability_holder
@onready var interraction_area:Area3D = $InterractionArea

@onready var backpack: Node3D = $BackPack

@export var recoil_dump:float=1
@export var base_speed:float = 50.0

@export var max_fov:float=95
@export var min_fov:float=10
@export var fov_step:float=10

@export var loadeble_models:Array[PlayerModel]

var mode:PLAYER_MODE
var team:GameplayProcessor.TEAM


var is_special_gun:bool=false
var gun:Node3D
var special_gun:Node3D

var ability:Node3D
var ability_cd:int=0

var is_shoot_btn:bool=false
var is_interraction_btn:bool=false


@export var hp_max:int
var hp_cur:float

@export var shield_max:int
@export var shield_regen_base:float
var shield_cur:float


@export var super_rubles:int=1000


var max_bulets_modifier:int=0
var max_shield_modifier:int=0
var max_hp_modifier:int=0
var shield_regen_modifier:float=0
var max_blinl_modifier:int=0
var crit_chance:float=0
var crit_multiplyer:float=1.5
var speed_modif:float=1
var dodge_chance:float=0

var blink_cd_time_decreaser:float=1
var rps_cd_time_decreaser:float=1
var reload_cd_time_decreaser:float=1


var poison_chance:float=0
var shock_chance:float=0
var frost_chance:float=0


var blink_multiplyer:int=50
var blink_count:int
var max_blink:int=1
var is_blink:bool=false

var is_recharged:bool=false


var last_shoot:int=0
var is_shoot_hold:bool=false
var bulets_in_clip:int
var clip_size:int
var is_reloaded:bool=true

var is_shocked:bool=false
var is_poisoned:bool=false
var poison_damage:float=0
var is_freezed:bool=false
var is_dead:bool=false
var is_invincible:bool=false
var is_invisible:bool=false


var is_initiated:bool=false
var owner_id:int
var recoil_force:Vector3
var shader_materials:Array[ShaderMaterial]=[]
var anim_player:AnimationPlayer=null

var kill_count:int=0



var items:Array[int]


var display_name:String

var item_in_store:Node3D=null

signal on_hp_change(hp:float, hp_max:int)
signal on_shield_change(shield:float, shield_max:int)
signal on_death
signal on_bulet_change(cur:int, max:int)
signal on_abil_change(cur:int)
signal on_gold_change(cur:int)
signal on_blink_change(cur:int, max:int)

var OID:String=""

func LoadModel(id:int)->void:
	var new_model:Node3D=loadeble_models[id].player_scene.instantiate()
	add_child(new_model)
	for i:String in loadeble_models[id].path_to_materials:
		shader_materials.append(new_model.get_node(i).get_active_material(0))
	
	anim_player=new_model.get_node(loadeble_models[id].path_to_anim_player)
	

func Initialize(new_owner_id:int, team_set:GameplayProcessor.TEAM, displ_name:String="")->void:
	kill_count=0
	
	var model_id:int=0
	
	match team_set:
		GameplayProcessor.TEAM.BLUE:
			model_id=1
		GameplayProcessor.TEAM.RED:
			model_id=0
	
	LoadModel(model_id)
	owner_id=new_owner_id
	
	if(new_owner_id==Networking.GetNetworkID()):
		mode=PLAYER_MODE.master
		camera.current=true
		GameplayProcessor.client_master=self
	else:
		mode=PLAYER_MODE.puppet
	
	if(Networking.is_server):
		items.clear()
		for i in range(-1,Item.GetAllID()):
			items.append(0)
		
		display_name=displ_name
		visible=false
		Networking.OneTimeSync(self, "visible")
		Networking.AddToFrameReplication(self, "blink_count", Networking.REPLICATION_MODE.FromServer)
	
	team=team_set
	
	is_initiated=true
	
	
	if(mode==PLAYER_MODE.puppet):
		remove_child(camera)
		camera.queue_free()
		camera=null
		
		remove_child(view_vinette)
		view_vinette.queue_free()
		view_vinette=null
		
	else:
		SceneProcessor.LoadUI(preload("res://UI/inGameUI/inGameUI.tscn"))
		Networking.AddToChangeReplication(self, "is_shoot_btn", Networking.REPLICATION_MODE.FromOwner)
		Networking.AddToFrameReplication(self, "position", Networking.REPLICATION_MODE.FromOwner)
		Networking.AddToFrameReplication(self, "rotation", Networking.REPLICATION_MODE.FromOwner)
		
		Networking.URPC(self, "MasterInitiated", [])
		if(Networking.is_server):
			MasterInitiated([], Networking.GetServerID())
		
		GameplayProcessor.RequestGameData()
		
		
		
		
	
	
	
	
	

func RecalculateBonuses()->void:
	if(!Networking.is_server):
		return
	
	speed_modif=1+(0.3*items[0])
	max_blinl_modifier=items[1]
	blink_cd_time_decreaser=pow((1-0.2), items[2])
	max_hp_modifier=items[3]*10
	max_shield_modifier=items[4]*25
	shield_regen_modifier=items[5]*10
	crit_chance=pow((1-0.1), items[6])
	poison_chance=pow((1-0.1), items[7])
	crit_multiplyer=1.5+(items[8]*0.5)
	frost_chance=pow((1-0.1), items[9])
	shock_chance=pow((1-0.1), items[10])
	dodge_chance=pow((1-0.1), items[11])
	max_bulets_modifier=items[12]
	rps_cd_time_decreaser=pow((1-0.2), items[13])
	reload_cd_time_decreaser=pow((1-0.2), items[14])
	
	
	var ui:Control=SceneProcessor.loaded_ui
	var params:Array=[]
	
	params.append(speed_modif)
	params.append(max_blinl_modifier)
	params.append(blink_cd_time_decreaser)
	params.append(max_hp_modifier)
	params.append(max_shield_modifier)
	params.append(shield_regen_modifier)
	params.append(crit_chance)
	params.append(poison_chance)
	params.append(crit_multiplyer)
	params.append(frost_chance)
	params.append(shock_chance)
	params.append(dodge_chance)
	params.append(max_bulets_modifier)
	params.append(rps_cd_time_decreaser)
	params.append(reload_cd_time_decreaser)
	
	if(ui==null):
		return
	if(owner_id==Networking.GetServerID()):
		ui.DisplayStats(params, owner_id)
	else:
		Networking.URPC(ui, "DisplayStats", params, [owner_id])
	is_recharged=true
	BlinkCD()

func RequestBuy(price:int, success_path:String, success_func:String, param:int)->void:
	if(Networking.is_server):
		GetBuyRequest([price, success_path, success_func, param], owner_id)
	else:
		Networking.URPC(self, "GetBuyRequest", [price, success_path, success_func, param])
	
	

func GetBuyRequest(arr:Array, caller:int)->void:
	if(caller!=owner_id):
		return
	
	if(super_rubles<arr[0]):
		return
	else:
		super_rubles-=arr[0]
		var success_execute:Node3D=get_node(arr[1])
		success_execute.call(arr[2], arr[3])
		on_gold_change.emit(super_rubles)
	UpdateUI()


func MasterInitiated(arr:Array, caller:int)->void:
	if(caller!=owner_id):
		return
	
	if(!Networking.is_server):
		return
	
	var map:Node3D=SceneProcessor.loaded_scene
	
	for i in map.get_node("Player_holder").get_children():
		i.ProcessSyncRequest([], caller)
	
	Spawn()
	


func Spawn()->void:
	if(owner_id==Networking.GetServerID()):
		GetSetMouse([], owner_id)
	else:
		Networking.URPC(self, "GetSetMouse", [], [owner_id])
	var new_pos:Vector3=GameplayProcessor.RequestRespawn(self).position
	RecalculateBonuses()
	is_dead=false
	Networking.OneTimeSync(self, "is_dead")
	new_pos.y=0
	Teleport(new_pos)
	
	visible=true
	Networking.OneTimeSync(self, "visible")
	
	hp_cur=hp_max+max_hp_modifier
	shield_cur=shield_max+max_shield_modifier
	
	on_hp_change.emit(hp_cur, hp_max+max_hp_modifier)
	on_shield_change.emit(shield_cur, shield_max+max_shield_modifier)
	UpdateUI()
	BlinkCD()

func Teleport(new_pos:Vector3)->void:
	if(!Networking.is_server):
		return
	
	if(mode==PLAYER_MODE.master):
		position=new_pos
	else:
		Networking.URPC(self, "GetTeleporRequest", [new_pos], [owner_id])
	

func GetTeleporRequest(arr:Array, caller:int)->void:
	if(Networking.GetServerID()!=caller):
		return
	position=arr[0]
	

func Death()->void:
	is_dead=true
	poison_damage=0
	is_poisoned=false
	is_shocked=false
	is_freezed=false
	DropBP()
	Networking.OneTimeSync(self, "is_dead")
	var tele_pos:Vector3=position
	tele_pos.y=-100
	Teleport(tele_pos)
	$Timer_folder/ReviveTimer.start()
	
	if(owner_id==Networking.GetServerID()):
		GetOpenDeath([], owner_id)
	else:
		Networking.URPC(self, "GetOpenDeath", [], [owner_id])
	visible=false
	Networking.OneTimeSync(self, "visible")
	
	var rng:RandomNumberGenerator=RandomNumberGenerator.new()
	
	var item_id:int=0
	for i in items:
		if(i>0):
			if(rng.randi_range(1, 3)==1):
				for g in range(0, ceil(float(i)/3)):
					RemoveItem(item_id)
		item_id+=1
	
	
	on_death.emit()
	UpdateUI()



func GetOpenDeath(arr:Array, caller:int)->void:
	
	if(caller!=Networking.GetServerID()):
		return
	SceneProcessor.ClearMouse()
	camera.position.y+=100
	SceneProcessor.LoadOverlay(preload("res://UI/dead/Dead.tscn"))
	


func GetSetMouse(arr:Array, caller:int)->void:
	camera.position.y-=100
	if(caller!=Networking.GetServerID()):
		return
	
	
	if(SceneProcessor.loaded_ovl==null):
		SceneProcessor.LoadMouse(preload("res://UI/inGameCursor/InGameCursor.tscn"))
	




func _process(delta:float)->void:
	if(!is_initiated):
		return
	if(is_dead):
		return
	if(Networking.is_server):
		if(is_shoot_btn):
			Shoot()
		else:
			is_shoot_hold=false
		
		if(is_poisoned):
			hp_cur-=poison_damage*delta
			if(hp_cur<=0):
				Death()
				SendKillFeed(display_name, "poison")
			on_hp_change.emit(hp_cur, hp_max+max_hp_modifier)
		
		if(is_recharged):
			shield_cur+=(shield_regen_base+shield_regen_modifier)*delta
			if(shield_cur>shield_max+max_shield_modifier):
				shield_cur=shield_max+max_shield_modifier
				is_recharged=false
			on_shield_change.emit(shield_cur, shield_max+max_shield_modifier)
		UpdateUI()
	var closest_dist:float=999999999
	var closest_interr:Node3D=null
	var highest_prior:int=-999999
	for i in interraction_area.get_overlapping_bodies():
		if(i.is_in_group("interractive")):
			for g in i.get_children():
				if(g.is_in_group("component")):
					if(g.priority>=highest_prior):
						if(highest_prior<g.priority):
							highest_prior=g.priority
							closest_dist=999999999
						if((i.position-position).length()<closest_dist):
							closest_dist=(i.position-position).length()
							closest_interr=i
	
	if(closest_interr!=null):
		var displ_name:String=""
		for i in closest_interr.get_children():
			if(i.is_in_group("component")):
				displ_name=i.interractor_name
				if(is_interraction_btn):
					i.Interract(owner_id)
					is_interraction_btn=false
		
		
		var mouse_ovl:Control=SceneProcessor.loaded_mouse
		
		if(mouse_ovl!=null && owner_id==Networking.GetNetworkID()):
			mouse_ovl.ShowInterractorTip(true, displ_name)
			pass
			
	else:
		is_interraction_btn=false
		
		if(mode!=PLAYER_MODE.master):
			return
		var mouse_ovl:Control=SceneProcessor.loaded_mouse
		if(mouse_ovl!=null):
			mouse_ovl.ShowInterractorTip(false)
		
		
		
	if(mode==0):
		if(Input.is_action_just_pressed("Blink")):
			if(blink_count>0):
				is_blink=true
		if(Input.is_action_just_pressed("Primary")):
			if(SceneProcessor.loaded_ovl==null):
				is_shoot_btn=true
		if(Input.is_action_just_released("Primary")):
			is_shoot_btn=false
		if(Input.is_action_just_pressed("Reload")):
			if(Networking.is_server):
				StartReload([], Networking.GetServerID())
			else:
				Networking.URPC(self, "StartReload", [])
		if(Input.is_action_just_pressed("Ability")):
			if(Networking.is_server):
				AbilityUse([], Networking.GetServerID())
			else:
				Networking.URPC(self, "AbilityUse", [])
		if(Input.is_action_just_pressed("Interract")):
			if(Networking.is_server):
				if(is_shocked):
					return
				is_interraction_btn=true
			else:
				Networking.URPC(self, "EnableInterractor", [])
		if(Input.is_action_just_pressed("ZoomIn")):
			if(camera.fov-fov_step>=min_fov):
				camera.fov-=fov_step
		if(Input.is_action_just_pressed("ZoomOut")):
			if(camera.fov+fov_step<=max_fov):
				camera.fov+=fov_step

func Blinked(arr:Array, caller:int)->void:
	if(caller!=owner_id):
		return
	
	blink_count-=1
	$Timer_folder/BlinkCD.start(blink_cd_time_decreaser)
	

func BlinkCD()->void:
	blink_count+=1
	if(blink_count>max_blink+max_blinl_modifier):
		blink_count=max_blink+max_blinl_modifier
	on_blink_change.emit(blink_count, max_blink+max_blinl_modifier)
	if(blink_count<max_blink+max_blinl_modifier):
		$Timer_folder/BlinkCD.start(blink_cd_time_decreaser)
	


func EnableInterractor(arr:Array, caller:int)->void:
	if(caller!=owner_id):
		return
	
	if(is_shocked):
		return
	
	is_interraction_btn=true
	


func _physics_process(delta:float)->void:
	if(!is_initiated):
		return
	if(is_dead):
		return
	if(mode==0):
		if(is_freezed):
			return
		var input_dir:Vector2 = Input.get_vector("MoveLeft", "MoveRight", "MoveUp", "MoveDown")
		var direction:Vector3 = ( Vector3(input_dir.x, 0, input_dir.y)).normalized()
		var calculated_speed:float
		calculated_speed=base_speed*delta*speed_modif
		if(is_blink):
			calculated_speed=calculated_speed*blink_multiplyer
			is_blink=false
			on_blink_change.emit(blink_count, max_blink+max_blinl_modifier)
			if(owner_id==Networking.GetServerID()):
				Blinked([], owner_id)
			else:
				Networking.URPC(self, "Blinked", [])
			
		recoil_force.x=move_toward(recoil_force.x, 0, recoil_dump)
		recoil_force.z=move_toward(recoil_force.z, 0, recoil_dump)
		if direction:
			velocity.x = direction.x * calculated_speed
			velocity.z = direction.z * calculated_speed
			RequestPlayAnim("Main_Rig|Run")
		else:
			velocity.x = move_toward(velocity.x, 0, calculated_speed)
			velocity.z = move_toward(velocity.z, 0, calculated_speed)
			RequestPlayAnim("Idle_001")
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
	
	
	if(Networking.is_server):
		if(item_in_store!=null):
			item_in_store.position=backpack.global_position
	


func SetCompassTarget(new_target:Node3D)->void:
	if(owner_id==Networking.GetServerID()):
		GetSetTarget([new_target.get_path(), true], Networking.GetServerID())
	else:
		Networking.URPC(self, "GetSetTarget", [new_target.get_path(), true], [owner_id])

func GetSetTarget(arr:Array, caller:int)->void:
	var ui:Control=SceneProcessor.loaded_ui
	if(arr[1]):
		ui.SetCompassTarget(get_node(arr[0]))
	else:
		ui.DropTarget()

func DropCompassTarget()->void:
	if(owner_id==Networking.GetServerID()):
		GetSetTarget([null, false], Networking.GetServerID())
	else:
		Networking.URPC(self, "GetSetTarget", [null, false], [owner_id])


func Shoot()->void:
	if(is_freezed):
		return
	if(is_shocked):
		return
	if(is_dead):
		return
	if(is_special_gun):
		
		var params:Array=[]
		
		params.append(speed_modif)
		params.append(max_blinl_modifier)
		params.append(blink_cd_time_decreaser)
		params.append(max_hp_modifier)
		params.append(max_shield_modifier)
		params.append(shield_regen_modifier)
		params.append(crit_chance)
		params.append(poison_chance)
		params.append(crit_multiplyer)
		params.append(frost_chance)
		params.append(shock_chance)
		params.append(dodge_chance)
		params.append(max_bulets_modifier)
		params.append(rps_cd_time_decreaser)
		params.append(reload_cd_time_decreaser)
		
		var ret_arr:Array[int]=special_gun.Shoot(self, params)
		
		bulets_in_clip=ret_arr[0]
		clip_size=ret_arr[1]
		
		on_bulet_change.emit(bulets_in_clip, clip_size)
		UpdateUI()
		
	else:
		if(gun==null):
			return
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
			if(Time.get_ticks_msec()-last_shoot<rps*rps_cd_time_decreaser):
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
			
			on_bulet_change.emit(bulets_in_clip, clip_size+max_bulets_modifier)
			UpdateUI()
			var rng:RandomNumberGenerator=RandomNumberGenerator.new()
			for i in range(0, traces_per_shot):
				var generated_angle:float=rng.randf_range(-spread/2, spread/2)
				var spread_angle:float=generated_angle*PI/180
				var hited:Array=WorldInterraction.Raycast(position, rotation.y+spread_angle, dist, $".", GameplayProcessor.TEAM.NO_TEAM, 1, true)
				if(hited!=[]):
					for g:Dictionary in hited:
						if(g["collider"].has_method("DealDamage")):
							var crit_check:float=rng.randf_range(0, 1)
							var calculated_damage:float=gun.damage
							if(crit_check>crit_chance):
								calculated_damage=calculated_damage*crit_multiplyer
							var poison_check:float=rng.randf_range(0, 1)
							var has_poison:float=false
							if(poison_check>poison_chance):
								has_poison=true
							var shock_check:float=rng.randf_range(0, 1)
							var has_shock:float=false
							if(shock_check>shock_chance):
								has_shock=true
							var frost_check:float=rng.randf_range(0, 1)
							var has_frost:float=false
							if(frost_check>frost_chance):
								has_frost=true
							
							g["collider"].DealDamage(calculated_damage, self, gun.is_penetrating, has_shock, has_frost, has_poison)
			gun.Shoot()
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
	if(!Networking.is_server):
		return
	for i in gun_holder.get_children():
		gun_holder.remove_child(i)
		i.queue_free()
	
	var new_gun_node:Node3D=ModdingApi.gun_mods[new_gun_id].instantiate()
	
	gun=new_gun_node
	gun_holder.add_child(new_gun_node)
	clip_size=gun.clip_size
	
	bulets_in_clip=clip_size+max_bulets_modifier
	
	on_bulet_change.emit(bulets_in_clip, clip_size)
	if(Networking.GetServerID()==owner_id):
		var ui:Control=SceneProcessor.loaded_ui
		ui.SetGun(new_gun_node.display_name)
	
	Networking.URPC(self, "CliSetGun", [new_gun_id])
	


func CliSetGun(arr:Array, caller:int)->void:
	if(Networking.GetServerID()!=caller):
		return
	
	
	for i in gun_holder.get_children():
		gun_holder.remove_child(i)
		i.queue_free()
	
	var new_gun_node:Node3D=ModdingApi.gun_mods[arr[0]].instantiate()
	
	gun=new_gun_node
	gun_holder.add_child(new_gun_node)
	
	var ui:Control=SceneProcessor.loaded_ui
	ui.SetGun(new_gun_node.display_name)
	


func OnKill()->void:
	ability_cd-=1
	kill_count+=1
	super_rubles+=100
	
	on_abil_change.emit(ability_cd)
	on_gold_change.emit(super_rubles)
	UpdateUI()

func RechargeDone()->void:
	is_recharged=true


func Heal(val:int)->void:
	
	hp_cur+=val
	if(hp_cur>hp_max+max_hp_modifier):
		hp_cur=hp_max+max_hp_modifier
	
	on_hp_change.emit(hp_cur, hp_max+max_hp_modifier)


func DealDamage(damage:int, dealer:Player, is_pierce:bool, has_shock:bool=false, has_frost:bool=false, has_poison:bool=false)->void:
	if(is_dead):
		return
	if(is_invincible):
		return
	var rng:RandomNumberGenerator=RandomNumberGenerator.new()
	var dodge_check:float=rng.randf_range(0, 1)
	
	if(has_poison):
		is_poisoned=true
		poison_damage+=float(damage)/10
		$Timer_folder/PoisonTime.start()
	
	if(has_shock):
		is_shocked=true
		$Timer_folder/ShockTimer.start()
	
	if(has_frost):
		is_freezed=true
		$Timer_folder/FrostTimer.start()
	
	
	if(dodge_check>dodge_chance):
		return
	is_recharged=false
	if(shield_cur==0):
		hp_cur-=damage
		if(hp_cur<=0):
			Death()
			SendKillFeed(display_name, dealer.display_name)
			dealer.OnKill()
		on_hp_change.emit(hp_cur, hp_max+max_hp_modifier)
		return
	
	
	var remained_damage:float=damage-shield_cur
	
	
	
	shield_cur-=damage
	if(shield_cur<=0):
		shieldbreak.Emmit()
		shield_cur=0
		
		if(is_pierce && remained_damage>0):
			hp_cur-=floor(remained_damage)
			if(hp_cur<=0):
				Death()
				SendKillFeed(display_name, dealer.display_name)
				dealer.OnKill()
			on_hp_change.emit(hp_cur, hp_max+max_hp_modifier)
	on_shield_change.emit(shield_cur, shield_max+max_shield_modifier)
	
	
	$Timer_folder/Recharge.start()
	UpdateUI()

func SendKillFeed(killer:String, by:String)->void:
	GetKilFeed([killer, by], Networking.GetServerID())
	Networking.URPC(self, "GetKilFeed", [killer, by])

func GetKilFeed(arr:Array, caller:int)->void:
	if(Networking.GetServerID()!=caller):
		return
	
	var ui:Control=SceneProcessor.loaded_ui
	if(ui==null):
		return
	ui.AddKillFeed(arr[0], arr[1])
	
	

func StartReload(args:Array, caller:int)->void:
	if(caller!=owner_id):
		return
	if(!is_reloaded):
		return
	
	is_reloaded=false
	bulets_in_clip=0
	on_bulet_change.emit(0, clip_size+max_bulets_modifier)
	$Timer_folder/Reload_timer.start(gun.reload_time*reload_cd_time_decreaser)
	gun.ReloadStart()
	UpdateUI()


func PoisonEnd()->void:
	is_poisoned=false
	poison_damage=0

func ShockEnd()->void:
	is_shocked=false


func FrostEnd()->void:
	is_freezed=false

func ReloadDone()->void:
	
	bulets_in_clip=clip_size+max_bulets_modifier
	on_bulet_change.emit(bulets_in_clip, clip_size+max_bulets_modifier)
	is_reloaded=true
	gun.Reloaded()
	UpdateUI()

func SetAbility(ability_index:int)->void:
	if(!Networking.is_server):
		return
	for i in ability_holder.get_children():
		ability_holder.remove_child(i)
		i.queue_free()
	
	var new_abil:Node3D=ModdingApi.ability_mods[ability_index].instantiate()
	
	ability=new_abil
	ability_holder.add_child(new_abil)
	ability_cd=0
	on_abil_change.emit(ability_cd)
	UpdateUI()


func AbilityUse(arr:Array, caller:int)->void:
	
	if(caller!=owner_id):
		return
	
	if(is_shocked):
		return
	
	if(ability==null):
		return
	
	if(ability_cd>0):
		return
	
	ability_cd=ability.reload_base
	on_abil_change.emit(ability_cd)
	UpdateUI()
	ability.Use(self)


func ProcessSyncRequest(arr:Array, caller:int)->void:
	
	if(is_invincible):
		Networking.URPC(self, "PopulateCoverRec", [true], [caller])
	
	if(is_invisible):
		if(GameplayProcessor.GetAllyID(team).has(caller)):
			Networking.URPC(self, "GetTransperent", [true], [caller])
		else:
			Networking.URPC(self, "GetInvisible", [true], [caller])

func RequestPlayAnim(anim_name:String)->void:
	if(owner_id==Networking.GetServerID()):
		PlayAnim([anim_name], owner_id)
	else:
		Networking.URPC(self, "PlayAnim", [anim_name])

func PlayAnim(arr:Array, caller:int)->void:
	if(caller!=owner_id):
		return
	if(!Networking.is_server):
		return
	anim_player.play(arr[0])
	Networking.URPC(self, "AnimRec", [arr[0]])


func AnimRec(arr:Array, caller:int)->void:
	if(caller!=Networking.GetServerID()):
		return
	
	anim_player.play(arr[0])
	


func MakeInvincible(time:float)->void:
	print(owner_id)
	for i in shader_materials:
		i.set_shader_parameter("is_in_cover", true)
	Networking.URPC(self, "PopulateCoverRec", [true])
	$Timer_folder/Invincible_timer.start(time)
	is_invincible=true

func PopulateCoverRec(arr:Array, caller:int)->void:
	if(Networking.GetServerID()!=caller):
		return
	for i in shader_materials:
		i.set_shader_parameter("is_in_cover", arr[0])



func InvincibleEnd()->void:
	is_invincible=false
	for i in shader_materials:
		i.set_shader_parameter("is_in_cover", false)
	Networking.URPC(self, "PopulateCoverRec", [false])
	

func AddItem(item_id:int)->void:
	items[item_id]+=1
	RecalculateBonuses()

func RemoveItem(item_id:int)->void:
	items[item_id]-=1
	if(items[item_id]<0):
		items[item_id]=0
	RecalculateBonuses()



func MakeInvisible(time:float)->void:
	for i in GameplayProcessor.GetAllyID(team):
		if(i!=Networking.GetServerID()):
			Networking.URPC(self, "GetTransperent", [true], [i])
		else:
			GetTransperent([true], Networking.GetServerID())
	
	for i in GameplayProcessor.GetEnemyID(team):
		if(i==owner_id):
			if(i!=Networking.GetServerID()):
				Networking.URPC(self, "GetTransperent", [true], [i])
			else:
				GetTransperent([true], Networking.GetServerID())
		else:
			
			if(i!=Networking.GetServerID()):
				Networking.URPC(self, "GetInvisible", [true], [i])
			else:
				GetInvisible([true], Networking.GetServerID())
		
	$Timer_folder/Invisible_timer.start(time)
	is_invisible=true

func GetTransperent(arr:Array, caller:int)->void:
	if(Networking.GetServerID()!=caller):
		return
	for i in shader_materials:
		i.set_shader_parameter("is_in_transperent", arr[0])
	

func GetInvisible(arr:Array, caller:int)->void:
	if(Networking.GetServerID()!=caller):
		return
	
	visible=!arr[0]
	


func InvisibleEnd()->void:
	is_invincible=false
	visible=true
	for i in shader_materials:
		i.set_shader_parameter("is_in_transperent", false)
	Networking.URPC(self, "GetInvisible", [false])
	Networking.URPC(self, "GetTransperent", [false])
	







func OnExitInterraction(body:Node3D)->void:
	if(mode!=PLAYER_MODE.master):
		return
	var mouse_ovl:Control=SceneProcessor.loaded_mouse
	if(mouse_ovl!=null):
		mouse_ovl.ShowInterractorTip(false)
	else:
		SceneProcessor.LoadMouse(preload("res://UI/inGameCursor/InGameCursor.tscn"))
	SceneProcessor.ClearOverlay()
	


func UpdateUI()->void:
	if(!Networking.is_server):
		return
	var data_arr:Array=[]
	data_arr.append(hp_cur)
	data_arr.append(hp_max+max_hp_modifier)
	data_arr.append(shield_cur)
	data_arr.append(shield_max+max_shield_modifier)
	data_arr.append(bulets_in_clip)
	data_arr.append(clip_size+max_bulets_modifier)
	data_arr.append(ability_cd)
	data_arr.append(super_rubles)
	
	if(owner_id==Networking.GetServerID()):
		GetUIUpdate(data_arr, owner_id)
	else:
		Networking.URPC(self, "GetUIUpdate", data_arr, [owner_id])
	

func GetUIUpdate(arr:Array, caller:int)->void:
	
	if(caller!=Networking.GetServerID()):
		return
	
	var ui:Control=SceneProcessor.loaded_ui
	if(ui==null):
		return
	ui.UpdateUI(arr)
	
	


func DropBP()->void:
	if(item_in_store==null):
		return
	
	var item:Node3D=item_in_store
	
	
	item.position.y=0
	item_in_store=null
	

func AddToBP(item:Node3D)->void:
	DropBP()
	item_in_store=item
