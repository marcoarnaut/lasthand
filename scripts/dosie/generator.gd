extends RefCounted

var dosieClass: RefCounted = preload("res://scripts/dosie/dep/dosie.gd")
var dateHandler: RefCounted = preload("res://scripts/dosie/dep/date.gd").new()
var placeholders: RefCounted = preload("res://scripts/dosie/dep/placeholders.gd").new()

var loader: Variant = preload("res://scripts/utils/load.gd").new()

var sins: Variant = loader.loadJson("res://data/sins.json")
var virtues: Variant = loader.loadJson("res://data/virtues.json")
var neutrals: Variant = loader.loadJson("res://data/neutrals.json")

func genBio(sex: String) -> Array:
	var text: Array = []

	var maxElementsCount: int = randi_range(36, 55)
	var neutralsRatio: float = randi_range(30, 40) / 100.0

	var neutralsCount: int = int(maxElementsCount * neutralsRatio)
	var altCount: int = int((maxElementsCount - neutralsCount) / 2.0)
	
	# Каким кол-вом каких предложений еще надо заполнить текст
	var needed = {
		"sin": altCount,
		"virtue": altCount,
		"neutral": neutralsCount
	}
	
	# Все шаблоны всех групп их типов
	var sentenceGroups = {
		"sin": sins,
		"virtue": virtues,
		"neutral": neutrals
	}

	var generatedIds: Array = []
	var availableConditions: Array = []
	var generatedTraits: Array = []
	var generatedTags: Array = []

	while needed["sin"] > 0 or needed["virtue"] > 0 or needed["neutral"] > 0:
		# Доступные предложения (исходя из пола и условий (requires ^ provides)
		var availableGroups: Dictionary = {}

		for groupName in sentenceGroups:
			var sentencesDict: Dictionary = sentenceGroups[groupName]

			if needed[groupName] <= 0:
				continue

			availableGroups[groupName] = sentenceGenerator(sentencesDict, sex, availableConditions, generatedIds)

		var filteredGroups: Dictionary = {}

		for groupName in availableGroups:
			if len(availableGroups[groupName]) > 0:
				filteredGroups[groupName] = availableGroups[groupName]

		availableGroups = filteredGroups

		if len(availableGroups) == 0:
			break

		var groupNames: Array = availableGroups.keys()
		var groupWeights: Array = []

		for groupName in groupNames:
			groupWeights.append(needed[groupName])
		
		# Выбранная группа исходя из надобности в квоте (needed)
		var groupName: String = _weightedChoice(groupNames, groupWeights)
		var availableSentences: Array = availableGroups[groupName]

		var sentenceWeights: Array = []

		for sentenceData in availableSentences:
			var sentence: Dictionary = sentenceData[1]
			sentenceWeights.append(getSentenceWeight(sentence, generatedTraits, generatedTags))

		var selectedIndex: int = _weightedChoiceIndex(sentenceWeights)

		var selectedTheme: String = availableSentences[selectedIndex][0]
		var selectedSentence: Dictionary = availableSentences[selectedIndex][1]

		if not generatedIds.has(selectedSentence["id"]):
			generatedIds.append(selectedSentence["id"])
		
		# Добавляем уже сделанные условия (типо если предложение provides key, то предложение с requires key может appendнуться только когда key в availableConditions)
		for condition in selectedSentence.get("provides", []):
			if not availableConditions.has(condition):
				availableConditions.append(condition)
		
		# Черты характера человека, о котором говорится в предложении
		for traitName in selectedSentence.get("traits", []):
			if not generatedTraits.has(traitName):
				generatedTraits.append(traitName)
		
		# О чем предложение
		for tagName in selectedSentence.get("tags", []):
			if not generatedTags.has(tagName):
				generatedTags.append(tagName)

		var sentenceText: String = selectedSentence["text"]

		if groupName == "sin" or groupName == "virtue":
			text.append("@%s@ %s" % [selectedTheme, sentenceText])
		else:
			text.append(sentenceText)

		needed[groupName] -= 1

	return [text, altCount]

## Возвращает список предложений, подходящих под условия (пол, requires ^ provides)
func sentenceGenerator(sentencesDict: Dictionary, sex: String, availableConditions: Array, generatedIds: Array) -> Array:
	var availableSentences: Array = []

	for theme in sentencesDict:
		var sexDict = sentencesDict[theme]

		if not sexDict.has(sex):
			continue

		for sentence in sexDict[sex]:
			if generatedIds.has(sentence["id"]):
				continue

			var requires: Array = sentence.get("requires", [])
			var conditionsAvailable: bool = true

			for requirement in requires:
				if not availableConditions.has(requirement):
					conditionsAvailable = false
					break

			if not conditionsAvailable:
				continue

			availableSentences.append([theme, sentence])

	return availableSentences

func getSentenceWeight(sentence: Dictionary, generatedTraits: Array, generatedTags: Array) -> float:
	var weight: float = sentence.get("weight", 1.0)

	var traits: Array = sentence.get("traits", [])
	var matchingTraits: int = 0

	for traitName in traits:
		if generatedTraits.has(traitName):
			matchingTraits += 1

	weight *= 1.0 + min(matchingTraits * 0.25, 1.0)

	var tags: Array = sentence.get("tags", [])
	var repeatedTags: bool = false

	for tagName in tags:
		if generatedTags.has(tagName):
			repeatedTags = true
			break

	if repeatedTags:
		weight *= 0.5

	return max(weight, 0.01)

func _weightedChoiceIndex(weights: Array) -> int:
	var totalWeight: float = 0.0

	for weight in weights:
		totalWeight += weight

	var randomWeight: float = randf_range(0.0, totalWeight)

	for i in range(len(weights)):
		randomWeight -= weights[i]

		if randomWeight <= 0:
			return i

	return len(weights) - 1

func _weightedChoice(items: Array, weights: Array) -> Variant:
	var selectedIndex: int = _weightedChoiceIndex(weights)
	
	return items[selectedIndex]

func genDosie() -> Dosie:
	var city: String = placeholders.parse("%randomCity%")
	var interval: String = dateHandler.genDateInterval(randi_range(25, 60), 2027 - 61, 2027)
	var age: int = dateHandler.getAge(interval)
	var sex: String = ["Мужской", "Женский"].pick_random()
	var weight: int = 0 # кг
	var height: int = 0 # см
	var profession: String = placeholders.parse("%randomProfession%", "", 0, 0, "", "", "", sex)
	
	# Чтобы у разных полов были свои средние рост, вес и пропорция
	if sex == "Мужской":
		var h1: int = 175
		var h2: int = 200
		height = randi_range(h1, h2)
		var W: int = 98
		var delta: int = 18
		weight = int((float(height) / float(h2)) * (randi_range(100 - delta, 100 + delta) / 100.0) * W)
	else:
		var h1: int = 160
		var h2: int = 185
		height = randi_range(h1, h2)
		var W: int = 67
		var delta: int = 14
		weight = int((float(height) / float(h2)) * (randi_range(100 - delta, 100 + delta) / 100.0) * W)
		
	var name: String = ""
	
	# Чтобы имя согласовывалось с полом
	if sex == "Мужской":
		name = placeholders.parse("%randomMaleName%")
	else:
		name = placeholders.parse("%randomFemName%")
		
	var pregenBio: Array = genBio(sex)
	var bio: String = placeholders.parse(" ".join(pregenBio[0]), city, weight, height, interval, name, profession, sex)
	
	return dosieClass.new(age, city, weight, height, interval, name, sex, profession, bio, pregenBio[1])
	
	
