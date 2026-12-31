extends Control

const Relay = preload("res://game/relay.gd")
const INK := Color("e6f2fc")
const DIM := Color("9daec6")
const LIVE := Color("72f6d2")
const ECHO := Color("c9a3ff")
const WARN := Color("ffc380")
const GRID_COLORS := ["19263c", "101626", "243b51", "293049"]
const SITE_NAMES := {0: "Harbor", 2: "Northlight", 4: "Observatory", 10: "Westgate", 12: "Relay", 14: "Eastgate", 22: "Southbank", 24: "Tidelock"}

var model := Relay.new()
var tiles: Array[Button] = []
var score: Label
var request_title: Label
var request_text: Label
var forecast: Label
var next_shift: Label
var log_line: Label
var send: Button
var undo: Button
var clear: Button
var restart: Button
var campaign_button: Button
var rotate_echo: Button
var play_tape: Button
var record_tape: Button
var offer_button: Button
var hold_button: Button
var beat_lamps: Array[Label] = []
var broadcasting := false

func _ready() -> void:
	var padding := MarginContainer.new()
	add_child(padding)
	padding.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for edge in ["top", "bottom", "left", "right"]:
		padding.add_theme_constant_override("margin_" + edge, 26)
	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 12)
	padding.add_child(layout)
	label(layout, "ZERO-DAY ASCENSION    /    01    /    NIGHT SHIFT", 14, LIVE)
	var masthead := HBoxContainer.new()
	layout.add_child(masthead)
	var heading := label(masthead, "Echo Relay", 42, INK)
	heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	score = label(masthead, "", 16, INK)
	var dispatch := HBoxContainer.new()
	layout.add_child(dispatch)
	var tagline := label(dispatch, "Today's route is tomorrow's echo. Save a tape to bring back an older route.", 17, DIM)
	tagline.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	campaign_button = button(dispatch, "", _switch_campaign)
	campaign_button.tooltip_text = "Switch campaigns and start a new run."
	var content := HBoxContainer.new()
	content.add_theme_constant_override("separation", 22)
	content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	layout.add_child(content)
	var grid := GridContainer.new()
	grid.columns = Relay.SIDE
	grid.custom_minimum_size.x = 548
	grid.add_theme_constant_override("h_separation", 5)
	grid.add_theme_constant_override("v_separation", 5)
	content.add_child(grid)
	for id in range(Relay.SIDE * Relay.SIDE):
		var tile := button(grid, "", _step.bind(id))
		tile.focus_mode = Control.FOCUS_NONE
		tile.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tile.size_flags_vertical = Control.SIZE_EXPAND_FILL
		tile.custom_minimum_size = Vector2(100, 65)
		tile.add_theme_font_size_override("font_size", 14)
		tiles.append(tile)
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", box(Color("141f32"), Color("3c4c68"), 16))
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_child(panel)
	var readout := VBoxContainer.new()
	readout.add_theme_constant_override("separation", 10)
	panel.add_child(readout)
	label(readout, "DISTRICT REQUEST", 13, LIVE)
	request_title = label(readout, "", 25, INK)
	request_text = label(readout, "", 16, INK)
	forecast = label(readout, "", 15, LIVE)
	next_shift = label(readout, "", 14, ECHO)
	offer_button = button(readout, "", _switch_offer)
	hold_button = button(readout, "Hold one beat / H", _hold)
	hold_button.tooltip_text = "Repeat the last tile for one beat. The favor is spent only when you transmit."
	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	readout.add_child(spacer)
	label(readout, "L = live pulse     E = last shift's echo\nSame tile + same beat cancels both pulses. Interference and missed requests each cost 1 integrity. Tape replaces the last shift’s echo for one broadcast. Record to save this route, even while playing an old tape.", 14, DIM)
	var timeline := HBoxContainer.new()
	timeline.add_theme_constant_override("separation", 8)
	layout.add_child(timeline)
	for beat in Relay.BEATS:
		var cell := PanelContainer.new()
		cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cell.add_theme_stylebox_override("panel", box(Color("141f32"), Color("3c4c68"), 5))
		timeline.add_child(cell)
		var lamp := label(cell, "", 13, DIM)
		lamp.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		beat_lamps.append(lamp)
	var commands := HBoxContainer.new()
	commands.add_theme_constant_override("separation", 8)
	layout.add_child(commands)
	send = button(commands, "Transmit  /  Enter", _transmit)
	send.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	undo = button(commands, "Undo  /  Backspace", _undo)
	clear = button(commands, "Clear route", _clear)
	rotate_echo = button(commands, "Rotate echo  /  R", _rotate_echo)
	play_tape = button(commands, "Play tape / T", _play_tape)
	record_tape = button(commands, "Record / C", _record_tape)
	restart = button(commands, "Restart", _restart)
	rotate_echo.tooltip_text = "Turn the selected echo 180° without changing its timing. Only transmitting spends a charge."
	record_tape.tooltip_text = "Arm recording: transmitting saves your live route and replaces any old tape."
	log_line = label(layout, "", 15, DIM)
	log_line.custom_minimum_size.y = 42
	_restart()

