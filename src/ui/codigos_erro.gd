extends RefCounted

# Identificadores publicados são permanentes. Atualize a origem quando mover a regra.
const SESSION = "src/sessao/sessao.gd"
const ROOM = "src/sessao/sala.gd"
const MENU = "src/ui/menu.gd"
const COMBAT = "src/partida/combate.gd"
const ESTATE = "game/feudo.gd"
const UI = "game/feudo/interface/"
const ORIGINS = {
	"LAN-101": SESSION+" • create / abrir descoberta UDP",
	"LAN-102": SESSION+" • create / iniciar servidor ENet",
	"LAN-103": SESSION+" • search / iniciar busca",
	"LAN-104": "src/sessao/lan.gd • poll / consultar rede",
	"LAN-105": SESSION+" • connect_room / anúncio expirado",
	"LAN-201": SESSION+" • connect_room / criar cliente ENet",
	"LAN-202": SESSION+" • _failed / conexão ENet",
	"LAN-203": SESSION+" • _connected / enviar pedido",
	"LAN-204": SESSION+" • _lost / desconexão antes da confirmação",
	"LAN-205": SESSION+" • _process / tempo limite de conexão",
	"LAN-206": SESSION+" • _process / tempo limite de confirmação",
	"LAN-301": SESSION+" • _lost / anfitrião sem resposta",
	"LAN-302": SESSION+" • _mark / participante sem resposta",
	"LAN-303": SESSION+" • _process / remoção por inatividade",
	"LAN-304": SESSION+" • _process / perda do anfitrião",
	"LAN-305": SESSION+" • _lost / desconexão ENet",
	"SALA-101": ROOM+" • admit / apelido inválido",
	"SALA-102": ROOM+" • admit / preparação iniciada",
	"SALA-103": ROOM+" • admit / apelido em uso",
	"SALA-104": ROOM+" • admit / vaga reservada",
	"SALA-105": ROOM+" • admit / lotação",
	"SALA-106": SESSION+" • _join / ID de sala divergente",
	"SALA-200": SESSION+" • _finish / encerramento sem código remoto",
	"SALA-201": SESSION+" • leave / fechamento pelo anfitrião",
	"SALA-202": SESSION+" • _join / reconexão em outro dispositivo",
	"SALA-301": SESSION+" • _remove / saída durante a carga",
	"SALA-302": SESSION+" • _process / tempo limite de carga",
	"SALA-400": SESSION+" • _room_error / aviso sem código remoto",
	"SALA-401": ROOM+" • edit_bot / alteração recusada",
	"SALA-402": ROOM+" • act / revisão desatualizada",
	"SALA-403": ROOM+" • act / operação não permitida",
	"MENU-101": MENU+" • choose / validação do apelido",
	"MENU-102": "src/balanceamento/catalogo.gd • read_catalog / catálogo indisponível",
	"MENU-103": "src/balanceamento/catalogo.gd • entries / dados incompletos",
	"COMB-100": COMBAT+" • execute / ordem desconhecida",
	"COMB-101": COMBAT+" • execute / formar batalhão",
	"COMB-102": COMBAT+" • execute / enviar batalhão",
	"COMB-103": COMBAT+" • execute / ordem tática",
	"FEUDO-101": ESTATE+" • _ready / validar catálogo",
	"FEUDO-102": ESTATE+" • affordable / recursos insuficientes",
	"FEUDO-103": ESTATE+" • build_house / fora da área permitida",
	"FEUDO-104": ESTATE+" • build_house / construção próxima",
	"FEUDO-105": ESTATE+" • build_house / fonte próxima",
	"FEUDO-106": ESTATE+" • build_house / casa próxima",
	"FEUDO-107": ESTATE+" • build_house / hexágono ocupado",
	"FEUDO-201": UI+"academia.gd • research",
	"FEUDO-202": UI+"treinamento.gd • train",
	"FEUDO-203": UI+"coleta.gd • build_worksite",
	"FEUDO-204": UI+"mercado.gd • buy",
	"FEUDO-205": UI+"mercado.gd • sell",
	"UI-101": "src/ui/erro.gd • copy_report / área de transferência indisponível",
	"UI-102": "src/ui/erro.gd • copy_report / falha ao verificar cópia"
}
