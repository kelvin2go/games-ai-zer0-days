extends SceneTree

const Relay = preload("res://game/relay.gd")
var routes: Array[Array] = []
var dead_ends: Dictionary = {}

func _initialize() -> void:
	var relay := Relay.new()
	if relay.step(6) or relay.step(14) or not relay.step(7) or not relay.step(2):
		_fail("Movement must be orthogonal and avoid offline tiles.")
		return
	relay.undo()
	if relay.route != [7]:
		_fail("Undo should remove only the last beat.")
		return
	relay.echo.assign([7, 2])
	if relay.preview().collisions != [1] or relay.preview().damage != 2:
		_fail("Only overlapping beats should interfere, and a missed request costs an additional point.")
		return
	var shortfall: Dictionary = relay.transmit()
	if shortfall.is_empty() or relay.integrity != 1 or relay.route.size() != 0 or relay.echo != [7]:
		_fail("Transmit should spend integrity and carry the submitted route forward exactly.")
		return
	var flipped := Relay.new()
	flipped.echo.assign([7, 2])
	flipped.route.assign([7, 2, 1, 0])
	if flipped.toggle_rotation() == false or flipped.echo_at(0) != 17 or flipped.echo_at(1) != 22 or flipped.preview().damage != 0 or flipped.rotations != Relay.ROTATIONS:
		_fail("Rotation must preserve timing, change tile positions, and be free to preview.")
		return
	if not flipped.toggle_rotation() or flipped.preview().collisions != [1, 2] or not flipped.toggle_rotation():
		_fail("Unrotating must restore the original interference forecast.")
		return
	flipped.transmit()
	if flipped.rotations != Relay.ROTATIONS - 1 or flipped.echo_rotated or flipped.echo != [7, 2, 1, 0]:
		_fail("Only a committed rotation spends a charge; the new live route becomes the next echo unchanged.")
		return
	_collect(Relay.new())
	var plan: Array = _perfect_plan(0, [])
	if plan.size() != Relay.SHIFTS.size():
		_fail("The six-shift campaign has no perfect solution.")
		return
	relay = Relay.new()
	for index in plan.size():
		var route: Array = plan[index]
		for tile in route:
			if not relay.step(tile):
				_fail("The campaign plan contained an illegal step.")
				return
		if index + 1 < plan.size():
			var before := relay.route.duplicate()
			var count := relay.next_options()
			if count < 1 or relay.route != before or relay.shift != index:
				_fail("Look-ahead must find a clean reply without editing the current shift.")
				return
		var forecast := relay.preview()
		if relay.transmit() != forecast:
			_fail("The live forecast disagrees with the transmitted result.")
			return
	if not relay.won() or relay.integrity != 3 or relay.cleared != Relay.SHIFTS.size():
		_fail("A perfect plan must clear every shift and preserve all integrity.")
		return
	print("PASS: movement, undo, interference, rotation charges, echo carryover, next-shift forecast, and a perfect six-shift clear")
	quit()

func _collect(relay: RefCounted) -> void:
	if not relay.route.is_empty():
		routes.append(relay.route.duplicate())
	for id in range(Relay.SIDE * Relay.SIDE):
		if relay.step(id):
			_collect(relay)
			relay.undo()

func _perfect_plan(index: int, echo: Array) -> Array:
	if index == Relay.SHIFTS.size():
		return []
	var key := str(index) + str(echo)
	if dead_ends.has(key):
		return []
	var relay := Relay.new()
	relay.shift = index
	relay.echo.assign(echo)
	for route in routes:
		relay.route.assign(route)
		var result := relay.preview()
		if result.damage != 0:
			continue
		var tail := _perfect_plan(index + 1, route)
		if index == Relay.SHIFTS.size() - 1 or not tail.is_empty():
			return [route] + tail
	dead_ends[key] = true
	return []

func _fail(message: String) -> void:
	printerr(message)
	quit(1)
