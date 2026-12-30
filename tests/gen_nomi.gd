extends SceneTree
func _init() -> void:
	var D = load("res://scripts/genesis/gen_dati.gd")
	var mut := []
	for x in D.MUTAZIONI:
		mut.append([x.a, x.b])
	var rif := []
	for x in D.RIFUGI:
		rif.append([x.n, x.b])
	var mac := []
	for x in D.MACRO:
		mac.append([x.m.n, x.t.n])
	var f := FileAccess.open("/tmp/gen_nomi.json", FileAccess.WRITE)
	f.store_string(JSON.stringify({"mut": mut, "rif": rif, "mac": mac, "par": D.PARASSITI}))
	quit()
