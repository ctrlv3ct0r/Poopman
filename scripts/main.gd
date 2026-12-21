extends Control

const NewsGeneratorScript = preload("res://scripts/news_generator.gd")

enum Phase { EAT, WAIT, ALARM, TOILET, CLEAN, GAME_OVER }
const FOOD := ["Молоко", "Огурцы", "Кофе", "Чернослив", "Банан", "Рис", "Овсянка", "Сыр", "Жирное мясо", "Газировка", "Бобовые", "Острый перец", "Кефир", "Пицца", "Яблоко", "Йогурт"]
const FOOD_ICONS := ["🥛", "🥒", "☕", "🫐", "🍌", "🍚", "🥣", "🧀", "🍖", "🥤", "🫘", "🌶️", "🥛", "🍕", "🍎", "🍦"]

var phase: Phase = Phase.EAT
var selected_food: Array[int] = []
var fridge_stock: Array[int] = []
var chosen_food: Array[int] = []
var wait_left := 0.0
var wait_total := 0
var alarm_left := 3.0
var poop_taps := 0
var required_taps := 40
var clean_progress := 0.0
var clean_tool := ""
var clean_quality := 0.0
var cycle := 1
var news := NewsGeneratorScript.new()
var current_news: Dictionary = {}
var feed_elapsed := 0.0
var scroll_offset := 0.0
var rng := RandomNumberGenerator.new()

var root: VBoxContainer
var header: Label
var scene_title: Label
var scene_text: Label
var art: TextureRect
var hero_sprite: TextureRect
var action_area: VBoxContainer
var status: Label
var timer_label: Label
var progress: ProgressBar

func _ready() -> void:
	rng.randomize()
	_build_ui()
	_show_eat()

func _process(delta: float) -> void:
	if phase == Phase.WAIT:
		wait_left -= delta
		feed_elapsed += delta
		scroll_offset += delta * 22.0
		if feed_elapsed >= 5.0:
			feed_elapsed = 0.0
			_add_news_card()
		_update_timer()
		if wait_left <= 0.0:
			_start_alarm()
	elif phase == Phase.ALARM:
		alarm_left -= delta
		timer_label.text = "⚠ ALARM!  %.1f" % maxf(alarm_left, 0.0)
		if alarm_left <= 0.0:
			_game_over("Не успел! Мама всё обнаружила.")
	elif phase == Phase.TOILET:
		timer_label.text = "Нажатий: %d / %d" % [poop_taps, required_taps]
	elif phase == Phase.CLEAN:
		timer_label.text = "Чистота: %d%%" % int(clean_progress * 100.0)

func _build_ui() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.color = Color("#111827")
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	root = VBoxContainer.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_theme_constant_override("separation", 12)
	root.add_theme_constant_override("margin_left", 22)
	root.add_theme_constant_override("margin_right", 22)
	root.add_theme_constant_override("margin_top", 18)
	root.add_theme_constant_override("margin_bottom", 18)
	add_child(root)

	header = Label.new()
	header.text = "POOPMAN   •   ДЕНЬ %02d" % cycle
	header.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	header.add_theme_font_size_override("font_size", 24)
	header.add_theme_color_override("font_color", Color("#facc15"))
	root.add_child(header)

	scene_title = Label.new()
	scene_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	scene_title.add_theme_font_size_override("font_size", 30)
	scene_title.add_theme_color_override("font_color", Color("#f8fafc"))
	root.add_child(scene_title)

	art = TextureRect.new()
	art.custom_minimum_size = Vector2(0, 300)
	art.size_flags_vertical = Control.SIZE_EXPAND_FILL
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	art.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	root.add_child(art)
	hero_sprite = TextureRect.new()
	hero_sprite.texture = load("res://assets/poopman.svg")
	hero_sprite.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	hero_sprite.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT
	hero_sprite.custom_minimum_size = Vector2(125, 250)
	hero_sprite.size = Vector2(125, 250)
	hero_sprite.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	hero_sprite.offset_left = -145
	hero_sprite.offset_top = -255
	hero_sprite.offset_right = -15
	hero_sprite.offset_bottom = -5
	hero_sprite.mouse_filter = Control.MOUSE_FILTER_IGNORE
	art.add_child(hero_sprite)

	scene_text = Label.new()
	scene_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	scene_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	scene_text.add_theme_font_size_override("font_size", 18)
	scene_text.add_theme_color_override("font_color", Color("#cbd5e1"))
	root.add_child(scene_text)

	timer_label = Label.new()
	timer_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	timer_label.add_theme_font_size_override("font_size", 22)
	timer_label.add_theme_color_override("font_color", Color("#fbbf24"))
	root.add_child(timer_label)

	status = Label.new()
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status.add_theme_font_size_override("font_size", 15)
	status.add_theme_color_override("font_color", Color("#94a3b8"))
	root.add_child(status)

	action_area = VBoxContainer.new()
	action_area.add_theme_constant_override("separation", 9)
	root.add_child(action_area)

