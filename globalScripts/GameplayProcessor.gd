extends Node

enum TEAM {RED=-1, NO_TEAM=0, BLUE=1}
enum GAMEMODES{CTF=0, BF=1, DM=2, TDM=3, CP=4, TGS=5, CK=6, BW=7, VRS=8, SND=9}
enum SPAWNER_TYPE{BASE=-1, PLAYER=0, PROP=1, GAMEPLAY=2, GAMBLER=3}

@export var game_length:float=300

var red_arr:Array[Node3D]
var blue_arr:Array[Node3D]
var nt_arr:Array[Node3D]

var red_score:int=0
var blue_score:int=0


var client_master:Node3D=null

var red_distrib:Array[int]
var blue_distrib:Array[int]

var red_base:Node3D=null
var blue_base:Node3D=null

var respawns:Array[Node3D]
var shuffled_respawns:Array[Node3D]

var game_obj_spawners:Array[Node3D]
var shuffled_game_obj_spawners:Array[Node3D]

var gambler_spawners:Array[Node3D]
var shuffled_gambler_spawners:Array[Node3D]

var prop_spawners:Array[Node3D]

var timer:float
var is_started:bool=false

var gambler_id:int=0

var CurGetAlly:Callable
var CurGetEnemy:Callable
var CurGetAllyID:Callable
var CurGetEnemyID:Callable
var CurRequestRespawn:Callable
var CurAddPlayer:Callable
var CurRemovePlayer:Callable
var CurOnStartDistribution:Callable
var CurSwitchTeam:Callable
var CurStartGame:Callable
var CurVerification:Callable
var CurEditPoints:Callable
var CurEndGame:Callable


var is_base_mod:bool=false

var cur_gamemode:GAMEMODES

func GetPlayerWithID(id:int)->Player:
	for i in red_arr:
		if(i.name==str(id)):
			return i
	for i in blue_arr:
		if(i.name==str(id)):
			return i
	return null


func GetPlayers()->Array[Player]:
	var ret:Array[Player]=[]
	for i in red_arr:
		ret.append(i)
	for i in blue_arr:
		ret.append(i)
	return ret

func ScoreTeam(val:int, scoring_team:TEAM)->void:
	match  scoring_team:
		TEAM.RED:
			red_score+=val
		TEAM.BLUE:
			blue_score+=val
	
	UpdateGameInfo()
	


func _process(delta:float)->void:
	if(!is_started):
		return
	timer-=delta
	if(timer<0):
		
		EndGame()
	

func SetTeam(id:int, new_team:TEAM)->void:
	match new_team:
		TEAM.RED:
			if(blue_distrib.has(id)):
				blue_distrib.erase(id)
			if(!red_distrib.has(id)):
				red_distrib.append(id)
		TEAM.NO_TEAM:
			if(blue_distrib.has(id)):
				blue_distrib.erase(id)
			if(red_distrib.has(id)):
				red_distrib.erase(id)
		TEAM.BLUE:
			if(red_distrib.has(id)):
				red_distrib.erase(id)
			if(!blue_distrib.has(id)):
				blue_distrib.append(id)


func GetAllyRids(requestor_team:TEAM)->Array[RID]:
	return CurGetAlly.call(requestor_team)

func GetEnemyRids(requestor_team:TEAM)->Array[RID]:
	return CurGetEnemy.call(requestor_team)

func GetAllyID(requestor_team:TEAM)->Array[int]:
	return CurGetAllyID.call(requestor_team)

func GetEnemyID(requestor_team:TEAM)->Array[int]:
	return CurGetEnemyID.call(requestor_team)


func RequestRespawn(requester:Node3D)->Node3D:
	return CurRequestRespawn.call(requester)

func AddPlayer(id:int)->void:
	CurAddPlayer.call(id)

func RemovePlayer(id:int)->void:
	for i in red_arr:
		i.DropCompassTarget()
	if(CurRemovePlayer!=Nothing):
		CurRemovePlayer.call(id)
	
	
	var map:Node3D=SceneProcessor.loaded_scene
	
	var flag:bool=true
	
	
	
	for i in red_arr:
		if(i.name==str(id)):
			red_arr.erase(i)
			map.DespawnByRef(i)
			flag=false
	if(flag):
		for i in blue_arr:
			if(i.name==str(id)):
				red_arr.erase(i)
				map.DespawnByRef(i)
	
	
	if(red_distrib.has(id)):
		red_distrib.erase(id)
	if(blue_distrib.has(id)):
		blue_distrib.erase(id)

