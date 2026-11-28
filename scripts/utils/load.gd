extends RefCounted

func loadJson(path: String) -> Variant:
	if FileAccess.file_exists(path):
		var file: FileAccess = FileAccess.open(path, FileAccess.READ)
		
		if file == null:
			return ERR_FILE_CANT_READ
			
		var content: String = file.get_as_text()
		file.close()
		
		var data: Variant = JSON.parse_string(content)
		
		if data == null:
			return ERR_PARSE_ERROR
		
		return data
		
	return ERR_FILE_NOT_FOUND
