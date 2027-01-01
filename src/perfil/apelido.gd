extends RefCounted

static var _format := RegEx.create_from_string("\\A[\\p{L}\\p{N}]{3,16}\\z")

static func valid(nickname: String) -> bool:
	return _format.search(nickname) != null
