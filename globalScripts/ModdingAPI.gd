extends Node

const api_version:float=0.1

const map_file_format:String="tscn"
const mod_file_format:String="pck"
const disabled_mod_file_format:String="off"

var mod_folder_path:String=""
var map_folder_path:String=""

var ability_mods:Array[PackedScene]
var gun_mods:Array[PackedScene]
var special_weapon_mods:Array[PackedScene]
var prop_mods:Array[PackedScene]
var entity_mods:Array[PackedScene]

var mod_file_list:Array[Dictionary]

var OID_descriptor:Dictionary={}

signal mod_loaded(path:String)
signal mod_sync_done()


func Initialize()->void:
	var temp_res:String=ProjectSettings.globalize_path("res://")
	if(temp_res==""):
		var container:PackedStringArray=(OS.get_executable_path()).split("/")
		temp_res=""
		for i in range(0, container.size()-1):
			temp_res+=container[i]+"/"
		
	var temp_acces:DirAccess=DirAccess.open(temp_res)
	if(!temp_acces.dir_exists("maps")):
		temp_acces.make_dir("maps")
	if(!temp_acces.dir_exists("mods")):
		temp_acces.make_dir("mods")
	mod_folder_path=temp_res+"mods/"
	map_folder_path=temp_res+"maps/"
	LoadMods()
	
	Networking.file_download_done.connect(OnFileDownloaded)
	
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
	ability_mods.clear()
	gun_mods.clear()
	special_weapon_mods.clear()
	prop_mods.clear()
	entity_mods.clear()
	mod_file_list.clear()
	OID_descriptor.clear()
	LoadModsFromDir(mod_folder_path)



func GetDisabledMods()->Array:
	var ret:Array=[]
	
	var mod_folder:DirAccess=DirAccess.open(mod_folder_path)
	var files:PackedStringArray=mod_folder.get_files()
	
	for file_path:String in files:
		if(file_path.split(".")[1]==disabled_mod_file_format):
			ret.append(file_path.split(".")[0])
	
	return ret



func GetEnabledMods()->Array:
	var ret:Array=[]
	
	var mod_folder:DirAccess=DirAccess.open(mod_folder_path)
	var files:PackedStringArray=mod_folder.get_files()
	
	for file_path:String in files:
		if(file_path.split(".")[1]==mod_file_format):
			ret.append(file_path.split(".")[0])
	
	return ret



func DisableMod(id:String)->void:
	
	var mod_folder:DirAccess=DirAccess.open(mod_folder_path)
	if(mod_folder.file_exists(id+"."+mod_file_format)):
		mod_folder.rename(id+"."+mod_file_format, id+"."+disabled_mod_file_format)



func EnableleMod(id:String)->void:
	var mod_folder:DirAccess=DirAccess.open(mod_folder_path)
	if(mod_folder.file_exists(id+"."+disabled_mod_file_format)):
		mod_folder.rename(id+"."+disabled_mod_file_format, id+"."+mod_file_format)

func RequestModSync(arr:Array, caller:int)->void:
	StartSyncMods(caller)

func LoadModsFromDir(dir:String)->void:
	
	var mod_folder:DirAccess=DirAccess.open(dir)
	var files:PackedStringArray=mod_folder.get_files()
	
	
	
	for file_path:String in files:
		if(file_path.split(".")[1]==mod_file_format):
			var loaded_json:Dictionary={}
			loaded_json=LoadPackage(mod_folder_path+file_path)
			if(!CheckDictionaryFields(loaded_json, ["author", "uid", "api_version", "display_name"], file_path)):
				return
			if(!CheckVersion(loaded_json, file_path)):
				return
			loaded_json["MID"]=loaded_json["author"]+"/"+loaded_json["uid"]
			var mod_info:Dictionary={}
			
			mod_info["author"]=loaded_json["author"]
			mod_info["display_name"]=loaded_json["display_name"]
			mod_info["path"]=file_path
			mod_info["MID"]=loaded_json["MID"]
			
			if(loaded_json.has("description")):
				mod_info["description"]=loaded_json["description"]
			
			mod_file_list.append(mod_info)
			
			var content_arr:Array=[]
			
			content_arr=loaded_json["content"]
			
			for i:String in content_arr:
				var type:String=i.split("@")[0]
				var path:String=i.split("@")[1]
				
				var new_load:PackedScene=load("res://"+loaded_json["uid"]+"/"+path)
				
				if(new_load==null):
					CriticalLoadError("Content load error", file_path)
				
				match type:
					"ability":
						ability_mods.append(new_load)
					"gun":
						gun_mods.append(new_load)
					"special_gun":
						special_weapon_mods.append(new_load)
					"prop":
						prop_mods.append(new_load)
					"entity":
						entity_mods.append(new_load)
					_:
						CriticalLoadError("Unknown content type", file_path)
				var test_probe:Node3D=new_load.instantiate()
				OID_descriptor[mod_info["MID"]+"/"+test_probe.display_name]=new_load
			
			mod_loaded.emit(file_path)
			

func GetSceneRef(oid:String)->PackedScene:
	if(OID_descriptor.has(oid)):
		return OID_descriptor[oid]
	else:
		return null





