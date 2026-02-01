extends Node2D
class_name CarnivalFloat



# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

func display_pawn(position:int,color):
	var node:Node2D= get_node("p"+str(position))
	var spriteNode:Sprite2D = node.get_children()[0]
	spriteNode.texture = load("res://mask_"+str(color)+".png")
	node.visible = true
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