func OnStartDistribution()->void:
	CurOnStartDistribution.call()
	return 

func SwitchTeam()->void:
	pass

func StartGame()->void:
	var map:Node3D=SceneProcessor.loaded_scene
	is_started=true
	red_score=0
	blue_score=0
	timer=game_length
	
	ScoreTeam(0, TEAM.RED)
	
	red_arr.clear()
	blue_arr.clear()
	
	for i in red_distrib:
		red_arr.append(map.AddPlayer(i, TEAM.RED))
	
	for i in blue_distrib:
		blue_arr.append(map.AddPlayer(i, TEAM.BLUE))
	
	var started_gamblers:int=ceil(float(gambler_spawners.size())/2)
	
	for i in range(0, started_gamblers):
		CreateGambler()
	
	for i in prop_spawners:
		i.Start()
	
	
	
	if(is_base_mod):
		if(red_base!=null):
			red_base=map.Spawn("base", "RedBase", 2, red_base.position, red_base.rotation)
			
		
		
		if(blue_base!=null):
			blue_base=map.Spawn("base", "BlueBase", 2, blue_base.position, blue_base.rotation)
			
		
		
	
	
	match cur_gamemode:
		GAMEMODES.CTF:
			pass
		GAMEMODES.BF:
			pass
		GAMEMODES.DM:
			pass
		GAMEMODES.TDM:
			pass
		GAMEMODES.CP:
			var flags_cou:int=ceil(float(game_obj_spawners.size())/2)
			game_obj_spawners.shuffle()
			for i in range(0, flags_cou):
				map.Spawn("flag", "NewFlag"+str(randi()), 2, game_obj_spawners[i].position, game_obj_spawners[i].rotation)
		GAMEMODES.TGS:
			pass
		GAMEMODES.CK:
			pass
		GAMEMODES.BW:
			blue_base.Initialize(TEAM.BLUE)
			red_base.Initialize(TEAM.RED)
		GAMEMODES.VRS:
			pass
		GAMEMODES.SND:
			blue_base.Initialize(TEAM.BLUE)
			red_base.Initialize(TEAM.RED)
			shuffled_game_obj_spawners.append_array(game_obj_spawners)
			shuffled_game_obj_spawners.shuffle()
			map.Spawn("core", "core"+str(randi()), 2, shuffled_game_obj_spawners.pop_front().position)
	
	pass

func Verify()->bool:
	return CurVerification.call()

func EditPoints()->void:
	pass


func EndGame()->void:
	var winer:String=CurEndGame.call()
	is_started=false
	Networking.StopGame()
	GreatWinners(winer)


func SetGamemode(new_gm:GAMEMODES)->void:
	cur_gamemode=new_gm
	match  new_gm:
		GAMEMODES.CTF:
			CurGetAlly=GetTeamedAllyRids
			CurGetEnemy=GetTeamedEnemiesRids
			CurRequestRespawn=GetRandomSpawn
			CurVerification=CheckRespawns
			CurOnStartDistribution=FreeForAllDistributor
			CurAddPlayer=AddFreePlayer
			CurRemovePlayer=Nothing
			CurGetAllyID=GetFreeForAllAlly
			CurGetEnemyID=GetFreeForAllEnemy
			CurEndGame=GetMostKills
			is_base_mod=true
		GAMEMODES.BF:
			pass
		GAMEMODES.DM:
			CurGetAlly=GetFreeForAllAllyRids
			CurGetEnemy=GetFreeForAllEnemyRids
			CurRequestRespawn=GetRandomSpawn
			CurVerification=CheckRespawns
			CurOnStartDistribution=FreeForAllDistributor
			CurAddPlayer=AddFreePlayer
			CurRemovePlayer=Nothing
			CurGetAllyID=GetFreeForAllAlly
			CurGetEnemyID=GetFreeForAllEnemy
			CurEndGame=GetMostKills
			is_base_mod=false
		GAMEMODES.TDM:
			pass
		GAMEMODES.CP:
			CurGetAlly=GetTeamedAllyRids
			CurGetEnemy=GetTeamedEnemiesRids
			CurRequestRespawn=GetRandomSpawn
			CurVerification=CheckRespawns
			CurOnStartDistribution=TeamDistributor
			CurAddPlayer=AddTeamPlayer
			CurRemovePlayer=Nothing
			CurGetAllyID=GetTeamAlly
			CurGetEnemyID=GetTeamEnemy
			CurEndGame=GetMostScore
			is_base_mod=false
		GAMEMODES.TGS:
			pass
		GAMEMODES.CK:
			pass
		GAMEMODES.BW:
			pass
		GAMEMODES.VRS:
			pass
		GAMEMODES.SND:
			pass

