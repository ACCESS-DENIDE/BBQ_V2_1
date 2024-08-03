extends Node


## Класс, ответственный за все сетевые взаимодействия, если у функции нет описания, значит вам НЕ НУЖНО её вызывать

## True когда подключенк серверу, или сам сервер, иначе False
var is_online:bool=false
## True когда пир является сервером
var is_server:bool=false
## True когда игра запущена
var is_started:bool=false
## Содержит уникальный сетевой идентификатор своего пира
var net_id:int=0
## Список возможных режимов
enum MULTIPLAYER_MODE {Steamworks=0, LAN=1}
## Означает момент, когда произошла ошибка
enum CONNECTION_ERROR_TYPE {OnConnect=-1, OnHost=-2}
## Содержит текущий сетевой режим: 0-Steam, 1-LAN
var cur_mode:MULTIPLAYER_MODE=MULTIPLAYER_MODE.Steamworks

#syncer variabels
## Список некритичных переменных для автоматической синхронизации
var unrel_list:Array
## Список критичных переменных для автоматической синхронизации
var rel_list:Array
## Список переменных для синхронизаци при изменении
var on_change_list:Dictionary
## Упакованные данные некритичных переменных для автоматической синхронизации
var unrel_sheet:Dictionary
## Упакованные данные критичных переменных для автоматической синхронизации
var rel_sheet:Dictionary
## Таймер синхронизации
var timer:Timer
## Промежуток синхронизации
var sync_clock:float=0.05
## Переменные, синхронизация которых не принимается
var blocked_sync:Array
## Направление синхронизации
enum REPLICATION_MODE {FromServer=0, FromOwner=1}
## Ссылка на лист для лобби в стиме
var calb_list:ItemList
## Найденные в последний поиск лобби
var found_arr:Array


## Сигнал, вызываемый на сервере при подключении нового пира
signal peer_connected(peer_id:int)
## Сигнал, вызываемый на сервере при отключении
signal peer_disconnected(peer_id:int)
## Сигнал, вызываемый на сервере при создании сервера
signal server_created(server_id:int)
## Сигнал, вызываемый на сервере при закрытии сервера
signal server_closed()
## Сигнал, вызываемый на клиенте при подключении к серверу
signal connected_to_server(connected_server_id:int)
## Сигнал, вызываемый на клиенте при отключении от сервера
signal disconnected_from_server()
## Сигнал, вызываемый на клиенте при ошибке подключения
signal connection_failed(error_code:int)
## Сигнал срабатывающий при получении текстового сообщения
signal message_recieved(sender_id:int, msg:String)
## Сигнал срабатывающий при обновлении данных лобби
signal lobby_data_update()
## Вызывается при изменении количества подключенных пиров
signal lobby_peers_update(peer_list:Array)
## Сигнал старта игры
signal game_start()

func _ready()->void:
	timer=Timer.new()
	add_child(timer)
	timer.timeout.connect(SendSync)
##Инициализация мультиплеера
func Initialize()->bool:
	var dict:Dictionary={}
	SteamNet.Initiate(dict, int(GlobalData.Core["AppID"]))
	LANnet.Initiate()
	
	return true

func _process(delta:float)->void:
	
	if(!is_online):
		return
	
	
	LoadUnrel()
	LoadRel()
	LoadOnChange()


func RecievedMessage(id:int, msg:String)->void:
	message_recieved.emit(id, msg)

func UpdatePeerList()->void:
	match cur_mode:
		0:
			lobby_peers_update.emit(SteamNet.GetLobbyPeers())
		1:
			lobby_peers_update.emit(LANnet.connected_peers)

func DataUpdate()->void:
	lobby_data_update.emit()


func StartDataSync()->void:
	timer.start(sync_clock)


func StopDataSync()->void:
	timer.stop()



func SendSync()->void:
	if(rel_sheet.keys().size()>0):
		URPC(self ,"LoadVariabels", [rel_sheet])
	
	if(unrel_sheet.keys().size()>0):
		URPC(self ,"LoadVariabels", [unrel_sheet], [], false)
	
	unrel_sheet.clear()
	rel_sheet.clear()


## Функция упаковки некритичных переменных
func LoadUnrel()->void:
	for i:String in unrel_list:
		var str_name:String=i.split(".")[0]
		if(!has_node(str_name)):
			return
		var ref:Node = get_node(str_name)
		unrel_sheet[i+".comm"]=ref.get(i.split(".")[1])



