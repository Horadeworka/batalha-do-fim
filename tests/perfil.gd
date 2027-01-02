extends SceneTree

const Profile = preload("../src/perfil/perfil.gd")

func _initialize() -> void:
	create_timer(10).timeout.connect(func(): quit(1))
	run.call_deferred()

func run() -> void:
	var path := "res://.godot/perfil-teste-%d.cfg" % OS.get_process_id()
	var profile := Profile.new(path)
	assert(profile.load_nickname().is_empty())
	assert(profile.load_skills().is_empty())
	assert(profile.save_nickname("João3") == OK)
	assert(Profile.new(path).load_nickname() == "João3")
	for invalid in ["", "ab", "Sem espaço", "NomeCom17Letras99"]:
		assert(profile.save_nickname(invalid) == ERR_INVALID_PARAMETER)
	assert(Profile.new(path).load_nickname() == "João3")

	var config := ConfigFile.new()
	config.set_value(Profile.SECTION, Profile.KEY, 123)
	config.set_value(Profile.SECTION, "outro_campo", true)
	assert(config.save(path) == OK)
	assert(profile.load_nickname().is_empty())
	assert(profile.save_nickname("Ana7") == OK)
	assert(config.load(path) == OK and config.get_value(Profile.SECTION, "outro_campo"))
	var builds := {"CombatPlayer":{march=2,maneuver=2,gate=1},"MngPlayer":{supplies=2,treasury=1}}
	assert(profile.save_skills(builds)==OK)
	assert(Profile.new(path).load_skills()==builds and profile.load_nickname()=="Ana7")

	var scene: PackedScene = load(ProjectSettings.get_setting("application/run/main_scene"))
	var menu = scene.instantiate()
	menu.profile = Profile.new(path)
	root.add_child(menu)
	assert(menu.field.text == "Ana7")
	assert(menu.session.preferred_skills==builds)
	menu.field.text = "Lia5"
	menu.field.text_changed.emit(menu.field.text)
	menu.notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
	assert(Profile.new(path).load_nickname() == "Lia5")
	assert(Profile.new(path).load_skills()==builds)
	builds.erase("CombatPlayer")
	assert(profile.save_skills(builds)==OK and Profile.new(path).load_skills()==builds)
	menu.free()
	assert(DirAccess.remove_absolute(path) == OK)
	print("PERFIL OK")
	quit()
