extends Resource
class_name MapFloor

@export var movment_speed_modif:float
@export var ref_to_model:String

@export var step_sound:AudioStreamOggVorbis
var MID:String

func Initialize(mod_dictionary:Dictionary, file_paths:String):
	MID=mod_dictionary["author"]+":"+mod_dictionary["uid"]
	movment_speed_modif=mod_dictionary["speed_modifier_chance"]
	ref_to_model=mod_dictionary["paths_to_scene"]
	step_sound=ModdingApi.LoadAudio(mod_dictionary["step_sound"], file_paths)
