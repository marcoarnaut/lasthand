extends UIBtn
class_name UImenuBtn

@onready var defaultText = text

func _on_mouse_entered() -> void:
	super()
	text = "> %s <" % [defaultText]

func _on_mouse_exited() -> void:
	super()
	text = defaultText
