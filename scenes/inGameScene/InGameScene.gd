extends Node3D

@onready var map:Node3D = $Map
@onready var player_holder:Node3D = $Player_holder
@onready var prop_holder:Node3D = $Prop_holder

enum GROUP {MAP=0, PLAYER=1, PROP=2}

var awaited_succeeds:int=0
var got_succeeds:int=0

var active_player_list:Array

var active_map_name:String

signal world_loaded

func StartGame(player_list:Array, gm:GameplayProcessor.GAMEMODES, map_name:String)->void:
	
	if(!Networking.is_server):
		return
	if(map_name=="(none)"):
		EmergencyStop("Map not selected")
		return
	
	active_player_list=player_list
	
	awaited_succeeds=player_list.size()
	got_succeeds=0
	
	GameplayProcessor.SetGamemode(gm)
	SetMap(map_name)
	
	
	GetSuccessSignal([], Networking.GetServerID())
	

func SuccesfullStart()->void:
	SceneProcessor.ClearUI()
	Networking.SuccessStart()
	SceneProcessor.loaded_scene.visible=true
	SpawnPlayers(active_player_list)
	Networking.URPC(self, "GetSuccessStart", [])

func GetSuccessStart(arr:Array, caller:int)->void:
	if(caller!=Networking.GetServerID()):
		return
	SceneProcessor.loaded_scene.visible=true
	SceneProcessor.ClearUI()
	

func RequestSync()->void:
	Networking.URPC(self, "GetRequestSync", [])

func _ready()->void:
	Networking.peer_disconnected.connect(RemovePlayer)
	Networking.file_download_done.connect(RequestLoad)

func RequestLoad(file:String, file_id:int):
	Networking.URPC(self, "GetSuccessMapRec", [file_id, file])

func GetSuccessMapRec(arr:Array, caller:int)->void:
	var temp_res:String=ProjectSettings.globalize_path("res://")
	var file:FileAccess=FileAccess.open(temp_res+arr[1], FileAccess.READ)
	var content:String=file.get_as_text()
	file.close()
	Networking.URPC(self, "RecMapLoad", [arr[1].split("/")[1], content.hash()], [caller])



func AddPlayer(id:int)->void:
	if(!Networking.is_server):
		return
	
	var all_obj:Array=[]
	var cou:int=0
	for i in $Player_holder.get_children():
		all_obj.append([])
		all_obj[cou].append("player")
		all_obj[cou].append(i.name)
		all_obj[cou].append(GROUP.PLAYER)
		all_obj[cou].append(i.position)
		all_obj[cou].append(i.rotation)
		all_obj[cou].append(i.scale)
		cou+=1
	
	
	Networking.URPC(self, "OnConnectedSync", [all_obj], [id])
	var new_pl:Node3D=Spawn("player", str(id), GROUP.PLAYER)
	new_pl.Initialize(id)


func EmergencyStop(reason:String)->void:
	if(!Networking.is_server):
		return
	Networking.URPC(self, "RecieverEmergencyGameStop", [reason])
	RecieverEmergencyGameStop([reason], Networking.GetNetworkID())

func RecieverEmergencyGameStop(arr:Array, caller:int)->void:
	if(caller!=Networking.GetServerID()):
		return
	SceneProcessor.ClearScene()
	if(Networking.is_server):
		Networking.StopGame()
		var temp:Control=SceneProcessor.LoadUI(preload("res://UI/lobby/LobbyUI.tscn"))
		temp.Initialize(Networking.net_id)
		temp.UpdatePlayerList(Networking.GetConnectedPeers())

	
	OS.alert(arr[0], "Match error")
	if(!Networking.is_server):
		var temp:Control=SceneProcessor.LoadUI(preload("res://UI/lobby/LobbyUI.tscn"))
		temp.Initialize(Networking.net_id)
	

