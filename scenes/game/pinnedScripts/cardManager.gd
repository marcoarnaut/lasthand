class_name CardManager
extends CanvasLayer

var remel: RefCounted = preload("res://scripts/utils/remel.gd").new()

@onready var main: Brain = get_parent()

@onready var blurManager: BlurManager = main.get_node("blurManager")

# ui 

@onready var field: VBoxContainer = $field
@onready var deathsRowComponent: HBoxContainer = field.get_node("deathsRow")
@onready var playersRowComponent: HBoxContainer = field.get_node("playersRow")
@onready var playersHand: HBoxContainer = $playersHand
@onready var rules: RichTextLabel = $rules

# Элементы стола

@onready var table: Node2D = main.get_node("cardsTable")
@onready var balanceTable: Polygon2D = table.get_node("balance2")

@onready var cardDefault: Button = main.get_node("def").get_node("card").duplicate()
@onready var highlightBlockDefault: Button = main.get_node("def").get_node("highlightBlock").duplicate()

# Иконки для типов карт

var cardTypeIskrennost: CompressedTexture2D = preload("res://assets/icons/cardTypes/iskrennost.png")
var cardTypeUserdie: CompressedTexture2D = preload("res://assets/icons/cardTypes/userdie.png")
var cardTypeSmirenie: CompressedTexture2D = preload("res://assets/icons/cardTypes/smirenie.png")
var cardTypeTerpenie: CompressedTexture2D = preload("res://assets/icons/cardTypes/terpenie.png")
var cardTypeUmerennost: CompressedTexture2D = preload("res://assets/icons/cardTypes/umerennost.png")
var cardTypeDobrojelatelnost: CompressedTexture2D = preload("res://assets/icons/cardTypes/dobrojelat.png")
var cardTypeShedrost: CompressedTexture2D = preload("res://assets/icons/cardTypes/shedrost.png")

var cardTypeGnev: CompressedTexture2D = preload("res://assets/icons/cardTypes/gnev.png")
var cardTypeChrevougodie: CompressedTexture2D = preload("res://assets/icons/cardTypes/chrevougodie.png")
var cardTypeAlchnost: CompressedTexture2D = preload("res://assets/icons/cardTypes/alchnost.png")
var cardTypeGordinya: CompressedTexture2D = preload("res://assets/icons/cardTypes/gordinya.png")
var cardTypeLoj: CompressedTexture2D = preload("res://assets/icons/cardTypes/loj.png")
var cardTypeZavist: CompressedTexture2D = preload("res://assets/icons/cardTypes/zavist.png")
var cardTypeLen: CompressedTexture2D = preload("res://assets/icons/cardTypes/len.png")

var cardTypeIconMap: Dictionary = {
	"Смирение": cardTypeSmirenie,
	"Щедрость": cardTypeShedrost,
	"Доброжелательность": cardTypeDobrojelatelnost,
	"Терпение": cardTypeTerpenie,
	"Искренность": cardTypeIskrennost,
	"Умеренность": cardTypeUmerennost,
	"Усердие": cardTypeUserdie,
	"Гордыня": cardTypeGordinya,
	"Алчность": cardTypeAlchnost,
	"Зависть": cardTypeZavist,
	"Гнев": cardTypeGnev,
	"Ложь": cardTypeLoj,
	"Чревоугодие": cardTypeChrevougodie,
	"Лень": cardTypeLen
}

# Флаг для первого рендера playersHand
var firstCardsLoaded: bool = false

var fieldBasePos: Vector2

var lastClickedStack: Array = []

var cardDisplay: Dictionary = {}

var deathsRow: Array = []
var playersRow: Array = []

var slotsPerRow: int = 7

var deathsStepCompleted: bool = false

var timerAfterAttack: float = 0.0

# >= 0 к концу игры - победа игрока
var balance: float = 0.0

@onready var deathsHand: Array = main.getDeathsHand() # массив просто из типов
@onready var deathsFakeHand: Array = main.getDeathsFakeHand()

var currentDeathsRowFakes: Array = []

# Задержка перед ходот Смерти
var randThinkTime: float = randi_range(1, 4)

