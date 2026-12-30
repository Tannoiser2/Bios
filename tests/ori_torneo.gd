extends SceneTree
## Torneo: un posto con la nuova IA esperta contro due posti con la vecchia IA esperta.
func _init() -> void:
	var args := OS.get_cmdline_user_args()
	var avz := args.size() > 0 and args[0] == "av"
	var n0 := int(args[1]) if args.size() > 1 else 0
	var n1 := int(args[2]) if args.size() > 2 else 3
	var cols := ["B", "W", "O"]
	if args.size() > 3:
		OriIA.USA_ROLLOUT = args[3].contains("R")
		OriIA.USA_ASTA = args[3].contains("A")
	var controllo := args.size() > 3 and args[3].contains("V")
	print("rollout ", OriIA.USA_ROLLOUT, " asta ", OriIA.USA_ASTA, " controllo ", controllo)
	for n in range(n0, n1):
		var t0 := Time.get_ticks_msec()
		var m := OriMotore.new()
		var nuovo := n % 3
		var gg := []
		for i in 3:
			gg.append({"col": cols[i], "nome": ("NUOVA" if i == nuovo else "vecchia%d" % i), "ia": true, "liv": 3})
		m.nuova({"giocatori": gg, "seme": 900 + n, "avanzato": avz})
		var passi := 0
		while not m.s.fine and passi < 9000:
			var g := m.chi_sceglie()
			if g < 0:
				break
			var k := OriIA.scegli(m, 3) if (g == nuovo and not controllo) else OriIAVecchia.scegli(m, 3)
			m.scegli(k)
			passi += 1
		var cl: Array = m.s.classifica
		var rr := []
		for d in cl:
			rr.append("%s:%d/%d" % [m.nome(int(d.g)), int(d.totale), int(d.somma)])
		print("RIS %s partita %d: vince %s  %s  (%d s)" % ["av" if avz else "base", n, m.nome(int(cl[0].g)) if not cl.is_empty() else "-", " ".join(rr), (Time.get_ticks_msec() - t0) / 1000])
	quit()
