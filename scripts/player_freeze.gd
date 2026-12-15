class_name PlayerFreeze
extends Node2D
## Visual ice block around a frozen player. Drawn in code; cracks accumulate
## as the player jumps to break free.

var hits_left: int = 3
var hits_max: int = 3


func setup(hits: int) -> void:
	hits_left = maxi(hits, 1)
	hits_max = hits_left


func crack() -> void:
	hits_left = maxi(hits_left - 1, 0)


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	var t := 0.6
	# Ice block around the body.
	var rect := Rect2(-14.0, -56.0, 28.0, 58.0)
	draw_rect(rect, Color(0.6, 0.85, 1.0, 0.28))
	# outline
	draw_rect(rect, Color(0.85, 0.95, 1.0, 0.7), false, 2.0)
	# crystals at corners
	for pos in [Vector2(-14, -56), Vector2(14, -56), Vector2(-14, 2), Vector2(14, 2)]:
		draw_circle(pos, 3.0, Color(0.85, 0.97, 1.0, 0.9))
	# cracks
	var cracks := hits_max - hits_left
	for i in cracks:
		var x := -8.0 + float(i) * 5.0
		draw_line(Vector2(x, -50.0), Vector2(x + 6.0, -10.0), Color(1.0, 1.0, 1.0, 0.8), 1.0)
	# tint overlay
	draw_rect(rect, Color(0.7, 0.9, 1.0, 0.12))