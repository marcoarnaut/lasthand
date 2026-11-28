class_name Brain
extends Node2D

# модули

var dosieGenerator: RefCounted = preload("res://scripts/dosie/generator.gd").new()
var textSplitter: RefCounted = preload("res://scripts/utils/formatRichText.gd").new()
var loader: RefCounted = preload("res://scripts/utils/load.gd").new()
var processor: Node = preload("res://scenes/game/processing.gd").new()

# ресурсы

var font: Font = preload("res://assets/fonts/pixel.ttf")

# разное

@onready var boss: AnimatedSprite2D = $boss
@onready var cardsTable: Node2D = $cardsTable

@onready var camera: Camera2D = $camera

# ui

@onready var overlay: CanvasLayer = $overlay
@onready var eyelidsTop: ColorRect = $overlay/Eyelids1
@onready var eyelidsBot: ColorRect = $overlay/Eyelids2
@onready var vinietka: TextureRect = $overlay/vinietka
@onready var exitButton: Button = $overlay/exit
@onready var effect: ColorRect = $effect
@onready var dark: CanvasModulate = $dark
@onready var debug: Label = $overlay/debug
@onready var auraEffect: ColorRect = $aura
@onready var zerno: TextureRect = $overlay/zerno

# managers

@onready var cardManager: CardManager = $cardManager
@onready var dialogManager: DialogManager = $dialogManager
@onready var dosieManager: DosieManager = $dosieManager

# lights

@onready var lampEmission: TextureRect = $lamp/lampEmiss
@onready var light: PointLight2D = $lamp/light
@onready var iconLight: PointLight2D = $dialogManager/dialogPanel/light

@onready var lightGroup: Array[PointLight2D] = [light, iconLight]
@onready var lightEmissions: Array[TextureRect] = [lampEmission]

var allDialogs: Dictionary
var gameStates: Array

# Все добродетели
var allVirtues: Array = [
	"Смирение",
	"Щедрость",
	"Доброжелательность",
	"Терпение",
	"Искренность",
	"Умеренность",
	"Усердие"
]

# Все грехи
var  allSins: Array = [
	"Гордыня",
	"Алчность",
	"Зависть",
	"Гнев",
	"Ложь",
	"Чревоугодие",
	"Лень"
]

# P.s Это не имеет смысла выносить в JSON, т.к так просто новый грех/добродетель не добавить, нужно писать новые шаблоны предложений для генератора, в предложениях какого типа будут встречаться данные грехи/добродетели

# Противоположности грехам
var opossitiveTypes: Dictionary = {
	"Гордыня": "Смирение",
	"Алчность": "Щедрость",
	"Зависть": "Доброжелательность",
	"Гнев": "Терпение",
	"Ложь": "Искренность",
	"Чревоугодие": "Умеренность",
	"Лень": "Усердие"
}

var baseDarkColor: Color

var baseExitButtonText: String

var timePassedAfterNewGameState: float = 0.0

var currentDialog: Array = [] # Группа из групп реплик, в этом диалоге
var dialogStepIdx: int = 0

var currentReplicsTimer: float = 0 # Сколько надо ждать до этой реплики
var currentReplics: Array = [] # Реплики в одной группе, в текущей части диалога
var currentVariants: Array = []

var dialogTimer: float = 0.0
var dialogGroupSent: bool = false # Флаг короче чтобы узнавать отправлена ли пачка реплик в dialogManager

# Состояние стейт машины для управления сценами в мейн лупе
var state: int = 0 # 0 - start
# Показывает, была ли проведена инициализация стейта
var stateProcessed: bool = false

# Используется для определения конкретных типов состояний
# Пример: во время типа состояний dialog, увеличивается непрозрачность виньетки
var gameType: String = ""
# Идентификатор состояния, используется если нужно сделать отдельную логику для обработки конкретного элемента, принадлежащего типу, а не всему типу
var gameStateId: String = ""

var dosie: Dosie = dosieGenerator.genDosie()

var timerStartValue: float = 180.0

var toDebugLabel: Array[String] = []

var timerValueSec: float = timerStartValue
var timerStarted: bool = false

