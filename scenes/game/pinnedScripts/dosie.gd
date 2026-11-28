class_name DosieManager
extends CanvasLayer

var pointer: CompressedTexture2D = preload("res://assets/cursors/cursor_pointer.png")
var default: CompressedTexture2D = preload("res://assets/cursors/cursor_default.png")

@onready var main: Brain = get_parent()

@onready var box: Control = $dosie

@onready var firstPageBio: RichTextLabel = $dosie/pattern/firstPage/bio
@onready var anyPageBio: RichTextLabel = $dosie/pattern/anyPage/bio
@onready var firstPage: Control = $dosie/pattern/firstPage
@onready var anyPage: Control = $dosie/pattern/anyPage

# информационные поля в интерфейсе досье

@onready var nameLabel: Label = $dosie/pattern/firstPage/top/info/v1/name
@onready var ageLabel: Label = $dosie/pattern/firstPage/top/info/v1/age
@onready var wLabel: Label = $dosie/pattern/firstPage/top/info/v1/w
@onready var sexLabel: Label = $dosie/pattern/firstPage/top/info/v2/sex
@onready var intervalLabel: Label = $dosie/pattern/firstPage/top/info/v2/interval
@onready var hLabel: Label = $dosie/pattern/firstPage/top/info/v2/h

@onready var iconMan: TextureRect = $dosie/pattern/firstPage/top/iconMan
@onready var iconWoman: TextureRect = $dosie/pattern/firstPage/top/iconWoman

# ui в досье

@onready var backBtn: Button = $dosie/pattern/buttons/back
@onready var nextBtn: Button = $dosie/pattern/buttons/next
@onready var endBtn = $dosie/pattern/buttons/end
@onready var timer: Label = $timer

@onready var space2 = $dosie/pattern/buttons/space2

@onready var blurManager: BlurManager = main.get_node("blurManager")

# noises

@onready var noiseCameraOffsetX: FastNoiseLite = main.getNewNoise()
@onready var noiseCameraOffsetY: FastNoiseLite = main.getNewNoise()
@onready var noiseX: FastNoiseLite = main.getNewNoise()
@onready var noiseY: FastNoiseLite = main.getNewNoise()

var renderedBio: Array

var currentPage: int = 0

var isBackBtnActive: bool = true
var isNextBtnActive: bool = true

var timerAlreadyElapsed: bool = false

var boxBasePos: Vector2 = Vector2(0.0, 0.0)

var downVec: Vector2 = Vector2(0, 1080.0)

var timerBasePosition: Vector2

func renderInfoLabels(dosie: Dosie) -> void:
	var letOrGoda: String = "лет"
	var age: int = dosie.age
	
	var lastTwo: int = age % 100
	var lastOne: int = age % 10
	
	if 11 <= lastTwo and lastTwo <= 14:
		letOrGoda = "лет"
	elif lastOne == 1:
		letOrGoda = "год"
	elif 2 <= lastOne and lastOne <= 4:
		letOrGoda = "года"
	
	nameLabel.text = "Имя: %s" % [dosie.name]
	ageLabel.text = "%s %s" % [str(age), letOrGoda]
	wLabel.text = "%s кг" % [str(dosie.weight)]
	hLabel.text = "%s м" % [str(dosie.height / 100.0)]
	sexLabel.text = "Пол: %s" % [dosie.sex]
	intervalLabel.text = dosie.interval
	
	if dosie.sex == "Мужской":
		iconMan.show()
		iconWoman.hide()
	else:
		iconMan.hide()
		iconWoman.show()
		
func genStrictBio(splittedBio: Array) -> Array:
	var newStrictBio: Array = []
	
	var idx: int = 0
	for page in splittedBio:
		var strictSentencesInPage: Array = []
		
		var innerIdx: int = 0
		
		var pageSentences: Array = (page if page[-1] == " " else page + " ").replace(". ", ". $end$").split("$end$", false)
		
		for sentence in pageSentences:
			var strictSentence: Dictionary = {}
			if sentence[0] == "@":
				var splittedSentence: Array = sentence.split("@", false)
				strictSentence = {
					"idx": idx,
					"inner_idx": innerIdx,
					"type": splittedSentence[0],
					"text": "@".join(splittedSentence.slice(1)),
					"state": "default"
				}
			else:
				strictSentence = {
					"idx": idx,
					"inner_idx": innerIdx,
					"type": "",
					"text": sentence,
					"state": "default"
				}
			
			strictSentencesInPage.append(strictSentence)
			
			idx += 1
			innerIdx += 1
			
		newStrictBio.append(strictSentencesInPage)
		
	return newStrictBio

