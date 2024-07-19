extends Node

var Core:Dictionary
var ServerVariables:Dictionary
var ClientVariables:Dictionary
var Settings:Dictionary


func Initialize()->void:
	tree_exited.connect(SaveData)
	LoadStoredData()

func LoadHardcodedData(type:String)->void:
	match type:
		"Core":
			Core["MinimalTextureSize"]=int(32)
			Core["AppID"]=int(480)
			Core["ObjectScale"]=int(4)
			Core["ZoomMax"]=float(1)
			Core["ZoomMin"]=float(0.1)
			Core["ZoomStep"]=float(0.1)
			Core["EditorCamSpeed"]=float(5)
			Core["RenderResolutionX"]=int(1152)
			Core["RenderResolutionY"]=int(648)
		"ServerData":
			ServerVariables["DefaultServerName"]=String("My Server")
			ServerVariables["DefaultPort"]=int(25565)
			ServerVariables["DefaultFriendMode"]=int(0)
		"ClientData":
			ClientVariables["DefaultName"]=String("Rubiroid")
			ClientVariables["DefaultTeam"]=int(0)
			ClientVariables["DefaultAbility"]=String("basecontent:RandomAbil")
			
		"Settings":
			Settings["ShowModLoadInfo"]=bool(false)


func LoadStoredData()->void:
	var dir:DirAccess=DirAccess.open("res://")
	if(!dir.dir_exists("data")):
		dir.make_dir("data")
	
	dir.change_dir("data")
	var storage:FileAccess
	
	if(dir.file_exists("core.json")):
		storage=FileAccess.open("res://data//core.json", FileAccess.READ)
		Core=JSON.parse_string(storage.get_as_text())
		storage.close()
	else:
		LoadHardcodedData("Core")
	
	if(dir.file_exists("server_data.json")):
		storage=FileAccess.open("res://data//server_data.json", FileAccess.READ)
		ServerVariables=JSON.parse_string(storage.get_as_text())
		storage.close()
	else:
		LoadHardcodedData("ServerData")
	
	if(dir.file_exists("client_data.json")):
		storage=FileAccess.open("res://data//client_data.json", FileAccess.READ)
		ClientVariables=JSON.parse_string(storage.get_as_text())
		storage.close()
	else:
		LoadHardcodedData("ClientData")
	
	if(dir.file_exists("settings.json")):
		storage=FileAccess.open("res://data//settings.json", FileAccess.READ)
		Settings=JSON.parse_string(storage.get_as_text())
		storage.close()
	else:
		LoadHardcodedData("Settings")
	

func SaveData()->void:
	var dir:DirAccess=DirAccess.open("res://")
	if(!dir.dir_exists("data")):
		dir.make_dir("data")
	
	
	var store:FileAccess=FileAccess.open("res://data//core.json", FileAccess.WRITE)
	store.store_string(JSON.stringify(Core, "\t"))
	store.close()
	
	store=FileAccess.open("res://data//server_data.json", FileAccess.WRITE)
	store.store_string(JSON.stringify(ServerVariables, "\t"))
	store.close()
	
	store=FileAccess.open("res://data//client_data.json", FileAccess.WRITE)
	store.store_string(JSON.stringify(ClientVariables, "\t"))
	store.close()
	
	store=FileAccess.open("res://data//settings.json", FileAccess.WRITE)
	store.store_string(JSON.stringify(Settings, "\t"))
	store.close()
