class_name WorldFx
extends Node2D
## 战斗层特效绘制：技能区域（火墙/陨星预警）、投射物、飘字、扩散圈、玩家施法指示器与塔范围提示。

var battle


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	if battle == null:
		return
	var t: float = battle.time
	_draw_tower_ranges()
	_draw_zones(t)
	_draw_fx(t)
	_draw_projectiles()
	_draw_player_hints()


func _draw_tower_ranges() -> void:
	var p = battle.player
	if p == null or not is_instance_valid(p) or not p.alive:
		return
	for tw in battle.towers:
		if not tw.alive or tw.team == battle.player_team:
			continue
		if tw.position.distance_to(p.position) < 1100.0:
			draw_arc(tw.position, tw.attack_range, 0.0, TAU, 64, Color(1.0, 0.35, 0.48, 0.35), 2.0)
			draw_arc(tw.position, tw.attack_range, 0.0, TAU, 64, Color(1.0, 0.35, 0.48, 0.07), 6.0)


func _zone_rect_points(z: Dictionary) -> PackedVector2Array:
	var c: Vector2 = z["center"]
	var d: Vector2 = z["dir"]
	var perp := Vector2(-d.y, d.x)
	var hl: float = float(z["length"]) * 0.5
	var ht: float = float(z["thick"]) * 0.5
	return PackedVector2Array([c - d * ht - perp * hl, c + d * ht - perp * hl, c + d * ht + perp * hl, c - d * ht + perp * hl])


func _draw_zones(t: float) -> void:
	for z in battle.zones:
		var kind: String = z["kind"]
		var col := Color(1.0, 0.45, 0.2)
		if kind == "wall":
			var pts := _zone_rect_points(z)
			var remain: float = float(z["until"]) - t
			var a: float = 0.22 + 0.08 * sin(t * 12.0)
			draw_colored_polygon(pts, Color(col.r, col.g, col.b, a))
			var loop := pts.duplicate()
			loop.append(pts[0])
			draw_polyline(loop, Color(1.0, 0.7, 0.3, 0.85), 2.0)
			if remain < 0.6:
				_z_alpha_hint(remain)
		elif kind == "meteor_warn":
			var c: Vector2 = z["pos"]
			var r: float = z["radius"]
			var left: float = maxf(float(z["until"]) - t, 0.0)
			var total: float = z["total"]
			var k: float = 1.0 - left / maxf(total, 0.01)
			draw_circle(c, r, Color(1.0, 0.35, 0.2, 0.12 + 0.14 * k))
			draw_arc(c, r, 0.0, TAU, 56, Color(1.0, 0.5, 0.3, 0.9), 3.0)
			draw_arc(c, r * 0.3, 0.0, TAU, 28, Color(1.0, 0.85, 0.5, 0.6), 2.0)
			draw_arc(c, r * k, 0.0, TAU, 48, Color(1.0, 0.9, 0.7, 0.9), 2.0)
		elif kind == "delayed_circle":
			var c2: Vector2 = z["pos"]
			var r2: float = z["radius"]
			var left2: float = maxf(float(z["until"]) - t, 0.0)
			var total2: float = z["total"]
			var k2: float = 1.0 - left2 / maxf(total2, 0.01)
			draw_circle(c2, r2, Color(1.0, 0.75, 0.35, 0.08))
			draw_arc(c2, r2, 0.0, TAU, 48, Color(1.0, 0.8, 0.45, 0.75), 2.0)
			draw_arc(c2, r2 * k2, 0.0, TAU, 40, Color(1.0, 0.95, 0.8, 0.9), 3.0)


func _z_alpha_hint(_remain: float) -> void:
	pass


func _draw_fx(t: float) -> void:
	var font: Font = battle.font
	for f in battle.fx:
		var age: float = t - float(f["t0"])
		var dur: float = float(f["dur"])
		if age < 0.0 or age > dur:
			continue
		var k: float = clampf(age / dur, 0.0, 1.0)
		var col: Color = f["color"]
		var kind: String = f["kind"]
		if kind == "ring":
			var r: float = lerpf(float(f["r0"]), float(f["r1"]), k)
			draw_arc(f["pos"], r, 0.0, TAU, 32, Color(col.r, col.g, col.b, col.a * (1.0 - k)), float(f.get("w", 3.0)))
		elif kind == "boom":
			var r2: float = float(f["r"]) * minf(1.0, k * 2.2)
			draw_circle(f["pos"], r2, Color(col.r, col.g, col.b, 0.35 * (1.0 - k)))
			draw_arc(f["pos"], r2, 0.0, TAU, 40, Color(col.r, col.g, col.b, 0.9 * (1.0 - k)), 3.0)
		elif kind == "text":
			var p: Vector2 = f["pos"] + Vector2(0, -34.0 * k)
			var a: float = 1.0 if k < 0.65 else (1.0 - (k - 0.65) / 0.35)
			var sz: int = int(f.get("size", 15))
			var txt: String = str(f["txt"])
			var w: float = font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x
			draw_string_outline(font, p - Vector2(w * 0.5, 0), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, sz, 4, Color(0.02, 0.03, 0.06, a))
			draw_string(font, p - Vector2(w * 0.5, 0), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, sz, Color(col.r, col.g, col.b, a))
		elif kind == "line":
			var a2: float = 1.0 - k
			draw_line(f["a"], f["b"], Color(col.r, col.g, col.b, col.a * a2), float(f.get("w", 3.0)))
		elif kind == "cast":
			draw_arc(f["pos"], float(f["r"]), 0.0, TAU, 28, Color(col.r, col.g, col.b, 0.6 * (1.0 - k)), 2.0)
		elif kind == "pillar":
			# 回城光柱
			draw_column(f["pos"], 26.0, 120.0, Color(col.r, col.g, col.b, 0.5 * (1.0 - k)))
		elif kind == "dash":
			draw_line(f["a"], f["b"], Color(col.r, col.g, col.b, 0.7 * (1.0 - k)), 10.0 * (1.0 - k) + 2.0)


