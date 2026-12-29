class_name Disegno
extends Control
## Controllo che disegna con una funzione: comodo per riquadri con cubetti, dadi e creeple.

var f: Callable

func _init(fun: Callable = Callable()) -> void:
	f = fun
	mouse_filter = MOUSE_FILTER_IGNORE

func _draw() -> void:
	if f.is_valid():
		f.call(self)
