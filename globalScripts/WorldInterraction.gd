extends Node

@export var debug_line:bool=true

func Raycast(pos1:Vector3, angle:float, dist:float, caster_coll:CollisionObject3D, team:GameplayProcessor.TEAM, max_intersections:int=1, is_include_enemy:bool=true, is_include_ally:bool=false)->Dictionary:
	var world:PhysicsDirectSpaceState3D=caster_coll.get_world_3d().direct_space_state
	var shape:PhysicsShapeQueryParameters3D=PhysicsShapeQueryParameters3D.new()
	var ignore_rids:Array[RID]
	var ret:Array[Dictionary]
	ignore_rids.append(caster_coll.get_rid())
	if(!is_include_ally):
		var append_arr:Array[RID]=GameplayProcessor.GetAllyRids(team)
		if(append_arr.size()>0):
			ignore_rids.append(append_arr)
	if(!is_include_enemy):
		var append_arr:Array[RID]=GameplayProcessor.GetEnemyRids(team)
		if(append_arr.size()>0):
			ignore_rids.append(append_arr)
	
	var pos2:Vector3=Vector3.ZERO
	pos2.y=pos1.y
	pos2.x=pos1.x-sin(angle)*dist
	pos2.z=pos1.z-cos(angle)*dist
	
	
	if(debug_line):
		var new_dl:DebugLine=preload("res://testingContent/debugLine/DebugLine.tscn").instantiate()
		new_dl.Initiate(pos1, pos2)
		add_child(new_dl)
	
	var ray:PhysicsRayQueryParameters3D=PhysicsRayQueryParameters3D.create(pos1, pos2, 0xFFFFFFFF, ignore_rids)
	var dic_ret:Dictionary=world.intersect_ray(ray)
	return dic_ret
