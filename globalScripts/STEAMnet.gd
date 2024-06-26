extends Node

## ВАМ СЮДА НЕ НАДО

#Steam user variables
var is_owned:bool=false
var is_online:bool=false
var steam_id:int=0
var steam_name=""

#Steam  lobby variabels
var data
var lobby_name:String=""
var lobby_id:int=0
var lobby_members:Array=[]
var is_lobby_invite_arg:bool=false
var lobby_host_id:int=0
enum LOBBY_STATUS {Private, Friends, Public, Invisible}
enum SEARCH_DIST {Close, Default, Far, Worldwide}


#Script variabels
var is_initiated:bool=false
var search_calb:Callable
var steam_peers_list:Dictionary
enum ERROR_CODES_STEAM {Ok=1, common_err=-1, not_an_owner=-2, not_connected=-3, not_initiated=-4, steam_not_started=-5}


func Initiate(err:Dictionary, app_id:int)->int:
	err.clear()
	
	var init=Steam.steamInit(true, app_id)
	
	if(!Steam.isSteamRunning()):
		return ERROR_CODES_STEAM.steam_not_started
	
	if(init["status"] != 1):
		err=init
		return ERROR_CODES_STEAM.common_err
	
	is_online=Steam.loggedOn()
	steam_id=Steam.getSteamID()
	steam_name=Steam.getPersonaName()
	is_owned=Steam.isSubscribed()
	
	if(!is_owned):
		return ERROR_CODES_STEAM.not_an_owner
	
	is_initiated=true
	ConnectSignals()
	CheckCMD()
	print("Steam intiated")
	return ERROR_CODES_STEAM.Ok


func _process(_delta):
	if(is_initiated):
		Steam.run_callbacks()
		if(lobby_id>0):
			ReadP2P()

func ConnectSignals():
	Steam.lobby_created.connect(OnLobbyCreated)
	Steam.lobby_match_list.connect(OnLobbyMatchList)
	Steam.lobby_joined.connect(OnLobbyJoined)
	Steam.lobby_invite.connect(OnLobbyInvited)
	Steam.lobby_chat_update.connect(OnLobbyChatUpdate)
	Steam.lobby_message.connect(OnLobbyMessage)
	Steam.lobby_data_update.connect(OnLobbyDataUpdate)
	Steam.join_requested.connect(OnLobbyJoinRequested)
	Steam.p2p_session_request.connect(P2PSessionRequest)
	Steam.p2p_session_connect_fail.connect(P2PSessionFail)


#Signals
func OnLobbyCreated(is_connected_now, id):
	if(!is_connected_now):
		return ERROR_CODES_STEAM.not_connected
	
	lobby_id=id
	Steam.setLobbyData(id, "name", lobby_name)
	Steam.setLobbyData(id, "lobby_host", str(steam_id))
	lobby_host_id=steam_id
	Networking.ServerCreated(steam_id)
	print("lobby created "+lobby_name)
	GetLobbyMembers()


func OnLobbyMatchList(lobbies:Array):
	search_calb.call(lobbies)


func OnLobbyJoined(id:int, _permiss:int, _is_lock:bool, response:int):
	if(Networking.is_server):
		return
	if(response==Steam.CHAT_ROOM_ENTER_RESPONSE_SUCCESS):
		lobby_id=id
		GetLobbyMembers()
		lobby_host_id=int(Steam.getLobbyData(id, "lobby_host"))
		Networking.ConnectedToServer(steam_id)
		MakeP2PHandshake("handshake request")
		print("Connected to lobby (lobby host id: "+str(lobby_host_id)+")")
	else:
		Networking.ConnectionFailed()
		print("lobby connection fail")

func OnLobbyInvited():
	print("Invited to lobby")
	#TODO Invite processor
	
	pass


func OnLobbyChatUpdate(_id:int, changer_id:int, _change_id:int, chat_state:int):
	print("Lobby chat update")
	GetLobbyMembers()
	match chat_state:
		1:
			GetLobbyMembers()
			Networking.NewPeerConnected(changer_id)
		2:
			steam_peers_list.erase(changer_id)
			Networking.PeerDisconnected(changer_id)
			GetLobbyMembers()
	
	#TODO Chat processor here
	
	

func OnLobbyMessage(_id:int, _sender_id:int, _msg:String, _type:int):
	#TODO Chat message processor
	
	pass


func OnLobbyDataUpdate(_is_success:bool, _id:int, _member:int):
	#TODO lobby data updater here
	pass


func OnLobbyJoinRequested(id, _owner_id):
	ConnectSteam(id)


#p2p zone

func P2PSessionRequest(remote_id:int):
	if(!Networking.is_server):
		if(lobby_host_id!=remote_id):
			Steam.closeP2PSessionWithUser(remote_id)
			return
	var requester: String = Steam.getFriendPersonaName(remote_id)
	print("%s is requesting a P2P session" % requester)
	Steam.acceptP2PSessionWithUser(remote_id)
	MakeP2PHandshake("handshake ans")

func P2PSessionFail(failed_steam_id:int, session_error:int):
	match session_error:
		0:
			print("WARNING: Session failure with %s: no error given" % failed_steam_id)
		1:
			print("WARNING: Session failure with %s: target user not running the same game" % failed_steam_id)
		2:
			print("WARNING: Session failure with %s: local user doesn't own app / game" % failed_steam_id)
		3:
			print("WARNING: Session failure with %s: target user isn't connected to Steam" % failed_steam_id)
		4:
			print("WARNING: Session failure with %s: connection timed out" % failed_steam_id)
		5:
			print("WARNING: Session failure with %s: unused" % failed_steam_id)
		
			
	pass

