extends Node2D
## Neon Snake - ular buah arcade bertema neon.
## Swipe / tombol panah untuk berbelok; makan buah, hindari dinding dan badan sendiri.

const COLS := 14
const ROWS := 20
const CELL := 32.0
const ORIGIN := Vector2(16.0, 130.0)
const SAVE_PATH := "user://neon_snake.cfg"
const MUTE_RECT := Rect2(416.0, 18.0, 48.0, 44.0)
const START_SPEED := 6.0
const MAX_SPEED := 15.0

const HudScript := preload("res://scripts/hud.gd")
const SfxScript := preload("res://scripts/sfx.gd")

const FRUITS: Array[Texture2D] = [
	preload("res://assets/fruits/apple1.png"),
	preload("res://assets/fruits/banana1.png"),
	preload("res://assets/fruits/cherry_1.png"),
	preload("res://assets/fruits/coconut.png"),
	preload("res://assets/fruits/grape.png"),
	preload("res://assets/fruits/strawberry.png"),
	preload("res://assets/fruits/pineapple_0.png"),
	preload("res://assets/fruits/blackberry_0.png"),
]

const DIRS: Array[Vector2i] = [Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT, Vector2i.UP]

enum State { TITLE, PLAYING, OVER }

var snake: Array[Vector2i] = []
var dir := Vector2i.RIGHT
var next_dir := Vector2i.RIGHT
var food := Vector2i.ZERO
var food_tex: Texture2D
var score := 0
var best := 0
var state: State = State.TITLE
var speed := START_SPEED
var move_t := 0.0
var rng := RandomNumberGenerator.new()
var hud
var sfx
var muted := false
var time := 0.0
var particles: Array = []
var popups: Array = []
var shake := 0.0
var food_t := 0.0
var demo := false
var demo_timer := 0.0
var touch_start := Vector2.ZERO
var mouse_start := Vector2.ZERO


func _ready() -> void:
	rng.randomize()
	demo = "--demo" in OS.get_cmdline_user_args()
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_load_cfg()

	hud = HudScript.new()
	add_child(hud)

	sfx = SfxScript.new()
	add_child(sfx)
	sfx.set_muted(muted)

	hud.set_best(best)
	_reset()
	hud.set_score(0)
	hud.show_title(best)
	state = State.TITLE
	if demo:
		_start()


func _process(delta: float) -> void:
	time += delta
	food_t += delta
	var i := particles.size() - 1
	while i >= 0:
		var pt: Dictionary = particles[i]
		pt.life -= delta
		if pt.life <= 0.0:
			particles.remove_at(i)
		else:
			pt.vel += Vector2(0.0, 260.0) * delta
			pt.pos += pt.vel * delta
		i -= 1
	i = popups.size() - 1
	while i >= 0:
		var pu: Dictionary = popups[i]
		pu.life -= delta
		pu.pos += Vector2(0.0, -40.0) * delta
		if pu.life <= 0.0:
			popups.remove_at(i)
		i -= 1
	shake = maxf(0.0, shake - delta * 26.0)

	if state == State.PLAYING:
		move_t += delta
		var step := 1.0 / speed
		while move_t >= step:
			move_t -= step
			_step()
			if state != State.PLAYING:
				break
	if demo:
		_demo_tick(delta)
	queue_redraw()


func _demo_tick(delta: float) -> void:
	if state == State.PLAYING:
		var d := _bfs_step()
		if d != Vector2i.ZERO:
			next_dir = d
	else:
		demo_timer -= delta
		if demo_timer <= 0.0:
			demo_timer = 1.2
			_start()


