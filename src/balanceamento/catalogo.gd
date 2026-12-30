extends RefCounted

const FILE = "res://src/balanceamento/dados.json"

static func read_catalog(issues: Array = []) -> Dictionary:
	if not FileAccess.file_exists(FILE):
		issues.append("Arquivo não encontrado.")
		return {}
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(FILE))!=OK:
		issues.append("Linha %d • %s" % [json.get_error_line(),json.get_error_message()])
		return {}
	return entries(json.data,issues)

static func entries(data, issues: Array = []) -> Dictionary:
	var result := {}
	if not data is Dictionary:
		return result
	for id in data:
		var row = data[id]
		for i in 2:
			if not row is Array or row.size() <= i or not row[i] is String or row[i].strip_edges().is_empty():
				issues.append("Catálogo %s • corrigir %s" % [id, ["nome","descrição"][i]])
				push_warning(issues.back())
				break
			if i == 1:
				if row.size() > 2 and (not row[2] is String or not row[2].is_valid_identifier()):
					issues.append("Catálogo %s • corrigir sprite" % id)
					push_warning(issues.back())
					continue
				result[id] = row
	return result
