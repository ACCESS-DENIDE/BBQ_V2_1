extends Node

@onready var world:Node3D = $World
@onready var ui_layer:CanvasLayer = $UI_layer

var loaded_scene:Node3D=null
var loaded_ui:Control=null

func LoadScene(new_scene:PackedScene)->Node3D:
	ClearScene()
	var inst_scene:Node3D=new_scene.instantiate()
	world.add_child(inst_scene)
	loaded_scene=inst_scene
	return inst_scene

func ClearScene()->void:
	for i in world.get_children():
		world.remove_child(i)
		i.queue_free()
	loaded_scene=null

func LoadUI(new_ui:PackedScene)->Control:
	ClearUI()
	var inst_ui:Control=new_ui.instantiate()
	ui_layer.add_child(inst_ui)
	loaded_ui=inst_ui
	return inst_ui

func ClearUI()->void:
	for i in ui_layer.get_children():
		ui_layer.remove_child(i)
		i.queue_free()
	loaded_ui=null