var allRules: Array = [
	"Одинаковые добродетели не должны стоять вместе",
	"Между картами $ и $ должно находиться минимум $-х слотов", # [рандом карта добродетель, рандом карта добродетель, рандом число в [2;4]
	"Карта $ не должна находиться на поле напротив греха $", # [рандом карта добродетель, рандом карта грех]
	"Карта $ не должна находиться на поле, где больше $ грехов", # [рандом карта добродетель, рандом число в [2;4]]
	"На поле должно быть минимум $ карты-добродетеля", # [рандом число в [2;4]]
]

var currentRules: Array = []
var violatedRulesArrayIndexes: Array = []

var newRuleChance: float = 0.3
var ifNewRuleNotProccedMultiplier: float = 1.497

# 0.3 * x^3 = 1.0
# x^3 = 3.35
# x = 3.35^(1/3)
# x = 1.497

func renderRuleText(arrayIndex: int, ruleText: String) -> String:
	if arrayIndex in violatedRulesArrayIndexes:
		ruleText = "[color=#a80006]%s[/color]" % [ruleText]
	
	return ruleText

func calculateViolatedRules() -> void:
	violatedRulesArrayIndexes = []
	
	var arrayIdx: int = 0
	
	for rule in currentRules:
		var ruleIdx: int = rule["idx"]
		var ruleData: Array = rule["data"]
		
		var ruleViolated: bool = false
		
		if ruleIdx == 0:
			var lastCardType: String = ""

			for cardDobr in playersRow:
				if cardDobr is Dictionary:
					var currentCardType: String = cardDobr.get("type", "")

					if lastCardType == currentCardType:
						ruleViolated = true
						break

					lastCardType = currentCardType
				else:
					lastCardType = ""
		elif ruleIdx == 1:
			"Между картами $ и $ должно находиться минимум $-х слотов" # [рандом карта добродетель, рандом карта добродетель, рандом число в [2;4]
			
			var virtue1: String = ruleData[0]
			var virtue2: String = ruleData[1]
			
			var randomSlotCount: int = ruleData[2]
			
			var firstVirtueIdxs: Array = []
			var secondVirtueIdxs: Array = []
			
			for cardDobr in playersRow:
				if cardDobr:
					var cardDobrType: String = cardDobr.get("type", "")
					var cardDobrIdx: int = cardDobr.get("idx", -1)
					
					if cardDobrIdx < 0:
						continue
					
					if cardDobrType == virtue1:
						firstVirtueIdxs.append(cardDobrIdx)
					elif cardDobrType == virtue2:
						secondVirtueIdxs.append(cardDobrIdx)
			
			for firstVirtueIdx in firstVirtueIdxs:
				for secondVirtueIdx in secondVirtueIdxs:
					var distanceMejnu: int = abs(firstVirtueIdx - secondVirtueIdx)
					
					if distanceMejnu <= randomSlotCount:
						ruleViolated = true
						
						break
		elif ruleIdx == 2:
			"Карта $ не должна находиться на поле напротив греха $" # [рандом карта добродетель, рандом карта грех]
			
			var virtueType: String = ruleData[0]
			var sinType: String = ruleData[1]
			
			var cardDobrIdxs: Array = []
			var cardSinIdxs: Array = []
			
			for cardDobr in playersRow:
				if cardDobr:
					var cardDobrType: String = cardDobr.get("type", "")
					var cardDobrIdx: int = cardDobr.get("idx", -1)
					
					if cardDobrIdx < 0:
						continue
					
					if cardDobrType == virtueType:
						cardDobrIdxs.append(cardDobrIdx)
			
			for cardSin in deathsRow:
				if cardSin:
					var cardSinType: String = cardSin.get("type", "")
					var cardSinIdx: int = cardSin.get("idx", -1)
					
					if cardSinIdx < 0:
						continue
					
					if cardSinType == sinType:
						cardSinIdxs.append(cardSinIdx)
						
			for cardDobrsIdx in cardDobrIdxs:
				if ruleViolated:
					break
					
				for cardSinIdx in cardSinIdxs:
					if cardDobrsIdx == cardSinIdx:
						ruleViolated = true
						
						break
		elif ruleIdx == 3:
			"Карта $ не должна находиться на поле, где больше $ грехов" # [рандом карта добродетель, рандом число в [2;4]]
			
			var virtue: String = ruleData[0]
			var maxSinCount: int = ruleData[1]
			
			var cardSinCount: int = 0
			
			for cardSin in deathsRow:
				if cardSin:
					cardSinCount += 1
			
			var isVirtueInPlayersRow: bool = false
			
			for cardVirtue in playersRow:
				if cardVirtue:
					var cardVirtueType: String = cardVirtue.get("type", "")
					
					if cardVirtueType == virtue:
						isVirtueInPlayersRow = true
						
						break
			
			if cardSinCount > maxSinCount and isVirtueInPlayersRow:
				ruleViolated = true
		elif ruleIdx == 4:
			"На поле должно быть минимум $ карты-добродетеля" # [рандом число в [2;4]]
			
			var minVirtuesCount: int = ruleData[0]
			
			var virtuesCount: int = 0
			
			for cardVirtue in playersRow:
				if cardVirtue:
					virtuesCount += 1
					
			if virtuesCount < minVirtuesCount:
				ruleViolated = true
		
		if ruleViolated:
			violatedRulesArrayIndexes.append(arrayIdx)
			
		arrayIdx += 1

