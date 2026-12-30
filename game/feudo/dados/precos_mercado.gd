class_name PrecosMercado
extends Resource

@export_group("Venda")

@export_range(1, 1000, 1, "or_greater") var madeira := 2
@export_range(1, 1000, 1, "or_greater") var pedra := 2
@export_range(1, 1000, 1, "or_greater") var ferro := 3
@export_range(1, 1000, 1, "or_greater") var comida := 1

@export_group("Compra")
@export_range(1, 1000, 1, "or_greater") var compra_madeira := 3
@export_range(1, 1000, 1, "or_greater") var compra_pedra := 3
@export_range(1, 1000, 1, "or_greater") var compra_ferro := 4
@export_range(1, 1000, 1, "or_greater") var compra_comida := 2

