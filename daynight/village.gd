extends Node3D
# Shows the clock. Hold the right arrow key to make the time run faster.

@onready var time := $DayNight
@onready var words: Label = $Screen/Clock


func _ready() -> void:
	time.night_started.connect(func() -> void: print("The lamps go on"))
	time.day_started.connect(func() -> void: print("Good morning"))


func _process(delta: float) -> void:
	if Input.is_action_pressed("ui_right"):
		time.hour += delta * 3.0
	words.text = time.clock()
