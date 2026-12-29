extends Node
## 截图工具：真实窗口模式下渲染菜单 / 对局 / 商店 / 记分板 / 暂停 / 结算，并保存 PNG。
## 用法：godot --path <工程> res://tools/shot_runner.tscn -- --shot --out=res://screenshots


var out_dir := "res://screenshots"


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out_dir = a.substr(6)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out_dir))
	DisplayServer.window_set_size(Vector2i(1280, 720))
	# ---------- 1. 菜单 ----------
	var menu: Control = load("res://menu.tscn").instantiate()
	get_tree().root.add_child.call_deferred(menu)
	while not menu.is_node_ready():
		await get_tree().process_frame
	await _frames(4)
	menu.sel_hero = 2
	menu.sel_diff = 1
	await _frames(3)
	await _shot("01_menu.png")
	menu.queue_free()
	await _frames(2)

	# ---------- 2. 对局 ----------
	Game.sim_mode = true
	Game.hero_id = "lingyu"
	Game.difficulty = 1
	var b = load("res://battle.tscn").instantiate()
	get_tree().root.add_child.call_deferred(b)
	while not b.is_node_ready():
		await get_tree().process_frame
	b.camera.position_smoothing_enabled = false
	await _frames(3)
	_ff(b, 12.0)
	await _frames(3)
	print("DBG player=%s cam=%s screen_center=%s zoom=%s win=%s" % [str(b.player.position), str(b.camera.position), str(b.camera.get_screen_center_position()), str(b.camera.zoom), str(DisplayServer.window_get_size())])
	await _shot("02_battle_start.png")
	_ff(b, 46.0)
	await _frames(3)
	await _shot("03_battle_lane.png")
	_ff(b, 55.0)
	await _frames(3)
	await _shot("04_battle_fight.png")
	# 商店
	b.shop_open = true
	await _frames(2)
	await _shot("05_shop.png")
	b.shop_open = false
	# 记分板
	b.scoreboard_open = true
	await _frames(2)
	await _shot("06_scoreboard.png")
	b.scoreboard_open = false
	# 暂停
	b.paused = true
	await _frames(2)
	await _shot("07_pause.png")
	b.paused = false
	# 推进到结束
	var guard := 0
	while not b.over and guard < 60 * 1150:
		b._process(1.0 / 60.0)
		guard += 1
	await _frames(4)
	await _shot("08_result.png")
	# 清理测试存档
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://canyon_clash.cfg"))
	print("SHOT_DONE time=%.1f over=%s winner=%d kills=%s" % [b.time, str(b.over), b.winner, str(b.kills)])
	get_tree().quit()


func _ff(b, secs: float) -> void:
	var n: int = int(secs * 60.0)
	for i in n:
		if b.over:
			return
		b._process(1.0 / 60.0)


func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _shot(file_name: String) -> void:
	await RenderingServer.frame_post_draw
	var img: Image = get_viewport().get_texture().get_image()
	var path: String = out_dir.path_join(file_name)
	img.save_png(path)
	print("SHOT %s %dx%d" % [ProjectSettings.globalize_path(path), img.get_width(), img.get_height()])