## Генерирует колоду для смерти, на основе текста
func genDeathsHand(markedBio: Array) -> void:
	var joinedBio: Array = []
	
	for page in markedBio:
		joinedBio.append_array(page)
	
	# Все грехи и соответсвенно добродетели который встречались в тексте
	var sinsArray: Array = []
	var virtuesArray: Array = []
	
	# Сколько грехов каждого типа в тексте
	var vsegoSinsInText: Dictionary = {}
	var sinsCount: int = 0
	
	# Сколько добродетелей каджого типа в тексте
	var vsegoVirtuesInText: Dictionary = {}
	var virtuesCount: int = 0
	
	for sentence in joinedBio:
		var sentenceType: String = sentence["type"]
		
		if sentenceType in main.getAllSins():
			var typeCount: int = vsegoSinsInText.get_or_add(sentenceType, 0)
			
			sinsCount += 1
			sinsArray.append(sentenceType)
			vsegoSinsInText.set(sentenceType, typeCount + 1)
		elif sentenceType in main.getAllVirtues():
			var typeCount: int = vsegoVirtuesInText.get_or_add(sentenceType, 0)
			
			virtuesCount += 1
			virtuesArray.append(sentenceType)
			vsegoVirtuesInText.set(sentenceType, typeCount + 1)
	
	# На сколько Смерть поддается
	var surrenderRatio: float = 0.0
	
	# Максимальное число карт грехов в колоде Смерти должно быть меньше чем макс. число добродетелей в тексте умноженное на коэф поддавания
	var maxSinsInDeathsHand: int = min(sinsCount, floor(virtuesCount * (1.0 - surrenderRatio)))
	
	var minFakeSinsRatio: int = 40 # / 100
	var maxFakeSinsRatio: int = 100 # / 100
	# В каком отношении от кол-ва настоящих карт Смерть получит фейковых карт
	var fakeSinsInDeathsHand: int = floor(maxSinsInDeathsHand * randi_range(minFakeSinsRatio, maxFakeSinsRatio) / 100.0)
	
	# Чтобы взять не первые и невозможно было "прочитать" некст ходы Смерти и соответсвенно где фейк карты
	sinsArray.shuffle()
	
	var deathsHand: Array = []
	var restSins: Array = [] # Грехи, невошедшие в пул настоящих карт
	
	for anySin in sinsArray:
		if len(deathsHand) != maxSinsInDeathsHand:
			deathsHand.append(anySin)
		else:
			restSins.append(anySin)
	
	var availableFakeSinTypes: Array = []
	
	# Короче, мое гениальное 200 IQ решение:
	# Если Карта не в колоде - она по факту не может быть фейковой
	# т.к она встречалась в тексте, просто смерть поддался и взял ее в колоду
	# значит 100 процетно вычислить фейк карту нельзя.
	# Можно гарантировано сказать что карта фейк, только если все встреченные в тексте
	# типы карты уже взяты в колоду
	# тогда след карты - фейк, при условии того, что
	# Смерть сначала использует все настоящие карты данного типа
	# (Это гарантируется)
	for sinType in main.getAllSins():
		if not sinType in restSins:
			availableFakeSinTypes.append(sinType)
	
	# Чтобы порядок выбрасывания фейковых кард не соответсвовал порядку, в котором типы грехов расположены в main.getAllSins()
	availableFakeSinTypes.shuffle()
	
	var deathsFakeHand: Array = []
	
	for i in range(fakeSinsInDeathsHand):
		if len(availableFakeSinTypes) == 0:
			break
			
		var maxRandIdx = len(availableFakeSinTypes) - 1
		
		deathsFakeHand.append(availableFakeSinTypes[randi_range(0, maxRandIdx)])
	
	var deathsOverallHand: Array = deathsHand.duplicate()
	
	deathsOverallHand.append_array(deathsFakeHand)
	
	main.setPlayersHand([]) # Инициализация стартовой колоды
	main.setDeathsHand(deathsOverallHand)
	main.setDeathsFakeHand(deathsFakeHand)
	
	#main.setPlayersHand(virtuesArray) # debug
	
	#print("Overall sins: %s" % [vsegoSinsInText])
	#print("Overall virtues: %s" % [vsegoVirtuesInText])
	#print("Sins / Virtues count: %s | %s" % [sinsCount, virtuesCount])
	#print("Death's hand count / fake: %s | %s" % [maxSinsInDeathsHand + fakeSinsInDeathsHand, fakeSinsInDeathsHand])
	#print("Death's hand: %s" % [deathsHand])
	#print("Death's fake hand: %s" % [deathsFakeHand])
	#print("Rest sins: %s" % [restSins])
	#print("Available sin types (to fake): %s" % [availableFakeSinTypes])
	#print("Death's overall hand: %s" % [deathsOverallHand])

