extends Resource

const Terrain = preload("terreno.gd")
@export var terrain: Terrain
@export_range(0,100,1,"suffix:%") var percent: int