func box(fill: Color, border: Color, padding: int = 8) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(1)
	style.set_corner_radius_all(8)
	for side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
		style.set_content_margin(side, padding)
	return style

func label(parent: Control, text: String, points: int, color: Color) -> Label:
	var node := Label.new()
	node.text = text
	node.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	node.add_theme_font_size_override("font_size", points)
	node.add_theme_color_override("font_color", color)
	parent.add_child(node)
	return node

func button(parent: Control, text: String, callback: Callable) -> Button:
	var node := Button.new()
	node.text = text
	node.custom_minimum_size.y = 41
	node.add_theme_stylebox_override("normal", box(Color("243b51"), LIVE))
	node.add_theme_stylebox_override("hover", box(Color("304c62"), INK))
	node.add_theme_stylebox_override("pressed", box(Color("365765"), LIVE))
	node.add_theme_stylebox_override("disabled", box(Color("151c2c"), Color("2b374a")))
	node.add_theme_color_override("font_disabled_color", DIM)
	node.pressed.connect(callback)
	parent.add_child(node)
	return node

func _switch_campaign() -> void:
	if not broadcasting:
		_start(not model.cold_storage and not model.dispatch, model.cold_storage)

func _restart() -> void:
	_start(model.cold_storage, model.dispatch)

func _start(cold: bool, dispatch: bool) -> void:
	if broadcasting:
		return
	model = Relay.new()
	model.cold_storage = cold
	model.dispatch = dispatch
	log_line.text = "Start at Relay. Click an adjacent tile or use arrow keys to plot up to four beats. Clear five of six requests to win."
	if cold:
		log_line.text = "Record early: a new tape cannot play on the next shift. Two recalls require a tape at a specific site."
	if dispatch:
		log_line.text = "Record early. On shift 2, choose who to help. The other district returns on shift 4."
	_refresh()

func _switch_offer() -> void:
	if not broadcasting and model.switch_offer():
		_refresh()

func _hold() -> void:
	if not broadcasting and model.hold():
		_refresh()

func _step(tile: int) -> void:
	if broadcasting:
		return
	if model.step(tile):
		_refresh()

func _undo() -> void:
	if broadcasting:
		return
	model.undo()
	_refresh()

func _clear() -> void:
	if broadcasting:
		return
	model.route.clear()
	_refresh()

func _rotate_echo() -> void:
	if not broadcasting and model.toggle_rotation():
		_refresh()

func _play_tape() -> void:
	if not broadcasting and model.toggle_tape():
		_refresh()

func _record_tape() -> void:
	if not record_tape.disabled and model.toggle_recording():
		_refresh()

func _transmit() -> void:
	if broadcasting or model.finished() or model.route.is_empty():
		return
	var shift_name: String = model.requests()[model.shift].name
	broadcasting = true
	_refresh()
	for beat in maxi(model.route.size(), model.echo_source().size()):
		var live := _beat_tile(model.route, beat)
		var echo := model.echo_at(beat)
		var collision := live >= 0 and live == echo
		var tint := WARN if collision else INK
		_draw_timeline(beat)
		if live >= 0:
			_pulse(live, WARN if collision else LIVE)
		if echo >= 0 and not collision:
			_pulse(echo, ECHO)
		log_line.text = "Broadcasting beat %d  ·  %s" % [beat + 1, "interference" if collision else "live and echo in motion" if live >= 0 and echo >= 0 else "one signal in motion"]
		log_line.modulate = tint
		await get_tree().create_timer(0.27).timeout
	var recorded := model.record_tape
	var replayed := model.use_tape
	var result := model.transmit()
	broadcasting = false
	log_line.modulate = Color.WHITE
	log_line.text = "%s: %s%s. %s" % [shift_name, "request cleared" if result.met else "request missed",
		" · interference" if not result.collisions.is_empty() else "",
		"The broadcast is over." if model.finished() else "New tape recorded." if recorded else "Tape spent." if replayed else "Your route is now the echo."]
	_refresh()

