extends Resource

class_name MapWall

@export var pierse_chance:float
@export var ref_to_model:String

@export var hit_sound:AudioStreamOggVorbis
var MID:String

func Initialize(mod_dictionary:Dictionary, file_paths:String):
	MID=mod_dictionary["author"]+":"+mod_dictionary["uid"]
	pierse_chance=mod_dictionary["pierce_chance"]
	ref_to_model=mod_dictionary["paths_to_scene"]
	hit_sound=ModdingApi.LoadAudio(mod_dictionary["hit_sound"], file_paths)
