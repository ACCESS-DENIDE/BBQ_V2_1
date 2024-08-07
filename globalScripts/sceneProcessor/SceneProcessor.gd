extends Node

@onready var world:Node3D = $SubViewportContainer/SubViewport/World
@onready var ui_layer:CanvasLayer = $UI_layer

@onready var mouse_layer:CanvasLayer = $Mouse_layer
@onready var overlay_layer:CanvasLayer = $OverlayLayer


var loaded_scene:Node3D=null
var loaded_ui:Control=null
var loaded_ovl:Control=null
var loaded_mouse:Control=null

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


func LoadOverlay(new_overlay:PackedScene)->Control:
	ClearOverlay()
	var inst_ovl:Control=new_overlay.instantiate()
	overlay_layer.add_child(inst_ovl)
	loaded_ovl=inst_ovl
	return inst_ovl


func LoadMouse(new_mouse:PackedScene)->Control:
	ClearMouse()
	Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN)
	var inst_ms:Control=new_mouse.instantiate()
	mouse_layer.add_child(inst_ms)
	loaded_mouse=inst_ms
	return inst_ms


func ClearOverlay()->void:
	for i in overlay_layer.get_children():
		overlay_layer.remove_child(i)
		i.queue_free()
	loaded_ovl=null


func ClearMouse()->void:
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	for i in mouse_layer.get_children():
		mouse_layer.remove_child(i)
		i.queue_free()
	loaded_mouse=null


func _process(delta):
	if(loaded_mouse!=null):
		for i in mouse_layer.get_children():
			i.position=get_viewport().get_mouse_position()


func OnInputEvent(event):
	$SubViewportContainer/SubViewport.push_input(event)
