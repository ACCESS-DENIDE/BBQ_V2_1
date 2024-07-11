extends Node

enum TEAM {RED=-1, NO_TEAM=0, BLUE=1}

func GetAllyRids(requestor_team:TEAM)->Array[RID]:
	var ret:Array[RID]=[]
	return ret

func GetEnemyRids(requestor_team:TEAM)->Array[RID]:
	var ret:Array[RID]=[]
	return ret

func RequestRespawn(requester:Node3D):
	pass
