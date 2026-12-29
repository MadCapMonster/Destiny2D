extends RefCounted

# These are artwork bounds, not a regular grid: each row has different spacing.
const FRAME_SPANS := {
	&"hunter": {
		&"idle": [225, 285, 343, 401, 459, 518, 578, 637, 694, 753, 812, 872, 930, 991, 1051, 1116],
		&"run": [215, 292, 335, 414, 452, 528, 571, 648, 690, 767, 811, 892, 937, 1013, 1058, 1137],
		&"jump": [219, 280, 318, 375, 404, 469, 500, 563],
		&"double_jump": [235, 295, 333, 398, 433, 501, 538, 609],
		&"shoot": [226, 305, 331, 417, 436, 528, 550, 660],
	},
	&"titan": {
		&"idle": [201, 264, 317, 380, 432, 495, 547, 611, 664, 726, 779, 841, 894, 957, 1009, 1073],
		&"run": [196, 274, 311, 386, 428, 509, 541, 622, 659, 743, 774, 855, 889, 966, 1007, 1083],
		&"jump": [205, 262, 304, 370, 404, 472, 506, 576],
		&"double_jump": [201, 263, 300, 370, 400, 472, 501, 576],
		&"shoot": [213, 288, 322, 398, 429, 519, 540, 668],
	},
	&"warlock": {
		&"idle": [203, 259, 310, 366, 418, 470, 523, 579, 627, 687, 736, 795, 845, 903, 953, 1009],
		&"run": [192, 273, 304, 382, 418, 494, 524, 603, 631, 713, 745, 823, 857, 933, 967, 1043],
		&"jump": [218, 273, 307, 364, 397, 449, 481, 528],
		&"double_jump": [233, 299, 326, 395, 418, 489, 511, 582, 606, 677, 702, 769],
		&"shoot": [220, 293, 324, 397, 426, 513, 533, 663],
	},
}

const ROW_BOUNDS := {
	&"idle": Vector2i(0, 105),
	&"run": Vector2i(106, 194),
	&"jump": Vector2i(194, 269),
	&"double_jump": Vector2i(269, 354),
	&"shoot": Vector2i(486, 551),
}

static func create(guardian_class: StringName, sheet: Texture2D) -> SpriteFrames:
	assert(FRAME_SPANS.has(guardian_class), "Unknown guardian class")
	var frames := SpriteFrames.new()
	frames.remove_animation(&"default")
	for animation in FRAME_SPANS[guardian_class]:
		frames.add_animation(animation)
		frames.set_animation_speed(animation, 8.0)
		var spans: Array = FRAME_SPANS[guardian_class][animation]
		var row: Vector2i = ROW_BOUNDS[animation]
		for i in range(0, spans.size(), 2):
			var left: int = spans[i] - 3
			var width: int = spans[i + 1] - spans[i] + 7
			var height := row.y - row.x
			var atlas := AtlasTexture.new()
			atlas.atlas = sheet
			atlas.region = Rect2(left, row.x, width, height)
			atlas.margin = Rect2((140 - width) / 2.0, 105 - height, 140 - width, 105 - height)
			frames.add_frame(animation, atlas)
	return frames