func updRulesLabel() -> void:
	calculateViolatedRules()
	
	var resultText: String = ""
	
	var idx: int = 0
	
	for ruleText in currentRules.map(func(rule): return rule["text"]):
		var renderedRuleText: String = renderRuleText(idx, ruleText)
		
		resultText += renderedRuleText
		
		if idx < len(currentRules) - 1:
			resultText += "\n"
		
		idx += 1
	
	if len(violatedRulesArrayIndexes):
		resultText += "\n\nЗа нарушение хотябы одного правила на момент хода, карты нарушителя слабеют в 2 раза"
	
	rules.text = resultText
	
var usedRules: Dictionary = {}

func genAnyRule() -> Dictionary:
	var randIdx: int = randi_range(0, len(allRules) - 1)
	
	var randomizedRule: String = allRules[randIdx]
	var rulesTextSplitted: Array = randomizedRule.split("$")
	
	var rulesData: Array = []
	
	var errDict: Dictionary = {
		"text": "",
		"data": [],
		"idx": -1
	}
	
	if randIdx == 0:
		if usedRules.get(randIdx, []):
			return errDict
			
		usedRules[randIdx] = usedRules.get(randIdx, []) + [0]
	elif randIdx == 1:
		var allVirtues: Array = main.getAllVirtues().duplicate()
		
		var availableVirtues = remel.removeElements(allVirtues, usedRules.get(randIdx, []))
		
		if not availableVirtues:
			return errDict
		
		var virtue1: String = availableVirtues.pick_random()
		var virtue2: String = remel.removeElements(allVirtues, [virtue1]).pick_random()
		
		usedRules[randIdx] = usedRules.get(randIdx, []) + [virtue1]
		
		var slotsCount: int = randi_range(2, 4)
		
		rulesData.append_array([virtue1, virtue2, slotsCount])
	elif randIdx == 2:
		var allVirtues: Array = main.getAllVirtues().duplicate()
		
		var availableVirtues = remel.removeElements(allVirtues, usedRules.get(randIdx, []))
		
		if not availableVirtues:
			return errDict
		
		var randVirtue: String = availableVirtues.pick_random()
		var randSin: String = main.getAllSins().pick_random()
		
		usedRules[randIdx] = usedRules.get(randIdx, []) + [randVirtue]
		
		rulesData.append_array([randVirtue, randSin])
	elif randIdx == 3:
		var allVirtues: Array = main.getAllVirtues().duplicate()
		
		var availableVirtues = remel.removeElements(allVirtues, usedRules.get(randIdx, []))
		
		if not availableVirtues:
			return errDict
		
		var randVirtue: String = availableVirtues.pick_random()
		
		var randomSinsCount: int = randi_range(2, 4)
		
		usedRules[randIdx] = usedRules.get(randIdx, []) + [randVirtue]
		
		rulesData.append_array([randVirtue, randomSinsCount])
	elif randIdx == 4:
		if usedRules.get(randIdx, []):
			return errDict
			
		var randVirtuesCount: int = randi_range(2, 4)
		
		rulesData.append_array([randVirtuesCount])
		
		usedRules[randIdx] = usedRules.get(randIdx, []) + [randVirtuesCount]
		
	var resultRuleText: String = ""
	var argIdx: int = 0
	
	for splittedPart in rulesTextSplitted:
		resultRuleText += splittedPart
		
		if argIdx < len(rulesTextSplitted) - 1:
			resultRuleText += str(rulesData[argIdx])
		
		argIdx += 1
		
	return {
		"text": resultRuleText,
		"data": rulesData,
		"idx": randIdx
	}

