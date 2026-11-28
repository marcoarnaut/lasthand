class_name DialogManager
extends CanvasLayer

@onready var main: Brain = get_parent()

# ui

@onready var nextBtn: Button = $dialogPanel/buttons/next
@onready var dialogText: RichTextLabel = $dialogPanel/text

var currentReplics: Array = []
var currentReplicaIdx: int = 0

var toWrite: String = ""

var chrIdx: int = 0

var nextPart: bool = true

var deltaAccamulate: float = 0.0
var chrsInSecond: float = 22.0

var currentVariants: Array

var lastClicked: Dictionary

func setVariants(variants: Array) -> void:
	currentVariants = variants
	processButtons(variants)

func setReplics(replics: Array) -> void:
	currentReplics = replics

## Занят ли DialogManager
func isFree() -> bool:
	return not len(currentReplics)
	
func _process(delta: float) -> void:
	if len(currentReplics):
		self.show()
			
		if currentReplicaIdx >= len(currentReplics):
			toWrite = ""
			return
		
		if chrIdx == -1:
			return
			
		if not nextPart: return
			
		deltaAccamulate += delta * chrsInSecond
		
		while deltaAccamulate >= 1.0:
			deltaAccamulate -= 1.0 # Остаток не теряется, скорость печати не зависит от вызова _process и соответсв. от фпс

			toWrite += currentReplics[currentReplicaIdx][chrIdx]

			if chrIdx >= currentReplics[currentReplicaIdx].length() - 1:
				chrIdx = -1
				nextPart = false
				
				if currentReplicaIdx == currentReplics.size() - 1:
					showVariants()
						
				break

			chrIdx += 1
				
		dialogText.text = toWrite
	else:
		self.hide()

## Ресетит переменные использующиеся для анимаци появления текста (юзать перед некст репликой)
func resetAnimationStates() -> void:
	chrIdx = 0
	nextPart = true
	toWrite = ""
	deltaAccamulate = 0.0
			
func showVariants() -> void:
	if not len(currentVariants):
		return

	nextBtn.hide()
	
	for child in nextBtn.get_parent().get_children():
		if child != nextBtn:
			child.show()
		
func processButtons(variants: Array) -> void:
	var parent: HBoxContainer = nextBtn.get_parent()
	
	for child in parent.get_children():
		if child != nextBtn:
			child.queue_free()
			
	if not len(variants): 
		nextBtn.show()
		
		return
	
	for v in variants:
		var vButton: Button = nextBtn.duplicate()
		
		vButton.hide()
		
		vButton.text = v["text"]
		vButton.pressed.connect(_callback.bind(v["id"]))
		
		parent.add_child(vButton)

	nextBtn.show()
	
func clearDialog() -> void:
	currentReplics = []
	currentVariants = []
	
	currentReplicaIdx = 0
	resetAnimationStates()

	lastClicked = {}

	dialogText.text = ""

	processButtons([])

func _callback(id: String) -> void:
	var clickedVariant: Dictionary

	for v in currentVariants:
		if v["id"] == id:
			main.operateDialogBtnCallback(v)
			clickedVariant = v
			
			break
	
	lastClicked = clickedVariant
	
func _on_next_pressed() -> void:
	if chrIdx != -1: # Скип анимации реплики
		chrIdx = -1
		dialogText.text = currentReplics[currentReplicaIdx]
		
		if currentReplicaIdx == currentReplics.size() - 1:
			showVariants()
	elif currentReplicaIdx + 1 < len(currentReplics): # Переход к след реплике
		currentReplicaIdx += 1
		
		resetAnimationStates()
	else: # Конец реплик
		resetAnimationStates()
		
		currentReplicaIdx = 0
		currentReplics = []
