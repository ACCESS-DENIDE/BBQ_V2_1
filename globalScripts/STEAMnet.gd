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
var lobby_host_steam_id:int=0
enum LOBBY_STATUS {Private, Friends, Public, Invisible}
enum SEARCH_DIST {Close, Default, Far, Worldwide}


#Script variabels
var is_initiated:bool=false
var search_calb:Callable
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
	return ERROR_CODES_STEAM.Ok


func _process(_delta):
	if(is_initiated):
		Steam.run_callbacks()
		SteamP2PGet()

func ConnectSignals():
	Steam.lobby_created.connect(OnLobbyCreated)
	Steam.lobby_match_list.connect(OnLobbyMatchList)
	Steam.lobby_joined.connect(OnLobbyJoined)
	Steam.lobby_invite.connect(OnLobbyInvited)
	Steam.lobby_chat_update.connect(OnLobbyChatMemberUpdate)
	Steam.lobby_message.connect(OnLobbyMessage)
	Steam.lobby_data_update.connect(OnLobbyDataUpdate)
	Steam.join_requested.connect(OnLobbyJoinRequested)
	Steam.network_messages_session_request.connect(SteamP2PHandshakeProceed)
	Steam.lobby_game_created.connect(OnLobbyGameStarted)


#Signals

#Emited when lobby successfuly created
#error_code-EResult from steam
#id-Lobby id
func OnLobbyCreated(error_code, id):
	if(error_code==1):
		lobby_id=id
		lobby_host_steam_id=steam_id
		Steam.setLobbyData(lobby_id, "lobby_host_id", str(steam_id))
		Steam.setLobbyData(lobby_id, "lobby_host_name", str(steam_id))
		Steam.setLobbyData(lobby_id, "lobby_name", lobby_name)
		GetLobbyMembers()
		Networking.ServerCreated(id)
		Networking.UpdatePeerList()
	else:
		lobby_id=-1
		lobby_name=""
		Networking.ConnectionFailed()

func OnLobbyMatchList(lobbies:Array):
	search_calb.call(lobbies)


# Called when connected to a lobby
#id- lobby id
#_permiss- unused, always 0
# is_lock-is only invite lobby
#response- response to connection
func OnLobbyJoined(id:int, _permiss:int, _is_lock:bool, response:int):
	if(response==1):
		lobby_id=id
		lobby_name=Steam.getLobbyData(id, "lobby_name")
		lobby_host_steam_id=int(Steam.getLobbyData(id, "lobby_host_id"))
		GetLobbyMembers()
		Networking.UpdatePeerList()
		if(steam_id!=lobby_host_steam_id):
			Networking.ConnectedToServer(id)
			StartMessagingWithServer(lobby_host_steam_id, 1)
	else:
		lobby_id=-1
		lobby_name=""
		Networking.ConnectionFailed()


#Called when someone invites you
#inviter_id- id of player who invites
#lobby_id- id of lobby where you invited
#game_id-id of game
func OnLobbyInvited(_inviter_id:int, _invited_lobby_id:int, _game_id:int):
	#TODO Invite processor
	ConnectSteam(_invited_lobby_id)
	pass



#Called on state change
#id -lobby id
#changed_id-id of user, who affected by change
#changer_id-id of user, who made change
#chat_state- return of stateChange
func OnLobbyChatMemberUpdate(_id:int, changed_id:int, _changer_id:int, chat_state:int):
	match chat_state:
		1:
			Networking.NewPeerConnected(changed_id)
			GetLobbyMembers()
		2:
			Networking.PeerDisconnected(changed_id)
			GetLobbyMembers()
	Networking.UpdatePeerList()

#On texst chat message recieve
#id-lobby id
#sender_id-message sender id
#msg-message
#type-yes
func OnLobbyMessage(_id:int, sender_id:int, msg:String, _type:int):
	Networking.RecievedMessage(sender_id, msg)

#Called when lobby data changed
#is_succes-if change applied-true, else false
#id-lobby id
#member-member, whos data changed
func OnLobbyDataUpdate(_is_success:bool, _id:int, _member:int):
	Networking.DataUpdate()
	pass


#Called in game, whent trying to connect from steam
#id-lobby id
#friend_id-id of a friend? who you connecting to
func OnLobbyJoinRequested(id, _friend_id):
	ConnectSteam(id)


#Signals end

func CheckCMD():
	var args=OS.get_cmdline_args()
	
	#Check if has arguments
	if(args.size()>0):
		for argument in args:
			if(is_lobby_invite_arg):
				is_lobby_invite_arg=false
				ConnectSteam(int (argument))
			
			if(argument=="+connect_lobby"):
				is_lobby_invite_arg=true