## Вернет даные типы, расположенные по середине в колоде
func pushDeathsCards(cards: Array) -> Array:
	if len(cards) > slotsPerRow:
		return []
		
	var row: Array = []

	var leftPadd: int = floor((slotsPerRow - len(cards)) / 2.0)

	for i in range(slotsPerRow):
		row.append("")

	for idx in range(len(cards)):
		row[leftPadd + idx] = cards[idx]
		
	return row

func processDeathsAttack(delta: float) -> void:
	if not deathsStepCompleted:
		timerAfterAttack += delta
		
		if timerAfterAttack < randThinkTime:
			return
		
		deathsStepCompleted = true
		
		timerAfterAttack = 0.0
		
		deathsHand.shuffle()
		
		var pool: Array = [] # Пул карт из колоды которыми Смерть пойдет
		var rest: Array = [] # Остальные карты в колоде
		
		var elInPool: int = randi_range(1, 5)
		
		for deathsCard in deathsHand:
			if len(pool) != elInPool:
				pool.append(deathsCard)
			else:
				rest.append(deathsCard)
		
		deathsHand = rest # Логично что оставшаяся колода = колода - то, что Смерть выкинет на поле
		
		var row: Array = pushDeathsCards(pool) # Карты, расположенные по центу на поле
		
		deathsRow = []
		
		var idx: int = 0
		
		for type in row:
			if type:
				deathsRow.append({
					"where": "deathrow",
					"type": type,
					"value": 1,
					"idx": idx
				})
			else:
				deathsRow.append("")
			
			idx += 1
		
		# Фейковые карты (которые гарантированно можно доказать) которые будут на столе
		var deathsUsedFakeCards: Array = []
		
		for deathsFakeCardType in deathsFakeHand:
			if deathsFakeCardType not in deathsHand: # deathsHand: Array[String] - короч массив типов
				for deathsCard in deathsRow:
					if deathsCard and deathsFakeCardType == deathsCard["type"] and deathsCard["idx"] not in currentDeathsRowFakes:
						currentDeathsRowFakes.append(deathsCard["idx"])
						deathsUsedFakeCards.append(deathsCard["type"])
						
						break
		
		# Из всех доступных фейковых карт Смерти вычитаем те, что Смерть юзнула этим ходом
		deathsFakeHand = remel.removeElements(deathsFakeHand, deathsUsedFakeCards)
						
		renderAll()

## Считает баланс после хода чистит поле
func calculateField() -> void:
	currentDeathsRowFakes = []
	
	for deathsCard in deathsRow:
		if deathsCard:
			var deathsCardIdx: int = deathsCard["idx"]
			var deathsCardType: String = deathsCard["type"]
			
			var playersCard = playersRow[deathsCardIdx] # Dictionary | String
			# Тк пустая карта - "", не пустая {...}
			
			var deathsCardValue: float = 1.0
			var playersCardValue: float = 0.0
			
			if playersCard:
				var playersCardType: String = playersCard["type"]
				
				playersCardValue = 0.5
				
				if playersCardType == main.getOppositiveTypes().get(deathsCardType, ""):
					playersCardValue *= 2
					
				if len(violatedRulesArrayIndexes):
					playersCardValue *= 0.5
			
			deathsRow[deathsCardIdx] = ""
			playersRow[deathsCardIdx] = ""
			
			balance += playersCardValue - deathsCardValue
	
	for playersCard in playersRow:
		if playersCard:
			var playersCardIdx: int = playersCard["idx"]
			var playersCardValue: float = 1.0
			
			if len(violatedRulesArrayIndexes):
				playersCardValue *= 0.5
			
			balance += playersCardValue
			
			playersRow[playersCardIdx] = ""
			
	renderAll()