var playersHand: Array = []
var deathsHand: Array = []

var deathsFakeHand: Array = []

var isCardsOpen: bool = false

var cardGameWin: bool = false
var cardGameFinished: bool = false

var lightRatio: float = 1.0

var exitClickedTimes: int = 0
var confirmStateText: String = "Текущая игра не сохранится, вы уверены, что хотите выйти?"

# Приватные методы

## Лоадер диалогов с валидацией
func loadAllDialogs() -> Dictionary:
	var result: Dictionary = {}
	
	var loadedData: Dictionary = loader.loadJson("res://data/dialogs.json")
	
	if not loadedData:
		push_error("data/dialogs.json не найден или записан некорректно")
		
		return {}
		
	for dataKey in loadedData.keys():
		var validDialog: Array = []
		
		var loadedDialog = loadedData.get(dataKey, [])
		
		if typeof(loadedDialog) != TYPE_ARRAY:
			push_error("Диалог с id %s записан некорректно" % [dataKey])
			
			continue
			
		if not len(loadedDialog):
			push_error("Диалог с id %s пуст или записан некорректно" % [dataKey])
			
			continue
		
		var idx: int = 0
		
		for message in loadedDialog:
			var validMessageType: bool = true
			
			if typeof(message) != TYPE_DICTIONARY:
				push_error("Сообщение с индексом %s записано некорректно" % [idx])
				
				validMessageType = false
			
			if validMessageType:
				validDialog.append(message)
				
			idx += 1
			
		if not len(validDialog):
			push_error("Диалог с id %s не содержит корректно записанных сообщений" % [dataKey])
			
		result.set(dataKey, validDialog)
	
	return result

## Лоадер геймстейтов с валидацией
func loadAllGameStates() -> Array:
	var result: Array = []
	
	var loadedData: Array = loader.loadJson("res://data/gamestates.json")
	
	if not loadedData:
		push_error("data/gamestates.json не найден или записан некорректно")
		
		return []
		
	var idx: int = 0
	
	for element in loadedData:
		var isElementValid: bool = true
		
		if typeof(element) == TYPE_DICTIONARY:
			var elementType = element.get("type", null)
			var elementId = element.get("id", null)
			
			if not elementType:
				push_error("Не задано поле type у элемента в data/gamestates.json с индексом %s" % [idx])
				
				isElementValid = false
			elif typeof(elementType) != TYPE_STRING:
				push_error("Некорректно задано поле type у элемента в data/gamestates.json с индексом %s" % [idx])
				
				isElementValid = false
				
			if not elementId:
				push_error("Не задано поле id у элемента в data/gamestates.json с индексом %s" % [idx])
				
				isElementValid = false
			elif typeof(elementId) != TYPE_STRING:
				push_error("Некорректно задано поле id у элемента в data/gamestates.json с индексом %s" % [idx])
				
				isElementValid = false
		else:
			push_error("Некорректно задан элемент с индексом %s в data/gamestates.json" % [idx])
			
			isElementValid = false
				
		if isElementValid:
			result.append(element)
				
		idx += 1
	
	return result

## Отрисовка дебаг стека
func renderDebug():
	debug.text = "\n".join(toDebugLabel)
	
	toDebugLabel = []

## След часть диалога
## Весь повтор одного и того же тут
func loadDialogStep() -> void:
	var step: Dictionary = currentDialog[dialogStepIdx]

	currentReplicsTimer = step.get("timer", 1.0)
	currentReplics = step.get("replics", [])

	currentVariants = step.get("variants", []).duplicate(true)

	if step.get("variants_generator", "") == "extend":
		currentVariants = generateExtendVariants()

	dialogTimer = 0.0
	dialogGroupSent = false

