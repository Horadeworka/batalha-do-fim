extends "res://src/Gerenciamento/interface/janela.gd"

const Studies = preload("res://src/Gerenciamento/pesquisas.gd")
var studies: Studies
var cards := {}
var progress := ProgressBar.new()

func setup(model: Studies) -> void:
	studies = model
	build("Academia do Feudo")
	progress.show_percentage = false
	progress.custom_minimum_size.y = 14
	body.add_child(progress)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	scroll_area(body).add_child(row)
	var branches := {}
	for tech in studies.technologies.values():
		if not branches.has(tech.branch):
			var column := VBoxContainer.new()
			column.add_theme_constant_override("separation", 10)
			row.add_child(column)
			heading(column, tech.branch)
			branches[tech.branch] = column
		var parent: VBoxContainer = branches[tech.branch]
		if not tech.requires.is_empty():
			var requirement := Label.new()
			var names := PackedStringArray()
			for required in tech.requires:
				names.append(studies.technologies[required].title)
			requirement.add_theme_color_override("font_color",Style.Hud.DIM)
			requirement.text = "↳ " + ", ".join(names)
			requirement.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			parent.add_child(requirement)
		cards[tech.id] = card(parent, research.bind(tech.id))

func research(id: String):
	var reason := studies.blocked_reason(id)
	if reason!="":
		preload("res://src/ui/erro.gd").present(self,"FEUDO-201","Falha ao iniciar pesquisa",reason,"Pesquisa: "+id)
	else:
		studies.start(id)

func refresh() -> void:
	var active := studies.active
	summary.text = "Escolha uma pesquisa disponível para melhorar o Feudo."
	progress.visible = not active.is_empty()
	if progress.visible:
		progress.value = 100 * (1 - studies.remaining / studies.duration(active))
		summary.text = "Em pesquisa   ·   %s   ·   %.1f s restantes" % [studies.technologies[active].title, studies.remaining]
	for id in cards:
		var tech: Studies.Catalog.Technology = studies.technologies[id]
		var reason := studies.blocked_reason(id)
		var action := reason if not reason.is_empty() else "Pesquisar · %.1f s" % studies.duration(id)
		cards[id].disabled = not reason.is_empty()
		cards[id].text = "%s\n\n%s\n%s\n\n%s" % [tech.title, tech.description, resources(tech.cost()), action]