func addLastClicked(data: Dictionary) -> void:
	lastClickedStack.append(data)
	lastClickedStack = lastClickedStack.slice(-2)

## Отрендерить строку на ноде
func renderRow(row: Array, component: BoxContainer, where: String, cardDef: Button, hbDef: Button) -> void:
	var prerenderRow: Array = row.duplicate_deep()
	
	while len(prerenderRow) < slotsPerRow:
		prerenderRow.append("")
	
	for child in component.get_children():
		child.queue_free()
	
	var idx: int = 0
	
	for el in prerenderRow:
		if el:
			var card = createCard(where, el["type"], el["value"], idx, cardDef)
			
			if card:
				component.add_child(card)
		else:
			var hb = hbDef.duplicate()
			
			var data: Dictionary = {
				"where": where,
				"type": "empty",
				"value": 0,
				"idx": idx
			}
			
			hb.pressed.connect(_callbackHb.bind(data))
			hb.show()
			
			component.add_child(hb)
			
		idx += 1

## Создает ноду карты по данным
func createCard(where: String, cardType: String, cardValue: int, cardIdx: int, cardDef) -> Button:
	var card = cardDef.duplicate()

	if cardValue <= 0:
		return null
		
	var cardBgNode: TextureRect = card.get_node("card")
	var cardIconNode: TextureRect = cardBgNode.get_node("icon")
	
	if cardTypeIconMap.has(cardType):
		cardIconNode.texture = cardTypeIconMap[cardType]

	cardBgNode.get_node("name").text = cardType
	cardIconNode.get_node("count").text = "+%s" % [cardValue]

	card.show()

	var data: Dictionary = {
		"where": where,
		"type": cardType,
		"value": cardValue,
		"idx": cardIdx
	}

	card.pressed.connect(_callbackCard.bind(data))

	return card

## Рендерит все поле, колоду игрока и правила
func renderAll() -> void:
	for child in playersHand.get_children():
		child.queue_free()
		
	for cardType in cardDisplay.keys():
		var card = createCard("playerhand", cardType, cardDisplay[cardType], -1, cardDefault)
		
		if card:
			card.name = "card_%s" % cardType
			
			card.modulate = Color(0.6, 0.6, 0.6, 1.0)
			
			if len(lastClickedStack) > 0:
				var lastClickedCard: Dictionary = lastClickedStack[-1]
			
				if lastClickedCard and lastClickedCard["where"] == "playerhand":
					var lastClickedCardType: String = lastClickedCard["type"]
					
					if lastClickedCardType and lastClickedCardType == cardType:
						card.modulate = Color(1.0, 1.0, 1.0, 1.0)
			
			playersHand.add_child(card)
			
	updRulesLabel()
		
	renderRow(deathsRow, deathsRowComponent, "deathrow", cardDefault, highlightBlockDefault)
	renderRow(playersRow, playersRowComponent, "playerrow", cardDefault, highlightBlockDefault)
	
	table.stepCompleted(deathsRow, playersRow)

func _ready() -> void:
	field.modulate.a = 0.0
	playersHand.modulate.a = 0.0
	rules.modulate.a = 0.0
	
	fieldBasePos = field.position
	
	self.hide()
	
	for i in range(slotsPerRow):
		playersRow.append("")
		deathsRow.append("")
		
	renderAll()

## Функция которую будет юзать скрипт стола для запроса данных для рендера на поля на столе
func requestUpd() -> void:
	table.stepCompleted(deathsRow, playersRow)

var cardsEnded: bool = false
var timeAfterCardsEnded: float = 0.0

var blurAlreadyDisabledByCardManager: bool = false

var cardsVisabilityTween: Tween