func _bfs_step() -> Vector2i:
	if snake.is_empty():
		return Vector2i.ZERO
	var head: Vector2i = snake[0]
	var blocked: Dictionary = {}
	for i in snake.size() - 1:
		blocked[snake[i]] = true
	var q: Array[Vector2i] = [head]
	var came: Dictionary = {head: head}
	while not q.is_empty():
		var cur: Vector2i = q.pop_front()
		if cur == food:
			break
		for d in DIRS:
			var nx: Vector2i = cur + d
			if nx.x < 0 or nx.y < 0 or nx.x >= COLS or nx.y >= ROWS:
				continue
			if blocked.has(nx) or came.has(nx):
				continue
			came[nx] = cur
			q.append(nx)
	if came.has(food):
		var cur: Vector2i = food
		while came[cur] != head:
			cur = came[cur]
		return cur - head
	# tidak ada jalur: pilih arah aman
	for d in DIRS:
		if d == -dir:
			continue
		var nx2: Vector2i = head + d
		if nx2.x < 0 or nx2.y < 0 or nx2.x >= COLS or nx2.y >= ROWS:
			continue
		if blocked.has(nx2):
			continue
		return d
	return dir


# ------------------------------------------------------------------ permainan

func _reset() -> void:
	snake.clear()
	var head := Vector2i(COLS / 2, ROWS / 2)
	for i in 4:
		snake.append(head - Vector2i(i, 0))
	dir = Vector2i.RIGHT
	next_dir = dir
	score = 0
	speed = START_SPEED
	move_t = 0.0
	particles.clear()
	popups.clear()
	shake = 0.0
	_spawn_food()


func _spawn_food() -> void:
	var free: Array[Vector2i] = []
	for y in ROWS:
		for x in COLS:
			var c := Vector2i(x, y)
			if not snake.has(c):
				free.append(c)
	if free.is_empty():
		return
	food = free[rng.randi() % free.size()]
	food_tex = FRUITS[rng.randi() % FRUITS.size()]
	food_t = 0.0


func _step() -> void:
	dir = next_dir
	var head: Vector2i = snake[0] + dir
	if head.x < 0 or head.y < 0 or head.x >= COLS or head.y >= ROWS:
		_die()
		return
	var eat := head == food
	var check_n := snake.size() if eat else snake.size() - 1
	for i in check_n:
		if snake[i] == head:
			_die()
			return
	snake.insert(0, head)
	if eat:
		score += 10
		speed = minf(speed + 0.35, MAX_SPEED)
		_burst(_cell_center(food), Color("ffd166"), 12)
		popups.append({
			"pos": _cell_center(food) + Vector2(0.0, -8.0),
			"life": 0.6,
			"max": 0.6,
			"text": "+10",
			"color": Color("ffd166"),
		})
		sfx.play("eat")
		_spawn_food()
		hud.set_score(score)
	else:
		snake.remove_at(snake.size() - 1)


func _die() -> void:
	state = State.OVER
	shake = 11.0
	_burst(_cell_center(snake[0]), Color("ff2e6e"), 22)
	var new_best := score > best
	if new_best:
		best = score
		_save_cfg()
	hud.set_best(best)
	hud.show_game_over(score, best, new_best)
	sfx.play("die")


func _start() -> void:
	_reset()
	state = State.PLAYING
	hud.hide_title()
	hud.hide_game_over()
	hud.set_score(0)
	hud.set_best(best)
	sfx.play("start")
	sfx.start_music()


func _turn(d: Vector2i) -> void:
	if state != State.PLAYING:
		return
	if d == -dir or d == -next_dir or d == next_dir:
		return
	next_dir = d


func _cell_center(c: Vector2i) -> Vector2:
	return ORIGIN + Vector2(c) * CELL + Vector2(CELL, CELL) * 0.5


