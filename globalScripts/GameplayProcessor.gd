extends Node

enum TEAM {RED=-1, NO_TEAM=0, BLUE=1}
enum GAMEMODES{CTF=0, BF=1, DM=2, TDM=3, CP=4, TGS=5, CK=6, BW=7, VRS=8, SND=9}
enum SPAWNER_TYPE{BASE=-1, PLAYER=0, PROP=1, GAMEPLAY=2, GAMBLER=3}

var red_arr:Array[Node3D]
var blue_arr:Array[Node3D]
var nt_arr:Array[Node3D]

var red_base:Node3D=null
var blue_base:Node3D=null

var respawns:Array[Node3D]
var shuffled_respawns:Array[Node3D]

var game_obj_spawners:Array[Node3D]
var shuffled_game_obj_spawners:Array[Node3D]

var gambler_spawners:Array[Node3D]
var shuffled_gambler_spawners:Array[Node3D]


var CurGetAlly:Callable
var CurGetEnemy:Callable
var CurRequestRespawn:Callable
var CurAddPlayer:Callable
var CurRemovePlayer:Callable
var CurOnStartDistribution:Callable
var CurTeamSellected:Callable
var CurSwitchTeam:Callable
var CurStartGame:Callable
var CurVerification:Callable
var CurEditPoints:Callable

func GetAllyRids(requestor_team:TEAM)->Array[RID]:
	return CurGetAlly.call(requestor_team)

func GetEnemyRids(requestor_team:TEAM)->Array[RID]:
	return CurGetEnemy.call(requestor_team)

func RequestRespawn(requester:Node3D)->Node3D:
	return CurRequestRespawn.call(requester)

func AddPlayer(id:int)->void:
	pass

func RemovePlayer(id:int)->void:
	pass

func OnStartDistribution()->void:
	pass

func TeamSellected()->void:
	pass

func SwitchTeam()->void:
	pass

func SetGamemode(new_gm:GAMEMODES)->void:
	match  new_gm:
		GAMEMODES.CTF:
			CurGetAlly=GetTeamedAlly
			CurGetEnemy=GetTeamedEnemies
			CurRequestRespawn=GetRandomSpawn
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

func GetTeamedAlly(requestor_team:TEAM)->Array[RID]:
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

func GetTeamedEnemies(requestor_team:TEAM)->Array[RID]:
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

func GetFreeForAllAlly(requestor_team:TEAM)->Array[RID]:
	var ret:Array[RID]=[]
	return ret

func GetFreeForAllEnemy(requestor_team:TEAM)->Array[RID]:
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


func AddPlayerInTeams(id:int)->void:
	if(red_arr.size()>blue_arr.size()):
		pass
	else:
		pass

func AddPlayerFreeForAll(id:int)->void:
	pass