func SetMap(map_name:String)->Node3D:
	if(!Networking.is_server):
		return null
	var map_file_path:String=map_name+"."+ModdingApi.map_file_format
	var loaded_scene:PackedScene=load(ModdingApi.map_folder_path+map_file_path)
	active_map_name=map_file_path
	var map_file:FileAccess=FileAccess.open(ModdingApi.map_folder_path+map_file_path, FileAccess.READ)
	var content:String=map_file.get_as_text()
	map_file.close()
	
	Networking.URPC(self, "RecMapLoad", [map_file_path, content.hash()])
	
	return LoadMap(ModdingApi.map_folder_path+map_file_path)
	
	

func GetSuccessSignal(arr:Array, caller:int)->void:
	got_succeeds+=1
	if(got_succeeds==awaited_succeeds):
		SuccesfullStart()
	pass

func GetMapRequestSignal(arr:Array, caller:int)->void:
	Networking.SendFile("maps/"+active_map_name, caller)
	var map_file:FileAccess=FileAccess.open(ModdingApi.map_folder_path+active_map_name, FileAccess.READ)
	var content:String=map_file.get_as_text()
	map_file.close()
	#Networking.URPC(self, "RecMapLoad", [active_map_name, content.hash()])
	

func GetErrorSignal(arr:Array, caller:int)->void:
	EmergencyStop("Player has map inconsistancy")



func RecMapLoad(args:Array, caller:int)->void:
	if(Networking.GetServerID()!=caller):
		return
	
	var path:String=args[0]
	var map_hash:int=args[1]
	
	var map_folder:DirAccess=DirAccess.open(ModdingApi.map_folder_path)
	
	if(!map_folder.file_exists(path)):
		Networking.URPC(self, "GetMapRequestSignal", [])
		return
	
	var map_file:FileAccess=FileAccess.open(ModdingApi.map_folder_path+path, FileAccess.READ)
	var content:String=map_file.get_as_text()
	map_file.close()
	
	
	if(map_hash!=content.hash()):
		Networking.URPC(self, "GetErrorSignal", [])
		return
	
	
	LoadMap(ModdingApi.map_folder_path+path)
	
	Networking.URPC(self, "GetSuccessSignal", [])
	

func LoadMap(full_path:String)->Node3D:
	SceneProcessor.loaded_scene.visible=false
	var temp:Node3D=load(full_path).instantiate()
	for i in map.get_children():
		map.remove_child(i)
		i.queue_free()
	
	map.add_child(temp)
	
	RegistrateSpawners(temp)
	
	return temp
	

func RegistrateSpawners(ref_to_parent:Node3D, is_recursive:bool=false)->void:
	if(!is_recursive):
		GameplayProcessor.respawns.clear()
		GameplayProcessor.shuffled_respawns.clear()
		GameplayProcessor.game_obj_spawners.clear()
		GameplayProcessor.shuffled_game_obj_spawners.clear()
		GameplayProcessor.gambler_spawners.clear()
		GameplayProcessor.shuffled_gambler_spawners.clear()
		
	
	for i:Node3D in ref_to_parent.get_children():
		if(i.is_in_group("spawners")):
			match i.spawner_type:
				GameplayProcessor.SPAWNER_TYPE.PLAYER:
					GameplayProcessor.respawns.append(i)
				GameplayProcessor.SPAWNER_TYPE.PROP:
					pass
				GameplayProcessor.SPAWNER_TYPE.GAMEPLAY:
					GameplayProcessor.game_obj_spawners.append(i)
				GameplayProcessor.SPAWNER_TYPE.GAMBLER:
					GameplayProcessor.gambler_spawners.append(i)
				GameplayProcessor.SPAWNER_TYPE.BASE:
					if(GameplayProcessor.red_base!=null):
						if(GameplayProcessor.blue_base!=null):
							ModdingApi.CriticalLoadError("Base duplication", "map loading")
						GameplayProcessor.blue_base=i
					if(GameplayProcessor.blue_base!=null):
						if(GameplayProcessor.red_base!=null):
							ModdingApi.CriticalLoadError("Base duplication", "map loading")
						GameplayProcessor.red_base=i
			for g in i.get_children():
				i.remove_child(g)
				g.queue_free()
		else:
			RegistrateSpawners(i, true)


