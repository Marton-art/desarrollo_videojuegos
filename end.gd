extends Area2D

@onready var the_end_node = $TheEnd

func _ready():
	the_end_node.hide()
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D):
	if body.is_in_group("player"):
		the_end_node.show()
		body_entered.disconnect(_on_body_entered)
