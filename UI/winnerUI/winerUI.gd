extends Control

func GreatWinner(winner:String)->void:
	$Label.text="WINNER IS \n"+winner

func OnClose()->void:
	SceneProcessor.ClearOverlay()
	SceneProcessor.LoadUI(preload("res://UI/lobby/LobbyUI2.tscn"))
	pass # Replace with function body.