func draw_column(pos: Vector2, w: float, h: float, c: Color) -> void:
	draw_colored_polygon(PackedVector2Array([pos + Vector2(-w, 0), pos + Vector2(w, 0), pos + Vector2(w * 0.5, -h), pos + Vector2(-w * 0.5, -h)]), c)


func _draw_projectiles() -> void:
	for p in battle.projectiles:
		var pos: Vector2 = p["pos"]
		var col: Color = p["color"]
		var r: float = p["radius"]
		if p["target"] != null:
			draw_line(pos - p["dir"] * (r * 2.0), pos, Color(col.r, col.g, col.b, 0.35), r * 1.1)
		else:
			draw_line(pos - p["dir"] * (r * 4.5), pos, Color(col.r, col.g, col.b, 0.35), r * 1.2)
		draw_circle(pos, r, col)
		draw_circle(pos, r * 0.45, Color(1, 1, 1, 0.8))


func _draw_player_hints() -> void:
	var p = battle.player
	if p == null or not is_instance_valid(p) or not p.alive:
		return
	# 普攻范围
	draw_arc(p.position, p.eff_range() + p.radius, 0.0, TAU, 48, Color(1, 1, 1, 0.16), 1.5)
	var slot: int = battle.aim_slot
	if slot < 0:
		return
	var aim: Vector2 = p.position + battle.aim_dir * 10.0
	var col := Color(0.4, 0.9, 1.0, 0.75)
	if slot == 3:
		var sd: Dictionary = Data.SUMMONERS[p.summoner]
		if sd["type"] == "flash":
			var endp: Vector2 = p.position + battle.aim_dir * float(sd["dist"])
			draw_line(p.position, endp, Color(col.r, col.g, col.b, 0.5), 6.0)
			draw_arc(endp, 24.0, 0.0, TAU, 20, col, 2.0)
		else:
			draw_arc(p.position, 60.0, 0.0, TAU, 24, col, 2.0)
		return
	if slot >= 3 or not p.skill_learned(slot):
		return
	var sd2: Dictionary = Data.skill_data(p.hero_id, slot)
	var sk: String = sd2["type"]
	var rng: float = float(sd2.get("range", 0.0))
	match sk:
		"dash_stun":
			var endp2: Vector2 = p.position + battle.aim_dir * minf(rng, p.position.distance_to(battle.aim_point) + 60.0)
			draw_line(p.position, endp2, Color(col.r, col.g, col.b, 0.45), 8.0)
			draw_arc(endp2, float(sd2["radius"]), 0.0, TAU, 32, col, 2.5)
		"linear", "pierce":
			var endp3: Vector2 = p.position + battle.aim_dir * rng
			var perp := Vector2(-battle.aim_dir.y, battle.aim_dir.x)
			var hw: float = float(sd2["radius"])
			draw_colored_polygon(PackedVector2Array([p.position + perp * hw, endp3 + perp * hw, endp3 - perp * hw, p.position - perp * hw]), Color(col.r, col.g, col.b, 0.18))
			draw_line(p.position, endp3, Color(col.r, col.g, col.b, 0.6), 2.0)
		"wall":
			var d: Vector2 = battle.aim_dir
			var c: Vector2 = p.position + d * minf(p.position.distance_to(battle.aim_point), rng)
			var perp2 := Vector2(-d.y, d.x)
			var hl: float = float(sd2["length"]) * 0.5
			var ht: float = float(sd2["thick"]) * 0.5
			var pts := PackedVector2Array([c - d * ht - perp2 * hl, c + d * ht - perp2 * hl, c + d * ht + perp2 * hl, c - d * ht + perp2 * hl])
			draw_colored_polygon(pts, Color(1.0, 0.5, 0.2, 0.22))
			pts.append(pts[0])
			draw_polyline(pts, col, 2.0)
		"meteor":
			var c2: Vector2 = p.position + battle.aim_dir * minf(p.position.distance_to(battle.aim_point), rng)
			draw_arc(c2, float(sd2["radius"]), 0.0, TAU, 48, col, 2.5)
			draw_arc(c2, float(sd2["radius"]) * 0.3, 0.0, TAU, 24, Color(col.r, col.g, col.b, 0.5), 1.5)
		"execute":
			draw_arc(p.position, float(sd2["range"]), 0.0, TAU, 40, col, 2.5)
		"haste", "buff_self", "stealth", "shield_reflect", "aoe_taunt", "aoe_bless":
			draw_arc(p.position, float(sd2.get("radius", 130.0)), 0.0, TAU, 36, col, 2.5)
		"heal", "shield_ally":
			draw_arc(p.position, float(sd2["range"]), 0.0, TAU, 48, Color(0.5, 1.0, 0.75, 0.6), 2.0)