extends RefCounted

var port := 38426
const QUERY = "BDF1?"
var socket := PacketPeerUDP.new()
var rooms := {}
var ip := address()
var next := 0
var last_error := OK

static func address() -> String:
	var list := IP.get_local_addresses()
	list.sort()
	for a in list:
		if ":" in a or not a.is_valid_ip_address():
			continue
		if a.begins_with("10.") or a.begins_with("192.168.") or (a.begins_with("172.") and int(a.get_slice(".",1)) in range(16,32)):
			return a
	return ""

func open(host: bool) -> bool:
	close()
	ip = address()
	last_error = ERR_UNAVAILABLE if ip=="" else socket.bind(port if host else 0, "*" if host else ip)
	if last_error != OK:
		return false
	socket.set_broadcast_enabled(true)
	return true

func close():
	socket.close()
	rooms.clear()
	next = 0

func send_to(target: String, destination_port: int, message: String) -> Error:
	var err := socket.set_dest_address(target, destination_port)
	return socket.put_packet(message.to_utf8_buffer()) if err == OK else err

func poll(now: int, host: bool, advert: Dictionary) -> int:
	if not socket.is_bound():
		last_error=ERR_UNCONFIGURED
		return -1
	var changed := 0
	if not host and now >= next:
		next = now + 1500
		send_to(ip, port, QUERY)
		last_error=send_to("255.255.255.255", port, QUERY)
		if last_error != OK:
			return -1
		for key in rooms.keys():
			if now - rooms[key].seen >= 10000:
				rooms.erase(key)
				changed = 1
	for i in mini(64,socket.get_available_packet_count()):
		var packet := socket.get_packet()
		if packet.size() > 512:
			continue
		var msg := packet.get_string_from_utf8()
		if host:
			if msg == QUERY and not advert.is_empty():
				send_to(socket.get_packet_ip(),socket.get_packet_port(),"BDF1!" + JSON.stringify(advert))
		elif msg.begins_with("BDF1!"):
			var item = JSON.parse_string(msg.substr(5))
			if not item is Dictionary or not item.get("id") is String or not item.get("nick") is String:
				continue
			if item.id.length() != 16 or not item.id.is_valid_hex_number() or not preload("sala.gd").valid(item.nick):
				continue
			if not rooms.has(item.id) or rooms[item.id].ip != socket.get_packet_ip():
				changed = 1
			item.ip = socket.get_packet_ip()
			item.seen = now
			rooms[item.id] = item
	return changed
