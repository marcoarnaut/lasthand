extends RefCounted

var dateGenerator: RefCounted = preload("res://scripts/dosie/dep/date.gd").new()

## Подставляет настоящие значения вместо плейсхолдеров
func parse(text: String, city: String = "", weight: int = 0, height: int = 0, interval: String = "", name: String = "", profession: String = "", sex: String = "") -> String:
	var regex: RegEx = RegEx.new()
	regex.compile("%.*?%") # %...%

	var matches: Array = regex.search_all(text)
	
	# Если шагать вперед, то нельзя будет на лету менять без смещения индекса
	for idx in range(len(matches) - 1, -1, -1):
		var match: RegExMatch = matches[idx]
		
		var command: String = match.get_string()
		
		var replacement: String = replaceCommand(command, city, weight, height, interval, name, profession, sex)

		text = text.substr(0, match.get_start()) + replacement + text.substr(match.get_end())

	return text

## Замещает 1 плейсхолдер настоящим значением
func replaceCommand(command: String, city: String, weight: int, height: int, interval: String, name: String, profession: String, sex: String) -> String:
	if "randomMaleName" in command:
		return ["Александр", "Дмитрий", "Максим", "Артём", "Михаил", "Иван", "Николай", "Сергей", "Владимир", "Константин", "Андрей", "Павел", "Роман", "Евгений", "Виктор"].pick_random()

	elif "randomFemName" in command:
		return ["Анастасия", "Екатерина", "Мария", "Александра", "Виктория", "Елизавета", "Дарья", "Наталья", "Ольга", "Светлана", "Анна", "Ирина", "Татьяна", "Юлия", "Ксения"].pick_random()

	elif "randomRoditelMaleName" in command:
		return ["Александра", "Дмитрия", "Максима", "Артёма", "Михаила", "Ивана", "Николая", "Сергея", "Владимира", "Константина", "Андрея", "Павла", "Романа", "Евгения", "Виктора"].pick_random()

	elif "randomRoditelFemName" in command:
		return ["Анастасии", "Екатерины", "Марии", "Александры", "Виктории", "Елизаветы", "Дарьи", "Натальи", "Ольги", "Светланы", "Анны", "Ирины", "Татьяны", "Юлии", "Ксении"].pick_random()

	elif "randomTvoritelMaleName" in command:
		return ["Александром", "Дмитрием", "Максимом", "Артёмом", "Михаилом", "Иваном", "Николаем", "Сергеем", "Владимиром", "Константином", "Андреем", "Павлом", "Романом", "Евгением", "Виктором"].pick_random()

	elif "randomTvoritelFemName" in command:
		return ["Анастасией", "Екатериной", "Марией", "Александрой", "Викторией", "Елизаветой", "Дарьей", "Натальей", "Ольгой", "Светланой", "Анной", "Ириной", "Татьяной", "Юлией", "Ксенией"].pick_random()

	elif "name" in command:
		return name

	elif "randomProfession" in command:
		var professions: Dictionary = {
			"Мужской": [
				"Инженер", "Программист", "Архитектор", "Врач", "Учитель", "Юрист", "Экономист", "Электрик", "Механик", "Строитель", "Бухгалтер", "Дизайнер", "Журналист", "Повар", "Водитель", "Полицейский", "Военный", "Учёный", "Фотограф", "Предприниматель", "Слесарь", "Агроном", "Психолог", "Переводчик", "Менеджер"
			],
			"Женский": [
				"Инженер", "Программист", "Архитектор", "Врач", "Учитель", "Юрист", "Экономист", "Электрик", "Механик", "Строитель", "Бухгалтер", "Дизайнер", "Журналист", "Повар", "Водитель", "Полицейский", "Военный", "Учёный", "Фотограф", "Предприниматель", "Слесарь", "Агроном", "Психолог", "Переводчик", "Менеджер"
			]
		}

		return professions[sex].pick_random()

	elif "profession" in command:
		return profession

	elif "randomGdeCity" in command:
		return ["Москве", "Санкт-Петербурге", "Новосибирске", "Екатеринбурге", "Казани", "Нижнем Новгороде", "Челябинске", "Самаре", "Омске", "Ростове-на-Дону", "Уфе", "Красноярске", "Воронеже", "Перми", "Волгограде", "Краснодаре", "Саратове", "Тюмени", "Томске", "Иркутске"].pick_random()

	elif "randomKudaCity" in command:
		return ["Москву", "Санкт-Петербург", "Новосибирск", "Екатеринбург", "Казань", "Нижний Новгород", "Челябинск", "Самару", "Омск", "Ростов-на-Дону", "Уфу", "Красноярск", "Воронеж", "Пермь", "Волгоград", "Краснодар", "Саратов", "Тюмень", "Томск", "Иркутск"].pick_random()

	elif "randomCity" in command:
		return ["Москва", "Санкт-Петербург", "Новосибирск", "Екатеринбург", "Казань", "Нижний Новгород", "Челябинск", "Самара", "Омск", "Ростов-на-Дону", "Уфа", "Красноярск", "Воронеж", "Пермь", "Волгоград", "Краснодар", "Саратов", "Тюмень", "Томск", "Иркутск"].pick_random()

	elif "randomAction" in command:
		return ["чтением", "письмом", "готовкой", "рисованием", "пением", "танцами", "учёбой", "фотографией", "спортом", "просмотром фильмов", "прослушиванием музыки"].pick_random()

	elif "randomAmount" in command:
		var args: Array = command.substr(1, command.length() - 2).split("-")
		var arg1: int = int(args[1])
		var arg2: int = int(args[2])

		return str(randi_range(arg1, arg2))

	elif "dateAlive" in command:
		var age: int = dateGenerator.getAge(interval)
		var inter: Array = interval.split("-")
		
		# 1ая граница интервала которая начинается с 40% жизни, чтобы было согласование со всеми шаблонами и randomAction и прочими плейсхолдерами
		var interBeginningLive: Variant = dateGenerator.addYears(dateGenerator._parseDate(inter[0]), int(age * 0.4))
		
		interBeginningLive = dateGenerator._formatDate(interBeginningLive)
		
		# вторая граница inter[1] - дата смерти, типо чтобы взять рандомную дату в интервале от 40% жизни человека до 100%
		return dateGenerator.getDateInInterval(interBeginningLive, inter[1])[0]

	elif "randomText" in command:
		var args = command.substr(1, command.length() - 2).split("-", false, 1)
		var jsonText = args[1].replace("'", "\"")
		var values = JSON.parse_string(jsonText)

		return values.pick_random()

	elif "randomCompanyName" in command:
		return "\"" + ["СеверТех", "АльфаГрупп", "ВекторСтрой", "Гранит", "МегаСофт", "НордЭнерго", "Прогресс", "ТехноМир", "СтальПром", "Горизонт", "Сфера", "МастерДом", "ЭкоЛайн", "Авангард", "ПрофСервис", "Рубин", "Орбита", "Форсаж", "Континент", "Премьер", "Кристалл", "Атлант", "Вега", "Монолит", "ТрансЛогистик", "НеоТех", "СитиСтрой", "Компас", "Терра", "Импульс", "Меридиан", "Спектр", "Феникс", "БайтСофт", "СтандартПлюс", "ВостокИнвест"].pick_random() + "\""

	elif "height" in command:
		return str(height)

	elif "weight" in command:
		return str(weight)

	elif "birthDate" in command:
		return interval.split("-")[0]

	elif "birthCity" in command:
		return city

	return "unk-placeholder"