func setCardsVisability(state: bool) -> void:
	if cardsVisabilityTween and cardsVisabilityTween.is_running(): cardsVisabilityTween.kill()
	
	cardsVisabilityTween = main.createSmoothTween(true)
	
	if state:
		self.show()
		
		cardsVisabilityTween.tween_property(rules, "modulate:a", 1.0, 0.5)
		cardsVisabilityTween.tween_property(playersHand, "modulate:a", 1.0, 0.5)
		cardsVisabilityTween.tween_property(field, "modulate:a", 1.0, 0.5)
	else:
		cardsVisabilityTween.tween_property(rules, "modulate:a", 0.0, 0.5)
		cardsVisabilityTween.tween_property(playersHand, "modulate:a", 0.0, 0.5)
		cardsVisabilityTween.tween_property(field, "modulate:a", 0.0, 0.5)
		
		cardsVisabilityTween.chain().tween_callback(func(): self.hide())
		
func _process(delta: float) -> void:
	main.toDebugLabel.append("Fakes: %s" % [currentDeathsRowFakes])
	main.toDebugLabel.append("Balance: %s" % [balance])
	
	processDeathsAttack(delta)
	
	if main.getGameType() != "game" or not main.getCardsOpenState():
		if not blurAlreadyDisabledByCardManager:
			blurAlreadyDisabledByCardManager = true
			blurManager.disableBlur()
			
		return
		
	# Все что ниже, при закрытом карточном интерфейсе обрабатываться не будет
	
	processField(delta)
	
	if not blurManager.isBlurEnabled():
		blurAlreadyDisabledByCardManager = false
		blurManager.enableBlur(1.0)
	
	if not firstCardsLoaded:
		firstCardsLoaded = true
		
		for uniqCard in main.getPlayersHand():
			var cardCount = cardDisplay.get_or_add(uniqCard, 0)
			cardDisplay.set(uniqCard, cardCount + 1)
			
		renderAll()
	
	if cardsEnded:
		timeAfterCardsEnded += delta
	
	var playersHandCardsCount: int = 0
	
	if balance < -5:
		balanceTable.balanceState = -2
	elif balance < 0:
		balanceTable.balanceState = -1
	elif balance == 0:
		balanceTable.balanceState = 0
	elif balance < 6:
		balanceTable.balanceState = 1
	else:
		balanceTable.balanceState = 2
	
	for cardType in cardDisplay.keys():
		playersHandCardsCount += cardDisplay[cardType]
		
	if max(playersHandCardsCount, len(deathsHand)) == 0 and not deathsStepCompleted and main.getGameType() == "game" and main.getTimePassedAfterNewGameState() > 10.0 and not main.getCardGameFinishedState() and not cardsEnded:
		calculateField()
		
		cardsEnded = true
		
	if timeAfterCardsEnded > 3.0:
		main.setIsCardGamePlayerWin(balance >= 0.0)
	
	processStack()

# noises

@onready var noiseFieldOffsetX = main.getNewNoise()
@onready var noiseFieldOffsetY = main.getNewNoise()

var offsetCounter: float = 0.0

func processField(delta: float) -> void:
	var speedOffset: float = 12
		
	offsetCounter += delta * speedOffset
	
	var maxAbsOffsetX: float = 80 * 0.5
	var maxAbsOffsetY: float = 60 * 0.5
	
	var offsetX = noiseFieldOffsetX.get_noise_1d(offsetCounter) * maxAbsOffsetX
	var offsetY = noiseFieldOffsetY.get_noise_1d(offsetCounter) * maxAbsOffsetY
	
	field.position = fieldBasePos + Vector2(offsetX, offsetY)

