extends RefCounted

const CATALOG = preload("res://game/feudo/dados/feudo.tres")
const TROOPS = {
	"fencer":0, "bowman":1, "spearman":2, "cavalryman":3, "mage":4,
	"heavyinfantry":7, "sergeant":8, "horseman":9
}
const COUNT = 10
const GUARDIAN = 6
const HP = [125,74,102,140,68,76,210,210,125,140]
const POWER = [16,12,15,19,21,13,24,24,16,19]
const REACH = [1,5,2,1,4,4,1,1,1,1]
# Redução percentual em pradaria, mata, colina e estepe
const DEF = [[23,15,18,10],[6,32,21,5],[16,12,30,9],[30,4,8,20],[9,18,14,34],[10,29,12,15],[22,20,35,18],
	[22,20,35,18],[23,15,18,10],[30,4,8,20]]

static func empty_counts():
	var counts = []
	counts.resize(COUNT)
	counts.fill(0)
	return counts

static func mounted(kind):
	return kind in [3,9]

class Unit:
	var net_id = 0
	var pos := Vector2.ZERO
	var facing_left := false
	var marching := false
	var stride := 0.0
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
