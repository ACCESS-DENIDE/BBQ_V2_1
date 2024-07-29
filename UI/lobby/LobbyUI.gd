extends Control

@onready var map_sellector:OptionButton = $Controls/Map_sellector
@onready var gamemode_sellector:OptionButton = $Controls/Gamemode_sellector
@onready var starter_weapon_sellector:OptionButton = $Controls/Starter_weapon_sellector
@onready var team_sellector:OptionButton = $Controls/Team_sellector
@onready var ability_sellector:OptionButton = $Controls/Ability_sellector

@onready var lobby_name:TextEdit =$Lobby_renamer/Lobby_name

@onready var player_list:ItemList = $PlayerList

@onready var kick_butn:Button = $Kick_butn

@onready var set_lobby_name:Button = $Lobby_renamer/Set_lobby_name

@onready var connecting_grid:GridContainer = $Connecting_grid

@onready var controls:GridContainer = $Controls
@onready var ready_window:Control = $Ready_window
@onready var lobby_renamer:Control = $Lobby_renamer

@onready var label_alias:Label = $Controls/Label_alias
@onready var alias_text:TextEdit = $Controls/Alias_text

@onready var label:Label = $Connecting_grid/Label


var alias_dictionary:Dictionary={}

var lobby_data:Dictionary={}

func _ready()->void:
	Networking.server_created.connect(Initialize)
	Networking.connected_to_server.connect(Initialize)
	Networking.lobby_peers_update.connect(UpdatePlayerList)
	Networking.connection_failed.connect(ConnectionError)
	Networking.disconnected_from_server.connect(LeaveLobby)

func Initialize(my_id:int)->void:
	connecting_grid.visible=false
	
	controls.visible=true
	ready_window.visible=true
	lobby_renamer.visible=true
	kick_butn.visible=true
	player_list.visible=true
	
	
	if(Networking.is_server):
		var new_items:Array=[]
		new_items=ModdingApi.GetMapList()
		for i:String in new_items:
			map_sellector.add_item(i)
		new_items=GenerateNameList(ModdingApi.gun_mods)
		for i:String in new_items:
			starter_weapon_sellector.add_item(i)
		new_items=GenerateNameList(ModdingApi.ability_mods)
		for i:String in new_items:
			ability_sellector.add_item(i)
		
		player_list.clear()
		
		if(Networking.GetMultiplayerMode()==Networking.MULTIPLAYER_MODE.Steamworks):
			lobby_name.text=Networking.GetDataFromLobby("lobby_name")
			alias_text.visible=false
			label_alias.visible=false
		else:
			lobby_renamer.visible=false
			lobby_name.text="It doesn't matter"
			alias_text.text=str(Networking.GetNetworkID())
		
		lobby_data["map"]="(none)"
		lobby_data["gamemode"]="Capture the flag"
		lobby_data["start_weapon"]="(none)"
		
	else:
		
		player_list.clear()
		kick_butn.disabled=true
		set_lobby_name.disabled=true
		lobby_name.editable=false
		map_sellector.disabled=true
		gamemode_sellector.disabled=true
		starter_weapon_sellector.disabled=true
		
		if(Networking.GetMultiplayerMode()==Networking.MULTIPLAYER_MODE.Steamworks):
			pass
		else:
			lobby_renamer.visible=false
			alias_text.text=str(Networking.GetNetworkID())
		

func UpdatePlayerList(arr:Array)->void:
	if(!Networking.is_server):
		return
	player_list.clear()
	var dat:Array=[]
	if(Networking.GetMultiplayerMode()==Networking.MULTIPLAYER_MODE.Steamworks):
		var peers:Array=Networking.GetConnectedPeers()
		for i:int in peers:
			
			dat.append(Steam.getFriendPersonaName(i))
			player_list.add_item(Steam.getFriendPersonaName(i))
		Networking.URPC(self, "ClientPlayerListUpdate", [dat])
	else:
		var peers:Array=Networking.GetConnectedPeers()
		for i:int in peers:
			if(alias_dictionary.has(str(i))):
				dat.append(alias_dictionary[str(i)])
				player_list.add_item(alias_dictionary[str(i)])
			else:
				dat.append(str(i))
				player_list.add_item(str(i))
		Networking.URPC(self, "ClientPlayerListUpdate", [dat])

func ClientPlayerListUpdate(arr:Array, caller:int)->void:
	if(caller!=Networking.GetServerID()):
		return
	
	player_list.clear()
	
	for i:String in arr[0]:
		player_list.add_item(i)

func GenerateNameList(inp:Array)->Array:
	var ret:Array=[]
	for i:PackedScene in inp:
		var test_subj:Node3D=i.instantiate()
		ret.append(test_subj.display_name)
		test_subj.queue_free()
	return ret

func MapSellected(index:int)->void:
	lobby_data["map"]=map_sellector.get_item_text(index)
	Networking.URPC(self, "UpdateLobbyData", [lobby_data])

func GamemodeSellected(index:int)->void:
	lobby_data["gamemode"]=gamemode_sellector.get_item_text(index)
	Networking.URPC(self, "UpdateLobbyData", [lobby_data])

func WeaponSellected(index:int)->void:
	lobby_data["start_weapon"]=starter_weapon_sellector.get_item_text(index)
	Networking.URPC(self, "UpdateLobbyData", [lobby_data])

func RenameLobby()->void:
	Networking.UpdateDataOnServer("lobby_name", lobby_name.text)

func LeaveLobby()->void:
	Networking.Leave()
	SceneProcessor.LoadUI(preload("res://UI/connectionGrid/ConnectionGrid.tscn"))

func  ConnectionError(code:int)->void:
	label.text="Connection error!"

func ReadAlias()->void:
	if(Networking.is_server):
		UpdateAlias([alias_text.text], Networking.GetServerID())
	else:
		Networking.URPC(self, "UpdateAlias", [alias_text.text])

func UpdateAlias(arr:Array, caller:int)->void:
	alias_dictionary[str(caller)]=arr[0]
	UpdatePlayerList(Networking.GetConnectedPeers())

func UpdateLobbyData(arr:Array, caller:int)->void:
	if(caller!=Networking.GetServerID()):
		return
	map_sellector.set_item_text(0, arr[0]["map"])
	gamemode_sellector.set_item_text(0, arr[0]["gamemode"])
	starter_weapon_sellector.set_item_text(0, arr[0]["start_weapon"])