func _ready() -> void:
	timer.hide()
	box.hide()
	
	timerBasePosition = timer.position
	
	boxBasePos = box.position
	box.position = boxBasePos + downVec
	
	var dosie: Dosie = main.getDosie()
	
	renderInfoLabels(dosie)
	
	var splittedBio: Array = main.textSplitter.splitToPages(dosie.bio, main.getFont(), 24, firstPageBio.size, anyPageBio.size)
	
	renderedBio = genStrictBio(splittedBio)
	
	genDeathsHand(renderedBio)

## Расставление BBCode и хайлайты выделенных предложений
func _renderSentence(sentence: Dictionary) -> String:
	var base: String = sentence["text"]
	var urlId: int = int(sentence["inner_idx"])
	
	if sentence["state"] == "highlight":
		base = "[bgcolor=ffffff64]%s[/bgcolor]" % [base]
	
	return "[url=%s]%s[/url]" % [urlId, base]

func setPlayersHandFromSelectedSentences() -> void:
	var joinedBio: Array = []
	for page in renderedBio:
		joinedBio.append_array(page)
		
	var selectedSentences: Array = joinedBio.filter(func(sentence): return sentence.state == "highlight")
	
	var handFromSelected: Array = selectedSentences.map(func(sentence): return sentence["type"])
	
	main.setPlayersHand(handFromSelected)
	
func _process(delta: float) -> void:
	if main.getTimerState():
		timer.show()
		endBtn.show()
		space2.show()
		
		processTimer()
	else:
		timer.hide()
		endBtn.hide()
		space2.hide()
	
	processPage()
	processBox(delta)

var offsetCounter: float = 0

func processTimer() -> void:
	var currTime: float = main.getTimerValue()
	var stTime: float = main.getTimerStartValue()
	
	timer.text = str(int(ceil(currTime)))
	
	var downProgress: float = currTime / stTime
	var upProgress: float = (stTime - currTime) / stTime
	
	timer.modulate.a = upProgress ** 2
	timer.modulate.g = downProgress ** 0.5
	timer.modulate.b = downProgress ** 0.5
	
	var extraScaleAmplitude: float = 1.5
	var baseScale: float = 1.0
	
	var scValue: float = baseScale + upProgress * extraScaleAmplitude
	
	timer.scale = Vector2(scValue, scValue)
	
	var maxAbsAmplitude: float = 20.0
	
	var startNoisePosition: float = 0.0 # noise offset
	var endNoisePosition: float = stTime
	
	var noiseSpeed: float = 5.0
	
	var noiseXposition: float = noiseSpeed * (endNoisePosition - startNoisePosition) * downProgress
	var noiseYposition: float = noiseSpeed * (endNoisePosition - startNoisePosition) * downProgress
	
	var offsetX: float = maxAbsAmplitude * noiseX.get_noise_1d(noiseXposition)
	var offsetY: float = maxAbsAmplitude * noiseY.get_noise_1d(noiseYposition)
	
	timer.position.x = timerBasePosition.x + offsetX
	timer.position.y = timerBasePosition.y + offsetY

