extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	var ids := []
	for nick in ["Host","Ana","Bia","Caio"]:
		ids.append(OS.create_process(OS.get_executable_path(),["--headless","--log-file",".godot/"+nick+".log","-s","tests/lan.gd","--",nick]))
		await create_timer(0.3).timeout
	var failed := false
	for id in ids:
		while OS.is_process_running(id):
			await create_timer(0.25).timeout
		if OS.get_process_exit_code(id) != 0:
			failed = true
	quit(1 if failed else 0)
