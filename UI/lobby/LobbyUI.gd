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


func _ready()->void:
	Networking.server_created.connect(Initialize)
	Networking.connected_to_server.connect(Initialize)
	Networking.lobby_peers_update.connect(UpdatePlayerList)

func Initialize(my_id:int)->void:
	connecting_grid.visible=false
	
	controls.visible=true
	ready_window.visible=true
	lobby_renamer.visible=true
	kick_butn.visible=true
	
	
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
		else:
			lobby_name.text="It doesn't matter"
		
	else:
		player_list.clear()
		kick_butn.disabled=true
		set_lobby_name.disabled=true
		lobby_name.editable=false
		map_sellector.disabled=true
		gamemode_sellector.disabled=true
		starter_weapon_sellector.disabled=true
		

func UpdatePlayerList(arr:Array)->void:
	player_list.clear()
	var dat:Array=[]
	if(Networking.GetMultiplayerMode()==Networking.MULTIPLAYER_MODE.Steamworks):
		var peers:Array=Networking.GetConnectedPeers()
		for i:int in peers:
			
			dat.append(Steam.getFriendPersonaName(i))
			player_list.add_item(Steam.getFriendPersonaName(i))
		Networking.URPC(self, "ClientPlayerListUpdate", [dat])
	pass

func ClientPlayerListUpdate(arr:Array, caller:int)->void:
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

func RenameLobby()->void:
	Networking.UpdateDataOnServer("lobby_name", lobby_name.text)


