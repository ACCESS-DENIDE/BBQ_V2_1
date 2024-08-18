extends Node
class_name InterractionComponent

@export var interractor_name:String
@export var priority:int=0
signal success_interract(id:int)

func _ready()->void:
	get_parent().add_to_group("interractive")
	add_to_group("component")

func Interract(id:int)->void:
	success_interract.emit(id)
