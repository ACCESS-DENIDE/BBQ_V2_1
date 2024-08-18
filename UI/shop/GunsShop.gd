extends GridContainer

@onready var guns_list:ItemList = $Guns_list
@onready var stand:Node3D = $GridContainer/Preview/SubViewport/Node3D/stand

@onready var display_name:Label = $GridContainer/GunInfo/display_name
@onready var effective_dist:Label = $GridContainer/GunInfo/Effective_dist
@onready var damage:Label = $GridContainer/GunInfo/Damage
@onready var spread:Label = $GridContainer/GunInfo/spread
@onready var clip_size:Label = $GridContainer/GunInfo/Clip_size
@onready var reload_time:Label = $GridContainer/GunInfo/Reload_time
@onready var shots_per_sec:Label = $GridContainer/GunInfo/Shots_per_sec
@onready var traces_per_shot:Label = $GridContainer/GunInfo/Traces_per_shot
@onready var recoil:Label = $GridContainer/GunInfo/Recoil
@onready var price:Label = $GridContainer/GunInfo/Price
@onready var auto_displ:TextureRect = $GridContainer/GunInfo/Special_info/Auto_displ
@onready var pierce_displ:TextureRect = $GridContainer/GunInfo/Special_info/Pierce_displ

var selected:int=0
var selected_price:int=0


func _ready()->void:
	var mod_list:Array=ModdingApi.gun_mods
	guns_list.clear()
	
	for i:PackedScene in mod_list:
		var temp_gun:Node3D=i.instantiate()
		guns_list.add_item(temp_gun.display_name)
		temp_gun.queue_free()
	
	OnSelected(0)
	guns_list.select(0)

func OnSelected(index:int)->void:
	var player_render:Node3D=preload("res://gameAssets/player/Player.tscn").instantiate()
	for i:Node3D in stand.get_children():
		stand.remove_child(i)
		i.queue_free()
	var mod_list:Array=ModdingApi.gun_mods
	
	var temp_gun:Node3D=mod_list[index].instantiate()
	
	
	
	player_render.get_node("./Gun_holder").add_child(temp_gun)
	var byer_team:GameplayProcessor.TEAM=GameplayProcessor.client_master.team
	var model_id:int=0
	match byer_team:
		GameplayProcessor.TEAM.BLUE:
			model_id=1
		GameplayProcessor.TEAM.RED:
			model_id=0
	player_render.LoadModel(model_id)
	stand.add_child(player_render)
	
	
	display_name.text=temp_gun.display_name+"    "
	effective_dist.text=str(temp_gun.effective_distance)+" m"+"    "
	damage.text=str(temp_gun.damage)+"    "
	spread.text=str(temp_gun.spread)+"°"+"    "
	clip_size.text=str(temp_gun.clip_size)+"    "
	reload_time.text=str(temp_gun.reload_time)+" s"+"    "
	shots_per_sec.text=str(temp_gun.rounds_per_second)+"    "
	traces_per_shot.text=str(temp_gun.traces_per_shot)+"    "
	recoil.text=str(temp_gun.recoil)+" m/s"+"    "
	price.text=str(temp_gun.price)+" p"+"    "
	
	selected_price=temp_gun.price
	
	auto_displ.visible=temp_gun.is_auto
	pierce_displ.visible=temp_gun.is_penetrating
	
	selected=index


func Buy()->void:
	GameplayProcessor.client_master.RequestBuy(selected_price, GameplayProcessor.client_master.get_path(), "SetGun", selected)

func Close()->void:
	var mouse_ovl:Control=SceneProcessor.loaded_mouse
	if(mouse_ovl!=null):
		mouse_ovl.ShowInterractorTip(false)
	else:
		SceneProcessor.LoadMouse(preload("res://UI/inGameCursor/InGameCursor.tscn"))
	SceneProcessor.ClearOverlay()
