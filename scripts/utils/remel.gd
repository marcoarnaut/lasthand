extends RefCounted

func removeElements(x: Array, y: Array) -> Array:
	var result: Array = x.duplicate()

	for el in y:
		result.erase(el)

	return result
