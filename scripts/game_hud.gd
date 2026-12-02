class_name UIViewModel
extends MarginContainer

@onready var labelNode : Label = $VBoxContainer/HBoxContainer/BeeCount
@onready var timerNode : ProgressBar = $VBoxContainer/Timer
@onready var timerLabel : Label = $VBoxContainer/Timer/Label
@onready var score_label := $VBoxContainer/HBoxContainer/EndlessScore

var beesRemaining : int
var elapsedTime : float
var maxTime : float
var score : float

func setMaxTime(newVal : float):
	maxTime = newVal
	timerNode.max_value = maxTime

func setBeesRemaining(newVal : int):
	beesRemaining = newVal
	
	if beesRemaining == 1:
		labelNode.text = "1 bee alive"
	else:
		labelNode.text = "%s bees alive" % beesRemaining

func setTimer(newVal : float):
	elapsedTime = newVal
	timerNode.value = elapsedTime
	timerLabel.text = "Time remaining: %.2fs" % (maxTime - elapsedTime)

func format_with_commas(value: int) -> String:
	var digits := str(absi(value))
	var formatted := ""
	while digits.length() > 3:
		formatted = "," + digits.right(3) + formatted
		digits = digits.left(digits.length() - 3)
	return ("-" if value < 0 else "") + digits + formatted

func setScore(new_val: float):
	score = new_val
	# score is truncated to int purposefully
	var fmt_score = format_with_commas(int(score))
	score_label.text = "Score: %s" % fmt_score

func addScore(change: float):
	setScore(score + change)

func _ready():
	score_label.visible = GameSession.endless
	timerNode.visible = !GameSession.endless
