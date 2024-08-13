extends StaticBody3D




var OID:String

func OnInterraction(id:int)->void:
	if(id==Networking.GetServerID()):
		GetOpenShop([], id)
	else:
		Networking.URPC(self, "GetOpenShop", [], [id])

func GetOpenShop(arr:Array, caller:int)->void:
	if(Networking.GetServerID()!=caller):
		return
	SceneProcessor.ClearMouse()
	SceneProcessor.LoadOverlay(preload("res://UI/shop/Shop.tscn"))
	
