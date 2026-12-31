extends SceneTree

const Campaign = preload("res://game/campaign.gd")

# Use an isolated XDG_DATA_HOME when opting into the save/load check.
func _initialize() -> void:
	var clean := Campaign.new()
	var risky := Campaign.new()
	for i in range(3):
		clean.play("tune")
		risky.play("tune")
	for i in range(3):
		clean.play("tick")
	if not clean.state.pending:
		_fail("Expected a pending patch after three days.")
		return
	if "--check-save" in OS.get_cmdline_user_args():
		if FileAccess.file_exists(Campaign.SAVE_PATH):
			_fail("Refusing to overwrite an existing save. Use an isolated data directory.")
			return
		var loaded := Campaign.new()
		var saved := clean.save_run()
		var restored := loaded.load_run() if saved else false
		var cleanup := DirAccess.remove_absolute(ProjectSettings.globalize_path(Campaign.SAVE_PATH)) if FileAccess.file_exists(Campaign.SAVE_PATH) else OK
		if not restored or loaded.state != clean.state or cleanup != OK:
			_fail("Pending-patch save did not round-trip cleanly.")
			return
		clean = loaded
		print("PASS: pending patch and campaign state survive save/load")
	for i in range(16):
		clean.play("clean" if clean.state.pending else "tick")
		clean.play("bridge")
	for i in range(18):
		risky.play("shortcut" if risky.state.pending else "tick")
	if clean.state.stage != 2 or risky.state.stage != 3:
		_fail("Expected both ending routes to resolve.")
		return
	print("PASS: prologue, patch timing, coexistence, audit shutdown")
	quit()

func _fail(message: String) -> void:
	printerr(message)
	quit(1)
