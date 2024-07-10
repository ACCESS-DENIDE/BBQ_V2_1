extends Node

const api_version:float=0.1

const mod_folder_path:String="res://mods//"

var ability_mods:Array
var map_floor_mods:Array
var map_wall_mods:Array
var gun_mods:Array
var special_weapon_mods:Array
var prop_mods:Array
var entity_mods:Array


signal ModLoaded(path:String)

func Initialize():
	LoadMods()
	
	
	if(GlobalData.Settings["ShowModLoadInfo"]):
		var string_info:String
		string_info="Mod load completed, loaded:\n
		Walls: "+str(map_wall_mods.size())+"\n
		Floors: "+str(map_floor_mods.size())+"\n
		Ability: "+str(ability_mods.size())+"\n
		Weapons: "+str(gun_mods.size())+"\n
		Special weapons: "+str(special_weapon_mods.size())+"\n
		Props: "+str(prop_mods.size())+"\n
		Entity: "+str(entity_mods.size())
		OS.alert(string_info, "Mods loaded successfuly")

func LoadMods():
	LoadModsFromDir(mod_folder_path)
	pass


func LoadModsFromDir(dir:String):
	var mod_folder:DirAccess=DirAccess.open(dir)
	
	var recurse_folders=mod_folder.get_directories()
	
	for i in recurse_folders:
		LoadModsFromDir(dir+"//"+i)
	
	var files=mod_folder.get_files()
	
	for i in files:
		if(i.split(".")[1]=="json"):
			var loaded_json:Dictionary
			var file_path:String=dir+"//"+i
			var file:FileAccess=FileAccess.open(file_path, FileAccess.READ)
			loaded_json=JSON.parse_string(file.get_as_text())
			file.close()
			if(!CheckModTags(loaded_json, file_path, ["author", "uid", "type", "api_version", "display_name"])):
				return
			if(!CheckVersion(loaded_json, file_path)):
				return
			match loaded_json["type"]:
				"map_floor":
					if(!CheckModTags(loaded_json, file_path, ["speed_modifier_chance", "paths_to_scene", "step_sound"])):
						return
					var new_floor:MapFloor=MapFloor.new()
					new_floor.Initialize(loaded_json, file_path)
					map_floor_mods.append(new_floor)
				"map_wall":
					if(!CheckModTags(loaded_json, file_path, ["paths_to_scene", "pierce_chance", "hit_sound"])):
						return
					var new_wall:MapWall=MapWall.new()
					new_wall.Initialize(loaded_json, file_path)
					map_wall_mods.append(new_wall)
				"ability":
					if(!CheckModTags(loaded_json, file_path, ["paths_to_script", "reload_base"])):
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
					if(!CheckModTags(loaded_json, file_path, ["paths_to_script", "paths_to_scene", "price", "description"])):
						return
					var new_abil:AbilityBase=AbilityBase.new()
					new_abil.Initialize(loaded_json, file_path)
					special_weapon_mods.append(new_abil)
				"prop":
					if(!CheckModTags(loaded_json, file_path, ["paths_to_script", "paths_to_scene"])):
						return
					var new_prop:PropBase=PropBase.new()
					new_prop.Initialize(loaded_json, file_path)
					prop_mods.append(new_prop)
				"entity":
					if(!CheckModTags(loaded_json, file_path, ["paths_to_script", "paths_to_scene"])):
						return
					var new_entity:EntityBase=EntityBase.new()
					new_entity.Initialize(loaded_json, file_path)
					prop_mods.append(new_entity)
				_:
					CriticalLoadError("Unknown mod type", file_path)
	
	pass


func TestGDApiFunc(a:int, b:int):
	var c=a+b
	return c

func CriticalLoadError(reason:String, location:String):
	location=location.replace("//", "/")
	reason=reason.replace("//", "/")
	var err:String
	err="Critical error on mod load!\nReason: "+reason+"\n Location: "+location;
	OS.alert(err, "Mod Loading")
	##TODO: Maybe add agressive quit
	get_tree().quit()

func CheckModTags(dic:Dictionary, dir:String, tags:Array)->bool:
	for i in tags:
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

func LoadScript(script_dist:String, script_owner:Node3D, functions:Array, root_path:String)->bool:
	
	if(!CheckFileExistance(script_dist, root_path)):
		return false
	
	if(!CheckFileFormat(script_dist, root_path, "gd")):
		return false
	
	var script_file:FileAccess=FileAccess.open(mod_folder_path+script_dist,FileAccess.READ)
	var internal_script=script_file.get_as_text()
	script_file.close()
	for i in functions:
		if(!CheckFunctionExistance(internal_script, i, mod_folder_path+script_dist, root_path)):
			return false
	
	var script := GDScript.new()
	script.source_code = internal_script
	script.reload()
	script_owner.set_script(script)
	
	return true

func LoadTextures(path:String, root_path:String)->ImageTexture:
	var ret:ImageTexture=null
	
	var img:Image=Image.new()
	
	if(!CheckFileExistance(path, root_path)):
		return null
	
	if(!CheckFileFormat(path, root_path, "png")):
		return null
	
	var err=img.load(mod_folder_path+path)
	
	var texture_size:int=int(GlobalData.Core["MinimalTextureSize"])
	if(err!=OK):
		return ret
	ret=ImageTexture.new()
	ret=ImageTexture.create_from_image(img)
	
	
	
	if(ret.get_height() < texture_size):
		CriticalLoadError("Too small texture heigh in: "+path+".", root_path)
		return null
	
	if(ret.get_width() < texture_size):
		CriticalLoadError("Too small texture width in: "+path+".", root_path)
		return null
	
	
	if(ret.get_height() % texture_size!=0):
		CriticalLoadError("Wrong texture heigh in: "+path+".", root_path)
		return null
	
	if(ret.get_width() % texture_size!=0):
		CriticalLoadError("Wrong texture width in: "+path+".", root_path)
		return null
	
	return ret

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
	
	if(!CheckFileFormat(path, root_path, "gltf")):
		return null
	var gltf_document_load = GLTFDocument.new()
	var gltf_state_load = GLTFState.new()
	gltf_document_load.append_from_file("res://mods//"+path, gltf_state_load)
	var gltf_scene_root_node = gltf_document_load.generate_scene(gltf_state_load)
	parrent.add_child(gltf_scene_root_node)
	return gltf_scene_root_node
	
	

