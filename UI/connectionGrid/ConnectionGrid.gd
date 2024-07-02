extends Control

@onready var ip_text:TextEdit = $GridContainer/IP_text
@onready var port_text:TextEdit = $GridContainer/Port_text


func OnHostPress():
	Networking.HostLobby({"max_players":32, "port":int(port_text.text)})
	SceneProcessor.ClearUI()
	SceneProcessor.LoadScene(preload("res://scenes/inGameScene/InGameScene.tscn"))
	SceneProcessor.loaded_scene.AddPlayer(Networking.net_id)

func OnConnectPress():
	Networking.ConnectToLobby({"ip":ip_text.text, "port":int(port_text.text)})
	SceneProcessor.ClearUI()
	SceneProcessor.LoadScene(preload("res://scenes/inGameScene/InGameScene.tscn"))
