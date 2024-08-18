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
@onready var chat:Control = $Chat

@onready var label_alias:Label = $Controls/Label_alias
@onready var alias_text:TextEdit = $Controls/Alias_text

@onready var label:Label = $Connecting_grid/Label

@onready var chat_window:RichTextLabel = $Chat/GridContainer/Chat_window
@onready var message_window:TextEdit = $Chat/GridContainer/GridContainer/Message_window

@onready var ready_label:Label = $Ready_window/Label

@onready var ready_butn:Button = $Ready_window/Button


var selected_abilities:Dictionary={}

var alias_dictionary:Dictionary={}

var lobby_data:Dictionary={}

var ready_arr:Dictionary={}

var connection_flag:bool=false

func _ready()->void:
	Networking.server_created.connect(Initialize)
	Networking.connected_to_server.connect(Initialize)
	Networking.lobby_peers_update.connect(UpdatePlayerList)
	Networking.connection_failed.connect(ConnectionError)
	Networking.disconnected_from_server.connect(LeaveLobby)
	Networking.message_recieved.connect(GetMessage)
	Networking.game_start.connect(StartGame)
	ModdingApi.mod_sync_done.connect(UnlockReady)
	if(Networking.is_connected):
		Initialize(Networking.GetNetworkID())
		UpdatePlayerList([])

func UnlockReady()->void:
	ModdingApi.LoadMods()
	ready_butn.disabled=false
	ChecConnectionFlag()

func StartGame()->void:
	var in_game_scene:Node3D=SceneProcessor.LoadScene(load("res://scenes/inGameScene/InGameScene.tscn"))
	var selected_gm:GameplayProcessor.GAMEMODES=gamemode_sellector.selected
	
	var name_aliases:Dictionary={}
	if(Networking.GetMultiplayerMode()==Networking.MULTIPLAYER_MODE.LAN):
		name_aliases=alias_dictionary
	else:
		var peers:Array=Networking.GetConnectedPeers()
		for i:int in peers:
			name_aliases[i]=(Steam.getFriendPersonaName(i))
	in_game_scene.StartGame(Networking.GetConnectedPeers(), map_sellector.get_item_text(map_sellector.selected), starter_weapon_sellector.selected, selected_abilities, name_aliases)


func OnConnectionWindow()->void:
	ChecConnectionFlag()


func GetTeamSetter(arr:Array, caller:int)->void:
	GameplayProcessor.SetTeam(caller, arr[0])


func ChecConnectionFlag()->void:
	if(connection_flag):
		if(Networking.is_server):
			return
		if(Networking.is_started):
				pass
				var in_game_scene:Node3D=SceneProcessor.LoadScene(load("res://scenes/inGameScene/InGameScene.tscn"))
				in_game_scene.PostStartConnect()
		else:
			connecting_grid.visible=false
			
			controls.visible=true
			ready_window.visible=true
			lobby_renamer.visible=true
			kick_butn.visible=true
			player_list.visible=true
			chat.visible=true
			
			kick_butn.disabled=true
			set_lobby_name.disabled=true
			lobby_name.editable=false
			map_sellector.disabled=true
			gamemode_sellector.disabled=true
			starter_weapon_sellector.disabled=true
			
			if(Networking.GetMultiplayerMode()!=Networking.MULTIPLAYER_MODE.Steamworks):
				lobby_renamer.visible=false
			
			
			var new_items:Array=[]
			new_items=GenerateNameList(ModdingApi.ability_mods)
			ability_sellector.clear()
			for i:String in new_items:
				ability_sellector.add_item(i)
			ability_sellector.select(0)
			Networking.URPC(self, "GetSelectedAbility", [0])
	else:
		connection_flag=true


func Initialize(my_id:int)->void:
	
	
	if(Networking.is_server):
		connecting_grid.visible=false
		controls.visible=true
		ready_window.visible=true
		lobby_renamer.visible=true
		kick_butn.visible=true
		player_list.visible=true
		chat.visible=true
		ready_butn.disabled=false
		
		GamemodeSellected(0)
		map_sellector.clear()
		starter_weapon_sellector.clear()
		ability_sellector.clear()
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
		
		if(map_sellector.item_count==0):
			map_sellector.add_item("(none)")
		
		if(starter_weapon_sellector.item_count==0):
			starter_weapon_sellector.add_item("(none)")
		
		if(ability_sellector.item_count==0):
			ability_sellector.add_item("(none)")
		
		ability_sellector.select(0)
		starter_weapon_sellector.select(0)
		map_sellector.select(0)
		
		player_list.clear()
		
		
		for i:int in Networking.GetConnectedPeers():
			ModdingApi.StartSyncMods(i)
		
		if(Networking.GetMultiplayerMode()==Networking.MULTIPLAYER_MODE.Steamworks):
			lobby_name.text=Networking.GetDataFromLobby("lobby_name")
		else:
			lobby_renamer.visible=false
			lobby_name.text="It doesn't matter"
			alias_text.text=str(Networking.GetNetworkID())
		
		lobby_data["map"]=map_sellector.get_item_text(0)
		lobby_data["gamemode"]="Capture the flag"
		lobby_data["start_weapon"]=starter_weapon_sellector.get_item_text(0)
		Networking.URPC(self, "UpdateLobbyData", [lobby_data])
		GetSelectedAbility([0], Networking.GetServerID())
	else:
		player_list.clear()
		Networking.URPC(ModdingApi, "RequestModSync", [])
		Networking.URPC(self, "CallUpdate", [])
		if(Networking.GetMultiplayerMode()!=Networking.MULTIPLAYER_MODE.Steamworks):
			alias_text.text=str(Networking.GetNetworkID())


