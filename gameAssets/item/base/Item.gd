extends Node3D

class_name Item

static var max_id:int=14

var OID:String
@export var posible_list:Array[ItemInfo]
var my_id:int


var my_name:String
var my_description:String

var gambler:Node3D=null

func Initiate(id:int, my_gambler:Node3D)->void:
	var model:Node3D=posible_list[id].model.instantiate()
	add_child(model)
	my_id=id
	gambler=my_gambler
	my_name=posible_list[id].display_name
	my_description=posible_list[id].desciption
	$InterractionComponent.interractor_name=my_name
	Networking.URPC(self, "InitiateClient", [id])

static func  GetAllID()->int:
	return max_id

func InitiateClient(arr:Array, caller:int)->void:
	if(caller!=Networking.GetServerID()):
		return
	var id:int=arr[0]
	var model:Node3D=posible_list[id].model.instantiate()
	add_child(model)
	my_id=id
	my_name=posible_list[id].display_name
	my_description=posible_list[id].desciption
	$InterractionComponent.interractor_name=my_name
	

func OnInterraction(id:int)->void:
	GameplayProcessor.GetPlayerWithID(id).AddItem(my_id)
	var map:Node3D=SceneProcessor.loaded_scene
	gambler.my_item=null
	map.DespawnByRef(self)
