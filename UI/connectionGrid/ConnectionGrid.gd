extends Control

@onready var ip_text:TextEdit = $GridContainer/IP_text
@onready var port_text:TextEdit = $GridContainer/Port_text

var found_arr:Array

func OnHostPress():
	Networking.HostLobby({"max_players":32, "port":int(port_text.text)})
	SceneProcessor.ClearUI()
	SceneProcessor.LoadScene(preload("res://scenes/inGameScene/InGameScene.tscn"))
	SceneProcessor.loaded_scene.AddPlayer(Networking.net_id)

func OnConnectPress():
	Networking.ConnectToLobby({"ip":ip_text.text, "port":int(port_text.text)})
	SceneProcessor.ClearUI()
	SceneProcessor.LoadScene(preload("res://scenes/inGameScene/InGameScene.tscn"))


func OnConnectSteamPress():
	Networking.SetMultiplayerMode(Networking.MULTIPLAYER_MODE.Steamworks)
	Networking.ConnectToListedLobby($SteamConnector/ItemList.get_selected_items()[0])
	SceneProcessor.LoadScene(preload("res://scenes/inGameScene/InGameScene.tscn"))
	pass # Replace with function body.


func OnCreatePress():
	Networking.SetMultiplayerMode(Networking.MULTIPLAYER_MODE.Steamworks)
	Networking.HostLobby({"display_name":$SteamConnector/TextEdit.text, "max_players":32, "stat":SteamNet.LOBBY_STATUS.Invisible})
	SceneProcessor.LoadScene(preload("res://scenes/inGameScene/InGameScene.tscn"))
	SceneProcessor.loaded_scene.AddPlayer(Networking.net_id)


func OnSearchPress():
	Networking.SetMultiplayerMode(Networking.MULTIPLAYER_MODE.Steamworks)
	Networking.StartLobbySearch($SteamConnector/TextEdit.text, SteamNet.SEARCH_DIST.Worldwide, $SteamConnector/ItemList)
	pass # Replace with function body.

