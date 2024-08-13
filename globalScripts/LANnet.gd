extends Node

## ВАМ СЮДА НЕ НАДО


var lobby_data:Dictionary
var connected_peers:Array[int]

enum ERROR_CODES_LAN {Ok=1, common_err=-1, no_ip=-2, wrong_port=-3}



func Initiate()->void:
	connected_peers.clear()
	ConnectSignals()

func ConnectSignals()->void:
	multiplayer.connected_to_server.connect(ConnectedToServer)
	multiplayer.peer_connected.connect(NewPeerConnected)
	multiplayer.peer_disconnected.connect(PeerDisconnected)
	multiplayer.server_disconnected.connect(ServerDisconnected)
	multiplayer.connection_failed.connect(ConnectionFailed)


#Signals

func ConnectionFailed()->void:
	Networking.ConnectionFailed(Networking.CONNECTION_ERROR_TYPE.OnConnect)

func ConnectedToServer()->void:
	Networking.ConnectedToServer(1)

func ServerDisconnected()->void:
	multiplayer.multiplayer_peer=null
	Networking.DisconnectedFromServer()

func NewPeerConnected(peer:int)->void:
	if(Networking.is_server):
		Networking.NewPeerConnected(peer)
		connected_peers.push_back(peer)
		rpc("LoadLobbyData", lobby_data)
		rpc("SyncPeerList", connected_peers)
		Networking.UpdatePeerList()


func PeerDisconnected(peer:int)->void:
	if(Networking.is_server):
		Networking.PeerDisconnected(peer)
		connected_peers.erase(peer)
		rpc("SyncPeerList", connected_peers)
		Networking.UpdatePeerList()
	

#End signals

func HostLAN(port:int, max_players:int)->int:
	connected_peers.clear()
	var peer:ENetMultiplayerPeer = ENetMultiplayerPeer.new()
	peer.create_server(port, max_players)
	if peer.get_connection_status() == MultiplayerPeer.CONNECTION_DISCONNECTED:
		Networking.ConnectionFailed(Networking.CONNECTION_ERROR_TYPE.OnHost)
		return ERROR_CODES_LAN.common_err
	multiplayer.multiplayer_peer = peer
	connected_peers.push_back(1)
	Networking.ServerCreated(1)
	Networking.UpdatePeerList()
	return ERROR_CODES_LAN.Ok
	


func ConnectLAN(ip:String, port:int)->int:
	
	if ip == "":
		return ERROR_CODES_LAN.no_ip
	
	if (port<1 || port>65535):
		return ERROR_CODES_LAN.wrong_port
	
	var peer:ENetMultiplayerPeer = ENetMultiplayerPeer.new()
	peer.create_client(ip, int(port))
	
	if peer.get_connection_status() == MultiplayerPeer.CONNECTION_DISCONNECTED:
		return ERROR_CODES_LAN.common_err
	
	multiplayer.multiplayer_peer = peer
	return ERROR_CODES_LAN.Ok


func LeaveLan()->void:
	if(Networking.is_server):
		Networking.CloseServer()
	else:
		Networking.DisconnectedFromServer()
	multiplayer.multiplayer_peer=null


func SendTexstMessage(msg:String)->void:
	if(multiplayer.get_unique_id()==1):
		rpc("GetMessageOnClient", msg, 1)
	else:
		rpc("GetMessageOnServer", msg)

@rpc("authority", "reliable")
func GetMessageOnClient(msg:String, sender:int)->void:
	Networking.RecievedMessage(sender, msg)

@rpc("any_peer", "reliable")
func GetMessageOnServer(msg:String)->void:
	Networking.RecievedMessage(multiplayer.get_remote_sender_id(), msg)
	rpc("GetMessageOnClient", msg, multiplayer.get_remote_sender_id())

func UpdateLobbyData(prop_name:String, val:String)->void:
	if(multiplayer.get_unique_id()!=1):
		return
	lobby_data[prop_name]=val
	rpc("LoadLobbyData", lobby_data)
	Networking.DataUpdate()



@rpc("authority", "reliable")
func LoadLobbyData(new_lobby_data:Dictionary)->void:
	lobby_data=new_lobby_data
	Networking.DataUpdate()



func RequestLobbyData(prop_name:String)->String:
	if(lobby_data.has(prop_name)):
		return lobby_data[prop_name]
	return ""

func SendStartSignal()->void:
	if(multiplayer.get_unique_id()==1):
		rpc("GameStartReciever")
		GameStartReciever()

@rpc("authority", "reliable")
func GameStartReciever()->void:
	Networking.StartGameSignal()

@rpc("authority", "reliable")
func SyncPeerList(new_peer_list:Array)->void:
	connected_peers.clear()
	for i:Variant in new_peer_list:
		connected_peers.append(int(i))
	
	Networking.UpdatePeerList()
