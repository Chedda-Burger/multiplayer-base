class_name Tools


static func check_string_for_numbers(string : String) -> bool:
	var intValueAsString: String = str(int(string))
	var strLength: int = string.length()
	var result: bool = strLength == intValueAsString.length()
	
	return result