## Функция упаковки критичных переменных
func LoadRel()->void:
	for i:String in rel_list:
		if(!has_node(i.split(".")[0])):
			return
		var ref:Node = get_node(i.split(".")[0])
		rel_sheet[i+".comm"]=ref.get(i.split(".")[1])

## Функция упаковки переменных при изменении
func LoadOnChange()->void:
	for i:String in on_change_list.keys():
		if(!has_node(i.split(".")[0])):
			return
		var ref:Node = get_node(i.split(".")[0])
		var val:Variant=ref.get(i.split(".")[1])
		if(on_change_list[i]!=val):
			rel_sheet[i+".unic"]=val
			on_change_list[i]=val


## Функция вызываемая при подключении нового пира
func NewPeerConnected(id:int)->void:
	if(!is_server):
		return
	OneTimeSync(self, "is_started")
	peer_connected.emit(id)


## Функция вызываемая при отключении пира
func PeerDisconnected(id:int)->void:
	if(!is_server):
		return
	
	peer_disconnected.emit(id)


## Функция вызываемая при создании сервера
func ServerCreated(my_id:int)->void:
	is_server=true
	is_online=true
	net_id=my_id
	
	server_created.emit(my_id)
	StartDataSync()

## Функция вызываемая при подключении к серверу
func ConnectedToServer(server_id:int)->void:
	is_server=false
	is_online=true
	match cur_mode:
		0:
			net_id=SteamNet.steam_id
		1:
			net_id=multiplayer.get_unique_id()
	connected_to_server.emit(server_id)
	
	StartDataSync()

## Функция вызываемая при отключении от сервера
func DisconnectedFromServer()->void:
	is_server=false
	is_online=false
	is_started=false
	disconnected_from_server.emit()
	StopDataSync()

## Функция вызываемая при ощибке подключения
func ConnectionFailed(code_error:int)->void:
	is_server=false
	is_online=false
	is_started=false
	connection_failed.emit(code_error)

## Функция вызываемая при закрытии сервера
func CloseServer()->void:
	is_server=false
	is_online=false
	is_started=false
	server_closed.emit()
	StopDataSync()

func StartGameSignal()->void:
	game_start.emit()

func SuccessStart()->void:
	is_started=true
	OneTimeSync(self, "is_started")

func StopGame()->void:
	is_started=false
	OneTimeSync(self, "is_started")

## Функция создания лобби, на вход получает словарь с данными лобби:
## display_name-Отображаемое имя
## stat-Статус для стим-лобби(Private, Friends, Public, Invisible)
## port- Порт для LAN лобби
## max_players-максимум игроков
func HostLobby(params:Dictionary)->void:
	if(is_online):
		return
	
	match cur_mode:
		0:
			SteamNet.HostSteam(params["display_name"], params["stat"], params["max_players"])
		1:
			LANnet.HostLAN(params["port"], params["max_players"])

## Функция подключения к лобби, на вход получает словарь с данными лобби:
## lobby_id-ID лобби в системе стима
## ip-IP адрес для LAN лобби
## port- Порт для LAN лобби
func ConnectToLobby(params:Dictionary)->void:
	if(is_online):
		return
	
	match cur_mode:
		0:
			SteamNet.ConnectSteam(params["lobby_id"])
		1:
			LANnet.ConnectLAN(params["ip"], params["port"])

## Функция выхода из лобби
func Leave()->void:
	if(!is_online):
		return
	
	match cur_mode:
		0:
			SteamNet.LeaveLobby()
		1:
			LANnet.LeaveLan()

## Устанавливает текущий режим мультиплеера, если возможно
func SetMultiplayerMode(new_mode:MULTIPLAYER_MODE)->void:
	if(is_online):
		return
	cur_mode=new_mode


## Возвращает текущщий режим мультиплеера
func GetMultiplayerMode()->MULTIPLAYER_MODE:
	return cur_mode

## Универсальная процедура удалённого вызова процедур
## caller-ссылка на владельца процедуры
## procedure_name-Имя вызываемой процедуры
## args-аргументы в виде массива
## peers- пиры, на которых нужно вызвать процедуру
func URPC(caller:Node ,procedure_name:String, args:Array, peers:Array=[], is_reliable:bool=true)->void:
	
	var packet:Dictionary={}
	
	packet["function"]=procedure_name
	packet["args"]=args
	packet["sender"]=GetNetworkID()
	packet["call_path"]=caller.get_path()
	
	peers.erase(Networking.GetNetworkID())
	
	match cur_mode:
		0:
			SteamNet.SteamP2PSend(peers, packet, is_reliable)
		1:
			if(is_reliable):
				if(peers.size()>0):
					if(is_server):
						for i:int in peers:
							rpc_id(i, "GetUniversalRPCReliable", packet)
				else:
					if(is_server):
						rpc("GetUniversalRPCReliable", packet)
					else:
						rpc_id(1, "GetUniversalRPCReliable", packet)
			else:
				if(peers.size()>0):
					if(is_server):
						for i:int in peers:
							rpc_id(i, "GetUniversalRPC", packet)
				else:
					if(is_server):
						rpc("GetUniversalRPC", packet)
					else:
						rpc_id(1, "GetUniversalRPC", packet)

