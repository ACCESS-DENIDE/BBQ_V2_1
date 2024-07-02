extends Node3D

@onready var map:Node3D = $Map
@onready var player_holder:Node3D = $Player_holder
@onready var prop_holder:Node3D = $Prop_holder

func _ready():
	Networking.peer_connected.connect(AddPlayer)
	Networking.lobby_peers_update.connect(RefreshPlayers)

func AddPlayer(id:int):
	var new_pl:Player=preload("res://gameAssets/player/Player.tscn").instantiate()
	
	new_pl.name=str(id)
	player_holder.add_child(new_pl)
	if(Networking.net_id==id):
		new_pl.Initialize(Player.PLAYER_MODE.master, id)
	else:
		new_pl.Initialize(Player.PLAYER_MODE.puppet, id)
	
	

func RefreshPlayers(new_ppers:Array):
	for i in player_holder.get_children():
		player_holder.remove_child(i)
		i.queue_free()
	for i in new_ppers:
		AddPlayer(int(i))
