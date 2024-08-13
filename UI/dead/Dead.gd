extends Control


var revive_timer:float=5

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta:float)->void:
	revive_timer-=delta
	
	$GridContainer/Timer.text=str("%.2f" % revive_timer)
	
	if(revive_timer<0):
		SceneProcessor.ClearOverlay()
	


func OpenShop()->void:
	SceneProcessor.ClearMouse()
	SceneProcessor.LoadOverlay(preload("res://UI/shop/Shop.tscn"))

