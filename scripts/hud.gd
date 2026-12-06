class_name SnakeHud
extends CanvasLayer
## UI Neon Snake: skor, best, layar judul, dan layar game over.

var score_label: Label
var best_label: Label
var title_root: Control
var title_best: Label
var title_pulse: Label
var title_tween: Tween
var over_root: Control
var over_score: Label
var over_best: Label
var new_best_label: Label
var retry_label: Label
var pulse_tween: Tween


func _ready() -> void:
	layer = 10
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build()


func _build() -> void:
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	score_label = _make_label("0", 52, Color("eaffff"), 12)
	score_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	score_label.grow_horizontal = Control.GROW_DIRECTION_BOTH
	score_label.offset_top = 16.0
	score_label.offset_bottom = 92.0
	root.add_child(score_label)

	best_label = _make_label("BEST 0", 17, Color("ffd166"), 6)
	best_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	best_label.grow_horizontal = Control.GROW_DIRECTION_BOTH
	best_label.offset_top = 92.0
	best_label.offset_bottom = 118.0
	root.add_child(best_label)

	_build_title(root)
	_build_game_over(root)


func _build_title(root: Control) -> void:
	title_root = Control.new()
	title_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	title_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title_root.visible = false
	root.add_child(title_root)

	var dim := ColorRect.new()
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.02, 0.0, 0.05, 0.55)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title_root.add_child(dim)

	var box := VBoxContainer.new()
	box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 6)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title_root.add_child(box)

	box.add_child(_make_label("NEON", 62, Color("22e8ff"), 12))
	box.add_child(_make_label("SNAKE", 62, Color("ff2bd6"), 12))
	box.add_child(_make_label("ULAR BUAH", 18, Color("eaffff"), 5))
	box.add_child(_spacer(22))
	title_best = _make_label("BEST 0", 22, Color("ffd166"), 6)
	box.add_child(title_best)
	box.add_child(_spacer(44))
	title_pulse = _make_label("TAP / SWIPE UNTUK MAIN", 26, Color.WHITE, 8)
	box.add_child(title_pulse)
	box.add_child(_spacer(16))
	box.add_child(_make_label("aset buah OpenGameArt (CC0)", 13, Color(0.75, 0.70, 0.90, 0.80), 3))


func _build_game_over(root: Control) -> void:
	over_root = Control.new()
	over_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	over_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	over_root.visible = false
	root.add_child(over_root)

	var dim := ColorRect.new()
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.02, 0.0, 0.05, 0.72)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	over_root.add_child(dim)

	var box := VBoxContainer.new()
	box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 10)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	over_root.add_child(box)

	box.add_child(_make_label("GAME OVER", 44, Color("ff2e6e"), 10))
	over_score = _make_label("0", 68, Color.WHITE, 12)
	box.add_child(over_score)
	over_best = _make_label("BEST 0", 19, Color("c9b8ff"), 5)
	box.add_child(over_best)
	new_best_label = _make_label("NEW BEST!", 23, Color("ffd166"), 7)
	new_best_label.visible = false
	box.add_child(new_best_label)

	box.add_child(_spacer(28))

	retry_label = _make_label("TAP UNTUK ULANGI", 26, Color.WHITE, 8)
	box.add_child(retry_label)


func _spacer(h: float) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(0.0, h)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c


func _make_label(text: String, size: int, color: Color, outline := 8) -> Label:
	var l := Label.new()
	l.text = text
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ls := LabelSettings.new()
	ls.font_size = size
	ls.font_color = color
	ls.outline_size = outline
	ls.outline_color = Color(0.03, 0.01, 0.08)
	ls.shadow_size = outline
	ls.shadow_color = Color(0.0, 0.0, 0.0, 0.35)
	ls.shadow_offset = Vector2(0.0, 4.0)
	l.label_settings = ls
	return l


# ------------------------------------------------------------------ public

func set_score(v: int) -> void:
	score_label.text = str(v)


func set_best(v: int) -> void:
	best_label.text = "BEST %d" % v
	title_best.text = "BEST %d" % v


func show_title(best: int) -> void:
	title_best.text = "BEST %d" % best
	title_root.visible = true
	if title_tween != null and title_tween.is_valid():
		title_tween.kill()
	title_tween = create_tween().set_loops()
	title_tween.tween_property(title_pulse, "modulate:a", 0.25, 0.6).set_trans(Tween.TRANS_SINE)
	title_tween.tween_property(title_pulse, "modulate:a", 1.0, 0.6).set_trans(Tween.TRANS_SINE)


func hide_title() -> void:
	title_root.visible = false
	if title_tween != null and title_tween.is_valid():
		title_tween.kill()
	title_pulse.modulate.a = 1.0


func show_game_over(final_score: int, best: int, new_best := false) -> void:
	over_root.visible = true
	over_score.text = str(final_score)
	over_best.text = "BEST %d" % best
	new_best_label.visible = new_best
	if pulse_tween != null and pulse_tween.is_valid():
		pulse_tween.kill()
	pulse_tween = create_tween().set_loops()
	pulse_tween.tween_property(retry_label, "modulate:a", 0.25, 0.55).set_trans(Tween.TRANS_SINE)
	pulse_tween.tween_property(retry_label, "modulate:a", 1.0, 0.55).set_trans(Tween.TRANS_SINE)


func hide_game_over() -> void:
	over_root.visible = false
	if pulse_tween != null and pulse_tween.is_valid():
		pulse_tween.kill()
	retry_label.modulate.a = 1.0
