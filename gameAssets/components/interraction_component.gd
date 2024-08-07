extends Node
class_name InterractionComponent

@export var interractor_name:String

signal success_interract(id:int)

func _ready():
	get_parent().add_to_group("interractive")
	add_to_group("component")

func Interract(id:int):
	pass

