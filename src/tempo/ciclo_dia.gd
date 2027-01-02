extends RefCounted

enum Period { DAWN, DAY, DUSK, NIGHT }
enum Alignment { NEUTRAL, LAWFUL, CHAOTIC }

const NAMES = ["Amanhecer","Dia","Anoitecer","Noite"]
const ENDS = [60.0,180.0,240.0,360.0]
const LENGTH = ENDS[Period.NIGHT]
const BONUSES = [0.0,0.25,0.0,-0.25]

static func seconds(elapsed: float) -> float:
	return fposmod(elapsed,LENGTH)

static func phase(elapsed: float) -> Period:
	var time := seconds(elapsed)
	for i in ENDS.size():
		if time<ENDS[i]: return i as Period
	return Period.DAWN

static func damage_bonus(elapsed: float) -> float:
	return BONUSES[phase(elapsed)]

static func damage_multiplier(alignment: Alignment, lawful_bonus: float) -> float:
	match alignment:
		Alignment.LAWFUL: return 1.0+lawful_bonus
		Alignment.CHAOTIC: return 1.0-lawful_bonus
		_: return 1.0
