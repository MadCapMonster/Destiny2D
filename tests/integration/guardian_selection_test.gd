extends Node

const MENU := "res://game/test_arena/guardian_test_arena.tscn"
const MAIN := "res://core/main/Main.tscn"

func _ready() -> void:
	call_deferred("_run")

func _run() -> void:
	var tree := get_tree()
	if ProjectSettings.get_setting("application/run/main_scene") != MENU:
		_fail("Guardian selection is not the project startup scene")
		return
	# Keep the test runner alive while the selected scenes are replaced.
	reparent(tree.root)
	for guardian_class in [&"titan", &"hunter", &"warlock"]:
		if tree.change_scene_to_file(MENU) != OK:
			_fail("Could not load the selection scene")
			return
		await tree.process_frame
		await tree.process_frame
		var buttons := tree.current_scene.find_children("*", "Button", true, false)
		var target: Button
		for button in buttons:
			if button.text.begins_with(String(guardian_class).to_upper()):
				target = button
				break
		if target == null:
			_fail("Selection button missing: " + guardian_class)
			return
		target.pressed.emit()
		await tree.create_timer(1.0).timeout
		if tree.current_scene.scene_file_path != MAIN:
			_fail("Selection did not open the main test level")
			return
		var player := tree.current_scene.get_node_or_null("Player") as Player
		if player == null or player.guardian_sprite == null:
			_fail("Selected Guardian sprite was not created: " + guardian_class)
			return
		if not tree.current_scene.get_node("ActiveLevel").get_child_count():
			_fail("The graybox level did not load")
			return
		var frames := player.guardian_sprite.sprite_frames
		var texture := frames.get_frame_texture(&"idle", 0) as AtlasTexture
		if texture == null or not texture.atlas.resource_path.ends_with(String(guardian_class) + ".png"):
			_fail("Incorrect Guardian artwork: " + guardian_class)
			return
		if texture.region.size.x >= 100:
			_fail("Idle frame includes neighboring artwork: " + guardian_class)
			return
		player.play_animation(EntityEnums.STATE.WALK)
		if player.guardian_sprite.animation != &"run":
			_fail("Walking animation was not selected")
			return
		player.play_animation(EntityEnums.STATE.JUMP)
		if player.guardian_sprite.animation != &"jump":
			_fail("Jump animation was not selected")
			return
		var start_x := player.global_position.x
		Input.action_press(&"ui_right")
		await tree.create_timer(0.3).timeout
		Input.action_release(&"ui_right")
		if player.global_position.x <= start_x:
			_fail("Player did not move right: " + guardian_class)
			return
		print("PASS: ", guardian_class)
	if tree.change_scene_to_file(MENU) != OK:
		_fail("Could not reopen the selection scene")
		return
	await tree.process_frame
	await tree.process_frame
	var option := tree.current_scene.find_child("CombatArenaOption", true, false) as CheckBox
	if option == null:
		_fail("Combat arena option is missing")
		return
	option.button_pressed = true
	var buttons := tree.current_scene.find_children("*", "Button", true, false)
	for button in buttons:
		if button.text.begins_with("HUNTER"):
			button.pressed.emit()
			break
	await tree.process_frame
	var guardian := tree.current_scene.get_node_or_null("Guardian") as DestinyGuardianController
	if tree.current_scene.scene_file_path != MENU or guardian == null or guardian.visual_sprite.sprite_frames == null:
		_fail("Combat arena selection did not activate the Guardian")
		return
	guardian.shoot()
	if tree.current_scene.get_node_or_null("Projectile") == null:
		_fail("Combat arena shooting did not create a projectile")
		return
	print("PASS: combat arena")
	if tree.change_scene_to_file(MENU) != OK:
		_fail("Could not reopen the selection scene")
		return
	await tree.process_frame
	await tree.process_frame
	var range_option := tree.current_scene.find_child("ShootingRangeOption", true, false) as CheckBox
	if range_option == null:
		_fail("Shooting range option is missing")
		return
	range_option.button_pressed = true
	for button in tree.current_scene.find_children("*", "Button", true, false):
		if button.text.begins_with("TITAN"):
			button.pressed.emit()
			break
	await tree.process_frame
	await tree.process_frame
	if tree.current_scene.scene_file_path != "res://game/test_arena/shooting_range.tscn" or Globals.selected_guardian != &"titan":
		_fail("Shooting range selection did not preserve the Guardian")
		return
	print("PASS: shooting range selection")
	tree.quit(0)

func _fail(message: String) -> void:
	push_error(message)
	get_tree().quit(1)
