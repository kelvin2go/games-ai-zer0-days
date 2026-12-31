extends RefCounted
## Deterministic rules for Echo Relay. Tile IDs are row-major on a 5 × 5 board.

const SIDE := 5
const ORIGIN := 12
const BLOCKED := [6, 18]
const BEATS := 4
const GOAL := 5
const ROTATIONS := 2
const SHIFTS := [
	{"name": "First Light", "sites": [2, 0], "sync": []},
	{"name": "Across the Divide", "sites": [2, 22, 24], "sync": []},
	{"name": "On the Same Beat", "sites": [22, 14, 4], "sync": [22, 14]},
	{"name": "The Western Line", "sites": [4, 10, 0], "sync": []},
	{"name": "Two Shores", "sites": [10, 14, 24], "sync": [10, 14]},
	{"name": "The Last Broadcast", "sites": [24, 2, 0], "sync": [24, 0]},
]

## Cold Storage: certain districts only accept a tape aged two shifts or more.
const COLD_SHIFTS := [
	{"name": "Archive Intake", "sites": [2, 0], "sync": []},
	{"name": "Night Freight", "sites": [2, 22, 24], "sync": []},
	{"name": "Southbank Recall", "sites": [22, 14, 24], "sync": [22, 14], "stamp": 22},
	{"name": "The Handoff", "sites": [14, 22, 24], "sync": [14, 24]},
	{"name": "Across the Water", "sites": [10, 22, 0], "sync": [10, 22]},
	{"name": "Harbor Recall", "sites": [2, 0, 24], "sync": [24, 0], "stamp": 0},
]
const CURE_TIME := 2

const DISPATCH_SHIFTS := [
	{"name": "Open the Lines", "sites": [2, 0], "sync": []},
	{},
	{"name": "Eastgate Check-In", "sites": [14], "sync": []},
	{},
	{"name": "Across the Water", "sites": [10, 22, 0], "sync": [10, 22]},
	{"name": "Harbor Recall", "sites": [2, 0, 24], "sync": [24, 0], "stamp": 0},
]
const OFFERS := [
	{"name": "Northlight Dispatch", "sites": [2, 22, 24], "sync": []},
	{"name": "Harbor Dispatch", "sites": [2, 10, 0], "sync": []},
]
const DEADLINES := [
	{"name": "Harbor Deadline", "sites": [0, 24], "sync": [0, 24], "stamp": 0},
	{"name": "Northlight Deadline", "sites": [14, 22, 24], "sync": [14, 24]},
]

var cold_storage := false
var dispatch := false
var offer := 0
var hold_available := false
var tape_age := 0

func requests() -> Array:
	if not dispatch:
		return COLD_SHIFTS if cold_storage else SHIFTS
	var schedule := DISPATCH_SHIFTS.duplicate()
	schedule[1] = OFFERS[offer]
	schedule[3] = DEADLINES[offer]
	return schedule

func tape_cures() -> bool:
	return cold_storage or dispatch

func switch_offer() -> bool:
	if not dispatch or finished() or shift != 1:
		return false
	offer = 1 - offer
	return true

func _has_hold() -> bool:
	for beat in range(1, route.size()):
		if route[beat] == route[beat - 1]:
			return true
	return false

func can_hold() -> bool:
	return not route.is_empty() and can_step(route.back())

func hold() -> bool:
	return can_hold() and step(route.back())

func _earns_favor(result: Dictionary, district: int) -> bool:
	return dispatch and shift == 1 and offer == district and result.met

func tape_ready() -> bool:
	return not tape.is_empty() and (not tape_cures() or tape_age >= CURE_TIME)

func _next_tape_age() -> int:
	if record_tape:
		return 1
	return 0 if use_tape or tape.is_empty() else tape_age + 1

var shift := 0
var integrity := 3
var cleared := 0
var route: Array[int] = []
var echo: Array[int] = []
var rotations := ROTATIONS
var echo_rotated := false
var tape: Array[int] = []
var use_tape := false
var record_tape := false

func echo_source() -> Array[int]:
	return tape if use_tape else echo

func toggle_tape() -> bool:
	if finished() or not tape_ready():
		return false
	use_tape = not use_tape
	return true

func toggle_recording() -> bool:
	if finished():
		return false
	record_tape = not record_tape
	return true

