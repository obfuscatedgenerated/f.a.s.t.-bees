class_name WinScreen
extends Control

@onready var winLabel : Label = $Label

@export var tweenDuration : float = 2.0

var beesLeft : int = 0

func setBees(newVal : int) -> void:
	beesLeft = newVal
	winLabel.text = "Man gets stung %d times and fucking dies." % beesLeft
