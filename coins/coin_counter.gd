extends Label
# Shows how many coins the player has. Put it on a Label.

signal all_found

var coins := 0
var left := 0


func _ready() -> void:
	# Wait one frame, so that every coin is in the group.
	await get_tree().process_frame
	for coin in get_tree().get_nodes_in_group("coins"):
		coin.picked_up.connect(_on_coin_picked_up)
		left += 1
	show_coins()


func _on_coin_picked_up(value: int) -> void:
	coins += value
	left -= 1
	show_coins()

	# A small jump of the number.
	pivot_offset = size / 2.0
	scale = Vector2.ONE * 1.35
	create_tween().tween_property(self, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if left == 0:
		all_found.emit()


func show_coins() -> void:
	text = "Coins: %d" % coins
	if left == 0:
		text += "  You found all!"