# ------------------------------------------------------------------ input

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey:
		var k := event as InputEventKey
		if not k.pressed or k.echo:
			return
		var d := Vector2i.ZERO
		match k.keycode:
			KEY_RIGHT, KEY_D:
				d = Vector2i.RIGHT
			KEY_LEFT, KEY_A:
				d = Vector2i.LEFT
			KEY_UP, KEY_W:
				d = Vector2i.UP
			KEY_DOWN, KEY_S:
				d = Vector2i.DOWN
			KEY_M:
				_toggle_mute()
				return
			KEY_SPACE:
				if state != State.PLAYING:
					_start()
				return
		if d != Vector2i.ZERO:
			if state == State.TITLE:
				_start()
			_turn(d)
	elif event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index != MOUSE_BUTTON_LEFT:
			return
		if mb.pressed:
			if MUTE_RECT.has_point(mb.position):
				_toggle_mute()
				return
			mouse_start = mb.position
			if state != State.PLAYING:
				_start()
		else:
			_swipe(mb.position - mouse_start)
	elif event is InputEventScreenTouch:
		var st := event as InputEventScreenTouch
		if st.pressed:
			if MUTE_RECT.has_point(st.position):
				_toggle_mute()
				return
			touch_start = st.position
			if state != State.PLAYING:
				_start()
		else:
			_swipe(st.position - touch_start)


func _swipe(delta: Vector2) -> void:
	if delta.length() < 24.0:
		return
	if absf(delta.x) > absf(delta.y):
		_turn(Vector2i.RIGHT if delta.x > 0.0 else Vector2i.LEFT)
	else:
		_turn(Vector2i.DOWN if delta.y > 0.0 else Vector2i.UP)


func _toggle_mute() -> void:
	muted = not muted
	sfx.set_muted(muted)
	_save_cfg()


# ------------------------------------------------------------------ simpan

func _load_cfg() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) == OK:
		best = int(cfg.get_value("score", "best", 0))
		muted = bool(cfg.get_value("audio", "muted", false))


func _save_cfg() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("score", "best", best)
	cfg.set_value("audio", "muted", muted)
	cfg.save(SAVE_PATH)


# ------------------------------------------------------------------ efek

func _burst(pos: Vector2, color: Color, n := 8) -> void:
	for i in n:
		particles.append({
			"pos": pos,
			"vel": Vector2(rng.randf_range(-120.0, 120.0), rng.randf_range(-180.0, -40.0)),
			"life": rng.randf_range(0.3, 0.7),
			"max": 0.7,
			"color": color,
			"size": rng.randf_range(2.0, 5.0),
		})
	while particles.size() > 280:
		particles.remove_at(0)


# ------------------------------------------------------------------ gambar

