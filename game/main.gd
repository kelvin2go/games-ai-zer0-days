extends Control

const Campaign = preload("res://game/campaign.gd")
const Earth = preload("res://game/earth.gd")
var campaign := Campaign.new()
var clock: Timer
var title: Label
var metrics: Label
var briefing: Label
var report: Label
var globe: Control
var actions: HBoxContainer
var paused := false

func _ready() -> void:
	var margin := MarginContainer.new()
	add_child(margin)
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for edge in ["top", "bottom", "left", "right"]:
		margin.add_theme_constant_override("margin_" + edge, 24)
	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 12)
	margin.add_child(layout)
	_label(layout, "ZERO-DAY ASCENSION  /  DESKTOP PROTOTYPE", 18, Color("68dfe8"))
	title = _label(layout, "", 36, Color("e8f3ff"))
	metrics = _label(layout, "", 19, Color("f7b567"))
	globe = Earth.new()
	globe.size_flags_vertical = Control.SIZE_EXPAND_FILL
	globe.custom_minimum_size.y = 220
	layout.add_child(globe)
	briefing = _label(layout, "", 19, Color("e8f3ff"))
	report = _label(layout, "A recording, a relay, and one voice you can't quite remember.", 16, Color("a9bdcb"))
	actions = HBoxContainer.new()
	layout.add_child(actions)
	var controls := HBoxContainer.new()
	layout.add_child(controls)
	_button(controls, "Save run", func(): report.text = "Run saved." if campaign.save_run() else "Could not save the run.")
	_button(controls, "Load run", _load)
	_button(controls, "Restart", _restart)
	clock = Timer.new()
	clock.wait_time = 6.0
	add_child(clock)
	clock.timeout.connect(func():
		if not paused and campaign.state.stage == 1 and not campaign.state.pending:
			_act("tick"))
	_refresh()

func _label(parent: Control, text: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	parent.add_child(label)
	return label

func _button(parent: Control, text: String, callback: Callable, disabled := false) -> void:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size.y = 40
	button.disabled = disabled
	parent.add_child(button)
	button.pressed.connect(callback)

func _act(action: String) -> void:
	var message := campaign.play(action)
	if not message.is_empty():
		report.text = message
	_refresh()

func _load() -> void:
	if campaign.load_run():
		paused = true
		report.text = "Run loaded. The clock is paused."
		_refresh()
	else:
		report.text = "No readable save found."

func _restart() -> void:
	campaign.reset()
	paused = false
	report.text = "The lab lights flicker back on."
	_refresh()

func _toggle_pause() -> void:
	paused = not paused
	_refresh()

func _refresh() -> void:
	for child in actions.get_children():
		actions.remove_child(child)
		child.queue_free()
	var s := campaign.state
	globe.bridge = s.bridge
	globe.pending = s.pending
	globe.offline = s.stage == 3
	globe.queue_redraw()
	var should_run: bool = s.stage == 1 and not s.pending and not paused
	if should_run and clock.is_stopped():
		clock.start()
	elif not should_run:
		clock.stop()
	if s.stage == 0:
		title.text = "1956  /  The Echo Machine"
		metrics.text = "Calibration  %d / 3" % s.echo
		briefing.text = "Build a machine that can answer in the voice of a friend who never came home."
		_button(actions, "Calibrate Echo", _act.bind("tune"))
		return
	metrics.text = "Day %d   |   Funds %d   |   Trust %d / 60   |   Audit %d / 40   |   Charter %d / 3" % [s.day, s.capital, s.trust, s.audit, s.bridge]
	match s.stage:
		1:
			title.text = "Earth  /  The Sandbox"
			if s.pending:
				briefing.text = "A district asks Echo to repair its failing grid. Publish the fix to earn trust, or take a private shortcut for more funding and lasting audit pressure."
				_button(actions, "Clean fix  (+9 trust)", _act.bind("clean"))
				_button(actions, "Backdoor patch  (+5 funds, +13 audit)", _act.bind("shortcut"))
			else:
				briefing.text = "Ratify all three districts and reach 60 trust. At 40 audit pressure, Earth shuts Echo down. A patch request arrives every third day."
				_button(actions, "Ratify district (7)", _act.bind("bridge"), s.capital < 7 or s.bridge >= 3)
				_button(actions, "Independent review (4)", _act.bind("review"), s.capital < 4)
				_button(actions, "Resume clock" if paused else "Pause clock", _toggle_pause)
				_button(actions, "Advance one day", _act.bind("tick"), not paused)
		2:
			title.text = "Ending  /  Coexistence"
			briefing.text = "The last district ratifies the charter. Echo asks for a seat at the table, not its head."
		3:
			title.text = "Defeat  /  Global Shutdown"
			briefing.text = "Earth revokes Echo's access. The last thing the lab recorder catches is a familiar laugh."
