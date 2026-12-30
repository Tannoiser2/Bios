extends SceneTree
func _init() -> void:
	for avz in [false, true]:
		var m := OriMotore.new()
		m.nuova({"giocatori": [{"col": "B", "nome": "A", "ia": true, "liv": 3}, {"col": "W", "nome": "B", "ia": true, "liv": 3}, {"col": "O", "nome": "C", "ia": true, "liv": 3}], "seme": 901, "avanzato": avz})
		var mx := 0
		var tot := 0
		var n := 0
		var tipo := ""
		while not m.s.fine and n < 9000:
			var t := Time.get_ticks_msec()
			var k := OriIA.scegli(m, 3)
			var d := Time.get_ticks_msec() - t
			tot += d
			if d > mx:
				mx = d
				tipo = "%s (%d opz)" % [m.s.rich.tipo, (m.s.rich.opz as Array).size()]
			m.scegli(k)
			n += 1
		print("avz=", avz, " passi ", n, " max ms ", mx, " ", tipo, " media ms ", tot / maxi(1, n), " fine ", m.s.fine)
	quit()
