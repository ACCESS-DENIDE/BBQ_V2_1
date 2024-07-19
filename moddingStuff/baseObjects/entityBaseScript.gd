extends Resource

class_name EntityBase

@export var ref_to_scene:String
@export var ref_to_script:String
var MID:String

func Initialize(mod_dictionary:Dictionary, file_paths:String)->void:
	MID=mod_dictionary["author"]+":"+mod_dictionary["uid"]
	ref_to_scene=mod_dictionary["paths_to_scene"]
	ref_to_script=mod_dictionary["paths_to_script"]