## Универсальная процедура удалённого вызова процедуры на владельце
## procedure_name-Имя вызываемой процедуры
## args-аргументы в виде массива
## node- нода, владельцу которой нужно передать управление
func URPCOwner(procedure_name:String, args:Array, node:Node, is_reliable:bool=true)->void:
	
	var repl_owner:int
	if("owner_id" in node):
		repl_owner=node.owner_id
	else:
		repl_owner=GetServerID()
	
	
	var packet:Dictionary={}
	
	packet["function"]=procedure_name
	packet["args"]=args
	packet["sender"]=net_id
	packet["call_path"]=node.get_path()
	
	match cur_mode:
		0:
			SteamNet.SteamP2PSend([repl_owner], packet, is_reliable)
		1:
			if(is_reliable):
				rpc_id(repl_owner, "GetUniversalRPCReliable", packet)
			else:
				rpc_id(repl_owner,"GetUniversalRPC", packet)



@rpc("any_peer", "unreliable")
func GetUniversalRPC(packet:Dictionary)->void:
	if(packet.keys().has("function")):
		var rpc_func:Callable
		if(packet["function"]=="LoadVariabels"):
			rpc_func=Callable(self, "LoadVariabels")
		else:
			if(!has_node(packet["call_path"])):
				return
			var caller:Node=get_node(packet["call_path"])
			rpc_func=Callable(caller, packet["function"])
		rpc_func.call(packet["args"], multiplayer.get_remote_sender_id())


@rpc("any_peer", "reliable")
func GetUniversalRPCReliable(packet:Dictionary)->void:
	if(packet.keys().has("function")):
		var rpc_func:Callable
		var caller:Node
		if(packet["function"]=="LoadVariabels"):
			rpc_func=Callable(self, "LoadVariabels")
		else:
			if(!has_node(packet["call_path"])):
				return
			caller=get_node(packet["call_path"])
			rpc_func=Callable(caller, packet["function"])
		rpc_func.call(packet["args"], multiplayer.get_remote_sender_id())




## Добавляет переменную в автореплецируемые
## ref-ссылка на источник переменной
## prop_name-имя переменной
func AddToFrameReplication(ref:Node, prop_name:String, destination:REPLICATION_MODE=REPLICATION_MODE.FromServer, is_reliable:bool=false)->void:
	var repl_owner:int
	if("owner_id" in ref):
		repl_owner=ref.owner_id
	else:
		repl_owner=GetServerID()
	
	if(destination==REPLICATION_MODE.FromServer && !is_server):
		return
	if(destination==REPLICATION_MODE.FromOwner && (repl_owner!=GetNetworkID())):
		return
	
	var path:String=str(ref.get_path())
	
	
	
	if(is_reliable):
		rel_list.push_back(path+"."+prop_name)
	else:
		unrel_list.push_back(path+"."+prop_name)


## Добавляет переменную в автореплецируемые при изменении
## ref-ссылка на источник переменной
## prop_name-имя переменной
func AddToChangeReplication(ref:Node, prop_name:String, destination:REPLICATION_MODE=REPLICATION_MODE.FromServer)->void:
	var repl_owner:int
	if("owner_id" in ref):
		repl_owner=ref.owner_id
	else:
		repl_owner=GetServerID()
	
	if(destination==REPLICATION_MODE.FromServer && !is_server):
		return
	if(destination==REPLICATION_MODE.FromOwner && (repl_owner!=GetNetworkID())):
		return
	
	var path:String=ref.get_path()
	
	on_change_list[str(path)+"."+prop_name]=ref.get(prop_name)

