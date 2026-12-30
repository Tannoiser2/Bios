extends SceneTree
func _init() -> void:
	var D = load("res://scripts/origins/ori_dati.gd")
	var f := FileAccess.open("/tmp/ori_dati.json", FileAccess.WRITE)
	f.store_string(JSON.stringify({"sfide": D.SFIDE, "idee": D.IDEE, "ev": D.EV_NOME, "az": D.AZ, "tech": D.TECH_NOME, "disc": D.DISC_NOME}))
	f.close()
	quit()