#Signals end



func CheckCMD():
	var args=OS.get_cmdline_args()
	
	#Check if has arguments
	if(args.size()>0):
		for argument in args:
			if(is_lobby_invite_arg):
				ConnectSteam(int (argument))
			
			if(argument=="+connect_lobby"):
				is_lobby_invite_arg=true

#p2p Processing
func ReadP2P():
	var packet_size:int=Steam.getAvailableP2PPacketSize(0)
	
	if(packet_size>0):
		var packet:Dictionary=Steam.readP2PPacket(packet_size, 0)
		
		if(packet.is_empty() || packet==null):
			return
		var _sender_id:int=packet["steam_id_remote"]
		var encrypted_data:PackedByteArray=packet["data"]
		var data_got:Dictionary=bytes_to_var(encrypted_data)
		print("Get P2P packet: "+str(data_got))
		if(data_got.keys().has("function")):
			var rpc_func:Callable
			if(data_got["function"]=="LoadVariabels"):
				rpc_func=Callable(Networking, "LoadVariabels")
			else:
				var caller=get_node(packet["call_path"])
				rpc_func=Callable(caller, packet["function"])
			rpc_func.call(data_got["args"], packet["steam_id_remote"])


func SendP2P(data_send:Dictionary, targets:Array=[], is_reliable:bool=0):
	var send_type:int
	var chanel:int=0
	var encrypted_data:Array=[]
	
	match (is_reliable):
		false:
			send_type=Steam.P2P_SEND_UNRELIABLE_NO_DELAY
		true:
			send_type=Steam.P2P_SEND_RELIABLE
	
	
	encrypted_data.append_array(var_to_bytes(data_send))
	print("Sended packets to: "+str(targets))
	if(Networking.is_server):
		if(targets.size()>0):
			for i in targets:
				Steam.sendP2PPacket(i, encrypted_data, send_type, chanel)
		else:
			if(lobby_members.size()>0):
				for i in lobby_members:
					if(i["steam_id"]!=steam_id):
						Steam.sendP2PPacket(i["steam_id"], encrypted_data, send_type, chanel)
	else:
		Steam.sendP2PPacket(lobby_host_id, encrypted_data, send_type, chanel)

func MakeP2PHandshake(msg:String):
	print("Sending P2P handshake to the lobby")
	SendP2P({"message": msg, "from": steam_id}, [lobby_host_id], true)
	pass


#Lobby processing
func HostSteam(display_name:String, stat:LOBBY_STATUS, max_players:int)->int:
	if(!is_initiated):
		return ERROR_CODES_STEAM.not_initiated
	if(lobby_id!=0):
		return ERROR_CODES_STEAM.common_err
	
	lobby_name=display_name
	Steam.createLobby(int(stat), max_players)
	print("trying creating lobby")
	return ERROR_CODES_STEAM.Ok

func ConnectSteam(id:int):
	if(!is_initiated):
		return ERROR_CODES_STEAM.not_initiated
	lobby_members.clear()
	print("trying connecting")
	Steam.joinLobby(id)

func GetLobbyMembers():
	if(!is_initiated):
		return ERROR_CODES_STEAM.not_initiated
	lobby_members.clear()
	if(lobby_id==0):
		return ERROR_CODES_STEAM.not_connected
	var members_am:int=Steam.getNumLobbyMembers(lobby_id)
	
	for member_num in range(0, members_am):
		var member_id:int=Steam.getLobbyMemberByIndex(lobby_id, member_num)
		var member_name:String=Steam.getFriendPersonaName(member_id)
		lobby_members.append({"steam_id":member_id, "steam_name":member_name})

func SearchLobbies(dist:SEARCH_DIST, search_name:String, calb:Callable):
	if(!is_initiated):
		return ERROR_CODES_STEAM.not_initiated
	
	if(search_name!=""):
		Steam.addRequestLobbyListStringFilter("name", search_name,Steam.LOBBY_COMPARISON_EQUAL)
	
	Steam.addRequestLobbyListDistanceFilter(int(dist))
	Steam.requestLobbyList()
	search_calb=calb

func SendMessage(msg:String)->int:
	
	if(lobby_id==0):
		return ERROR_CODES_STEAM.not_connected
	var is_sent=Steam.sendLobbyChatMsg(lobby_id, msg)
	
	if(!is_sent):
		return ERROR_CODES_STEAM.common_err
	return ERROR_CODES_STEAM.Ok

func LeaveLobby():
	if(lobby_id==0):
		return ERROR_CODES_STEAM.common_err
	
	Steam.leaveLobby(lobby_id)
	
	for member in lobby_members:
		Steam.closeP2PSessionWithUser(member["steam_id"])
	
	lobby_members.clear()
	lobby_id=0
	Networking.DisconnectedFromServer()


#RuntimeFunc
func SteamIdByPeer(peer:int)->int:
	
	return steam_peers_list[peer]

func PeerBySteamId(search_steam_id:int)->int:
	
	for i in range(0, steam_peers_list.keys().size()):
		if(search_steam_id==steam_peers_list[steam_peers_list.keys()[i]]):
			return steam_peers_list[steam_peers_list.keys()[i]]
	
	return -1

func SteamRPC(_procedure_name:String, _arguments:Array, _peers:Array):
	pass