func _next_tape() -> Array[int]:
	if record_tape:
		return route
	if use_tape:
		return []
	return tape

func toggle_rotation() -> bool:
	if finished() or echo_source().is_empty() or rotations == 0:
		return false
	echo_rotated = not echo_rotated
	return true

func echo_at(beat: int) -> int:
	var source := echo_source()
	if beat < 0 or beat >= source.size():
		return -1
	return SIDE * SIDE - 1 - source[beat] if echo_rotated else source[beat]

## Counts clean replies available after sending this draft, by next echo source.
## Evaluates each legal nonempty route, including routes shorter than four beats.
func next_options(rotated: bool = false, from_tape: bool = false) -> int:
	if finished() or shift + 1 >= requests().size() or route.is_empty():
		return 0
	var result := preview()
	if rotated and rotations - int(echo_rotated) + int(_earns_favor(result, 1)) <= 0:
		return 0
	if from_tape and tape_cures() and _next_tape_age() < CURE_TIME:
		return 0
	var source := _next_tape() if from_tape else route
	if source.is_empty() or integrity <= int(result.damage):
		return 0
	var probe = get_script().new()
	probe.shift = shift + 1
	probe.cold_storage = cold_storage
	probe.dispatch = dispatch
	probe.offer = offer
	probe.hold_available = (hold_available and not _has_hold()) or _earns_favor(result, 0)
	probe.echo_rotated = rotated
	if from_tape:
		probe.tape.assign(source)
		probe.tape_age = _next_tape_age()
		probe.use_tape = true
	else:
		probe.echo.assign(source)
	probe.echo_rotated = rotated
	return probe._count_clean_routes()

func _count_clean_routes() -> int:
	var count := 0
	if not route.is_empty() and preview().damage == 0:
		count = 1
	for tile in SIDE * SIDE:
		if step(tile):
			count += _count_clean_routes()
			undo()
	return count

func finished() -> bool:
	return shift == requests().size() or integrity == 0

func can_step(tile: int) -> bool:
	if finished() or route.size() == BEATS or tile < 0 or tile >= SIDE * SIDE or tile in BLOCKED:
		return false
	var from := ORIGIN if route.is_empty() else route.back() as int
	if tile == from:
		return hold_available and not route.is_empty() and not _has_hold()
	@warning_ignore("integer_division")
	return absi(from % SIDE - tile % SIDE) + absi(from / SIDE - tile / SIDE) == 1

func step(tile: int) -> bool:
	if not can_step(tile):
		return false
	route.append(tile)
	return true

func undo() -> void:
	if not finished() and not route.is_empty():
		route.pop_back()

func preview() -> Dictionary:
	if finished():
		return {}
	var request: Dictionary = requests()[shift]
	var powered: Dictionary = {}
	var sync_pair: Array = request.sync
	var synced := sync_pair.is_empty()
	var collisions: Array[int] = []
	var stamp: int = request.get("stamp", -1)
	var accepted := stamp < 0
	for beat in BEATS:
		var live := route[beat] if beat < route.size() else -1
		var memory := echo_at(beat)
		if live >= 0 and live == memory:
			collisions.append(beat + 1)
			continue
		if stamp >= 0 and memory == stamp and use_tape and tape_ready():
			accepted = true
		for tile in [live, memory]:
			if tile in request.sites:
				powered[tile] = true
		if not sync_pair.is_empty() and live in sync_pair and memory in sync_pair:
			synced = true
	var met: bool = powered.size() == request.sites.size() and synced and accepted
	return {"powered": powered, "synced": synced, "accepted": accepted, "collisions": collisions,
		"met": met, "damage": int(not met) + int(not collisions.is_empty())}

func transmit() -> Dictionary:
	if finished() or route.is_empty():
		return {}
	var result := preview()
	cleared += int(result.met)
	integrity = maxi(0, integrity - int(result.damage))
	rotations += int(_earns_favor(result, 1)) - int(echo_rotated)
	hold_available = (hold_available and not _has_hold()) or _earns_favor(result, 0)
	echo_rotated = false
	tape_age = _next_tape_age()
	if record_tape:
		tape.assign(route)
	elif use_tape:
		tape.clear()
	use_tape = false
	record_tape = false
	echo.assign(route)
	route.clear()
	shift += 1
	return result

func won() -> bool:
	return finished() and integrity > 0 and cleared >= GOAL
