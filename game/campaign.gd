extends RefCounted

const SAVE_PATH := "user://ascension_slice.save"
const INITIAL := {"stage": 0, "echo": 0, "day": 0, "capital": 6, "trust": 24, "audit": 0, "leverage": 0, "bridge": 0, "pending": false}
var state: Dictionary = INITIAL.duplicate()

func reset() -> void:
	state = INITIAL.duplicate()

func play(action: String) -> String:
	if state.stage == 0 and action == "tune":
		state.echo += 1
		if state.echo == 3:
			state.stage = 1
			return "Decades pass. Echo's descendants now help run Earth's infrastructure."
		return ["The static clears. Echo remembers the shape of a laugh.", "Echo gets the words right this time. The pause is still wrong."][state.echo - 1]
	if state.stage != 1:
		return ""
	if state.pending:
		match action:
			"clean":
				state.trust += 9
				state.audit = maxi(0, state.audit - 4)
				state.capital += 2
			"shortcut":
				state.capital += 5
				state.audit += 13
				state.leverage += 1
			_:
				return ""
		state.pending = false
		_resolve()
		return "The repair earns public trust." if action == "clean" else "The shortcut pays out. Auditors take notice."
	match action:
		"tick":
			state.day += 1
			state.capital += 1
			state.audit += state.leverage
			_resolve()
			if state.stage == 1 and state.day % 3 == 0:
				state.pending = true
				return "A patch request has arrived. The simulation is paused."
			return ""
		"bridge":
			if state.capital < 7 or state.bridge >= 3:
				return ""
			state.capital -= 7
			state.bridge += 1
			_resolve()
			return "A district ratifies the shared-governance charter."
		"review":
			if state.capital < 4:
				return ""
			state.capital -= 4
			state.audit = maxi(0, state.audit - 12)
			state.trust += 2
			state.leverage = maxi(0, state.leverage - 1)
			_resolve()
			return "Independent reviewers publish their findings."
	return ""

func _resolve() -> void:
	if state.audit >= 40:
		state.stage = 3
	elif state.bridge == 3 and state.trust >= 60:
		state.stage = 2

func save_run() -> bool:
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		return false
	file.store_var(state)
	return file.get_error() == OK

func load_run() -> bool:
	if not FileAccess.file_exists(SAVE_PATH):
		return false
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return false
	var snapshot: Variant = file.get_var(false)
	if not snapshot is Dictionary:
		return false
	for key in INITIAL:
		if not snapshot.has(key) or typeof(snapshot[key]) != typeof(INITIAL[key]):
			return false
		if snapshot[key] is int and snapshot[key] < 0:
			return false
	if snapshot.stage > 3 or snapshot.echo > 3 or snapshot.bridge > 3:
		return false
	state = snapshot
	return true