func CallUpdate(arr:Array, caller:int)->void:
	UpdatePlayerList([])

func UpdatePlayerList(arr:Array)->void:
	if(!Networking.is_server):
		return
	ready_arr.clear()
	player_list.clear()
	var dat:Array=[]
	var peers:Array=Networking.GetConnectedPeers()
	if(Networking.GetMultiplayerMode()==Networking.MULTIPLAYER_MODE.Steamworks):
		for i:int in peers:
			ready_arr[i]=false
			dat.append(Steam.getFriendPersonaName(i))
			player_list.add_item(Steam.getFriendPersonaName(i))
		Networking.URPC(self, "ClientPlayerListUpdate", [dat])
	else:
		for i:int in peers:
			ready_arr[i]=false
			if(alias_dictionary.has(str(i))):
				dat.append(alias_dictionary[str(i)])
				player_list.add_item(alias_dictionary[str(i)])
			else:
				dat.append(str(i))
				player_list.add_item(str(i))
		Networking.URPC(self, "ClientPlayerListUpdate", [dat])
	UpdateReadyCounter()
	Networking.URPC(self, "UpdateLobbyData", [lobby_data])
	
	for i:int in peers:
		if(!selected_abilities.keys().has(str(i))):
			selected_abilities[str(i)]=-1
	
	if(selected_abilities.keys().size()>peers.size()):
		
		for i:String in selected_abilities.keys():
			if(!peers.has(int(i))):
				selected_abilities.erase(i)
		

func GetSelectedAbility(arr:Array, caller:int)->void:
	selected_abilities[str(caller)]=arr[0]
 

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
	GameplayProcessor.SetGamemode(index)
	Networking.URPC(self, "UpdateLobbyData", [lobby_data])

func WeaponSellected(index:int)->void:
	lobby_data["start_weapon"]=starter_weapon_sellector.get_item_text(index)
	Networking.URPC(self, "UpdateLobbyData", [lobby_data])

func TeamSellected(index:int)->void:
	if(Networking.is_server):
		GetTeamSetter([index-1], Networking.GetServerID())
	else:
		Networking.URPC(self, "GetTeamSetter", [index-1])

func AbilSellected(index:int)->void:
	if(Networking.is_server):
		GetSelectedAbility([index], Networking.GetServerID())
	else:
		Networking.URPC(self, "GetSelectedAbility", [index])



func RenameLobby()->void:
	Networking.UpdateDataOnServer("lobby_name", lobby_name.text)

func LeaveLobby()->void:
	Networking.Leave()
	SceneProcessor.LoadUI(load("res://UI/connectionGrid/ConnectionGrid.tscn"))

func  ConnectionError(code:int)->void:
	label.text="Connection error!"

func ReadAlias()->void:
	if(Networking.is_server):
		UpdateAlias([alias_text.text], Networking.GetServerID())
	else:
		Networking.URPC(self, "UpdateAlias", [alias_text.text])

func UpdateAlias(arr:Array, caller:int)->void:
	alias_dictionary[str(caller)]=arr[0]
	Networking.OneTimeSync(self, "alias_dictionary")
	UpdatePlayerList(Networking.GetConnectedPeers())

func UpdateLobbyData(arr:Array, caller:int)->void:
	if(caller!=Networking.GetServerID()):
		return
	
	if(!arr[0].has("map")):
		arr[0]["map"]="(none)"
	if(!arr[0].has("gamemode")):
		arr[0]["gamemode"]="Capture the flag"
	if(!arr[0].has("start_weapon")):
		arr[0]["start_weapon"]="(none)"
	
	
	map_sellector.set_item_text(0, arr[0]["map"])
	gamemode_sellector.set_item_text(0, arr[0]["gamemode"])
	starter_weapon_sellector.set_item_text(0, arr[0]["start_weapon"])

func UpdateReadyCounter()->void:
	if(!Networking.is_server):
		return
	var new_text:String="Ready: "
	var ready_count:int=0
	var all:int=0
	for i:bool in ready_arr.values():
		all+=1
		if(i):
			ready_count+=1
	
	new_text+=str(ready_count)+"/"+str(all)
	
	
	ready_label.text=new_text
	Networking.URPC(self, "GetReadyLabel", [new_text])
	if(all==ready_count):
		Networking.StartGame()

func GetReadyLabel(arr:Array, caller:int)->void:
	if(caller!=Networking.GetServerID()):
		return
	
	ready_label.text=arr[0]
	

func ClickReady()->void:
	if(Networking.is_server):
		ready_arr[Networking.GetServerID()]=bool(!(ready_arr[Networking.GetServerID()]))
		UpdateReadyCounter()
	else:
		Networking.URPC(self, "RequestServerReadyUpdate", [])

func RequestServerReadyUpdate(arr:Array, caller:int)->void:
	ready_arr[caller]=bool(!(ready_arr[caller]))
	UpdateReadyCounter()

func SendMessage()->void:
	Networking.SendTexstMessage(message_window.text)
	if(Networking.is_server):
		GetMessage(Networking.GetServerID(), message_window.text)
	message_window.text=""

func GetMessage(sender_id:int, msg:String)->void:
	var new_msg:String=""
	if(Networking.GetMultiplayerMode()==Networking.MULTIPLAYER_MODE.Steamworks):
		new_msg=Steam.getFriendPersonaName(sender_id)
	else:
		if(alias_dictionary.has(str(sender_id))):
			new_msg=alias_dictionary[str(sender_id)]
		else:
			new_msg=str(sender_id)
	
	new_msg+=": "+msg+"\n"
	
	chat_window.text+=new_msg
