extends Control

@onready var hp_bar:ProgressBar = $HealthInfo/HP_bar
@onready var shield_bar:ProgressBar = $HealthInfo/Shield_bar
@onready var gun_amo:Label = $GunInfo/GunAmo
@onready var ability_cd:Label = $Ability_info/AbilityCD
@onready var gold:Label = $HealthInfo/Gold

@onready var red_score:Label = $MatchInfo/RedScore
@onready var timer:Label = $MatchInfo/Timer
@onready var blue_score:Label = $MatchInfo/BlueScore

@onready var gun_name:Label = $GunInfo/GunName
@onready var kill_feed:RichTextLabel = $KillFeed

@onready var compass:Control = $Compass


@onready var speed:Label = $QuickStats/GridContainer/speed
@onready var dash:Label = $QuickStats/GridContainer/dash
@onready var dash_cd:Label = $QuickStats/GridContainer/dash_cd
@onready var hp:Label = $QuickStats/GridContainer/hp
@onready var shield:Label = $QuickStats/GridContainer/shield
@onready var shield_regen:Label = $QuickStats/GridContainer/shield_regen
@onready var crit_chance:Label = $QuickStats/GridContainer/crit_chance
@onready var crit_multipluer:Label = $QuickStats/GridContainer/crit_multipluer
@onready var poison:Label = $QuickStats/GridContainer/poison
@onready var shock:Label = $QuickStats/GridContainer/shock
@onready var frost:Label = $QuickStats/GridContainer/frost
@onready var dodge:Label = $QuickStats/GridContainer/dodge
@onready var mag_increaser:Label = $QuickStats/GridContainer/mag_increaser
@onready var rps:Label = $QuickStats/GridContainer/rps
@onready var reload:Label = $QuickStats/GridContainer/reload


var timer_time:float=0

var compass_target:Node3D=null

func UpdateUI(data:Array)->void:
	hp_bar.value=CalcPercent(data[1], data[0])
	shield_bar.value=CalcPercent(data[3], data[2])
	gun_amo.text=str(data[4])+"/"+str(data[5])
	ability_cd.text=str(data[6])
	gold.text=str(data[7])+" p"




func SetMatchInfo(data:Array)->void:
	if(data[0]>0):
		timer_time=data[0]
		timer.text=str(data[0])
	
	red_score.text=str(data[1])
	blue_score.text=str(data[2])
	

func SetGun(new_gun_name:String)->void:
	gun_name.text=new_gun_name


func CalcPercent(a:float, b:float)->float:
	return b/(a/100)


func _process(delta:float)->void:
	$QuickStats.visible=Input.is_action_pressed("ShowStat")
	timer_time-=delta
	var int_mins:int=floor(timer_time/60)
	var int_sec:int=floor(timer_time-int_mins*60)
	
	timer.text=str(int_mins)+":"+str(int_sec)
	
	if(compass_target!=null):
		compass.visible=true
		var dir_vector:Vector3=compass_target.position-GameplayProcessor.client_master.position
		var dir_2d:Vector2=Vector2(dir_vector.x, dir_vector.z)
		dir_2d=dir_2d.normalized()
		
		var compass_rot:float=0
		
		if(dir_2d.x<0):
			compass_rot=asin(dir_2d.y)+(PI/2)
		else:
			compass_rot=asin(0-dir_2d.y)+(PI/2)-PI
		
		compass.rotation=-compass_rot
	else:
		compass.visible=false


func SetCompassTarget(new_targ:Node3D)->void:
	compass_target=new_targ

func DropTarget()->void:
	compass_target=null

func AddKillFeed(killed:String, by:String)->void:
	var new_info:String=by+">"+killed
	
	kill_feed.text+=new_info+"\n"


func DisplayStats(arr:Array, caller:int)->void:
	if(caller!=Networking.GetServerID()):
		return
	
	speed.text=str(int((arr[0])*100))+" %"
	dash.text=str(arr[1]+1)
	dash_cd.text=str(int((arr[2])*100))+" %"
	hp.text="+"+str(arr[3])+" u"
	shield.text="+"+str(arr[4])+" u"
	shield_regen.text="+"+str(arr[5])+" u/s"
	crit_chance.text=str(float((1-arr[6])*100))+" %"
	crit_multipluer.text="x"+str(arr[8])
	poison.text=str(float((1-arr[7])*100))+" %"
	shock.text=str(float((1-arr[10])*100))+" %"
	frost.text=str(float((1-arr[9])*100))+" %"
	dodge.text=str(float((1-arr[11])*100))+" %"
	mag_increaser.text="+"+str(arr[12])
	rps.text=str(int((arr[13])*100))+" %"
	reload.text=str(int((arr[14])*100))+" %"
