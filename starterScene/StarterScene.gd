extends Node

##TODO: Before release enable unused variable and unused parametr warning

## TODO Complete shader list here
@export var compilable_shaders:Array[ShaderMaterial]
@onready var shader_core:MeshInstance3D = $ShaderCore

# Called when the node enters the scene tree for the first time.
func _ready()->void:
	
	
	GlobalData.Initialize()
	Networking.Initialize()
	ModdingApi.Initialize()
	
	
	
	
	SceneProcessor.LoadUI(preload("res://UI/mainMenu/MainMenu.tscn"))
	Networking.SetMultiplayerMode(Networking.MULTIPLAYER_MODE.LAN)

var counter:int=0

func _process(delta:float)->void:
	shader_core.set_surface_override_material(0, compilable_shaders[counter])
	counter+=1
	if(compilable_shaders.size()<=counter):
		get_parent().remove_child(self)
		queue_free()