func GetTeamedAllyRids(requestor_team:TEAM)->Array[RID]:
	var ret:Array[RID]=[]
	match requestor_team:
		TEAM.RED:
			for i:Node3D in red_arr:
				ret.append(i)
		TEAM.NO_TEAM:
			ret=[]
		TEAM.BLUE:
			for i:Node3D in blue_arr:
				ret.append(i)
	return ret

func GetMostKills()->String:
	var most:int=0
	var ret_name:String=""
	for i in red_arr:
		if(i.kill_count>most):
			most=i.kill_count
			ret_name=i.display_name
	for i in blue_arr:
		if(i.kill_count>most):
			most=i.kill_count
			ret_name=i.display_name
	
	return ret_name

func GetMostScore()->String:
	if(red_score>blue_score):
		return "RED TEAM"
	
	return "BLUE TEAM"


func GetTeamedEnemiesRids(requestor_team:TEAM)->Array[RID]:
	var ret:Array[RID]=[]
	match requestor_team:
		TEAM.RED:
			for i:Node3D in blue_arr:
				ret.append(i)
			for i:Node3D in nt_arr:
				ret.append(i)
		TEAM.NO_TEAM:
			for i:Node3D in blue_arr:
				ret.append(i)
			for i:Node3D in nt_arr:
				ret.append(i)
			for i:Node3D in red_arr:
				ret.append(i)
		TEAM.BLUE:
			for i:Node3D in nt_arr:
				ret.append(i)
			for i:Node3D in red_arr:
				ret.append(i)
	return ret

func GetFreeForAllAllyRids(requestor_team:TEAM)->Array[RID]:
	var ret:Array[RID]=[]
	return ret

func GetFreeForAllEnemyRids(requestor_team:TEAM)->Array[RID]:
	var ret:Array[RID]=[]
	for i:Node3D in blue_arr:
		ret.append(i)
	for i:Node3D in nt_arr:
		ret.append(i)
	for i:Node3D in red_arr:
		ret.append(i)
	return ret

func GetRandomSpawn(requester:Node3D)->Node3D:
	if (shuffled_respawns.size()==0):
		for i:Node3D in respawns:
			shuffled_respawns.append(i)
		shuffled_respawns.shuffle()
	
	var ret:Node3D=shuffled_respawns.pop_back()
	return ret

func GetBaseSpawn(requester:Node3D)->Node3D:
	if(requester.my_team==TEAM.RED):
		return red_base
	else:
		return blue_base


func CheckRespawns()->bool:
	if(respawns.size()>0):
		return true
	else:
		return false

func CheckBases()->bool:
	if(red_base== null or blue_base==null):
		return false
	else:
		return true


func TeamDistributor()->void:
	var peers:Array[int]=Networking.GetConnectedPeers()
	
	for i in blue_distrib:
		peers.erase(i)
	
	for i in red_distrib:
		peers.erase(i)
	
	peers.shuffle()
	
	for i in peers:
		if(red_distrib.size()>blue_distrib.size()):
			blue_distrib.append(i)
		else:
			red_distrib.append(i)
	
	

func FreeForAllDistributor()->void:
	red_distrib.clear()
	blue_distrib.clear()
	var peers:Array[int]=Networking.GetConnectedPeers()
	for i in peers:
		red_distrib.append(i)


