extends Control

var bridge := 0
var pending := false
var offline := false

func _draw() -> void:
	var center := size * Vector2(0.5, 0.5)
	var radius := minf(size.x, size.y) * 0.43
	var cyan := Color("68dfe8") if not offline else Color("b46a76")
	draw_circle(center, radius, Color("102d42"), true, -1.0, true)
	draw_arc(center, radius, 0, TAU, 96, cyan, 2.0, true)
	var latitudes: Array[float] = [-0.6, -0.3, 0.0, 0.3, 0.6]
	for latitude in latitudes:
		var half_width := radius * sqrt(1.0 - latitude * latitude)
		var y := radius * latitude
		draw_line(center + Vector2(-half_width, y), center + Vector2(half_width, y), Color("24516b"), 1.0, true)
	var districts: Array[Vector2] = [Vector2(-0.52, -0.2), Vector2(0.06, 0.39), Vector2(0.5, -0.34)]
	for index in range(districts.size()):
		var pos := center + districts[index] * radius
		draw_line(center, pos, Color("35667b"), 2.0, true)
		draw_circle(pos, 8.0, cyan if index < bridge else Color("526e81"), true, -1.0, true)
	if pending:
		draw_arc(center, radius + 8, 0, TAU, 96, Color("f7b567"), 2.0, true)
