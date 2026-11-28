extends Control

var pointer: CompressedTexture2D = preload("res://assets/cursors/cursor_pointer.png")
var default: CompressedTexture2D = preload("res://assets/cursors/cursor_default.png")

@onready var main: Brain = get_parent()
@onready var paper: TextureButton = $paper

@onready var dosieManager: DosieManager = main.get_node("dosieManager")

var posYdefault: float
var posXdefault: float

var paperAppeared: bool = false

var paperMoved: bool = false

var paperTweenOffsetY: float = 60.0

var posYoffsetOnMouseEnter: float = 50.0

var posXoffsetOnState2 = 270.0

func _ready() -> void:
	paper.modulate.a = 0
	
	posYdefault = self.position.y + paperTweenOffsetY
	posXdefault = self.position.x
	
func _process(delta: float) -> void:
	if main.getGameType() == "dosie" and not paperAppeared:
		paperAppeared = true
		var tween: Tween = main.createSmoothTween(true)
		
		tween.tween_property(self, "position:y", posYdefault, 1.0)
		tween.tween_property(paper, "modulate:a", 1.0, 0.4)
		
	if main.getState() == 2 and not paperMoved:
		if tweenExited and tweenExited.is_running(): tweenExited.kill()
		if tweenEntered and tweenEntered.is_running(): tweenEntered.kill()
		
		paperMoved = true
		var tween: Tween = main.createSmoothTween(true)
		
		tween.tween_property(self, "position:x", posXdefault + posXoffsetOnState2, 1.0)
		tween.tween_property(self, "rotation", deg_to_rad(-12.0), 1.0)
	
	if main.getTimerState():
		main.setTimerValue(main.getTimerValue() - delta)
	
func timeToDosie() -> bool:
	return main.getState() in [1, 4] and main.getTimePassedAfterNewGameState() > 1.0 and not dosieManager.onTop

var tweenEntered: Tween

func _on_paper_mouse_entered() -> void:
	if not timeToDosie(): return
	
	Input.set_custom_mouse_cursor(pointer, Input.CURSOR_ARROW, Vector2(6, 0))
	
	# Курсор поинтер должен работать только пока листок кликабелен
	
	if tweenExited and tweenExited.is_running(): tweenExited.kill()
	if tweenEntered and tweenEntered.is_running(): tweenEntered.kill()
	
	tweenEntered = main.createSmoothTween(true)
	
	tweenEntered.tween_property(self, "position:y", posYdefault - posYoffsetOnMouseEnter, 1.0)

var tweenExited: Tween

func _on_paper_mouse_exited() -> void:
	Input.set_custom_mouse_cursor(default, Input.CURSOR_ARROW, Vector2(0, 0))
	# Сброс курсора до дефолта должен работать всегда
	
	if not timeToDosie(): return
	
	if tweenExited and tweenExited.is_running(): tweenExited.kill()
	if tweenEntered and tweenEntered.is_running(): tweenEntered.kill()
	
	tweenExited = main.createSmoothTween(true)
	
	tweenExited.tween_property(self, "position:y", posYdefault, 2.0)

func _on_paper_pressed() -> void:
	if not timeToDosie() or dosieManager.settingUp: return
	
	if main.getState() == 1:
		main.setTimerStarted()
	
	dosieManager.setDosieState(true)
