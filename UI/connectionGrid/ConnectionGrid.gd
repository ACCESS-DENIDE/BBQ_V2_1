extends Control

@onready var ip_text:TextEdit = $GridContainer/IP_text
@onready var port_text:TextEdit = $GridContainer/Port_text

var found_arr:Array

func OnHostPress()->void:
	SceneProcessor.LoadUI(preload("res://UI/lobby/LobbyUI2.tscn"))
	Networking.SetMultiplayerMode(Networking.MULTIPLAYER_MODE.LAN)
	Networking.HostLobby({"max_players":32, "port":int(port_text.text)})
	


func OnConnectPress()->void:
	SceneProcessor.LoadUI(preload("res://UI/lobby/LobbyUI2.tscn"))
	Networking.SetMultiplayerMode(Networking.MULTIPLAYER_MODE.LAN)
	Networking.ConnectToLobby({"ip":ip_text.text, "port":int(port_text.text)})
	


func OnConnectSteamPress()->void:
	SceneProcessor.LoadUI(preload("res://UI/lobby/LobbyUI2.tscn"))
	Networking.SetMultiplayerMode(Networking.MULTIPLAYER_MODE.Steamworks)
	Networking.ConnectToListedLobby($SteamConnector/ItemList.get_selected_items()[0])
	


func OnCreatePress()->void:
	SceneProcessor.LoadUI(preload("res://UI/lobby/LobbyUI2.tscn"))
	Networking.SetMultiplayerMode(Networking.MULTIPLAYER_MODE.Steamworks)
	Networking.HostLobby({"display_name":$SteamConnector/TextEdit.text, "max_players":32, "stat":SteamNet.LOBBY_STATUS.Invisible})
	


func OnSearchPress()->void:
	Networking.SetMultiplayerMode(Networking.MULTIPLAYER_MODE.Steamworks)
	Networking.StartLobbySearch($SteamConnector/TextEdit.text, SteamNet.SEARCH_DIST.Worldwide, $SteamConnector/ItemList)
