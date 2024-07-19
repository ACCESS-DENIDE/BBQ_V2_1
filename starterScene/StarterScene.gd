extends Node

##TODO: Before release enable unused variable and unused parametr warning

# Called when the node enters the scene tree for the first time.
func _ready()->void:
	GlobalData.Initialize()
	Networking.Initialize()
	ModdingApi.Initialize()
	
	SceneProcessor.LoadUI(preload("res://UI/mainMenu/MainMenu.tscn"))
	Networking.SetMultiplayerMode(Networking.MULTIPLAYER_MODE.LAN)



# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta:float)->void:
	pass
