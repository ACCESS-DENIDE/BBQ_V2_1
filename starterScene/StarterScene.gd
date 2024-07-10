extends Node


# Called when the node enters the scene tree for the first time.
func _ready():
	GlobalData.Initialize()
	Networking.Initialize()
	ModdingApi.Initialize()
	
	SceneProcessor.LoadUI(preload("res://UI/mainMenu/MainMenu.tscn"))
	Networking.SetMultiplayerMode(Networking.MULTIPLAYER_MODE.LAN)
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta):
	pass