func AddTeamPlayer(id:int)->void:
	var map:Node3D=SceneProcessor.loaded_scene
	
	if(red_distrib.size()>blue_distrib.size()):
		blue_distrib.append(id)
		red_arr.append(map.AddPlayer(id, TEAM.BLUE))
	else:
		red_distrib.append(id)
		red_arr.append(map.AddPlayer(id, TEAM.RED))

func GetFreeForAllEnemy(requestor_team:TEAM)->Array[int]:
	var ret:Array[int]=[]
	for i in red_arr:
		ret.append(int(i.name.substr(0)))
	for i in blue_arr:
		ret.append(int(i.name.substr(0)))
	
	return ret
	


func GetFreeForAllAlly(requestor_team:TEAM)->Array[int]:
	return []


func GetTeamAlly(requestor_team:TEAM)->Array[int]:
	var ret:Array[int]=[]
	match requestor_team:
		TEAM.RED:
			for i in red_arr:
				ret.append(int(i.name.substr(0)))
		TEAM.BLUE:
			for i in blue_arr:
				ret.append(int(i.name.substr(0)))
	
	return ret


func GetTeamEnemy(requestor_team:TEAM)->Array[int]:
	var ret:Array[int]=[]
	match requestor_team:
		TEAM.RED:
			for i in blue_arr:
				ret.append(int(i.name.substr(0)))
		TEAM.BLUE:
			for i in red_arr:
				ret.append(int(i.name.substr(0)))
	
	return ret



func AddFreePlayer(id:int)->void:
	var map:Node3D=SceneProcessor.loaded_scene
	red_distrib.append(id)
	red_arr.append(map.AddPlayer(id, TEAM.RED))

func SingleEnemyDistributor()->void:
	red_distrib.clear()
	blue_distrib.clear()
	var peers:Array[int]=Networking.GetConnectedPeers()
	for i in peers:
		blue_distrib.append(i)
	
	
	blue_distrib.shuffle()
	
	red_distrib.append(blue_distrib.pop_front())

func Nothing()->void:
	return


func RequestGameData()->void:
	Networking.URPC(self, "GetDataRequest", [])

func GetDataRequest(arr:Array, caller:int)->void:
	var dat_array:Array=[]
	dat_array.append(timer)
	dat_array.append(red_score)
	dat_array.append(blue_score)
	Networking.URPC(self, "GetUpdateRequest", dat_array, [caller])

func UpdateGameInfo()->void:
	var dat_array:Array=[]
	dat_array.append(timer)
	dat_array.append(red_score)
	dat_array.append(blue_score)
	Networking.URPC(self, "GetUpdateRequest", dat_array)
	GetUpdateRequest(dat_array, Networking.GetServerID())
	

func GetUpdateRequest(arr:Array, caller:int)->void:
	if(Networking.GetServerID()!=caller):
		return
	
	var ui:Control=SceneProcessor.loaded_ui
	if(ui==null):
		return
	if(ui.has_method("SetMatchInfo")):
		ui.SetMatchInfo(arr)


func GreatWinners(winners:String)->void:
	Networking.URPC(self, "GetGreatWinners", [winners])
	GetGreatWinners([winners], Networking.GetServerID())


func GetGreatWinners(arr:Array, caller:int)->void:
	if(caller!=Networking.GetServerID()):
		return
	
	SceneProcessor.ClearScene()
	SceneProcessor.ClearMouse()
	SceneProcessor.ClearUI()
	var winner_screen:Control=SceneProcessor.LoadOverlay(preload("res://UI/winnerUI/winerUI.tscn"))
	winner_screen.GreatWinner(arr[0])
	



func CreateGambler()->void:
	var map:Node3D=SceneProcessor.loaded_scene
	if(shuffled_gambler_spawners.size()==0):
		for i:Node3D in gambler_spawners:
			shuffled_gambler_spawners.append(i)
		shuffled_gambler_spawners.shuffle()
	gambler_id+=1
	var spawner:Node3D=shuffled_gambler_spawners.pop_front()
	map.Spawn("gambler", spawner.name+"#gambler#"+str(gambler_id), 2, spawner.position, spawner.rotation)
