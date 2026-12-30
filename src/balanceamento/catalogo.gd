extends RefCounted

const FILE = "res://src/balanceamento/dados.json"

static func read_catalog() -> Dictionary:
	if not FileAccess.file_exists(FILE):
		return {}
	return entries(JSON.parse_string(FileAccess.get_file_as_string(FILE)))

static func entries(data) -> Dictionary:
	var result := {}
	if not data is Dictionary:
		return result
	for id in data:
		var row = data[id]
		for i in 2:
			if not row is Array or row.size() <= i or not row[i] is String or row[i].strip_edges().is_empty():
				push_warning("Catálogo %s • corrigir %s" % [id, ["nome","descrição"][i]])
				break
			if i == 1:
				if row.size() > 2 and (not row[2] is String or not row[2].is_valid_identifier()):
					push_warning("Catálogo %s • corrigir sprite" % id)
					continue
				result[id] = row
	return result