## Единоразово обновляет переменную
## ref-ссылка на источник переменной
## prop_name-имя переменной
func OneTimeSync(ref:Node, prop_name:String, destination:REPLICATION_MODE=REPLICATION_MODE.FromServer, is_reliable:bool=true)->void:
	var repl_owner:int
	if("owner_id" in ref):
		repl_owner=ref.owner_id
	else:
		repl_owner=GetServerID()
	
	if(destination==REPLICATION_MODE.FromServer && !is_server):
		return
	if(destination==REPLICATION_MODE.FromOwner && (repl_owner!=GetNetworkID())):
		return
	
	
	var path:String=ref.get_path()
	var val:Variant=ref.get(prop_name)
	if(is_reliable):
		rel_sheet[str(path)+"."+prop_name+"."+"unic"]=val
	else:
		unrel_sheet[str(path)+"."+prop_name+".unic"]=val

## блокирует обновление переменной
## ref-ссылка на источник переменной
## prop_name-имя переменной
func BlockSync(ref:Node, prop:String)->void:
	blocked_sync.push_back(str(ref.get_path())+"."+prop)

func LoadVariabels(data:Array, caller:int)->void:
	var variable_data:Dictionary=data[0]
	
	
	
	for i:String in variable_data.keys():
		var path:String=i.split(".")[0]
		var param:String=i.split(".")[1]
		var unic:String=i.split(".")[2]
		if(!has_node(path)):
			return
		var ref:Node=get_node(path)
		if(ref==null):
			print("Error, variable not found")
		else:
			if(!(blocked_sync.has(path+"."+param))):
				if(is_server):
					var repl_owner:int
					if("owner_id" in ref):
						repl_owner=ref.owner_id
						var peers:Array=GetConnectedPeers()
						peers.erase(repl_owner)
						if(peers.size()>0):
							URPC(self, "LoadVariabels", [{i:variable_data[i]}], peers)
					else:
						repl_owner=GetServerID()
					if(repl_owner==caller):
						ref.set(param, variable_data[i])
						if(unic=="unic"):
							if(ref.has_method("OnSyncVar")):
								ref.OnSyncVar(param)
				else:
					if(caller==GetServerID()):
						ref.set(param, variable_data[i])
						if(unic=="unic"):
							if(ref.has_method("OnSyncVar")):
								ref.OnSyncVar(param)
	


## Возвращает ID сервера
func GetServerID()->int:
	if(!is_online):
		return -1
	match cur_mode:
		0:
			return SteamNet.lobby_host_steam_id
		1:
			return 1
	return -1

## Возвращает список всех пиров
func GetConnectedPeers()->Array:
	if(!is_online):
		return []
	
	match cur_mode:
			0:
				return SteamNet.GetLobbyPeers()
			1:
				return LANnet.connected_peers
	
	return []
	

## Начинает поиск быстрого лобби
func QuickLobby()->void:
	pass

## Отменяет поиск быстрого лобби
func CancelQuickLobby()->void:
	pass

## Отправляет сообщение в текстовый чат
func SendTexstMessage(msg:String)->int:
	if(!is_online):
		return -1
	match cur_mode:
		0:
			return SteamNet.SendTexstMessage(msg)
		1:
			LANnet.SendTexstMessage(msg)
	return -1

## Обновляет данные лобби на сервере
func UpdateDataOnServer(var_name:String, new_val:String)->void:
	if(!is_online):
		return
	match cur_mode:
		0:
			SteamNet.SetDataByName(var_name, new_val)
		1:
			return LANnet.UpdateLobbyData(var_name, new_val)

## Читает данные лобби на сервере
func GetDataFromLobby(var_name:String)->String:
	
	
	if(!is_online):
		return ""
	match cur_mode:
		0:
			return SteamNet.GetDataByName(var_name)
		1:
			return LANnet.RequestLobbyData(var_name)
	return ""


## Отправляет сигнал начала игры
func StartGame()->void:
	if(!is_online):
		return
	match cur_mode:
		0:
			SteamNet.SendStartSignal()
		1:
			LANnet.SendStartSignal()
	return 

## Запуск лобби по имени с дальнейшим отображением в списке
func StartLobbySearch(search_name:String, dist:SteamNet.SEARCH_DIST, calb_list_ref:ItemList)->int:
	if(cur_mode!=MULTIPLAYER_MODE.Steamworks):
		return -1
	
	calb_list=calb_list_ref
	found_arr.clear()
	calb_list.clear()
	SteamNet.SearchLobbies(dist, search_name, SearchCalback)
	return 1

## Подключение к лобби, найденному в процессе поиска
func ConnectToListedLobby(id:int)->int:
	if(cur_mode!=MULTIPLAYER_MODE.Steamworks):
		return -1
	
	if(found_arr.size()==0):
		return -1
	
	SteamNet.ConnectSteam(found_arr[id])
	return 1