func CheckDictionaryFields(dict:Dictionary, fields:Array, path:String="")->bool:
	for i:String in fields:
		if(!dict.has(i)):
			CriticalLoadError("Manifest has no critical info: "+ i, path)
			return false
	return true

func CriticalLoadError(reason:String, location:String)->void:
	location=location.replace("//", "/")
	reason=reason.replace("//", "/")
	var err:String
	err="Critical error on mod load!\nReason: "+reason+"\n Location: "+mod_folder_path+location
	OS.alert(err, "Mod Loading")
	OS.kill(OS.get_process_id())

func CheckVersion(dic:Dictionary, path:String)->bool:
	var mod_api:float=dic["api_version"]
	if(mod_api>api_version):
		CriticalLoadError("Too old client api, requered: "+ str(mod_api)+", installed: "+str(api_version), path)
		return false
	return true

func CheckFileExistance(path:String, root_path:String)->bool:
	var mod_folder:DirAccess=DirAccess.open("res://")
	if(!mod_folder.file_exists(path)):
		CriticalLoadError("File not found in location: "+path, root_path)
		return false
	return true


func CheckFileFormat(path:String, root_path:String, format:String)->bool:
	if(path.split(".")[1]!=format):
		CriticalLoadError("Wrong file format. Expected '"+format+"', got '"+path.split(".")[1]+"'", root_path)
		return false
	return true

func GetMapList()->Array:
	var ret:Array[String]=[]
	var mod_folder:DirAccess=DirAccess.open(map_folder_path)
	var files:PackedStringArray=mod_folder.get_files()
	
	for i:String in files:
		if(i.split(".")[1]==map_file_format):
			ret.append(i.split(".")[0]) 
	
	return ret



func LoadPackage(path:String)->Dictionary:
	var mod_manifest:Dictionary={}
	var res:bool=ProjectSettings.load_resource_pack(path)
	
	if(!res):
		CriticalLoadError("Can't load mod properly", path)
		return {}
	
	if(!CheckFileExistance("ModManifest.json", path)):
		return {}
	
	var file:FileAccess=FileAccess.open("res://ModManifest.json", FileAccess.READ)
	mod_manifest=JSON.parse_string(file.get_as_text())
	file.close()
	
	var dir:DirAccess = DirAccess.open("res://")
	dir.remove("res://ModManifest.json")
	
	return mod_manifest





func StartSyncMods(peer:int)->void:
	var mod_folder:Array=GetEnabledMods()
	if(mod_folder.size()==0):
		return
	var mod_file:FileAccess=FileAccess.open(mod_folder_path+mod_folder[0]+"."+mod_file_format, FileAccess.READ)
	var content:String=mod_file.get_as_text()
	mod_file.close()
	
	
	Networking.URPC(self, "CheckMod", [0, mod_folder[0], content.hash()], [peer])

var synced_mod_counter:int=0

func CheckMod(arr:Array, caller:int)->void:
	if(Networking.GetServerID()!=caller):
		return
	var mod_folder:DirAccess=DirAccess.open(mod_folder_path)
	
	if(arr[0]==0):
		synced_mod_counter=0
		for i in mod_folder.get_files():
			DisableMod(i.split(".")[0])
	
	arr[1]=arr[1].split(".")[0]+"."+disabled_mod_file_format
	
	if(!mod_folder.file_exists(arr[1])):
		Networking.URPC(self, "GetModRequest", [arr[1]])
		return
	
	var mod_file:FileAccess=FileAccess.open(mod_folder_path+arr[1], FileAccess.READ)
	var content:String=mod_file.get_as_text()
	mod_file.close()
	
	
	if(arr[2]!=content.hash()):
		OS.alert("Mod overlapping!")
		Networking.Leave()
		return
	
	EnableleMod(arr[1].split(".")[0])
	synced_mod_counter+=1
	Networking.URPC(self, "NextSyncMod", [arr[0]+1])
	


func GetModRequest(arr:Array, caller:int)->void:
	Networking.SendFile("mods/"+arr[0].split(".")[0]+"."+mod_file_format, caller)


func GetModSyncDone(arr:Array, caller:int)->void:
	if(Networking.GetServerID()!=caller):
		return
	
	
	LoadMods()
	mod_sync_done.emit()


func OnFileDownloaded(file_name:String, id:int)->void:
	synced_mod_counter+=1
	if(file_name.split(".")[1]==mod_file_format):
		Networking.URPC(self, "NextSyncMod", [synced_mod_counter+1])

func NextSyncMod(arr:Array, caller:int)->void:
	
	
	
	var mod_folder:Array=GetEnabledMods()
	if(arr[0]>mod_folder.size()-1):
		Networking.URPC(self, "GetModSyncDone", [], [caller])
		return
	var mod_file:FileAccess=FileAccess.open(mod_folder_path+mod_folder[arr[0]]+"."+mod_file_format, FileAccess.READ)
	var content:String=mod_file.get_as_text()
	mod_file.close()
	
	
	Networking.URPC(self, "CheckMod", [arr[0], mod_folder[arr[0]+"."+mod_file_format], content.hash()], [caller])




