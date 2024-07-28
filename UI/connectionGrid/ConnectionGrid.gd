extends Control

@onready var ip_text:TextEdit = $GridContainer/IP_text
@onready var port_text:TextEdit = $GridContainer/Port_text

var found_arr:Array

func OnHostPress()->void:
	Networking.HostLobby({"max_players":32, "port":int(port_text.text)})
	SceneProcessor.LoadUI(preload("res://UI/lobby/LobbyUI.tscn"))


func OnConnectPress()->void:
	Networking.ConnectToLobby({"ip":ip_text.text, "port":int(port_text.text)})
	SceneProcessor.LoadUI(preload("res://UI/lobby/LobbyUI.tscn"))


func OnConnectSteamPress()->void:
	Networking.SetMultiplayerMode(Networking.MULTIPLAYER_MODE.Steamworks)
	Networking.ConnectToListedLobby($SteamConnector/ItemList.get_selected_items()[0])
	SceneProcessor.LoadUI(preload("res://UI/lobby/LobbyUI.tscn"))


func OnCreatePress()->void:
	Networking.SetMultiplayerMode(Networking.MULTIPLAYER_MODE.Steamworks)
	Networking.HostLobby({"display_name":$SteamConnector/TextEdit.text, "max_players":32, "stat":SteamNet.LOBBY_STATUS.Invisible})
	SceneProcessor.LoadUI(preload("res://UI/lobby/LobbyUI.tscn"))


func OnSearchPress()->void:
	Networking.SetMultiplayerMode(Networking.MULTIPLAYER_MODE.Steamworks)
	Networking.StartLobbySearch($SteamConnector/TextEdit.text, SteamNet.SEARCH_DIST.Worldwide, $SteamConnector/ItemList)
