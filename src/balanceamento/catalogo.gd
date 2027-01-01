extends RefCounted

const FILE = "res://src/balanceamento/catalogo.tres"
const DATA = preload(FILE)

static func read_catalog(issues: Array = []) -> Dictionary:
	var rows := {}
	for item in DATA.goods:
		if item: rows[item.id]=[item.title,item.description]
	for unit in DATA.units + DATA.special:
		if unit: rows[unit.id]=[unit.title,unit.description,unit.sprite]
	return entries(rows,issues)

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
				if row.size() > 2 and not row[2] is Texture2D:
					issues.append("Catálogo %s • corrigir sprite" % id)
					push_warning(issues.back())
					continue
				result[id] = row
	return result
