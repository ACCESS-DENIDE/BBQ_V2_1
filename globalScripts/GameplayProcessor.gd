extends Node

enum TEAM {RED=-1, NO_TEAM=0, BLUE=1}
enum GAMEMODES{CTF=0, BF=1, DM=2, TDM=3, CP=4, TGS=5, CK=6, BW=7, VRS=8, SND=9}
enum SPAWNER_TYPE{BASE=-1, PLAYER=0, PROP=1, GAMEPLAY=2, GAMBLER=3}

var red_arr:Array[Node3D]
var blue_arr:Array[Node3D]
var nt_arr:Array[Node3D]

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
	
	
	for i in red_distrib:
		red_arr.append(map.AddPlayer(i, TEAM.RED))
	
	for i in blue_distrib:
		blue_arr.append(map.AddPlayer(i, TEAM.RED))
	
	
	for i in prop_spawners:
		i.Start()
	
	
	##TODO: DEBUG ZONE
	
	if(red_base!=null):
		var new_base:Node3D=preload("res://gameAssets/interractables/base/base.tscn").instantiate()
		new_base.position=red_base.position
		add_child(new_base)
	
	if(blue_base!=null):
		var new_base:Node3D=preload("res://gameAssets/interractables/base/base.tscn").instantiate()
		new_base.position=blue_base.position
		add_child(new_base)
	
	
	pass

func Verify()->bool:
	return CurVerification.call()

func EditPoints()->void:
	pass



func SetGamemode(new_gm:GAMEMODES)->void:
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
		GAMEMODES.BF:
			pass
		GAMEMODES.DM:
			pass
		GAMEMODES.TDM:
			pass
		GAMEMODES.CP:
			pass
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
