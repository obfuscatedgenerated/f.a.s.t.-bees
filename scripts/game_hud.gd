class_name UIViewModel
extends MarginContainer

@onready var labelNode : Label = $VBoxContainer/BeeCount
@onready var timerNode : ProgressBar = $VBoxContainer/Timer
@onready var timerLabel : Label = $VBoxContainer/Timer/Label

var beesRemaining : int
var elapsedTime : float
var maxTime : float

func setMaxTime(newVal : float):
	maxTime = newVal
	timerNode.max_value = maxTime

func setBeesRemaining(newVal : int):
	beesRemaining = newVal
	labelNode.text = "Bees remaining: %s" % beesRemaining

func setTimer(newVal : float):
	elapsedTime = newVal
	timerNode.value = elapsedTime
	timerLabel.text = "Time remaining: %.2fs" % (maxTime - elapsedTime)