func _draw() -> void:
	draw_rect(Rect2(0.0, 0.0, 480.0, 800.0), Color(0.02, 0.0, 0.06))
	# grid halus
	for y in ROWS:
		for x in COLS:
			if (x + y) % 2 == 0:
				continue
			draw_rect(Rect2(ORIGIN + Vector2(x, y) * CELL, Vector2(CELL, CELL)), Color(0.05, 0.02, 0.12, 0.40))

	var off := Vector2.ZERO
	if shake > 0.0:
		off = Vector2(rng.randf_range(-1.0, 1.0), rng.randf_range(-1.0, 1.0)) * shake
	draw_set_transform(off)

	# bingkai papan
	var frame := Rect2(ORIGIN - Vector2(7.0, 7.0), Vector2(COLS, ROWS) * CELL + Vector2(14.0, 14.0))
	var glow := 0.35 + 0.15 * sin(time * 3.0)
	draw_rect(frame, Color(0.13, 0.9, 1.0, glow), false, 3.0)
	draw_rect(frame.grow(5.0), Color(0.8, 0.2, 1.0, glow * 0.45), false, 2.0)

	# buah
	var fc := _cell_center(food)
	var pulse := 1.0 + 0.08 * sin(food_t * 6.0)
	draw_circle(fc, CELL * 0.58 * pulse, Color(1.0, 0.85, 0.4, 0.16))
	draw_texture_rect(food_tex, Rect2(fc - Vector2(CELL, CELL) * 0.5 * pulse, Vector2(CELL, CELL) * pulse), false)

	# ular
	var n := maxi(snake.size() - 1, 1)
	for i in range(snake.size() - 1, -1, -1):
		var c: Vector2i = snake[i]
		var f := float(i) / float(n)
		var col := Color("22e8ff").lerp(Color("b22bff"), f)
		var r := Rect2(ORIGIN + Vector2(c) * CELL, Vector2(CELL, CELL)).grow(-3.0)
		_rounded_rect(r, 9.0, Color(col.r, col.g, col.b, 0.35))
		_rounded_rect(r.grow(-2.0), 7.0, col)
		_rounded_rect(Rect2(r.position + Vector2(4.0, 4.0), Vector2(r.size.x - 8.0, 3.0)), 1.5, col.lightened(0.45))
	# mata
	var head_c := _cell_center(snake[0])
	var perp := Vector2(-dir.y, dir.x)
	for s in [-1.0, 1.0]:
		var eye: Vector2 = head_c + Vector2(dir) * 5.0 + perp * 6.0 * float(s)
		draw_circle(eye, 3.6, Color.WHITE)
		draw_circle(eye + Vector2(dir) * 1.4, 1.8, Color(0.04, 0.02, 0.1))

	# partikel
	for pt in particles:
		var a: float = clampf(float(pt.life) / float(pt.max), 0.0, 1.0)
		var col: Color = pt.color
		draw_circle(pt.pos, float(pt.size) * a, Color(col.r, col.g, col.b, a))

	# popup skor
	var font := ThemeDB.fallback_font
	for pu in popups:
		var a2: float = clampf(float(pu.life) / float(pu.max), 0.0, 1.0)
		var col2: Color = pu.color
		draw_string(font, pu.pos, pu.text, HORIZONTAL_ALIGNMENT_CENTER, 40.0, 20, Color(col2.r, col2.g, col2.b, a2))

	draw_set_transform(Vector2.ZERO)

	# ikon mute
	draw_rect(MUTE_RECT, Color(0.04, 0.02, 0.10, 0.75))
	draw_rect(MUTE_RECT, Color(0.35, 0.85, 1.0, 0.5), false, 1.5)
	var mc := MUTE_RECT.get_center()
	var white := Color(0.85, 0.95, 1.0)
	draw_rect(Rect2(mc + Vector2(-12.0, -5.0), Vector2(6.0, 10.0)), white)
	draw_colored_polygon(PackedVector2Array([
		mc + Vector2(-6.0, -9.0), mc + Vector2(2.0, -5.0), mc + Vector2(2.0, 5.0), mc + Vector2(-6.0, 9.0),
	]), white)
	if muted:
		draw_line(mc + Vector2(-10.0, -10.0), mc + Vector2(12.0, 10.0), Color(1.0, 0.3, 0.35), 3.0)
	else:
		draw_arc(mc + Vector2(4.0, 0.0), 8.0, -0.9, 0.9, 10, white, 2.0)
		draw_arc(mc + Vector2(4.0, 0.0), 13.0, -0.9, 0.9, 12, Color(0.85, 0.95, 1.0, 0.6), 2.0)


func _rounded_rect(r: Rect2, rad: float, col: Color) -> void:
	var rr := minf(rad, minf(r.size.x, r.size.y) * 0.5)
	draw_rect(Rect2(r.position + Vector2(rr, 0.0), Vector2(r.size.x - rr * 2.0, r.size.y)), col)
	draw_rect(Rect2(r.position + Vector2(0.0, rr), Vector2(r.size.x, r.size.y - rr * 2.0)), col)
	draw_circle(r.position + Vector2(rr, rr), rr, col)
	draw_circle(r.position + Vector2(r.size.x - rr, rr), rr, col)
	draw_circle(r.position + Vector2(rr, r.size.y - rr), rr, col)
	draw_circle(r.position + Vector2(r.size.x - rr, r.size.y - rr), rr, col)