## Обработка последовательности кликов
func processStack() -> void:
	if not deathsStepCompleted: return
	
	if len(lastClickedStack) == 2:
		# Если клик из колоды игрока, а потом клик на строку игрока на поле - обработать возможное перемещение карты с колоды на поле
		if lastClickedStack[-2]["where"] == "playerhand" and lastClickedStack[-1]["where"] == "playerrow":
			# card vars
			var card: Dictionary = lastClickedStack[-2]
			var cardType: String = card["type"]
			
			# slot vars
			var slot: Dictionary = lastClickedStack[-1]
			var slotType: String = slot["type"]
			var slotIdx: int = slot["idx"]
			
			#rest logika
			if slotType != "empty":
				lastClickedStack = []
				
				return
			
			cardDisplay[cardType] -= 1 # Ниже 0 не упадет - карты с 0 не рендерятся

			playersRow[slotIdx] = {
				"where": "playerrow",
				"type": cardType,
				"value": 1,
				"idx": slotIdx
			}
			
			lastClickedStack = []
			
			renderAll()
		# Если клик был по кнопке "Оспорить" потом на строку Смерти на поле - обработка возможного оспаривания карты Смерти
		elif lastClickedStack[-2]["where"] == "contest" and lastClickedStack[-1]["where"] == "deathrow":
			#print("Оспорить карту %s" % [lastClickedStack[-1]])
			var selectedDeathsCard: Dictionary = lastClickedStack[-1] # Выбранная игроком карта смерти которую он хочет оспорить
			
			if not selectedDeathsCard:
				lastClickedStack = []
				
				return
				
			var selectedDeathsCardIdx = selectedDeathsCard["idx"]
			
			if selectedDeathsCardIdx in currentDeathsRowFakes: # Если выбраная карта Смерти реально фейк - удаляем с поля
				deathsRow[selectedDeathsCardIdx] = ""
			else:
				# Если игрок ошибся - удаляем карту с его строки на поле, если там ничего нету, то с колоды
				var availableCardsInPlayersRow: Array = []
				
				for playersRowCard in playersRow:
					if playersRowCard:
						availableCardsInPlayersRow.append(playersRowCard)
				
				if len(availableCardsInPlayersRow) == 0:
					for cardType in cardDisplay.keys():
						if cardDisplay[cardType] > 0:
							cardDisplay[cardType] -= 1
							break
				else:
					availableCardsInPlayersRow.shuffle()
					
					var target: Dictionary = availableCardsInPlayersRow[0]
					
					var targetIdx: int = target["idx"]
					
					playersRow[targetIdx] = ""
			
			lastClickedStack = []
			
			renderAll()
	if len(lastClickedStack) == 1:
		# Обработка клика по своей карте на поле (типо вернуть можно ее к себе в колоду)
		if lastClickedStack[0]["where"] == "playerrow":
			var slot: Dictionary = lastClickedStack[0]
			var slotType: String = slot["type"]
			var slotIdx: int = slot["idx"]

			if slotType == "empty":
				lastClickedStack = []
				return

			cardDisplay[slotType] += 1

			playersRow[slotIdx] = ""

			lastClickedStack = []

			renderAll()
			
func _callbackHb(data: Dictionary):
	addLastClicked(data)

func _callbackCard(data: Dictionary):
	addLastClicked(data)
	
	renderAll()

func _on_click_area_pressed() -> void:
	lastClickedStack = []
	
	setCardsVisability(false)
	
	main.setCardsOpenState(false)
	
func newRuleDoesntProcced() -> void:
	newRuleChance = min(1.0, newRuleChance * ifNewRuleNotProccedMultiplier)

func addNewRule() -> void:
	var newRule: Dictionary = genAnyRule()
	
	if newRule.get("idx", -1) < 0:
		newRuleDoesntProcced()
		
		return
		
	newRuleChance = 0.1
	
	main.playAnimationAction()
	
	currentRules.append(newRule)
	updRulesLabel()
	
func anyCardOnField() -> bool:
	for deathCard in deathsRow:
		if deathCard:
			return true
	
	for playerCard in playersRow:
		if playerCard:
			return true
			
	return false
			
func _on_next_pressed() -> void:
	if deathsStepCompleted and anyCardOnField():
		calculateField()
		
		if randf() < newRuleChance:
			main.scheduleEvent(addNewRule, randf_range(0.5, 4.5))
			
		randThinkTime = randi_range(1, 4)
		deathsStepCompleted = false

func _on_contest_pressed() -> void:
	addLastClicked({
		"where": "contest",
		"type": "empty",
		"value": 0,
		"idx": -1
	})
	
var scaleTween: Tween

func _on_field_mouse_entered() -> void:
	if scaleTween and scaleTween.is_running(): scaleTween.kill()
	
	scaleTween = main.createSmoothTween()
	
	scaleTween.tween_property(field, "scale", Vector2(1.08, 1.08), 0.6)

func _on_field_mouse_exited() -> void:
	if scaleTween and scaleTween.is_running(): scaleTween.kill()
	
	scaleTween = main.createSmoothTween()
	
	scaleTween.tween_property(field, "scale", Vector2(1.0, 1.0), 0.6)
