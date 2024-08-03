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

@onready var ready_butn = $Ready_window/Button


var alias_dictionary:Dictionary={}

var lobby_data:Dictionary={}

var ready_arr:Dictionary={}

func _ready()->void:
	Networking.server_created.connect(Initialize)
	Networking.peer_connected.connect(SyncerFunction)
	Networking.connected_to_server.connect(Initialize)
	Networking.lobby_peers_update.connect(UpdatePlayerList)
	Networking.connection_failed.connect(ConnectionError)
	Networking.disconnected_from_server.connect(LeaveLobby)
	Networking.message_recieved.connect(GetMessage)
	Networking.game_start.connect(StartGame)

func StartGame()->void:
	var in_game_scene:Node3D=SceneProcessor.LoadScene(preload("res://scenes/inGameScene/InGameScene.tscn"))
	var selected_gm:GameplayProcessor.GAMEMODES=gamemode_sellector.selected
	in_game_scene.StartGame(Networking.GetConnectedPeers(), selected_gm, map_sellector.get_item_text(map_sellector.selected))

func SyncerFunction(peer:int)->void:
	StartSyncMods(peer)

func OnConnectionWindow()->void:
	if(Networking.is_server):
		return
	if(Networking.is_started):
			var in_game_scene:Node3D=SceneProcessor.LoadScene(preload("res://scenes/inGameScene/InGameScene.tscn"))
			in_game_scene.RequestSync()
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
		
		for i in Networking.GetConnectedPeers():
			StartSyncMods(i)
		
		if(Networking.GetMultiplayerMode()==Networking.MULTIPLAYER_MODE.Steamworks):
			lobby_name.text=Networking.GetDataFromLobby("lobby_name")
		else:
			lobby_renamer.visible=false
			lobby_name.text="It doesn't matter"
			alias_text.text=str(Networking.GetNetworkID())
		
		lobby_data["map"]="(none)"
		lobby_data["gamemode"]="Capture the flag"
		lobby_data["start_weapon"]="(none)"
		
	else:
		player_list.clear()
		if(Networking.GetMultiplayerMode()!=Networking.MULTIPLAYER_MODE.Steamworks):
			alias_text.text=str(Networking.GetNetworkID())


func UpdatePlayerList(arr:Array)->void:
	if(!Networking.is_server):
		return
	ready_arr.clear()
	player_list.clear()
	var dat:Array=[]
	if(Networking.GetMultiplayerMode()==Networking.MULTIPLAYER_MODE.Steamworks):
		var peers:Array=Networking.GetConnectedPeers()
		for i:int in peers:
			ready_arr[i]=false
			dat.append(Steam.getFriendPersonaName(i))
			player_list.add_item(Steam.getFriendPersonaName(i))
		Networking.URPC(self, "ClientPlayerListUpdate", [dat])
	else:
		var peers:Array=Networking.GetConnectedPeers()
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
	Networking.OneTimeSync(self, "alias_dictionary")
	UpdatePlayerList(Networking.GetConnectedPeers())

func UpdateLobbyData(arr:Array, caller:int)->void:
	if(caller!=Networking.GetServerID()):
		return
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


func StartSyncMods(peer:int):
	var mod_folder:DirAccess=DirAccess.open(ModdingApi.mod_folder_path)
	if(mod_folder.get_files().size()==0):
		return
	var mod_file:FileAccess=FileAccess.open(ModdingApi.mod_folder_path+mod_folder.get_files()[0], FileAccess.READ)
	var content:String=mod_file.get_as_text()
	mod_file.close()
	
	
	Networking.URPC(self, "CheckMod", [0, mod_folder.get_files()[0], content.hash()], [peer])

func CheckMod(arr:Array, caller:int):
	if(Networking.GetServerID()!=caller):
		return
	var mod_folder:DirAccess=DirAccess.open(ModdingApi.mod_folder_path)
	
	if(arr[0]==0):
		for i in mod_folder.get_files():
			ModdingApi.DisableMod(i.split(".")[0])
	
	arr[1]=arr[1].split(".")[0]+"."+ModdingApi.disabled_mod_file_format
	
	if(!mod_folder.file_exists(arr[1])):
		Networking.URPC(self, "GetModRequest", [arr[1]])
		return
	
	var mod_file:FileAccess=FileAccess.open(ModdingApi.mod_folder_path+arr[1], FileAccess.READ)
	var content:String=mod_file.get_as_text()
	mod_file.close()
	
	
	if(arr[2]!=content.hash()):
		OS.alert("Mod overlapping!")
		Networking.Leave()
		return
	
	ModdingApi.EnableleMod(arr[1].split(".")[0])
	
	Networking.URPC(self, "NextSyncMod", [arr[0]+1])
	


func GetModRequest(arr:Array, caller:int):
	Networking.SendFile("mods/"+arr[0].split(".")[0]+"."+ModdingApi.mod_file_format, caller)


func GetModSyncDone(arr:Array, caller:int):
	if(Networking.GetServerID()!=caller):
		return
	
	ready_butn.disabled=false
	ModdingApi.LoadMods()
	


func NextSyncMod(arr:Array, caller:int):
	
	
	
	var mod_folder:DirAccess=DirAccess.open(ModdingApi.mod_folder_path)
	print(mod_folder.get_files().size()-1)
	if(arr[0]>mod_folder.get_files().size()-1):
		Networking.URPC(self, "GetModSyncDone", [], [caller])
		return
	var mod_file:FileAccess=FileAccess.open(ModdingApi.mod_folder_path+mod_folder.get_files()[arr[0]], FileAccess.READ)
	var content:String=mod_file.get_as_text()
	mod_file.close()
	
	
	Networking.URPC(self, "CheckMod", [arr[0], mod_folder.get_files()[arr[0]], content.hash()], [caller])