func _input(event: InputEvent) -> void:
	if broadcasting or not event is InputEventKey or not event.pressed or event.echo or model.finished():
		return
	var from: int = Relay.ORIGIN if model.route.is_empty() else model.route.back()
	var target := -1
	match event.keycode:
		KEY_UP: target = from - Relay.SIDE
		KEY_DOWN: target = from + Relay.SIDE
		KEY_LEFT: target = from - 1
		KEY_RIGHT: target = from + 1
		KEY_BACKSPACE: _undo()
		KEY_R: _rotate_echo()
		KEY_T: _play_tape()
		KEY_C: _record_tape()
		KEY_H: _hold()
		KEY_ENTER, KEY_KP_ENTER: _transmit()
		_: return
	if target >= 0:
		_step(target)
	get_viewport().set_input_as_handled()

func _names(ids: Array) -> String:
	var names: PackedStringArray = []
	for id in ids:
		names.append(SITE_NAMES[id])
	return ", ".join(names)

func _marks(route: Array[int], id: int, prefix: String) -> String:
	var marks: PackedStringArray = []
	for beat in route.size():
		if route[beat] == id:
			marks.append(prefix + str(beat + 1))
	return " ".join(marks)

func _beat_tile(path: Array[int], beat: int) -> int:
	return path[beat] if beat < path.size() else -1

func _tile_caption(tile: int) -> String:
	if tile < 0:
		return "—"
	@warning_ignore("integer_division")
	return SITE_NAMES.get(tile, "%s%d" % ["ABCDE"[tile % Relay.SIDE], tile / Relay.SIDE + 1])

func _draw_timeline(active: int = -1) -> void:
	for beat in beat_lamps.size():
		var live := _beat_tile(model.route, beat)
		var echo := model.echo_at(beat)
		var collision := live >= 0 and live == echo
		var lamp := beat_lamps[beat]
		lamp.text = "BEAT %d%s\nL %s  /  E %s" % [beat + 1, "  ×" if collision else "", _tile_caption(live), _tile_caption(echo)]
		var accent := WARN if collision else LIVE if beat == active else DIM
		lamp.add_theme_color_override("font_color", accent)
		lamp.get_parent().add_theme_stylebox_override("panel", box(Color("243b51") if beat == active else Color("141f32"), accent if beat == active or collision else Color("3c4c68"), 5))

func _pulse(id: int, color: Color) -> void:
	var tile := tiles[id]
	var base: StyleBox = tile.get_theme_stylebox("disabled")
	tile.add_theme_stylebox_override("disabled", box(color.darkened(0.72), color, 2))
	var tween := create_tween()
	tween.tween_interval(0.23)
	tween.tween_callback(func() -> void: tile.add_theme_stylebox_override("disabled", base))

