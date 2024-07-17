extends Node3D

@onready var map:Node3D = $Map
@onready var player_holder:Node3D = $Player_holder
@onready var prop_holder:Node3D = $Prop_holder

enum GROUP {MAP=0, PLAYER=1, PROP=2}

signal world_loaded

func _ready():
	Networking.peer_connected.connect(AddPlayer)
	Networking.lobby_peers_update.connect(RefreshPlayers)

func AddPlayer(id:int):
	var new_pl=Spawn("res://gameAssets/player/Player.tscn", str(id), GROUP.PLAYER)
	if(Networking.net_id==id):
		new_pl.Initialize(Player.PLAYER_MODE.master, id)
	else:
		new_pl.Initialize(Player.PLAYER_MODE.puppet, id)
	
	var all_obj:Array=[]
	var cou:int=0
	for i in $Map.get_children():
		all_obj.append([])
		#all_obj[cou][0]=
	
	Networking.URPC(self, "OnConnectedSync", [all_obj], [id])
	

func Spawn(pac_scn:String, new_name:String, group:GROUP, pos:Vector3=Vector3.ZERO, rot:Vector3=Vector3.ZERO, scl:Vector3=Vector3(1, 1, 1))->Node3D:
	var new_scene:Node3D=load(pac_scn).instantiate()
	new_scene.name=new_name
	match group:
		GROUP.MAP:
			$Map.add_child(new_scene)
		GROUP.PLAYER:
			$Player_holder.add_child(new_scene)
		GROUP.PROP:
			$Prop_holder.add_child(new_scene)
	
	
	new_scene.position=pos
	new_scene.rotation=rot
	new_scene.scale=scl
	
	Networking.URPC(self, "SyncedSpawn", [pac_scn, new_name, group, pos, rot, scl])
	
	return new_scene

func SyncedSpawn(args:Array, id:int):
	var new_scene:Node3D=load(args[0]).instantiate()
	new_scene.name=args[1]
	match args[2]:
		GROUP.MAP:
			$Map.add_child(new_scene)
		GROUP.PLAYER:
			$Player_holder.add_child(new_scene)
		GROUP.PROP:
			$Prop_holder.add_child(new_scene)
	
	
	new_scene.position=args[3]
	new_scene.rotation=args[4]
	new_scene.scale=args[5]

func OnConnectedSync(args:Array, id:int):
	pass

func RefreshPlayers(new_ppers:Array):
	for i in player_holder.get_children():
		player_holder.remove_child(i)
		i.queue_free()
	for i in new_ppers:
		AddPlayer(int(i))


func PlayAnimation(ref_to_player:AnimationPlayer, animation_name:String):
	ref_to_player.play(animation_name)
	Networking.URPC(self, "AnimationReciever", [ref_to_player.get_path(), animation_name])

func AnimationReciever(args:Array, sender:int):
	var ref_to_player:AnimationPlayer=get_node(args[0])
	ref_to_player.play(args[1])

func PlayAudio(ref_to_player:AudioStreamPlayer3D):
	ref_to_player.play()
	Networking.URPC(self, "AudioReciever", [ref_to_player.get_path()])

func AudioReciever(args:Array, sender:int):
	var ref_to_player:AudioStreamPlayer3D=get_node(args[0])
	ref_to_player.play()
