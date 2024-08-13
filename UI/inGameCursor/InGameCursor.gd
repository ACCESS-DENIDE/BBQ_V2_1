extends Control
@onready var label:Label = $Interractorhint/Label

func ShowInterractorTip(is_active:bool, interraction_name:String="")->void:
	label.text="press  E to interract with: "+ interraction_name
	label.visible=is_active
