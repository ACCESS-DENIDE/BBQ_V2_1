extends Resource
class_name GunBase

@export var dist:float
@export var damage:float
@export var spread:float
@export var clip_size:int
@export var reload_time:float
@export var rps:float
@export var traces_per_shot:int
@export var price:int
@export var recoil:float
@export var is_auto:bool
@export var is_penetrating:bool
@export var ref_to_model:String
var ref_to_sourse:String

@export var shoot_sound:AudioStreamOggVorbis
@export var reload_start_sound:AudioStreamOggVorbis
@export var reload_end_sound:AudioStreamOggVorbis
var MID:String

func Initialize(mod_dictionary:Dictionary, file_paths:String)->void:
	MID=mod_dictionary["author"]+":"+mod_dictionary["uid"]
	dist=mod_dictionary["effective_distance"]
	damage=mod_dictionary["damage"]
	spread=mod_dictionary["spread"]
	clip_size=mod_dictionary["mag_size"]
	reload_time=mod_dictionary["reload_time"]
	rps=mod_dictionary["rounds_per_second"]
	traces_per_shot=mod_dictionary["raycasts_per_shot"]
	price=mod_dictionary["price"]
	recoil=mod_dictionary["recoil"]
	is_auto=mod_dictionary["is_auto"]
	is_penetrating=mod_dictionary["is_penetration"]
	ref_to_model=mod_dictionary["paths_to_scene"]
	shoot_sound=ModdingApi.LoadAudio(mod_dictionary["shoot_sound"], file_paths)
	reload_start_sound=ModdingApi.LoadAudio(mod_dictionary["reload_start_sound"], file_paths)
	reload_end_sound=ModdingApi.LoadAudio(mod_dictionary["reload_end_sound"], file_paths)
	ref_to_sourse=file_paths
	

