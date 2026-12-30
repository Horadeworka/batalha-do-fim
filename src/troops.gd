extends RefCounted

const NAMES = ["Guerreiro","Arqueiro","Lanceiro","Cavalaria","Mago","Curandeiro","Guardião"]
const COLORS = ["ff804e","b3ee54","58d3fa","ffce49","bf84ff","faffed","ff7ac9"]
const HP = [125,74,102,140,68,76,210]
const POWER = [16,12,15,19,21,13,24]
const REACH = [1,5,2,1,4,4,1]
# Redução percentual em pradaria, mata, colina e estepe
const DEF = [[23,15,18,10],[6,32,21,5],[16,12,30,9],[30,4,8,20],[9,18,14,34],[10,29,12,15],[22,20,35,18]]



class Unit:
	var net_id = 0
	var kind
	var team
	var hp
	var cell=null
	var goal=null
	var target=null
	var delay=randf()
	var boost=1.0
	var hit=0.0

static func create(kind,team):
	var unit=Unit.new()
	unit.kind=kind
	unit.team=team
	unit.hp=float(HP[kind])
	return unit
