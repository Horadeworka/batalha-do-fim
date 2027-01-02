extends RefCounted

const Nickname = preload("apelido.gd")
const Skills = preload("../balanceamento/habilidades.gd")
const DEFAULT_PATH := "user://perfil.cfg"
const SECTION := "perfil"
const KEY := "nickname"
const SKILLS_KEY := "habilidades"

var _path: String

func _init(path := DEFAULT_PATH) -> void:
	_path = path

func load_nickname() -> String:
	var config := ConfigFile.new()
	if config.load(_path) != OK:
		return ""
	var nickname: Variant = config.get_value(SECTION, KEY, "")
	if nickname is String and Nickname.valid(nickname):
		return nickname
	return ""

func save_nickname(nickname: String) -> Error:
	if not Nickname.valid(nickname):
		return ERR_INVALID_PARAMETER
	return save_value(KEY,nickname)

func load_skills() -> Dictionary:
	var config := ConfigFile.new()
	if config.load(_path)!=OK: return {}
	return Skills.profile_allocations(config.get_value(SECTION,SKILLS_KEY,{}))

func save_skills(allocations: Dictionary) -> Error:
	return save_value(SKILLS_KEY,Skills.profile_allocations(allocations))

func save_value(key: String, value: Variant) -> Error:
	var config := ConfigFile.new()
	var read_error := config.load(_path)
	if read_error == ERR_PARSE_ERROR:
		config.clear()
	elif read_error != OK and read_error != ERR_FILE_NOT_FOUND:
		return read_error
	if config.has_section_key(SECTION,key):
		var previous: Variant = config.get_value(SECTION,key)
		if typeof(previous)==typeof(value) and previous==value: return OK
	config.set_value(SECTION,key,value)
	var temporary_path := "%s.%d.tmp" % [_path, OS.get_process_id()]
	var write_error := config.save(temporary_path)
	if write_error == OK:
		write_error = DirAccess.rename_absolute(temporary_path, _path)
	if write_error != OK and FileAccess.file_exists(temporary_path):
		DirAccess.remove_absolute(temporary_path)
	return write_error
