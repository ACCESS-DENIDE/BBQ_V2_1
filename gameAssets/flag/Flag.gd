extends Node3D


@export var req_control_points:int
@export var control_points_per_player:int
@export var point_time_delay:float


@onready var capture_zone:Area3D = $CaptureZone
@onready var zone_viewer:MeshInstance3D = $ZoneViewer
@onready var radial_progress:RadialProgress = $MeshInstance3D/SubViewport/Control/RadialProgress
@onready var points_timer:Timer = $PointsTimer

var cur_control_points:float=0
var frame_red_delta:float=0
var frame_blue_delta:float=0

var is_controlled:bool=false

var OID:String

func _ready()->void:
	radial_progress.max_value=req_control_points
	radial_progress.progress=0
	if(Networking.is_server):
		cur_control_points=0
		Networking.OneTimeSync(self, "cur_control_points")

func _process(delta:float)->void:
	frame_red_delta=0
	frame_blue_delta=0
	if(Networking.is_server):
		for i:Node3D in capture_zone.get_overlapping_bodies():
			if(i is Player):
				if(i.team==GameplayProcessor.TEAM.RED):
					frame_red_delta+=control_points_per_player*delta
				elif (i.team==GameplayProcessor.TEAM.BLUE):
					frame_blue_delta+=control_points_per_player*delta
					
		if(frame_blue_delta==0 && frame_red_delta==0):
			if(!is_controlled):
				if(cur_control_points!=0):
					if(cur_control_points>0):
						cur_control_points-=control_points_per_player*delta
						if(cur_control_points<0):
							cur_control_points=0
					else:
						cur_control_points+=control_points_per_player*delta
						if(cur_control_points>0):
							cur_control_points=0
					Networking.OneTimeSync(self, "cur_control_points")
					radial_progress.progress=cur_control_points
		else:
			if(frame_blue_delta!=frame_red_delta):
				var full_delt:float=frame_blue_delta-frame_red_delta
				var last_val:float=cur_control_points
				cur_control_points+=full_delt
				if(full_delt>0):
					radial_progress.bar_color=Color(0, 255, 255, 255)
					Networking.URPC(self, "GetBarColor", [Vector4(0, 255, 255, 255)])
				else:
					radial_progress.bar_color=Color(255, 0, 0, 255)
					Networking.URPC(self, "GetBarColor", [Vector4(255, 0, 0, 255)])
					
				if(abs(cur_control_points)>=req_control_points):
					is_controlled=true
					if(points_timer.is_stopped()):
						points_timer.start(point_time_delay)
					if(cur_control_points>0):
						cur_control_points=req_control_points
					elif(cur_control_points<0):
						cur_control_points=-req_control_points
				if(last_val*cur_control_points<0):
					is_controlled=false
					points_timer.stop()
				Networking.OneTimeSync(self, "cur_control_points")
	radial_progress.progress=cur_control_points
	var calculated_color:float=1-(float(abs(cur_control_points))/float(req_control_points))
	if(cur_control_points>0):
		zone_viewer.get_active_material(0).set_shader_parameter("color", Vector4(calculated_color, 1, 1, 1))
	else:
		zone_viewer.get_active_material(0).set_shader_parameter("color", Vector4(1, calculated_color, calculated_color, 1))


func AddPoint()->void:
	if(cur_control_points>0):
		GameplayProcessor.ScoreTeam(1, GameplayProcessor.TEAM.BLUE)
	else:
		GameplayProcessor.ScoreTeam(1, GameplayProcessor.TEAM.RED)


func GetMeshColor(arr:Array, caller:int)->void:
	if(caller!=Networking.GetServerID()):
		return
	
	zone_viewer.get_active_material(0).set_shader_parameter("color", arr[0])

func GetBarColor(arr:Array, caller:int)->void:
	if(caller!=Networking.GetServerID()):
		return
	
	radial_progress.bar_color=Color(arr[0].x, arr[0].y, arr[0].z, arr[0].w)
