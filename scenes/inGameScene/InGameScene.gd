extends Node3D

@onready var map:Node3D = $Map
@onready var player_holder:Node3D = $Player_holder
@onready var prop_holder:Node3D = $Prop_holder

enum GROUP {MAP=0, PLAYER=1, PROP=2}

signal world_loaded

func _ready()->void:
	Networking.peer_connected.connect(AddPlayer)
	map.add_child(LoadRuntimeScene(ModdingApi.mod_folder_path+"test_map.tscn"))
	#Networking.lobby_peers_update.connect(RefreshPlayers)

func AddPlayer(id:int)->void:
	if(!Networking.is_server):
		return
	
	
	
	
	var all_obj:Array=[]
	var cou:int=0
	for i in $Player_holder.get_children():
		all_obj.append([])
		all_obj[cou].append("core:player")
		all_obj[cou].append(i.name)
		all_obj[cou].append(GROUP.PLAYER)
		all_obj[cou].append(i.position)
		all_obj[cou].append(i.rotation)
		all_obj[cou].append(i.scale)
		cou+=1
	
	
	Networking.URPC(self, "OnConnectedSync", [all_obj], [id])
	var new_pl:Node3D=Spawn("core:player", str(id), GROUP.PLAYER)
	new_pl.Initialize(id)

func Spawn(UID:String, new_name:String, group:GROUP, pos:Vector3=Vector3.ZERO, rot:Vector3=Vector3.ZERO, scl:Vector3=Vector3(1, 1, 1))->Node3D:
	
	var new_scene:Node3D=NodeCreator(UID, new_name, pos, rot, scl)
	
	match group:
		GROUP.MAP:
			$Map.add_child(new_scene)
		GROUP.PLAYER:
			$Player_holder.add_child(new_scene)
		GROUP.PROP:
			$Prop_holder.add_child(new_scene)
	Networking.URPC(self, "SyncedSpawn", [UID, new_name, group, pos, rot, scl])
	
	new_scene.UID=UID
	
	return new_scene

func SyncedSpawn(args:Array, id:int)->void:
	
	if(Networking.GetServerID()!=id):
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


func NodeCreator(UID:String, new_name:String, pos:Vector3, rot:Vector3, scl:Vector3)->Node3D:
	var type:String=UID.split(":")[0]
	var MID:String=UID.right(-1-type.length())
	
	var new_scene:Node3D=null
	
	match type:
		"item":
			##TODO: Make item spawner
			pass
		"prop":
			##TODO: Make prop spawner
			pass
		"entity":
			##TODO: Make entity spawner
			pass
		"core":
			match MID:
				"player":
					new_scene=preload("res://gameAssets/player/Player.tscn").instantiate()
					
				
			pass
		
	
	
	new_scene.name=new_name
	new_scene.position=pos
	new_scene.rotation=rot
	new_scene.scale=scl
	
	return new_scene


func OnConnectedSync(args:Array, id:int)->void:
	for i:Array in args[0]:
		SyncedSpawn(i, id)

func RefreshPlayers(new_pers:Array)->void:
	for i in player_holder.get_children():
		player_holder.remove_child(i)
		i.queue_free()
	for i:int in new_pers:
		AddPlayer(int(i))


func PlayAnimation(ref_to_player:AnimationPlayer, animation_name:String)->void:
	ref_to_player.play(animation_name)
	Networking.URPC(self, "AnimationReciever", [ref_to_player.get_path(), animation_name])

func AnimationReciever(args:Array, sender:int)->void:
	var ref_to_player:AnimationPlayer=get_node(args[0])
	ref_to_player.play(args[1])

func PlayAudio(ref_to_player:AudioStreamPlayer3D)->void:
	ref_to_player.play()
	Networking.URPC(self, "AudioReciever", [ref_to_player.get_path()])

func AudioReciever(args:Array, sender:int)->void:
	var ref_to_player:AudioStreamPlayer3D=get_node(args[0])
	ref_to_player.play()

func LoadRuntimeScene(path:String)->Node3D:
	var new_inst:Node3D=load(path).instantiate()
	return new_inst
