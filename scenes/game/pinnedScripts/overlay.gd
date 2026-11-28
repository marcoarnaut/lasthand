extends CanvasLayer

@onready var main: Brain = get_parent()

func _on_open_cards_debug_pressed() -> void:
	main.setCardsOpenState(true)