#Lobby processing
func HostSteam(display_name:String, stat:LOBBY_STATUS, max_players:int)->int:
	if(!is_initiated):
		return ERROR_CODES_STEAM.not_initiated
	if(lobby_id!=0):
		return ERROR_CODES_STEAM.common_err
	
	lobby_members.clear()
	lobby_name=display_name
	Steam.createLobby(int(stat), max_players)
	return ERROR_CODES_STEAM.Ok

func ConnectSteam(id:int):
	if(!is_initiated):
		return ERROR_CODES_STEAM.not_initiated
	lobby_members.clear()
	Steam.joinLobby(id)

func LeaveLobby():
	if(lobby_id==0):
		return ERROR_CODES_STEAM.common_err
	
	Steam.closeChannelWithUser(lobby_host_steam_id, 1)
	Steam.leaveLobby(lobby_id)
	
	lobby_members.clear()
	lobby_id=0
	Networking.DisconnectedFromServer()

func GetLobbyPeers():
	var ret:Array=[]
	GetLobbyMembers()
	for i in lobby_members:
		ret.append(i["steam_id"])
	return ret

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
		Steam.addRequestLobbyListStringFilter("lobby_name", search_name,Steam.LOBBY_COMPARISON_EQUAL)
	
	Steam.addRequestLobbyListDistanceFilter(int(dist))
	Steam.requestLobbyList()
	search_calb=calb

func SendTexstMessage(msg:String)->int:
	
	if(lobby_id==0):
		return ERROR_CODES_STEAM.not_connected
	var is_sent=Steam.sendLobbyChatMsg(lobby_id, msg)
	
	if(!is_sent):
		return ERROR_CODES_STEAM.common_err
	return ERROR_CODES_STEAM.Ok

func StartMessagingWithServer(server_id:int, chanel:int):
	var hs_packet:PackedByteArray=PackedByteArray(["Handshake"])
	Steam.sendMessageToUser(server_id, hs_packet, 8, chanel)

func SteamP2PHandshakeProceed(sendeer_id:int):
	if(steam_id==lobby_host_steam_id):
		Steam.acceptSessionWithUser(sendeer_id)
	else:
		if(sendeer_id==lobby_host_steam_id):
			Steam.acceptSessionWithUser(sendeer_id)

func SteamP2PSend(peers_id:Array, payload:Dictionary, is_reliable:bool=false):
	var payload_bytearray:PackedByteArray=DictToPBA(payload)
	var flags:int=4
	
	
	if(is_reliable):
		flags=8
	
	
	
	if(peers_id.size()>0):
		for i in peers_id:
			if(i!=lobby_host_steam_id):
				if(steam_id==lobby_host_steam_id):
					Steam.sendMessageToUser(i, payload_bytearray, flags, 1)
			else:
					Steam.sendMessageToUser(i, payload_bytearray, flags, 1)
	else:
		if(steam_id==lobby_host_steam_id):
			for i in lobby_members:
				if(i["steam_id"]!=steam_id):
					Steam.sendMessageToUser(i["steam_id"], payload_bytearray, flags, 1)

func SteamP2PGet():
	var msg:Array=Steam.receiveMessagesOnChannel(1, 10)
	
	if(msg.size()>0):
		for i in msg:
			var encrypted_pld:PackedByteArray=i["payload"]
			var payload=PBAToDict(encrypted_pld)
			
			if(payload.has("function")):
				var caller=get_node(payload["call_path"])
				var rpc_func:Callable=Callable(caller, payload["function"])
				rpc_func.call(payload["args"], payload["sender"])

func OnLobbyGameStarted(_started_lobby_id:int, _server_id:int, _server_ip:int, _port:int):
	Networking.StartGameSignal()


func DictToPBA(inp:Dictionary)->PackedByteArray:
	var inp_as_str=JSON.stringify(inp)
	var ret:PackedByteArray=[]
	
	for i in range(0, inp_as_str.length()):
		ret.append(inp_as_str.unicode_at(i))
	
	
	return ret

func PBAToDict(inp:PackedByteArray)->Dictionary:
	var ret:Dictionary={}
	var arr:Array=Array(inp)
	var data_str:String=""
	
	for i in arr:
		data_str+=String.chr(i)
	
	ret=JSON.parse_string(data_str)
	
	return ret

func SetDataByName(var_name:String, new_val:String):
	Steam.setLobbyData(lobby_id, var_name, new_val)

func GetDataByName(var_name:String)->String:
	return Steam.getLobbyData(lobby_id, var_name)

func SendStartSignal():
	Steam.setLobbyGameServer(lobby_id)
