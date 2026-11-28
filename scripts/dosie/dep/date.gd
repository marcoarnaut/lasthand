extends RefCounted

## Выдаст кол-во полных лет человека с интервалом жизни dd.mm.yyyy-dd.mm.yyyy
func getAge(interval: String) -> int:
	var dates: Array = interval.split("-")
	var d1: Dictionary = _parseDate(dates[0]) # stt
	var d2: Dictionary = _parseDate(dates[1]) # end

	var delta: int = d2.year - d1.year # age

	if d2.month < d1.month or (d2.month == d1.month and d2.day < d1.day): # неполн год
		delta -= 1

	return delta

## Выдает lim рандомных дат в заданном интервале
func getDateInInterval(startStr: String, endStr: String, lim: int = 100) -> Array[String]:
	var start: Dictionary = _parseDate(startStr)
	var end: Dictionary = _parseDate(endStr)

	var startUnix: int = Time.get_unix_time_from_datetime_dict(start)
	var endUnix: int = Time.get_unix_time_from_datetime_dict(end)
	
	var msInDay: int = 86400

	var deltaDays = int((endUnix - startUnix) / float(msInDay)) 

	var result: Array[String] = []

	for i in range(lim):
		var randomDays: int = randi_range(0, deltaDays)
		var randomDate: int = startUnix + randomDays * msInDay

		var dateDict: Dictionary = Time.get_datetime_dict_from_unix_time(randomDate)
		
		result.append(_formatDate(dateDict))

	return result

## Добавляет год к дате
func addYears(d: Dictionary, years: int) -> Dictionary:
	var result: Dictionary = d.duplicate()
	
	result.year += years
	
	# Обработка весокосных годов
	if result.month == 2 and result.day == 29 and not _isVisokosniGod(result.year):
		result.day = 28

	return result

## Генерация интервала размахом от minDeltaY до minDeltaY + 1 в промежутке между startY годом и endY годом
func genDateInterval(minDeltaY: int, startY: int, endY: int) -> String:
	if endY - startY < minDeltaY:
		return ""

	var minD1: Dictionary = {
		"year": startY,
		"month": 1,
		"day": 1,
		"hour": 0,
		"minute": 0,
		"second": 0
	}

	var maxD1: Dictionary = {
		"year": endY - minDeltaY,
		"month": 12,
		"day": 31,
		"hour": 0,
		"minute": 0,
		"second": 0
	}

	var daysForD1: int = _daysBetween(minD1, maxD1)
	
	var msInDay: int = 86400

	var d1Unix: int = Time.get_unix_time_from_datetime_dict(minD1)
	d1Unix += randi_range(0, daysForD1) * msInDay

	var d1: Dictionary = Time.get_datetime_dict_from_unix_time(d1Unix)

	var minD2: Dictionary = addYears(d1, minDeltaY)

	var maxD2: Dictionary = {
		"year": endY,
		"month": 12,
		"day": 31,
		"hour": 0,
		"minute": 0,
		"second": 0
	}

	var daysForD2: int = _daysBetween(minD2, maxD2)

	var d2Unix: int = Time.get_unix_time_from_datetime_dict(minD2)
	d2Unix += randi_range(0, daysForD2) * 86400

	var d2: Dictionary = Time.get_datetime_dict_from_unix_time(d2Unix)

	return _formatDate(d1) + "-" + _formatDate(d2)

func _parseDate(dateStr: String) -> Dictionary:
	var parts = dateStr.split(".")

	return {
		"year": int(parts[2]),
		"month": int(parts[1]),
		"day": int(parts[0]),
		"hour": 0,
		"minute": 0,
		"second": 0
	}

func _formatDate(date: Dictionary) -> String:
	return "%02d.%02d.%04d" % [date.day, date.month, date.year]

func _daysBetween(date1: Dictionary, date2: Dictionary) -> int:
	var unix1: int = Time.get_unix_time_from_datetime_dict(date1)
	var unix2: int = Time.get_unix_time_from_datetime_dict(date2)
	
	var msInDay: int = 86400

	return int((unix2 - unix1) / float(msInDay))

func _isVisokosniGod(year: int) -> bool:
	return year % 400 == 0 or (year % 4 == 0 and year % 100 != 0)
