extends StaticBody3D


@export var max_hp:float

var base_hp:float

var OID:String

var team:GameplayProcessor.TEAM

func OnInterraction(id:int)->void:
	if(GameplayProcessor.cur_gamemode==GameplayProcessor.GAMEMODES.SND):
		var interractor:Player=GameplayProcessor.GetPlayerWithID(id)
		if(interractor.item_in_store!=null):
			if(interractor.item_in_store is core):
				if(team!=interractor.team):
					GameplayProcessor.ScoreTeam(1, interractor.team)
					var map:Node3D=SceneProcessor.loaded_scene
					map.DespawnByRef(interractor.item_in_store)
					interractor.item_in_store=null
					if(GameplayProcessor.shuffled_game_obj_spawners.size()==0):
						GameplayProcessor.shuffled_game_obj_spawners.append_array(GameplayProcessor.game_obj_spawners)
						GameplayProcessor.shuffled_game_obj_spawners.shuffle()
					map.Spawn("core", "core"+str(randi()), 2, GameplayProcessor.shuffled_game_obj_spawners.pop_front().position)
					
					
					return
	
	if(id==Networking.GetServerID()):
		GetOpenShop([], id)
	else:
		Networking.URPC(self, "GetOpenShop", [], [id])

func GetOpenShop(arr:Array, caller:int)->void:
	if(Networking.GetServerID()!=caller):
		return
	SceneProcessor.ClearMouse()
	SceneProcessor.LoadOverlay(preload("res://UI/shop/Shop.tscn"))
	

func Initialize(asigned_team:GameplayProcessor.TEAM)->void:
	if(Networking.is_server):
		team=asigned_team
		if(GameplayProcessor.cur_gamemode==GameplayProcessor.GAMEMODES.BW):
			base_hp=max_hp
			GameplayProcessor.ScoreTeam(int(max_hp), asigned_team)
			


func DealDamage(damage:int, dealer:Player, is_pierce:bool, has_shock:bool=false, has_frost:bool=false, has_poison:bool=false)->void:
	if(GameplayProcessor.cur_gamemode==GameplayProcessor.GAMEMODES.BW):
		base_hp-=damage
		GameplayProcessor.ScoreTeam(-damage, team)
		if(base_hp<=0):
			GameplayProcessor.EndGame()
