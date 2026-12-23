extends SceneTree
func _initialize():
 var products=preload("res://scripts/commerce_catalog.gd").products()
 var file=FileAccess.open("res://../one-pair-online/store-catalog.json",FileAccess.WRITE)
 file.store_string(JSON.stringify(products,"  ")+"\n");file.close();quit()