func processPage() -> void:
	var bioText: String = "".join(renderedBio[currentPage].map(_renderSentence))
	
	if currentPage:
		if currentPage == len(renderedBio) - 1:
			isBackBtnActive = true
			isNextBtnActive = false
		else:
			isBackBtnActive = true
			isNextBtnActive = true
			
		anyPageBio.text = bioText
		anyPage.show()
		firstPageBio.text = ""
		firstPage.hide()
	else:
		isBackBtnActive = false
		isNextBtnActive = true
			
		firstPageBio.text = bioText
		firstPage.show()
		anyPageBio.text = ""
		anyPage.hide()
	
	var nextBtnModulateAlphaChannel: float = 1.0
	if not isNextBtnActive:
		nextBtnModulateAlphaChannel = 0.35
	
	var backBtnModulateAlphaChannel: float = 1.0
	if not isBackBtnActive:
		backBtnModulateAlphaChannel = 0.35
		
	nextBtn.modulate.a = nextBtnModulateAlphaChannel
	backBtn.modulate.a = backBtnModulateAlphaChannel
	
func processBox(delta: float):
	if settingUp or not onTop: return
	
	var speedOffset: float = 10
		
	offsetCounter += delta * speedOffset
	
	var maxAbsOffsetX: float = 80 * 0.5
	var maxAbsOffsetY: float = 100 * 0.5
	
	var offsetX = noiseCameraOffsetX.get_noise_1d(offsetCounter) * maxAbsOffsetX
	var offsetY = noiseCameraOffsetY.get_noise_1d(offsetCounter) * maxAbsOffsetY
	
	box.position = boxBasePos + Vector2(offsetX, offsetY)

func _on_back_pressed() -> void:
	currentPage = max(0, currentPage - 1)

func _on_next_pressed() -> void:
	currentPage = min(len(renderedBio) - 1, currentPage + 1)
	
var tweenScaleUp: Tween
var tweenScaleDown: Tween

func _on_dosie_mouse_entered() -> void:
	if tweenScaleDown and tweenScaleDown.is_running(): tweenScaleDown.kill()
	
	tweenScaleUp = main.createSmoothTween()
	
	tweenScaleUp.tween_property(box, "scale", Vector2(1.2, 1.2), 1.0)

func _on_dosie_mouse_exited() -> void:
	if tweenScaleUp and tweenScaleUp.is_running(): tweenScaleUp.kill()
	
	tweenScaleDown = main.createSmoothTween()
	
	tweenScaleDown.tween_property(box, "scale", Vector2(1.0, 1.0), 2.0)

func _on_ready_pressed() -> void:
	if settingUp: return
	
	setDosieState(false)
	
var dosieStateTween: Tween

var settingUp: bool = false
var onTop: bool = false

func settingUpReadyShowed() -> void:
	onTop = true
	settingUp = false

func settingUpReadyHidden() -> void:
	onTop = false
	box.hide()
	settingUp = false
	
func setDosieState(visibleState: bool) -> void:
	settingUp = true
	
	if tweenScaleDown and tweenScaleDown.is_running(): tweenScaleDown.kill()
	if tweenScaleUp and tweenScaleUp.is_running(): tweenScaleUp.kill()
	
	if dosieStateTween and dosieStateTween.is_running(): dosieStateTween.kill()
	
	dosieStateTween = main.createSmoothTween()
	
	if visibleState:
		box.show()
		
		if not blurManager.isBlurEnabled():
			blurManager.enableBlur()
			
		dosieStateTween.tween_property(box, "position", boxBasePos, 1.0)
		dosieStateTween.tween_callback(settingUpReadyShowed)
	else:
		if blurManager.isBlurEnabled():
			blurManager.disableBlur()
			
		dosieStateTween.tween_property(box, "position", boxBasePos + downVec, 0.5)
		dosieStateTween.tween_callback(settingUpReadyHidden)

func _on_bio_meta_clicked(meta: Variant) -> void:
	var innerIdx: int = int(meta)
	
	var sentenceClicked: Dictionary = renderedBio[currentPage][innerIdx]
	
	if sentenceClicked["state"] == "default":
		sentenceClicked["state"] = "highlight"
	else:
		sentenceClicked["state"] = "default"
		
	setPlayersHandFromSelectedSentences()

func _on_bio_mouse_entered() -> void:
	Input.set_custom_mouse_cursor(pointer, Input.CURSOR_ARROW, Vector2(6, 0))

func _on_bio_mouse_exited() -> void:
	Input.set_custom_mouse_cursor(default, Input.CURSOR_ARROW, Vector2(0, 0))

func _on_end_pressed() -> void:
	main.setTimerValue(0.0)