func _clear_actions() -> void:
	for child in action_area.get_children():
		child.queue_free()

func _button(caption: String, callback: Callable, danger := false) -> Button:
	var b := Button.new()
	b.text = caption
	b.custom_minimum_size = Vector2(0, 58)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.add_theme_font_size_override("font_size", 20)
	b.add_theme_color_override("font_color", Color.WHITE)
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color("#b91c1c") if danger else Color("#2563eb")
	normal.corner_radius_top_left = 12
	normal.corner_radius_top_right = 12
	normal.corner_radius_bottom_left = 12
	normal.corner_radius_bottom_right = 12
	b.add_theme_stylebox_override("normal", normal)
	var hover := normal.duplicate()
	hover.bg_color = Color("#dc2626") if danger else Color("#3b82f6")
	b.add_theme_stylebox_override("hover", hover)
	b.pressed.connect(callback)
	action_area.add_child(b)
	return b

func _draw_scene(kind: String) -> void:
	var scene_path := "res://assets/kitchen.svg"
	match kind:
		"fridge": scene_path = "res://assets/kitchen.svg"
		"sofa": scene_path = "res://assets/living.svg"
		"hall": scene_path = "res://assets/hall.svg"
		"toilet", "clean": scene_path = "res://assets/bathroom.svg"
		"alarm": scene_path = "res://assets/hall.svg"
	art.texture = load(scene_path)

func _show_eat() -> void:
	phase = Phase.EAT
	selected_food.clear()
	fridge_stock.clear()
	while fridge_stock.size() < 8:
		var pick := rng.randi_range(0, FOOD.size() - 1)
		if not fridge_stock.has(pick):
			fridge_stock.append(pick)
	_clear_actions()
	scene_title.text = "ФАЗА 1 — ХОЛОДИЛЬНИК"
	scene_text.text = "Красные дверцы открыты. Выбери продукты на свой страх и риск."
	timer_label.text = ""
	status.text = "Цикл %d • Выбрано: 0" % cycle
	_draw_scene("fridge")
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(0, 330)
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	action_area.add_child(scroll)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	scroll.add_child(grid)
	for i in range(fridge_stock.size()):
		var food_id: int = fridge_stock[i]
		var b := Button.new()
		b.text = FOOD_ICONS[food_id] + "  " + FOOD[food_id]
		b.custom_minimum_size = Vector2(0, 48)
		b.add_theme_font_size_override("font_size", 16)
		b.toggle_mode = true
		b.button_pressed = false
		b.toggled.connect(func(on: bool): _toggle_food(food_id, on))
		grid.add_child(b)
	_button("СЪЕСТЬ ВЫБРАННОЕ", _eat_food, true)

func _toggle_food(index: int, on: bool) -> void:
	if on and selected_food.size() < 5:
		selected_food.append(index)
	elif not on:
		selected_food.erase(index)
	status.text = "Цикл %d • Выбрано: %d" % [cycle, selected_food.size()]

func _eat_food() -> void:
	if selected_food.is_empty():
		status.text = "Нужно выбрать хотя бы один продукт."
		return
	chosen_food = selected_food.duplicate()
	var combo := _combo_level()
	wait_total = clampi(85 - combo * 13 + rng.randi_range(-8, 8), 5, 85)
	required_taps = clampi(100 - combo * 17 + rng.randi_range(-5, 5), 6, 100)
	_show_wait_intro()

func _combo_level() -> int:
	var s := {}
	for f in chosen_food:
		s[f] = true
	var score := 0
	if s.has(0) and s.has(1): score += 6 # молоко + огурцы
	if s.has(0) and s.has(2): score += 3
	if s.has(3) and s.has(0): score += 5
	if s.has(2) and s.has(8): score += 4
	if s.has(9) and s.has(10): score += 3
	if s.has(3) and s.has(12): score += 5
	if s.has(5) and s.has(4): score -= 2
	if s.has(6) and s.has(4): score -= 2
	return clampi(score, 0, 6)