func SpawnPlayers(peers:Array)->void:
	for id:int in peers:
		var new_pl:Node3D=Spawn("player", str(id), GROUP.PLAYER)
		new_pl.Initialize(id)


func RemovePlayer(id:int)->void:
	if(!Networking.is_server):
		return
	
	DespawnByName(str(id), GROUP.PLAYER)
	

func GetRequestSync(arr:Array, caller:int)->void:
	# TODO MAKE LITTLE TROLLING HERE (sync)
	AddPlayer(caller)

func Spawn(OID:String, new_name:String, group:GROUP, pos:Vector3=Vector3.ZERO, rot:Vector3=Vector3.ZERO, scl:Vector3=Vector3(1, 1, 1))->Node3D:
	
	if(!Networking.is_server):
		return
	
	var new_scene:Node3D=NodeCreator(OID, new_name, pos, rot, scl)
	
	match group:
		GROUP.MAP:
			$Map.add_child(new_scene)
		GROUP.PLAYER:
			$Player_holder.add_child(new_scene)
		GROUP.PROP:
			$Prop_holder.add_child(new_scene)
	Networking.URPC(self, "SyncedSpawn", [OID, new_name, group, pos, rot, scl])
	
	new_scene.OID=OID
	
	return new_scene

func DespawnByRef(ref:Node3D)->void:
	if(!Networking.is_server):
		return
	
	Networking.URPC(self, "SyncedDespawn", [ref])
	ref.get_parent().remove_child(ref)
	ref.queue_free()
	

func DespawnByName(despawned_name:String, group:GROUP)->void:
	if(!Networking.is_server):
		return
	
	var temp_owner:Node3D
	match group:
		GROUP.MAP:
			temp_owner=$Map
		GROUP.PLAYER:
			temp_owner=$Player_holder
		GROUP.PROP:
			temp_owner=$Prop_holder
	
	for i in temp_owner.get_children():
		if(i.name==despawned_name):
			Networking.URPC(self, "SyncedDespawn", [i])
			temp_owner.remove_child(i)
			i.queue_free()


func SyncedDespawn(args:Array, caller:int)->void:
	if(Networking.GetServerID()!=caller):
		return
	
	var temp_node:Node3D=get_node(args[0])
	temp_node.get_parent().remove_child(temp_node)
	temp_node.queue_free()

func SyncedSpawn(args:Array, caller:int)->void:
	
	if(Networking.GetServerID()!=caller):
		return
	
	var new_scene:Node3D=NodeCreator(args[0], args[1], args[3], args[4], args[5])
	match args[2]:
		GROUP.MAP:
			$Map.add_child(new_scene)
		GROUP.PLAYER:
			$Player_holder.add_child(new_scene)
			new_scene.Initialize(int(args[1].substr(0)))
		GROUP.PROP:
			$Prop_holder.add_child(new_scene)


func NodeCreator(oid:String, new_name:String, pos:Vector3, rot:Vector3, scl:Vector3)->Node3D:
	
	
	var new_scene:Node3D=null
	
	var scene_ref:PackedScene=ModdingApi.GetSceneRef(oid)
	
	if(scene_ref==null):
		match oid:
			"player":
				scene_ref=preload("res://gameAssets/player/Player.tscn")
			_:
				return null
		
	new_scene=scene_ref.instantiate()
	
	new_scene.name=new_name
	new_scene.position=pos
	new_scene.rotation=rot
	new_scene.scale=scl
	
	return new_scene


func OnConnectedSync(args:Array, caller:int)->void:
	if(Networking.GetServerID()!=caller):
		return
	for i:Array in args[0]:
		SyncedSpawn(i, caller)

func RefreshPlayers(new_pers:Array)->void:
	for i in player_holder.get_children():
		player_holder.remove_child(i)
		i.queue_free()
	for i:int in new_pers:
		AddPlayer(int(i))

func LoadRuntimeScene(path:String)->Node3D:
	var new_inst:Node3D=load(path).instantiate()
	return new_inst

