extends Node

const SAVE_PATH: String = "user://save.cfg"

var save_file: ConfigFile = ConfigFile.new()


func _ready() -> void:
	save_file.load(SAVE_PATH)


func is_endless_unlocked() -> bool:
	return save_file.get_value("progress", "endless_unlocked", false)


func unlock_endless() -> void:
	save_file.set_value("progress", "endless_unlocked", true)
	save_file.save(SAVE_PATH)


func get_high_score() -> float:
	return save_file.get_value("progress", "endless_high_score", 0.0)


# returns true if this is a new high score
func submit_score(score: float) -> bool:
	if score <= get_high_score():
		return false
	save_file.set_value("progress", "endless_high_score", score)
	save_file.save(SAVE_PATH)
	return true
