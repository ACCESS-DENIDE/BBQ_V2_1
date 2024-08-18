extends Node3D

class_name core

@export var lifetime:float
@export var color_grad:Gradient
@onready var radial_progress: RadialProgress = $TimerView/SubViewport/RadialProgress
@onready var sphere: MeshInstance3D = $Sphere

var lifetime_max:float=0
var material:ShaderMaterial
var is_enabled:bool=false

var holder:int=-1

var OID:String

func _ready() -> void:
	radial_progress.max_value=lifetime
	radial_progress.progress=lifetime
	lifetime_max=lifetime
	material=sphere.get_active_material(0)
	
	


func _process(delta: float) -> void:
	
	if(is_enabled):
		
		if(Networking.is_server):
			Networking.OneTimeSync(self, "position")
		lifetime-=delta
		radial_progress.progress=lifetime
		var offset:float=lifetime/lifetime_max
		material.set_shader_parameter("modelColor", color_grad.sample(offset))
		if(lifetime<=0):
			if(!Networking.is_server):
				return
			var map:Node3D=SceneProcessor.loaded_scene
			if(GameplayProcessor.shuffled_game_obj_spawners.size()==0):
				GameplayProcessor.shuffled_game_obj_spawners.append_array(GameplayProcessor.game_obj_spawners)
				GameplayProcessor.shuffled_game_obj_spawners.shuffle()
			map.Spawn("core", "core"+str(randi()), 2, GameplayProcessor.shuffled_game_obj_spawners.pop_front().position)
			map.DespawnByRef(self)


func OnInterract(id: int) -> void:
	is_enabled=true
	
	for i:Player in GameplayProcessor.GetPlayers():
		i.SetCompassTarget(self)
	
	Networking.URPC(self, "Interract", [])
	var interractor:Player=GameplayProcessor.GetPlayerWithID(id)
	
	if(holder!=-1):
		var holder_ref:Player=GameplayProcessor.GetPlayerWithID(holder)
		holder_ref.DropBP()
	
	
	
	if(holder!=id):
		holder=id
		interractor.AddToBP(self)
	else:
		holder=-1

func Interract(arr:Array, caller:int)->void:
	if(caller!=Networking.GetServerID()):
		return
	
	
	is_enabled=true