func _show_wait_intro() -> void:
	phase = Phase.WAIT
	wait_left = float(wait_total)
	feed_elapsed = 0.0
	_clear_actions()
	scene_title.text = "ФАЗА 2 — ДИВАН"
	scene_text.text = "Ты устроился на диване и открыл телефон. Лента бесконечна…"
	timer_label.text = "Листай ленту"
	status.text = "Время ожидания: неизвестно"
	_draw_scene("sofa")
	_add_news_card()
	_button("ЛИСТАТЬ ДАЛЬШЕ  ↓", _add_news_card)

func _add_news_card() -> void:
	if phase != Phase.WAIT:
		return
	current_news = news.next_story()
	scene_text.text = "📰  НОВОСТИ • #%05d\n\n%s\n\n%s\n\n[Иллюстрация: %s]" % [
		current_news.number, current_news.headline, current_news.body, current_news.illustration
	]

func _update_timer() -> void:
	timer_label.text = "Лента обновляется…"
	status.text = "Телефон в руках • ещё немного скроллинга"

func _start_alarm() -> void:
	phase = Phase.ALARM
	alarm_left = 3.0
	_clear_actions()
	scene_title.text = "⚠ СРОЧНО!"
	scene_text.text = "Тревога! Нужно успеть в туалет. Нажми немедленно!"
	timer_label.text = "⚠ ALARM! 3.0"
	status.text = "Три секунды — и катастрофа."
	_draw_scene("alarm")
	_button("БЕЖАТЬ В ТУАЛЕТ!", _enter_toilet, true)

func _enter_toilet() -> void:
	if phase != Phase.ALARM:
		return
	phase = Phase.TOILET
	_clear_actions()
	scene_title.text = "ФАЗА 3 — ТУАЛЕТ"
	scene_text.text = "Видны только ноги. Никаких лишних подробностей. Жми большую кнопку!"
	timer_label.text = ""
	status.text = "Осталось нажатий: %d" % required_taps
	_draw_scene("toilet")
	var b := _button("💩  POOP!", _poop_press, true)
	b.custom_minimum_size.y = 100

func _poop_press() -> void:
	if phase != Phase.TOILET:
		return
	poop_taps += 1
	status.text = "Нажатий: %d / %d" % [poop_taps, required_taps]
	if poop_taps >= required_taps:
		_show_cleaning()

func _show_cleaning() -> void:
	phase = Phase.CLEAN
	_clear_actions()
	scene_title.text = "ПОСЛЕДНЕЕ ИСПЫТАНИЕ"
	scene_text.text = "Выбери инструмент и очисти всё до конца."
	timer_label.text = ""
	status.text = "У каждого инструмента своя ширина следа."
	_draw_scene("clean")
	_button("Зубная щётка — аккуратно, но долго", func(): _choose_tool("Зубная щётка", 0.12, 0.92))
	_button("Ёршик — быстрее и шире", func(): _choose_tool("Ёршик", 0.22, 0.82))
	_button("Рука — очень широко, но разводы", func(): _choose_tool("Рука", 0.34, 0.48), true)

func _choose_tool(tool: String, rate: float, quality: float) -> void:
	clean_tool = tool
	clean_quality = quality
	clean_progress = 0.0
	_clear_actions()
	scene_text.text = "Инструмент: %s. Нажимай, чтобы отмыть туалет." % tool
	_button("ЧИСТИТЬ!", func(): _clean_press(rate), true)

func _clean_press(rate: float) -> void:
	if phase != Phase.CLEAN:
		return
	clean_progress = minf(1.0, clean_progress + rate)
	timer_label.text = "Чистота: %d%%" % int(clean_progress * 100.0)
	if clean_progress >= 1.0:
		if clean_tool == "Рука" and rng.randf() > 0.35:
			_game_over("Ты что больной???? Мама увидела разводы!")
		else:
			_cycle_complete()

func _cycle_complete() -> void:
	cycle += 1
	_clear_actions()
	scene_title.text = "ЦИКЛ ЗАВЕРШЁН"
	scene_text.text = "Ты справился. Возвращение на кухню…"
	timer_label.text = ""
	status.text = "Следующий раунд начинается."
	_draw_scene("hall")
	_button("К ХОЛОДИЛЬНИКУ", _show_eat)

func _game_over(reason: String) -> void:
	phase = Phase.GAME_OVER
	_clear_actions()
	scene_title.text = "GAME OVER"
	scene_text.text = reason + "\n\nДень %d завершён." % cycle
	timer_label.text = "💀"
	status.text = "Попробуешь ещё раз?"
	_draw_scene("gameover")
	_button("НАЧАТЬ ЗАНОВО", _restart, true)

func _restart() -> void:
	cycle = 1
	poop_taps = 0
	_show_eat()