## Генерит 3 выбора для удвоения карт
## Первый выбор - рандомная из двух самых повтор. карт (таких нет = рандом)
## Второй выбор - рандомная из двух самых не повтор. карт, при этом не масти первой (таких нет = рандом)
## Третий выбор - фул рандом карта не масти двух первых
func generateExtendVariants() -> Array:
	var availableCards: Array = getPlayersHand().duplicate()

	var cardCounts: Dictionary = {}

	for virtue in availableCards:
		cardCounts[virtue] = cardCounts.get(virtue, 0) + 1

	var deckTypes: Array = cardCounts.keys()

	var variant1: String
	var variant2: String
	var variant3: String

	if len(deckTypes) >= 2:
		var topCards: Array = deckTypes.duplicate()

		topCards.sort_custom(func(a, b): return cardCounts[a] > cardCounts[b])

		variant1 = topCards.slice(0, 2).pick_random()
	else:
		var fallback: Array = allVirtues.duplicate()
		fallback.shuffle()
		variant1 = fallback[0]

	var remainingCards: Array = deckTypes.filter(func(card): return card != variant1)

	if len(remainingCards) >= 2:
		remainingCards.sort_custom(func(a, b): return cardCounts[a] < cardCounts[b])

		variant2 = remainingCards.slice(0, 2).pick_random()
	else:
		var fallback: Array = allVirtues.filter(
			func(card): return card != variant1
		)

		variant2 = fallback.pick_random()

	var randomCards: Array = allVirtues.filter(func(card): return card != variant1 and card != variant2)

	variant3 = randomCards.pick_random()

	return [
		{
			"text": variant1,
			"id": "extend:%s" % variant1
		},
		{
			"text": variant2,
			"id": "extend:%s" % variant2
		},
		{
			"text": variant3,
			"id": "extend:%s" % variant3
		}
	]
	
## Обработчик колбэка из dialogManager
func operateDialogBtnCallback(v: Dictionary) -> void:
	if v["id"] == "1:net":
		var targetId: int = getStateIndex("guide")
		
		if targetId == -1:
			push_error("Не найден state с Id: %s" % [targetId])
			
			return
			
		state = targetId
		stateProcessed = false
		
		dialogManager.clearDialog()
	elif v["id"].begins_with("extend:"):
		var cardType: String = v["id"].trim_prefix("extend:")

		var plCards: Array = getPlayersHand().duplicate()

		var extendCards: Array = plCards.filter(func(card): return card == cardType)

		plCards.append_array(extendCards)
		
		setPlayersHand(plCards, false, true)

## Ищет индекс по айдишке в геймстейтах
func getStateIndex(id: String) -> int:
	for i in range(len(gameStates)):
		if gameStates[i]["id"] == id:
			return i

	return -1

func resetTimePassedAfterNewGameState() -> void:
	timePassedAfterNewGameState = 0.0

func setGameType(newGameType: String) -> void:
	gameType = newGameType
	
func incrementTimePassedAfterNewGameState(delta: float) -> void:
	timePassedAfterNewGameState += delta
	
func setCardGameFinished() -> void:
	if getCardGameFinishedState():
		return

	cardGameFinished = true

	var targetId: String = "end-win" if getIsCardGamePlayerWin() else "end-lose"
	var targetState: int = getStateIndex(targetId)

	if targetState == -1:
		push_error("Не найден state с Id: %s" % [targetId])
		
		return

	state = targetState
	stateProcessed = false
	
	cardManager.setCardsVisability(false)
	cardsTable.setTableCardsVisability(false)
	
	var effectOpacityTween: Tween = createSmoothTween()
	
	effectOpacityTween.tween_method(func(nextValue: float): effect.set_instance_shader_parameter("opacity", nextValue), 1.0, 0.0, 2.0)

# Публичные методы

func getNewNoise() -> FastNoiseLite:
	var noise = FastNoiseLite.new()
	
	noise.seed = randi() % 10000
	
	return noise

## Заранее настроенный блюр (интерполяция кубическая)
func createSmoothTween(isParallel: bool = false) -> Tween:
	var tween: Tween = create_tween()
	
	tween.set_parallel(isParallel)
	
	tween.set_trans(Tween.TRANS_CUBIC)
	tween.set_ease(Tween.EASE_IN_OUT)
	
	return tween

## Выполняет функцию event через delaySeconds после вызова scheduleEvent
func scheduleEvent(event: Callable, delaySeconds: float) -> void:
	var timerTween: Tween = create_tween()
	
	timerTween.tween_interval(delaySeconds)
	timerTween.tween_callback(event)

