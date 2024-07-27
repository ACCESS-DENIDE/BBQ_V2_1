extends Node

const api_version:float=0.1
const is_in_editor:bool=true

var mod_folder_path:String=""

var ability_mods:Array
var gun_mods:Array
var special_weapon_mods:Array
var prop_mods:Array
var entity_mods:Array


signal ModLoaded(path:String)

func Initialize()->void:
	if(is_in_editor):
		mod_folder_path="res://mods/"
	else:
		mod_folder_path=OS.get_executable_path()
		var dirs:Array=mod_folder_path.split("/")
		mod_folder_path=""
		for i:int in range(0, dirs.size()-1):
			mod_folder_path+=("/")
			mod_folder_path+=dirs[i]
		
		mod_folder_path+="/"
		mod_folder_path+="mods/"
	LoadMods()
	
	
	if(GlobalData.Settings["ShowModLoadInfo"]):
		var string_info:String
		string_info="Mod load completed, loaded:\n
		Ability: "+str(ability_mods.size())+"\n
		Weapons: "+str(gun_mods.size())+"\n
		Special weapons: "+str(special_weapon_mods.size())+"\n
		Props: "+str(prop_mods.size())+"\n
		Entity: "+str(entity_mods.size())
		OS.alert(string_info, "Mods loaded successfuly")

func LoadMods()->void:
	LoadModsFromDir(mod_folder_path)


func LoadModsFromDir(dir:String)->void:
	
	var mod_folder:DirAccess=DirAccess.open(dir)
	var recurse_folders:PackedStringArray=mod_folder.get_directories()
	
	for i in recurse_folders:
		LoadModsFromDir(dir+"/"+i)
	
	var files:PackedStringArray=mod_folder.get_files()
	
	for i:String in files:
		if(i.split(".")[1]=="json"):
			var loaded_json:Dictionary
			var file_path:String=dir+"/"+i
			var file:FileAccess=FileAccess.open(file_path, FileAccess.READ)
			loaded_json=JSON.parse_string(file.get_as_text())
			file.close()
			if(!CheckModTags(loaded_json, file_path, ["author", "uid", "type", "api_version", "display_name"])):
				return
			if(!CheckVersion(loaded_json, file_path)):
				return
			match loaded_json["type"]:
				"ability":
					if(!CheckModTags(loaded_json, file_path, ["paths_to_scene", "reload_base"])):
						return
					var new_abil:AbilityBase=AbilityBase.new()
					new_abil.Initialize(loaded_json, file_path)
					ability_mods.append(new_abil)
				"gun":
					if(!CheckModTags(loaded_json, file_path, ["effective_distance", "damage", 
					"spread", "mag_size", "reload_time", "rounds_per_second", "raycasts_per_shot", 
					"price", "is_auto", "is_penetration", "paths_to_scene", "shoot_sound", "reload_end_sound", "reload_start_sound", "recoil"])):
						return
					
					var new_gun:GunBase=GunBase.new()
					new_gun.Initialize(loaded_json, file_path)
					gun_mods.append(new_gun)
					
				"special_gun":
					if(!CheckModTags(loaded_json, file_path, ["paths_to_scene", "price", "description"])):
						return
					var new_abil:AbilityBase=AbilityBase.new()
					new_abil.Initialize(loaded_json, file_path)
					special_weapon_mods.append(new_abil)
				"prop":
					if(!CheckModTags(loaded_json, file_path, ["paths_to_scene"])):
						return
					var new_prop:PropBase=PropBase.new()
					new_prop.Initialize(loaded_json, file_path)
					prop_mods.append(new_prop)
				"entity":
					if(!CheckModTags(loaded_json, file_path, ["paths_to_scene"])):
						return
					var new_entity:EntityBase=EntityBase.new()
					new_entity.Initialize(loaded_json, file_path)
					prop_mods.append(new_entity)
				_:
					CriticalLoadError("Unknown mod type", file_path)


func CriticalLoadError(reason:String, location:String)->void:
	location=location.replace("//", "/")
	reason=reason.replace("//", "/")
	var err:String
	err="Critical error on mod load!\nReason: "+reason+"\n Location: "+location;
	OS.alert(err, "Mod Loading")
	##TODO: Maybe add agressive quit
	OS.crash("I'm dead")

func CheckModTags(dic:Dictionary, dir:String, tags:Array)->bool:
	for i:String in tags:
		if(!dic.has(i)):
			CriticalLoadError("Mod has no data: ["+i+"]", dir)
			return false
	return true

func CheckVersion(dic:Dictionary, path:String)->bool:
	var mod_api:float=dic["api_version"]
	if(mod_api>api_version):
		CriticalLoadError("Too old client api, requered: "+ str(mod_api)+", installed: "+str(api_version), path)
		return false
	return true

func CheckFileExistance(path:String, root_path:String)->bool:
	var mod_folder:DirAccess=DirAccess.open(mod_folder_path)
	if(!mod_folder.file_exists(path)):
		CriticalLoadError("File not found in location: "+path, root_path)
		return false
	return true

func CheckFunctionExistance(program:String, function:String, path:String, root_path:String)->bool:
	var script := GDScript.new()
	script.source_code = program
	
	if(!script.has_method(function)):
		CriticalLoadError("Function < "+function+ " > not found in location: "+path, root_path)
		return false
	return true

func CheckFileFormat(path:String, root_path:String, format:String)->bool:
	if(path.split(".")[1]!=format):
		CriticalLoadError("Wrong file format. Expected '"+format+"', got '"+path.split(".")[1]+"'", root_path)
		return false
	return true


func LoadAudio(path:String, root_path:String)->AudioStreamOggVorbis:
	var new_as:AudioStreamOggVorbis=AudioStreamOggVorbis.new()
	if(!CheckFileExistance(path, root_path)):
		return null
	
	if(!CheckFileFormat(path, root_path, "ogg")):
		return null
	
	new_as=AudioStreamOggVorbis.load_from_file(mod_folder_path+path)
	
	return new_as
	
	

func LoadScene(path:String, root_path:String, parrent:Node3D)->Node3D:
	if(!CheckFileExistance(path, root_path)):
		return null
	
	if(!CheckFileFormat(path, root_path, "tscn")):
		return null
	var new_scene:Node3D=load(path).instantiate()
	parrent.add_child(new_scene)
	return new_scene
