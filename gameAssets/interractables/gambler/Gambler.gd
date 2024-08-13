extends Node3D


var OID:String

@export var lose_chance:float
@export var roll_price:int

@onready var spawn_pos:Node3D = $SpawnPos

var my_item:Item=null

var id_holder:int=0

func OnInterract(id:int)->void:
	var map:Node3D=SceneProcessor.loaded_scene
	map.MakeHiddenByRef(self, GameplayProcessor.TEAM.RED, 1)
	GameplayProcessor.GetPlayerWithID(id).RequestBuy(roll_price, self.get_path(), "Roll", 0)


func Roll(inp:int)->void:
	var rng:RandomNumberGenerator=RandomNumberGenerator.new()
	var map:Node3D=SceneProcessor.loaded_scene
	if(rng.randi_range(1, 100)<lose_chance):
		SelfDistruct()
		map.DespawnByRef(self)
		return
	
	if(my_item!=null):
		map.DespawnByRef(my_item)
	
	var id:int=rng.randi_range(0, Item.max_id)
	id_holder+=1
	var new_item:Item=map.Spawn("item", name+"#item#"+str(id_holder), 2, spawn_pos.global_position, spawn_pos.global_rotation)
	
	my_item=new_item
	new_item.Initiate(id, self)
	


func SelfDistruct()->void:
	GameplayProcessor.CreateGambler()


