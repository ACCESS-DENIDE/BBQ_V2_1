extends Node

enum TEAM {RED=-1, NO_TEAM=0, BLUE=1}
enum GAMEMODES{CTF=0, BF=1, DM=2, TDM=3, CP=4, TGS=5, CK=6, BW=7, VRS=8, SND=9}

var red_arr:Array
var blue_arr:Array
var nt_arr:Array

var red_base:Node3D
var blue_base:Node3D

var respawns:Array
var shuffled_respawns:Array

var CurGetAlly:Callable
var CurGetEnemy:Callable
var CurRequestRespawn:Callable
var CurAddPlayer:Callable
var CurRemovePlayer:Callable
var CurOnStartDistribution:Callable
var CurTeamSellected:Callable
var CurSwitchTeam:Callable


func GetAllyRids(requestor_team:TEAM)->Array[RID]:
	return CurGetAlly.call(requestor_team)

func GetEnemyRids(requestor_team:TEAM)->Array[RID]:
	return CurGetEnemy.call(requestor_team)

func RequestRespawn(requester:Node3D)->Node3D:
	return CurRequestRespawn.call(requester)

func AddPlayer(id:int):
	pass

func RemovePlayer(id:int):
	pass

func OnStartDistribution():
	pass

func TeamSellected():
	pass

func SwitchTeam():
	pass

func SetGamemode(new_gm:GAMEMODES):
	match  new_gm:
		GAMEMODES.CTF:
			pass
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
			for i in red_arr:
				ret.append(i)
		TEAM.NO_TEAM:
			ret=[]
		TEAM.BLUE:
			for i in blue_arr:
				ret.append(i)
	return ret

func GetTeamedEnemies(requestor_team:TEAM)->Array[RID]:
	var ret:Array[RID]=[]
	match requestor_team:
		TEAM.RED:
			for i in blue_arr:
				ret.append(i)
			for i in nt_arr:
				ret.append(i)
		TEAM.NO_TEAM:
			for i in blue_arr:
				ret.append(i)
			for i in nt_arr:
				ret.append(i)
			for i in red_arr:
				ret.append(i)
		TEAM.BLUE:
			for i in nt_arr:
				ret.append(i)
			for i in red_arr:
				ret.append(i)
	return ret

func GetFreeForAllAlly(requestor_team:TEAM)->Array[RID]:
	var ret:Array[RID]=[]
	return ret

func GetFreeForAllEnemy(requestor_team:TEAM)->Array[RID]:
	var ret:Array[RID]=[]
	for i in blue_arr:
		ret.append(i)
	for i in nt_arr:
		ret.append(i)
	for i in red_arr:
		ret.append(i)
	return ret

func GetRandomSpawn(requester:Node3D)->Node3D:
	if (shuffled_respawns.size()==0):
		for i in respawns:
			shuffled_respawns.append(i)
		shuffled_respawns.shuffle()
	
	var ret:Node3D=shuffled_respawns.pop_back()
	return ret

func GetBaseSpawn(requester:Node3D)->Node3D:
	if(requester.my_team==TEAM.RED):
		return red_base
	else:
		return blue_base
	return null

func AddPlayerInTeams(id:int):
	if(red_arr.size()>blue_arr.size()):
		pass
	else:
		pass

func AddPlayerFreeForAll(id:int):
	pass



