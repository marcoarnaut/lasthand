class_name BlurManager
extends Node

@onready var main: Brain = get_parent()

var blurTween: Tween
var currentBlurValue: float = 0.0

var blurMaxValue: float = 7.0
var blurMinValue: float = 0.0

var blurEnabled: bool = false

func isBlurEnabled() -> bool:
	return blurEnabled

func enableBlur(animationTime: float = 1.0) -> void:
	blurEnabled = true
	
	animateBlur(blurMaxValue, animationTime)

func disableBlur(animationTime: float = 1.0) -> void:
	blurEnabled = false
	
	animateBlur(blurMinValue, animationTime)

func setBlurStrenght(newValue: float) -> void:
	currentBlurValue = newValue
	
	self.material.set_shader_parameter("blurRad", round(newValue))

func animateBlur(targetValue: float, animationTime: float) -> void:
	if blurTween and blurTween.is_running():
		blurTween.kill()

	blurTween = main.createSmoothTween(true)

	blurTween.tween_method(
		func(newValue: float): setBlurStrenght(newValue),
		currentBlurValue,
		targetValue,
		animationTime
	)
