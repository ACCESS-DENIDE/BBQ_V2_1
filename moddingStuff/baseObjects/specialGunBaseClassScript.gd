extends Resource

class_name SpecialGunBase


@export var price:int
@export var ref_to_model:String
@export var description:String
@export var ref_to_script:String
var MID:String

func Initialize(mod_dictionary:Dictionary, file_paths:String)->void:
	MID=mod_dictionary["author"]+":"+mod_dictionary["uid"]
	price=mod_dictionary["price"]
	ref_to_model=mod_dictionary["paths_to_scene"]
	ref_to_script=mod_dictionary["paths_to_script"]
	description=mod_dictionary["description"]


func Shoot(user:Player)->void:
	pass