func _refresh() -> void:
	_draw_timeline()
	var done := model.finished()
	var request: Dictionary = {} if done else model.requests()[model.shift]
	var result := model.preview()
	score.text = "SHIFT %d / %d     CLEARED %d / %d     INTEGRITY %d / 3" % [mini(model.shift + 1, model.requests().size()), model.requests().size(), model.cleared, Relay.GOAL, model.integrity]
	restart.disabled = broadcasting
	campaign_button.disabled = broadcasting
	campaign_button.text = "Campaign: %s" % ("District Dispatch" if model.dispatch else "Cold Storage" if model.cold_storage else "Night Shift")
	offer_button.visible = model.dispatch and not done and model.shift == 1
	offer_button.disabled = broadcasting
	offer_button.text = "View offer: %s" % ("Harbor" if model.offer == 0 else "Northlight")
	hold_button.visible = not done and model.hold_available
	hold_button.disabled = broadcasting or not model.can_hold()
	rotate_echo.disabled = broadcasting or done or model.echo_source().is_empty() or model.rotations == 0
	rotate_echo.text = "%s / R (%d left)" % ["Unrotate" if model.echo_rotated else "Rotate echo", model.rotations]
	play_tape.disabled = broadcasting or done or not model.tape_ready()
	play_tape.text = "Use last / T" if model.use_tape else "Play tape / T"
	if model.tape_cures() and not model.tape.is_empty() and not model.tape_ready():
		play_tape.text = "Tape curing"
	var taped_beats := PackedStringArray()
	for tile in model.tape:
		taped_beats.append(_tile_caption(tile))
	play_tape.tooltip_text = "Tape: " + ("empty" if taped_beats.is_empty() else " → ".join(taped_beats))
	record_tape.disabled = broadcasting or done or model.shift == model.requests().size() - 1
	record_tape.text = "Recording / C" if model.record_tape else "Record / C"
	send.disabled = broadcasting or done or model.route.is_empty()
	undo.disabled = send.disabled
	clear.disabled = send.disabled
	if done:
		request_title.text = "Signal restored" if model.won() else "The relay goes quiet"
		request_text.text = "%d requests cleared. %d integrity left." % [model.cleared, model.integrity]
		forecast.text = "Earth heard both voices." if model.won() else "Keep the relay alive and clear at least five requests."
		forecast.modulate = LIVE if model.won() else WARN
		next_shift.text = "Restart to try a different sequence."
	else:
		request_title.text = request.name
		request_text.text = "Power: " + _names(request.sites)
		if not request.sync.is_empty():
			request_text.text += "\nSame beat: " + _names(request.sync)
		if request.has("stamp"):
			request_text.text += "\nTape must power %s." % _tile_caption(request.stamp)
		if model.dispatch and model.shift == 1:
			request_text.text += "\nFavor: %s\nShift 4: %s" % [
				"Hold one beat" if model.offer == 0 else "+1 rotation charge",
				"Harbor needs tape at beat 4" if model.offer == 0 else "Northlight needs a synchronized pair"]
		var misses: Array[int] = []
		for id in request.sites:
			if not result.powered.has(id):
				misses.append(id)
		forecast.text = "PROJECTION    %d / %d beats plotted" % [model.route.size(), Relay.BEATS]
		if result.met:
			forecast.text += "\nRequest satisfied."
		if not misses.is_empty():
			forecast.text += "\nStill dark: " + _names(misses)
		if not result.accepted:
			forecast.text += "\nTape delivery missing."
		if not result.synced:
			forecast.text += "\nPair not synchronized."
		if not result.collisions.is_empty():
			forecast.text += "\nInterference on beat(s): " + str(result.collisions)
		forecast.modulate = LIVE if result.damage == 0 else WARN
		next_shift.text = "No requests after this shift."
		if model.shift + 1 < model.requests().size():
			var upcoming: Dictionary = model.requests()[model.shift + 1]
			next_shift.text = "NEXT SHIFT  /  " + _names(upcoming.sites)
			if model.dispatch and model.shift == 0:
				next_shift.text = "NEXT SHIFT / CHOOSE A DISPATCH\nNorthlight: " + _names(Relay.OFFERS[0].sites) + "\nHarbor: " + _names(Relay.OFFERS[1].sites)
			if not upcoming.sync.is_empty():
				next_shift.text += "\nSame beat: " + _names(upcoming.sync)
			if upcoming.has("stamp"):
				next_shift.text += "\nTape delivery: %s" % _tile_caption(upcoming.stamp)
			if not model.route.is_empty() and not (model.dispatch and model.shift == 0):
				if model.integrity <= int(result.damage):
					next_shift.text += "\nThis broadcast would end the run."
				else:
					var normal := model.next_options()
					var turned := model.next_options(true)
					var taped := model.next_options(false, true)
					var turned_tape := model.next_options(true, true)
					if normal + turned + taped + turned_tape == 0:
						next_shift.text += "\nThis draft leaves no clean reply."
					else:
						next_shift.text += "\nClean replies: %d echo · %d tape" % [normal, taped]
						if model.rotations - int(model.echo_rotated) > 0 or turned + turned_tape > 0:
							next_shift.text += "\nWith rotation: %d echo · %d tape" % [turned, turned_tape]
	var effective_echo: Array[int] = []
	for beat in model.echo_source().size():
		effective_echo.append(model.echo_at(beat))
	for id in tiles.size():
		var tile := tiles[id]
		var live := _marks(model.route, id, "L")
		var echo := _marks(effective_echo, id, "E")
		var is_request: bool = not done and id in request.sites
		var powered: bool = is_request and result.powered.has(id)
		var available := not broadcasting and model.can_step(id)
		var tile_name := _tile_caption(id)
		if id in Relay.BLOCKED:
			tile_name = "Offline"
		var marks := (live + " " + echo).strip_edges()
		tile.text = tile_name + ("\n" + marks if not marks.is_empty() else "\nSYNC" if is_request and id in request.sync else "\nNEED" if is_request else "")
		tile.disabled = not available
		var fill := Color(GRID_COLORS[0])
		if id in Relay.BLOCKED:
			fill = Color(GRID_COLORS[1])
		elif not live.is_empty() or powered:
			fill = Color(GRID_COLORS[2])
		elif not echo.is_empty():
			fill = Color(GRID_COLORS[3])
		var border := Color("3a4b65")
		if is_request and not powered:
			border = WARN
		elif not live.is_empty() or powered or id == Relay.ORIGIN:
			border = LIVE
		elif not echo.is_empty():
			border = ECHO
		tile.add_theme_stylebox_override("normal", box(fill.lightened(0.12), border, 2))
		tile.add_theme_stylebox_override("disabled", box(fill, border, 2))
		tile.add_theme_stylebox_override("hover", box(fill.lightened(0.22), INK, 2))
		tile.add_theme_color_override("font_disabled_color", border if is_request or powered else INK if not marks.is_empty() else DIM)
		tile.tooltip_text = "%s%s%s" % [tile_name, " · requested" if is_request else "", " · " + marks if not marks.is_empty() else ""]
