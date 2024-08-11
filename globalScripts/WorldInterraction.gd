extends Node

@export var debug_line:bool=false

func Raycast(pos1:Vector3, angle:float, dist:float, caster_coll:CollisionObject3D, team:GameplayProcessor.TEAM, max_intersections:int=1, is_tracer:bool=false, is_include_enemy:bool=true, is_include_ally:bool=false, is_ignore_walls:bool=false)->Array[Dictionary]:
	var world:PhysicsDirectSpaceState3D=caster_coll.get_world_3d().direct_space_state
	var ignore_rids:Array[RID]=[]
	var ret:Array[Dictionary]=[]
	var layers:int=1
	var flag:bool=true
	var start_pos:Vector3
	if(!is_ignore_walls):
		layers+=2
	ignore_rids.append(caster_coll.get_rid())
	if(!is_include_ally):
		var append_arr:Array[RID]=GameplayProcessor.GetAllyRids(team)
		if(append_arr.size()>0):
			ignore_rids.append(append_arr)
	if(!is_include_enemy):
		var append_arr:Array[RID]=GameplayProcessor.GetEnemyRids(team)
		if(append_arr.size()>0):
			ignore_rids.append(append_arr)
	
	start_pos=pos1
	pos1.y=1
	
	while (flag):
		var pos2:Vector3=Vector3.ZERO
		pos2.y=1
		pos2.y=pos1.y
		pos2.x=pos1.x-sin(angle)*dist
		pos2.z=pos1.z-cos(angle)*dist
		
		
		var ray:PhysicsRayQueryParameters3D=PhysicsRayQueryParameters3D.create(pos1, pos2, layers, ignore_rids)
		var dic_ret:Dictionary=world.intersect_ray(ray)
		
		if(debug_line):
			var new_dl:DebugLine=preload("res://testingContent/debugLine/DebugLine.tscn").instantiate()
			if(dic_ret!={}):
				new_dl.Initiate(pos1, dic_ret["position"])
			else:
				new_dl.Initiate(pos1, pos2)
			add_child(new_dl)
		
		if(is_tracer):
			var map:Node3D=SceneProcessor.loaded_scene
			var new_tracer:Tracer=map.Spawn("tracer", str(pos1)+str(pos2), 2, )
			if(dic_ret!={}):
				new_tracer.Initiate(pos1, dic_ret["position"])
			else:
				new_tracer.Initiate(pos1, pos2)
		
		
		if(dic_ret!={}):
			ret.append(dic_ret)
			var p_2:Vector3=dic_ret["position"]
			ignore_rids.append(dic_ret["rid"])
			var traveled_dist:float=sqrt(pow(p_2.x-pos1.x, 2)+pow(p_2.y-pos1.y, 2))
			max_intersections-=1
			dist=dist-traveled_dist
		
		if(max_intersections==0 || dic_ret=={}):
			flag=false
	
	return ret


func Explode(pos:Vector3, radius:float, max_damage:float, min_damage:float)->void:
	pass
