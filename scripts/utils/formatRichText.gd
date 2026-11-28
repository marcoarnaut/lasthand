extends RefCounted

func splitToPages(text: String, font: Font, fontSize: int, boxFirst: Vector2, boxAny: Vector2) -> Array[String]:
	var sentences: PackedStringArray = (text + " ").replace(". ", ". $end$").split("$end$", false)
	var pages: Array[String] = []
	
	# Наполнение текущей страницы
	var currentPageProcess: String = ""
	
	var idx: int = 0
	
	while idx < len(sentences):
		var height: float = boxFirst.y
		var width: float = boxFirst.x
		
		if len(pages):
			height = boxAny.y
			width = boxAny.x
			
		var pageProcessCandidate: String = currentPageProcess + sentences[idx]
		
		# Размер бокса который нужен для того, чтобы текущее наполнение страницы туда поместилось
		var currentPageProcessSize: Vector2 = font.get_multiline_string_size(pageProcessCandidate, HORIZONTAL_ALIGNMENT_LEFT, width, fontSize)
		
		if currentPageProcessSize.y < height:
			currentPageProcess = pageProcessCandidate
			idx += 1
		else:
			# Если была попытка добавить предложение на пустую страницу (типо предложение заполняет более 1 страницы)
			if not len(currentPageProcess):
				push_error("Предложение не влазит в страницу %s: " % [pageProcessCandidate])
				currentPageProcess = pageProcessCandidate
				idx += 1
			else:
				# Наполнение страницы сохраняется в список страниц, след итерация - добавление предложения, которое не влезло в эту страницу
				pages.append(currentPageProcess)
				currentPageProcess = ""
	
	# Еслик какие то остатки остались
	if currentPageProcess != "":
		pages.append(currentPageProcess)
	
	return pages
