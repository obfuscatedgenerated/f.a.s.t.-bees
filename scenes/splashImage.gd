extends Sprite2D

@export var beeSprite : Sprite2D
@export var startPosition : Vector2 = Vector2(1, 1)
@export var endPosition : Vector2 = Vector2(10, 10)
@export var bouncePosition : Vector2 = Vector2(5, 5) 
@export var tweenDuration : float = 2.5

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	position = startPosition
	var tween = get_tree().create_tween().set_loops()
	tween.tween_property(beeSprite, "position", endPosition, tweenDuration)
	tween.tween_property(beeSprite, "position", bouncePosition, tweenDuration)