## Системный калюэк для поиска
func SearchCalback(result:Array)->void:
	found_arr=result
	for i:int in result:
		var lobby_name:String=Steam.getLobbyData(i, "lobby_name")
		if(lobby_name!=""):
			calb_list.add_item(lobby_name)

func GetNetworkID()->int:
	if(!is_online):
		return -1
	match cur_mode:
		0:
			return SteamNet.steam_id
		1:
			
			return multiplayer.get_unique_id()
	return -1


var sendable_data:Array[Dictionary]=[]
var recieved_data:Array[Dictionary]=[]
var file_id_generator:int=0

func GetFile(arr:Array, sender:int)->void:
	if (Networking.GetServerID()!=sender):
		return
	
	if(arr[1]==-1):
		var file_info:Dictionary={}
		var temp_arr:Array[PackedByteArray]=[]
		file_info["file_name"]=arr[3]
		file_info["packets_amount"]=arr[0]
		file_info["got"]=-1
		file_info["file_id"]=arr[2]
		file_info["packets"]=temp_arr
		
		recieved_data.append(file_info)
		
		URPC(self, "RequestNextPacket", [file_info["file_id"], file_info["got"]+1])
		
	else:
		for i:Dictionary in recieved_data:
			if(i["file_id"]==arr[2]):
				i["got"]=arr[1]
				var compressed_packet:PackedByteArray=arr[0]
				i["packets"].append(compressed_packet)
				print("Got: "+str(i["got"]+1)+" of: "+str(i["packets_amount"]))
				if(i["got"]==i["packets_amount"]-1):
					StoreFile(i)
				else:
					URPC(self, "RequestNextPacket", [i["file_id"], i["got"]+1])
	

func StoreFile(file_data:Dictionary)->void:
	var temp_res:String=ProjectSettings.globalize_path("res://")
	var content:PackedByteArray=[]
	
	for i:PackedByteArray in file_data["packets"]:
		content.append_array(i)
	
	content=content.decompress_dynamic(-1, 3)
	
	
	
	var file:FileAccess=FileAccess.open(temp_res+file_data["file_name"], FileAccess.WRITE)
	
	print(content)
	file.store_buffer(content)
	file.close()
	
	if(file_data["file_name"].split(".")[1]==ModdingApi.map_file_format):
		
		URPC(self, "GetSuccessMapRec", [file_data["file_id"]])
	
	recieved_data.erase(file_data)
	


func GetSuccessMapRec(arr:Array, caller:int)->void:
	var temp_res:String=ProjectSettings.globalize_path("res://")
	for i:Dictionary in sendable_data:
		if(i["file_id"]==arr[0]):
			var file:FileAccess=FileAccess.open(temp_res+i["file_name"], FileAccess.READ)
			var content:String=file.get_as_text()
			file.close()
			URPC(SceneProcessor.loaded_scene, "RecMapLoad", [i["file_name"].split("/")[1], content.hash()], [caller])
			sendable_data.erase(i)
			return


func RequestNextPacket(arr:Array, caller:int)->void:
	for i in sendable_data:
		if(i["file_id"]==arr[0]):
			URPC(self, "GetFile", [i["packets"][arr[1]], arr[1], i["file_id"]])

func SendFile(res_path:String, peer:int)->void:
	
	var temp_res:String=ProjectSettings.globalize_path("res://")
	
	var file_info:Dictionary={}
	
	var formed_packets:Array[PackedByteArray]=[]
	
	var content_packed:PackedByteArray=FileAccess.get_file_as_bytes(temp_res+res_path)
	
	
	
	
	content_packed=content_packed.compress(3)
	
	var cou:int=0
	var packet_splitter:PackedByteArray=[]
	for i in content_packed:
		cou+=1
		packet_splitter.append(i)
		if(cou==512):
			var temp_array:PackedByteArray=[]
			for g in packet_splitter:
				temp_array.append(g)
			formed_packets.append(temp_array)
			cou=0
			packet_splitter.clear()
	
	if(packet_splitter.size()>0):
		formed_packets.append(packet_splitter)
	
	file_info["file_name"]=res_path
	file_info["packets_amount"]=formed_packets.size()
	file_info["file_id"]=GetFileID()
	file_info["packets"]=formed_packets
	
	sendable_data.append(file_info)
	
	URPC(self, "GetFile", [formed_packets.size(), -1, file_info["file_id"], res_path], [peer])



func GetFileID()->int:
	file_id_generator+=1
	return file_id_generator
