extends Node

const api_version:float=0.1

const mod_folder_path:String="res://Mods//"

var AbilityMods:Array
var MapFloorMods:Array
var MapWallMods:Array
var WeaponMods:Array
var SpecialWeaponMods:Array
##TODO Add PropMods
var PropMods:Array
var SpawnableMods:Array


signal ModLoaded(path:String)

func Initialize():
	LoadMods()
	
	
	if(GlobalData.Settings["ShowModLoadInfo"]):
		var string_info:String
		string_info="Mod load completed, loaded:\n
		Walls: "+str(MapWallMods.size())+"\n
		Floors: "+str(MapFloorMods.size())+"\n
		Ability: "+str(AbilityMods.size())+"\n
		Weapons: "+str(WeaponMods.size())+"\n
		Special weapons: "+str(SpecialWeaponMods.size())+"\n
		Props: "+str(PropMods.size())+"\n
		Other: "+str(SpawnableMods.size())
		OS.alert(string_info, "Success")

func LoadMods():
	LoadModsFromDir("res://Mods")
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
					if(!CheckModTags(loaded_json, file_path, ["texture_path", "step_sound_path"])):
						return
					#var test_zone:MapFloor=MapFloor.new()
					#test_zone.Initialize(loaded_json, file_path)
					#MapFloorMods.append(test_zone)
				"map_wall":
					if(!CheckModTags(loaded_json, file_path, ["texture_path", "hit_sound_path"])):
						return
					#var test_zone:MapWall=MapWall.new()
					#test_zone.Initialize(loaded_json, file_path)
					#MapWallMods.append(test_zone)
				_:
					CriticalLoadError("Unknown mod type", file_path)
	
	pass


func GetNewAPIEntry()->LuaAPI:
	var new_api:LuaAPI=LuaAPI.new()
	
	new_api.bind_libraries(["base", "table", "string"])
	new_api.push_variant("TestGDAPI", TestGDApiFunc)
	
	return new_api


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
	var mod_folder:DirAccess=DirAccess.open("res://Mods")
	if(!mod_folder.file_exists(path)):
		CriticalLoadError("File not found in location: "+path, root_path)
		return false
	return true

func CheckFunctionExistance(program:String, function:String, path:String, root_path:String)->bool:
	var test_api:LuaAPI=LuaAPI.new()
	test_api.do_string(program)
	if(!test_api.function_exists(function)):
		CriticalLoadError("Function < "+function+ " > not found in location: "+path, root_path)
		return false
	return true

func CheckFileFormat(path:String, root_path:String, format:String)->bool:
	if(path.split(".")[1]!=format):
		CriticalLoadError("Wrong file format. Expected '"+format+"', got '"+path.split(".")[1]+"'", root_path)
		return false
	return true

func LoadScript(script_dist:String, ref:LuaAPI, functions:Array, root_path:String)->bool:
	
	if(!CheckFileExistance(script_dist, root_path)):
		return false
	
	if(!CheckFileFormat(script_dist, root_path, "lua")):
		return false
	
	var script_file:FileAccess=FileAccess.open(mod_folder_path+script_dist,FileAccess.READ)
	var internal_script=script_file.get_as_text()
	script_file.close()
	for i in functions:
		if(!CheckFunctionExistance(internal_script, i, mod_folder_path+script_dist, root_path)):
			return false
	
	ref.do_string(internal_script)
	return true

func LoadTextures(path:String, root_path:String)->ImageTexture:
	var ret:ImageTexture=null
	
	var img:Image=Image.new()
	
	if(!CheckFileExistance(path, root_path)):
		return null
	
	if(!CheckFileFormat(path, root_path, "png")):
		return null
	
	var err=img.load(mod_folder_path+path)
	
	var texture_size:int=int(GlobalData.Core["TextureSize"])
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

func GetCropedTexture(img:Texture, x:int, y:int)->AtlasTexture:
	var texture_size:int=int(GlobalData.Core["TextureSize"])
	var reg:Rect2=Rect2(texture_size*x, texture_size*y,texture_size, texture_size)
	var ret:AtlasTexture=AtlasTexture.new()
	
	ret.atlas=img
	ret.region=reg
	
	
	return ret

func LoadAudio(path:String, root_path:String)->AudioStreamOggVorbis:
	var new_as:AudioStreamOggVorbis=AudioStreamOggVorbis.new()
	if(!CheckFileExistance(path, root_path)):
		return null
	
	if(!CheckFileFormat(path, root_path, "ogg")):
		return null
	
	new_as=AudioStreamOggVorbis.load_from_file(mod_folder_path+path)
	
	return new_as
	
	
