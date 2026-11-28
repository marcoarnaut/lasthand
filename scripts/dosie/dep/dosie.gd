extends RefCounted
class_name Dosie

var age: int
var birthCity: String
var weight: int
var height: int
var interval: String
var name: String
var sex: String
var profession: String
var bio: String
var altCount: int

func _init(_age: int, _city: String, _w: int, _h: int, _interval: String, _name: String, _sex: String, _prof: String, _bio: String, _altCount: int) -> void:
	age = _age
	birthCity = _city
	weight = _w
	height = _h
	interval = _interval
	name = _name
	sex = _sex
	profession = _prof
	bio = _bio
	altCount = _altCount