func setGameStateId(newStateId: String) -> void:
	gameStateId = newStateId
	
func getGameStateId() -> String:
	return gameStateId

func setIsCardGamePlayerWin(newState: bool) -> void:
	cardGameWin = newState
	
	setCardGameFinished()

func getIsCardGamePlayerWin() -> bool:
	return cardGameWin

func getCardGameFinishedState() -> bool:
	return cardGameFinished

func getOppositiveTypes() -> Dictionary:
	return opossitiveTypes

func getAllSins() -> Array:
	return allSins

func getAllVirtues() -> Array:
	return allVirtues

func getFont() -> Font:
	return font

func getDosie() -> Dosie:
	return dosie

func getTimePassedAfterNewGameState() -> float:
	return timePassedAfterNewGameState

func getGameType() -> String:
	return gameType

func getCardsOpenState() -> bool:
	return isCardsOpen
	
func setCardsOpenState(newState: bool) -> void:
	isCardsOpen = newState
	
func getDeathsFakeHand() -> Array:
	return deathsFakeHand
	
func setDeathsFakeHand(newDeathsFakeHand: Array) -> void:
	deathsFakeHand = newDeathsFakeHand

func getDeathsHand() -> Array:
	return deathsHand
	
func setDeathsHand(newDeathsHand: Array) -> void:
	deathsHand = newDeathsHand

func getPlayersHand() -> Array:
	return playersHand

func setPlayersHand(newPlayersHand: Array, limits: bool = true, clear: bool = false) -> void:
	if clear:
		playersHand = newPlayersHand
		
		return
		
	var selectedCardTypes: Array = newPlayersHand.slice(0, 12) if limits else newPlayersHand

	var res: Array = allVirtues.duplicate()

	for el in selectedCardTypes:
		if el and el in allVirtues:
			res.append(el)

	playersHand = res

func setTimerStarted() -> void:
	timerStarted = true
	
func getTimerState() -> bool:
	return timerStarted
	
func getTimerStartValue() -> float:
	return timerStartValue

func setTimerValue(newValue: float):
	timerValueSec = newValue
	
func getTimerValue() -> float:
	return timerValueSec

func nextState() -> void:
	state += 1

func getState() -> int:
	return state

func playAnimationAction() -> void:
	boss.play("action")

## Init
func _ready() -> void:
	if not SettingsManager.auraEffectModes[SettingsManager.auraEffectCurrentIdx]:
		auraEffect.hide()
	if not SettingsManager.zernistostModes[SettingsManager.zernistostCurrentIdx]:
		zerno.hide()
		
	baseDarkColor = dark.color
	var anyDarkColorChannel: float = baseDarkColor.r
	
	var lightsValue: float = SettingsManager.lightsValue
	
	var deltaColorChannel: float = 0.2
	var colorChannel: float = lerp(max(0.0, anyDarkColorChannel - deltaColorChannel), min(1.0, anyDarkColorChannel + deltaColorChannel), lightsValue)
	
	dark.color = Color(colorChannel, colorChannel, colorChannel, 1.0)
	
	processor.init()
	
	allDialogs = loadAllDialogs()
	gameStates = loadAllGameStates()
	
	dosieManager.show()
	light.show()
	overlay.show()
	eyelidsBot.show()
	eyelidsTop.show()
	vinietka.show()
	
	baseExitButtonText = exitButton.text
	
	var tween: Tween = createSmoothTween(true)
	
	tween.tween_property(eyelidsTop, "position:y", -1080, 1.0)
	tween.tween_property(eyelidsBot, "position:y", 1080, 1.0)
	tween.tween_property(vinietka, "modulate:a", 0.15, 2.0)

