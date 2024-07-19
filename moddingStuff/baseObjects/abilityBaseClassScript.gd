extends Resource

class_name AbilityBase

@export var reload_base:int
@export var script_paths:String
var MID:String


func Initialize(mod_dictionary:Dictionary, file_paths:String)->void:
	MID=mod_dictionary["author"]+":"+mod_dictionary["uid"]
	reload_base=mod_dictionary["reload_base"]
	script_paths=mod_dictionary["paths_to_script"]
	

func Use(user:Player)->void:
	pass