func _process(delta: float) -> void:
	toDebugLabel.append("After State Upd: %s" % [str(getTimePassedAfterNewGameState()).substr(0, 4)])
	toDebugLabel.append("FPS: %s" % [round((1.0 / delta) * 10.0) / 10.0])
	toDebugLabel.append("Zoom: %s" % [str(camera.zoom.x).substr(0, 4)])
	toDebugLabel.append("Offset X: %s Y: %s" % [round(camera.offset.x * 10.0) / 10.0, round(camera.offset.y * 10.0) / 10.0])
	toDebugLabel.append("State: %s" % [getState()])
	toDebugLabel.append("Player's hand: %s" % [getPlayersHand()])
	toDebugLabel.append("Deaths's hand: %s" % [len(getDeathsHand())])
	toDebugLabel.append("Deaths's fakes: %s" % [len(getDeathsFakeHand())])
	toDebugLabel.append("Lights value: %s" % [SettingsManager.lightsValue])
	
	incrementTimePassedAfterNewGameState(delta)
	
	processStates(delta)
	renderDebug()
	
	processor.processExitButton(exitButton, exitClickedTimes, baseExitButtonText, confirmStateText)
	processor.processLightGroup(delta, lightGroup, lightEmissions, lightRatio)
	processor.processBoss(delta, boss)
	processor.processCamera(delta, camera)

## Стейт машина
func processStates(delta: float) -> void:
	if not state in range(len(gameStates)):
		push_error("state задан некорректно: %s (max state: %s)" % [state, len(gameStates) - 1])
		
		return
	
	setGameType(gameStates[state]["type"])
	setGameStateId(gameStates[state]["id"])
	
	if not stateProcessed: # false
		resetTimePassedAfterNewGameState()
		stateProcessed = true
		
		if getGameType() == "dialog":
			var tween: Tween = createSmoothTween()
			
			tween.tween_property(vinietka, "modulate:a", 0.6, 4.0)
			currentDialog = allDialogs[getGameStateId()]
			#replicaIdx = 0
			dialogStepIdx = 0
			loadDialogStep()
		elif getGameType() == "dosie":
			timerValueSec = getTimerStartValue()
		elif getGameType() == "game":
			cardsTable.setTableCardsVisability(true)
			
			var effectOpacityTween: Tween = createSmoothTween()
			
			effectOpacityTween.tween_method(func(nextValue: float): effect.set_instance_shader_parameter("opacity", nextValue), 0.0, 1.0, 3.0)
		elif getGameType() == "end":
			lightRatio = 0.7
	else: # true
		if getGameType() == "dialog":
			processDialog(delta)
			
			if dialogGroupSent and dialogStepIdx == len(currentDialog) - 1 and dialogManager.isFree() and getTimePassedAfterNewGameState() > 1.0:

				if getGameStateId() in ["end-win", "end-lose"]:
					state = getStateIndex("ending")
				else:
					nextState()

				stateProcessed = false
				
				var tween: Tween = createSmoothTween()
			
				tween.tween_property(vinietka, "modulate:a", 0.25, 5.0)
		elif getGameType() == "dosie":
			if getTimerValue() <= 0.0:
				timerStarted = false
				nextState()
				stateProcessed = false
				dosieManager._on_ready_pressed()
		elif getGameType() == "game":
			# Для gameType == "game" действия для конца этапа находятся в finishCardGame из за того, что над state происходи операция присвоения, вместо инкремента (nextState())
			pass
		elif getGameType() == "end":
			if getTimePassedAfterNewGameState() > 2.0:
				get_tree().change_scene_to_file("res://scenes/menu/menu.tscn")

## Отправить на обработку в dialogManager
func _pasteReplics(replics: Array, variants: Array) -> void:
	dialogManager.setReplics(replics)
	dialogManager.setVariants(variants)

	dialogTimer = 0.0
	dialogGroupSent = true

## Обработка диалога
func processDialog(delta: float) -> void:
	if not dialogManager.isFree():
		return

	if not dialogGroupSent:
		dialogTimer += delta

		if dialogTimer >= currentReplicsTimer:
			_pasteReplics(currentReplics.map(str), currentVariants)

		return

	if dialogStepIdx + 1 < len(currentDialog):

		dialogStepIdx += 1
		loadDialogStep()

func _on_exit_pressed() -> void:
	exitClickedTimes += 1
	
	scheduleEvent(func(): exitClickedTimes -= 1, 5.0)
	
	if exitClickedTimes >= 2:
		get_tree().change_scene_to_file("res://scenes/menu/menu.tscn")
