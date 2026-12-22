extends Control

const NewsGeneratorScript = preload("res://scripts/news_generator.gd")
enum Phase { EAT, WAIT, ALARM, TOILET, CLEAN, GAME_OVER }
const FOOD := ["Молоко", "Огурцы", "Кофе", "Чернослив", "Банан", "Рис", "Овсянка", "Сыр", "Жирное мясо", "Газировка", "Бобовые", "Острый перец", "Кефир", "Пицца", "Яблоко", "Йогурт"]
# Per-background hit regions: x, y, width, height, food ID (540x960 logical canvas).
const EAT_HOTSPOTS := [
    [[82,150,70,170,0],[190,180,110,130,8],[300,190,90,120,7],[420,170,95,150,1],[105,340,155,120,13],[330,345,155,120,10],[115,490,130,145,9],[270,500,105,145,11],[415,500,105,145,12],[115,700,140,100,6],[370,700,145,100,14],[260,850,150,75,5]],
    [[80,170,90,180,0],[170,220,130,100,4],[290,240,75,90,14],[360,220,110,120,7],[95,360,140,105,5],[250,350,140,110,8],[395,350,115,110,10],[100,500,100,130,1],[270,500,145,130,8],[420,500,100,130,6],[130,650,160,110,9],[360,650,155,110,11]],
    [[85,170,95,180,0],[210,190,120,120,4],[350,190,100,130,14],[455,190,80,130,7],[100,350,135,100,5],[245,350,125,100,8],[390,350,130,100,10],[105,500,100,125,1],[265,500,145,125,8],[430,500,90,125,6],[120,680,140,110,9],[390,680,130,110,11]],
    [[80,160,100,170,0],[205,190,110,120,4],[330,180,110,120,14],[440,170,90,150,1],[90,360,130,110,5],[245,360,130,110,8],[390,360,125,110,10],[105,520,100,120,1],[250,520,130,120,13],[410,520,100,120,8],[130,700,130,100,6],[380,700,140,100,14]],
    [[80,170,100,180,0],[180,210,110,100,3],[300,200,110,120,4],[430,200,90,120,7],[100,380,120,110,14],[245,380,125,110,8],[390,380,130,110,10],[105,540,105,125,12],[250,540,115,125,1],[400,540,110,125,9],[130,720,150,100,6],[390,720,140,100,14]],
    [[80,170,100,180,0],[180,220,105,110,3],[300,220,110,100,4],[430,190,100,140,1],[100,370,140,110,5],[250,370,110,110,7],[390,370,130,110,8],[100,540,120,110,6],[250,540,140,110,10],[410,540,100,110,9],[110,720,150,100,6],[390,720,130,100,11]],
    [[80,170,105,180,0],[190,220,110,100,3],[310,220,105,100,4],[430,190,95,140,9],[100,370,140,110,5],[250,370,150,110,8],[410,370,105,110,7],[100,530,120,110,12],[250,530,140,110,1],[410,530,100,110,6],[110,710,150,100,6],[390,710,140,100,11]],
    [[80,170,105,180,0],[190,220,110,100,3],[310,220,105,100,4],[430,190,95,140,7],[100,370,140,110,5],[250,370,150,110,8],[410,370,105,110,14],[100,530,120,110,1],[250,530,140,110,6],[410,530,100,110,10],[110,710,150,100,6],[390,710,140,100,14]],
    [[80,170,105,180,2],[190,220,110,100,14],[310,220,105,100,7],[430,190,95,140,11],[100,370,140,110,5],[250,370,150,110,8],[410,370,105,110,6],[100,530,120,110,1],[250,530,140,110,13],[410,530,100,110,9],[110,710,150,100,6],[390,710,140,100,10]],
    [[80,170,105,180,2],[190,220,110,100,14],[310,220,105,100,7],[430,190,95,140,11],[100,370,140,110,5],[250,370,150,110,8],[410,370,105,110,6],[100,530,120,110,1],[250,530,140,110,13],[410,530,100,110,9],[110,710,150,100,6],[390,710,140,100,10]],
    [[80,170,105,180,0],[190,220,110,100,4],[310,220,105,100,14],[430,190,95,140,1],[100,370,140,110,5],[250,370,150,110,8],[410,370,105,110,6],[100,530,120,110,1],[250,530,140,110,13],[410,530,100,110,9],[110,710,150,100,6],[390,710,140,100,10]]
]
const EAT_BACKGROUNDS := ["eat.png", "eat1.webp", "eat2.png", "eat4.png", "eat5.png", "eat6.png", "eat7.png", "eat8.png", "eat9.png", "eat10.png", "eat11.png"]
const EAT_ITEM_MAP := {
    "eat.png": [
        [Vector2(116, 238), Vector2(72, 170), 0], [Vector2(235, 265), Vector2(128, 120), 8],
        [Vector2(309, 292), Vector2(94, 112), 7], [Vector2(414, 255), Vector2(104, 170), 1],
        [Vector2(136, 420), Vector2(112, 122), 6], [Vector2(282, 430), Vector2(112, 132), 10],
        [Vector2(412, 420), Vector2(132, 132), 13], [Vector2(143, 590), Vector2(112, 150), 5],
        [Vector2(304, 592), Vector2(112, 150), 11], [Vector2(426, 590), Vector2(98, 150), 9],
        [Vector2(184, 748), Vector2(170, 118), 6], [Vector2(404, 748), Vector2(150, 118), 14]
    ],
    "eat1.webp": [
        [Vector2(116, 238), Vector2(72, 170), 0], [Vector2(235, 265), Vector2(128, 120), 8],
        [Vector2(309, 292), Vector2(94, 112), 7], [Vector2(414, 255), Vector2(104, 170), 1],
        [Vector2(136, 420), Vector2(112, 122), 6], [Vector2(282, 430), Vector2(112, 132), 10],
        [Vector2(412, 420), Vector2(132, 132), 13], [Vector2(143, 590), Vector2(112, 150), 5],
        [Vector2(304, 592), Vector2(112, 150), 11], [Vector2(426, 590), Vector2(98, 150), 9],
        [Vector2(184, 748), Vector2(170, 118), 6], [Vector2(404, 748), Vector2(150, 118), 14]
    ],
    "eat2.png": [
        [Vector2(116, 245), Vector2(92, 180), 2], [Vector2(245, 245), Vector2(140, 115), 4],
        [Vector2(218, 295), Vector2(108, 110), 14], [Vector2(290, 295), Vector2(80, 105), 14],
        [Vector2(386, 270), Vector2(110, 170), 3], [Vector2(450, 300), Vector2(110, 100), 7],
        [Vector2(140, 430), Vector2(120, 130), 5], [Vector2(280, 435), Vector2(130, 120), 8],
        [Vector2(420, 440), Vector2(130, 120), 14], [Vector2(145, 585), Vector2(120, 145), 1],
        [Vector2(310, 585), Vector2(160, 150), 8], [Vector2(430, 585), Vector2(100, 145), 6]
    ],
    "eat4.png": [
        [Vector2(120, 245), Vector2(82, 170), 0], [Vector2(205, 270), Vector2(105, 120), 14],
        [Vector2(285, 245), Vector2(125, 120), 4], [Vector2(355, 270), Vector2(100, 120), 7],
        [Vector2(430, 265), Vector2(100, 170), 1], [Vector2(140, 440), Vector2(110, 130), 5],
        [Vector2(280, 450), Vector2(130, 120), 8], [Vector2(420, 450), Vector2(130, 130), 6],
        [Vector2(140, 590), Vector2(100, 145), 1], [Vector2(280, 590), Vector2(120, 140), 3],
        [Vector2(420, 590), Vector2(125, 140), 8], [Vector2(300, 745), Vector2(190, 130), 14]
    ],
    "eat5.png": [
        [Vector2(120, 245), Vector2(80, 170), 0], [Vector2(200, 275), Vector2(95, 125), 3],
        [Vector2(300, 250), Vector2(135, 120), 4], [Vector2(420, 260), Vector2(135, 170), 8],
        [Vector2(150, 430), Vector2(115, 130), 14], [Vector2(285, 435), Vector2(120, 120), 5],
        [Vector2(425, 435), Vector2(140, 130), 8], [Vector2(140, 590), Vector2(100, 145), 12],
        [Vector2(270, 590), Vector2(110, 150), 1], [Vector2(415, 590), Vector2(110, 150), 9],
        [Vector2(170, 745), Vector2(150, 120), 6], [Vector2(410, 745), Vector2(150, 120), 14]
    ],
    "eat6.png": [
        [Vector2(120, 245), Vector2(85, 175), 0], [Vector2(205, 280), Vector2(100, 125), 3],
        [Vector2(300, 260), Vector2(130, 135), 4], [Vector2(430, 260), Vector2(105, 170), 1],
        [Vector2(145, 435), Vector2(125, 125), 5], [Vector2(285, 435), Vector2(120, 130), 7],
        [Vector2(425, 435), Vector2(140, 130), 8], [Vector2(145, 590), Vector2(140, 130), 6],
        [Vector2(290, 590), Vector2(145, 125), 8], [Vector2(430, 590), Vector2(120, 130), 6],
        [Vector2(170, 755), Vector2(180, 120), 6], [Vector2(405, 755), Vector2(170, 120), 1]
    ],
    "eat7.png": [
        [Vector2(120, 245), Vector2(85, 175), 0], [Vector2(225, 280), Vector2(130, 125), 4],
        [Vector2(350, 250), Vector2(95, 150), 2], [Vector2(425, 300), Vector2(110, 115), 5],
        [Vector2(150, 435), Vector2(135, 125), 6], [Vector2(290, 435), Vector2(145, 135), 8],
        [Vector2(425, 435), Vector2(130, 125), 7], [Vector2(145, 590), Vector2(100, 140), 12],
        [Vector2(280, 590), Vector2(130, 150), 1], [Vector2(430, 590), Vector2(120, 140), 6],
        [Vector2(170, 745), Vector2(160, 125), 14], [Vector2(410, 745), Vector2(170, 125), 1]
    ],
    "eat8.png": [
        [Vector2(120, 245), Vector2(85, 175), 0], [Vector2(225, 280), Vector2(130, 125), 3],
        [Vector2(330, 280), Vector2(130, 130), 4], [Vector2(430, 280), Vector2(110, 170), 1],
        [Vector2(140, 440), Vector2(115, 125), 5], [Vector2(280, 440), Vector2(145, 130), 8],
        [Vector2(430, 440), Vector2(140, 130), 14], [Vector2(140, 590), Vector2(120, 145), 6],
        [Vector2(285, 590), Vector2(130, 140), 8], [Vector2(430, 590), Vector2(110, 145), 14],
        [Vector2(170, 745), Vector2(170, 125), 6], [Vector2(405, 745), Vector2(170, 125), 14]
    ],
    "eat9.png": [
        [Vector2(120, 245), Vector2(85, 175), 2], [Vector2(235, 275), Vector2(130, 135), 14],
        [Vector2(330, 280), Vector2(120, 130), 7], [Vector2(430, 270), Vector2(120, 170), 3],
        [Vector2(145, 440), Vector2(120, 130), 5], [Vector2(290, 440), Vector2(135, 130), 8],
        [Vector2(430, 440), Vector2(140, 130), 6], [Vector2(145, 590), Vector2(110, 140), 1],
        [Vector2(280, 590), Vector2(150, 150), 13], [Vector2(430, 590), Vector2(105, 145), 9],
        [Vector2(180, 745), Vector2(180, 125), 6], [Vector2(405, 745), Vector2(175, 125), 14]
    ],
    "eat10.png": [
        [Vector2(120, 245), Vector2(85, 175), 2], [Vector2(235, 275), Vector2(140, 145), 4],
        [Vector2(365, 275), Vector2(120, 150), 3], [Vector2(445, 275), Vector2(100, 150), 15],
        [Vector2(145, 440), Vector2(130, 130), 5], [Vector2(285, 440), Vector2(120, 130), 7],
        [Vector2(430, 440), Vector2(140, 130), 8], [Vector2(145, 590), Vector2(140, 140), 6],
        [Vector2(285, 590), Vector2(120, 130), 1], [Vector2(430, 590), Vector2(140, 140), 8],
        [Vector2(175, 745), Vector2(170, 125), 6], [Vector2(405, 745), Vector2(170, 125), 14]
    ],
    "eat11.png": [
        [Vector2(120, 245), Vector2(85, 175), 2], [Vector2(235, 275), Vector2(130, 140), 14],
        [Vector2(345, 275), Vector2(100, 130), 7], [Vector2(445, 275), Vector2(115, 160), 10],
        [Vector2(145, 440), Vector2(120, 135), 5], [Vector2(290, 440), Vector2(150, 140), 8],
        [Vector2(435, 440), Vector2(145, 135), 6], [Vector2(145, 590), Vector2(120, 145), 8],
        [Vector2(280, 590), Vector2(130, 150), 1], [Vector2(430, 590), Vector2(130, 145), 6],
        [Vector2(180, 745), Vector2(180, 125), 6], [Vector2(405, 745), Vector2(180, 125), 8]
    ]
}

var phase: Phase = Phase.EAT
var selected_food: Array[int] = []
var fridge_stock: Array[int] = []
var chosen_food: Array[int] = []
var wait_left := 0.0
var wait_total := 0
var alarm_left := 3.0
var poop_taps := 0
var required_taps := 18
var clean_progress := 0.0
var clean_tool := ""
var cycle := 1
var news = NewsGeneratorScript.new()
var feed_scroll: ScrollContainer
var feed_column: VBoxContainer
var timer_label: Label
var status_label: Label
var title_label: Label
var action_layer: Control
var background: TextureRect
var food_hotspots: Array[Button] = []
var food_button_ids: Array[int] = []
var food_sprites: Array[TextureRect] = []
var food_auras: Array[Panel] = []
const FOOD_SPRITES := ["milk", "pickles", "coffee", "prunes", "banana", "rice", "oatmeal", "cheese"]
var rng := RandomNumberGenerator.new()
var feed_count := 0
var feed_auto_left := 0.0
var feed_interval := 2.8
var poop_button: Button
var poop_flash: ColorRect
var dirt_image: Image
var dirt_texture: ImageTexture
var dirt_canvas: TextureRect
var dirt_total_pixels := 0
var dirt_removed_pixels := 0
var swipe_start := Vector2.ZERO
var swipe_tracking := false
var scene_tween: Tween
var dirt_overlay: TextureRect
var clean_swipe_active := false
var clean_last_point := Vector2.ZERO
var clean_tool_key := ""
var clean_cursor: TextureRect
var dirt_spots: Array[TextureRect] = []
var clean_spots_total := 0

func _ready() -> void:
    rng.randomize()
    _build_base()
    _show_eat()

func _input(event: InputEvent) -> void:
    if phase == Phase.CLEAN and clean_tool != "":
        if event is InputEventScreenTouch:
            if event.pressed:
                clean_swipe_active = true
                clean_last_point = event.position
                _clean_scrub(event.position)
            else:
                clean_swipe_active = false
        elif event is InputEventScreenDrag and clean_swipe_active:
            clean_last_point = event.position
            _clean_scrub(event.position)
        elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
            clean_swipe_active = event.pressed
            clean_last_point = event.position
            if event.pressed:
                _clean_scrub(event.position)
        elif event is InputEventMouseMotion and clean_swipe_active and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
            clean_last_point = event.position
            _clean_scrub(event.position)
        return
    if phase != Phase.WAIT:
        return
    if event is InputEventScreenTouch:
        if event.pressed:
            swipe_start = event.position
            swipe_tracking = true
        elif swipe_tracking:
            var swipe_delta: Vector2 = event.position - swipe_start
            swipe_tracking = false
            if swipe_delta.y < -48.0 and absf(swipe_delta.y) > absf(swipe_delta.x) * 1.15:
                _next_news_card()
    elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
        if event.pressed:
            swipe_start = event.position
            swipe_tracking = true
        elif swipe_tracking:
            var swipe_delta: Vector2 = event.position - swipe_start
            swipe_tracking = false
            if swipe_delta.y < -48.0 and absf(swipe_delta.y) > absf(swipe_delta.x) * 1.15:
                _next_news_card()

func _process(delta: float) -> void:
    if phase == Phase.WAIT:
        wait_left -= delta
        feed_auto_left -= delta
        if feed_auto_left <= 0.0 and wait_left > 0.0:
            _next_news_card()
            feed_auto_left = feed_interval
        timer_label.text = "ЛЕНТА • %02d:%02d" % [int(maxf(wait_left, 0.0)) / 60, int(maxf(wait_left, 0.0)) % 60]
        if wait_left <= 0.0:
            _start_alarm()
    elif phase == Phase.ALARM:
        alarm_left -= delta
        timer_label.text = "!!!  %.1f" % maxf(alarm_left, 0.0)
        if alarm_left <= 0.0:
            _game_over("Ты не успел добежать. Мама открыла дверь.")
    elif phase == Phase.TOILET:
        timer_label.text = "%d / %d" % [poop_taps, required_taps]
    elif phase == Phase.CLEAN:
        timer_label.text = "ЧИСТОТА  %d%%" % int(clean_progress * 100.0)

func _build_base() -> void:
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    background = TextureRect.new()
    background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    background.stretch_mode = TextureRect.STRETCH_SCALE
    background.mouse_filter = Control.MOUSE_FILTER_IGNORE
    add_child(background)
    var vignette := ColorRect.new()
    vignette.color = Color(0.02, 0.015, 0.02, 0.18)
    vignette.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    vignette.mouse_filter = Control.MOUSE_FILTER_IGNORE
    add_child(vignette)
    action_layer = Control.new()
    action_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    action_layer.mouse_filter = Control.MOUSE_FILTER_PASS
    add_child(action_layer)
    title_label = Label.new()
    title_label.position = Vector2(22, 22)
    title_label.size = Vector2(496, 44)
    title_label.add_theme_font_size_override("font_size", 25)
    title_label.add_theme_color_override("font_color", Color("#fff0d5"))
    title_label.add_theme_color_override("font_shadow_color", Color("#160e12"))
    title_label.add_theme_constant_override("shadow_offset_x", 2)
    title_label.add_theme_constant_override("shadow_offset_y", 3)
    title_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
    action_layer.add_child(title_label)
    timer_label = Label.new()
    timer_label.position = Vector2(22, 70)
    timer_label.size = Vector2(496, 32)
    timer_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
    timer_label.add_theme_font_size_override("font_size", 18)
    timer_label.add_theme_color_override("font_color", Color("#ffe2a5"))
    timer_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
    action_layer.add_child(timer_label)
    status_label = Label.new()
    status_label.position = Vector2(22, 900)
    status_label.size = Vector2(496, 38)
    status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    status_label.add_theme_font_size_override("font_size", 16)
    status_label.add_theme_color_override("font_color", Color("#fff0d5"))
    status_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
    action_layer.add_child(status_label)

func _clear_layer() -> void:
    for child in action_layer.get_children():
        if child != title_label and child != timer_label and child != status_label:
            child.queue_free()
    food_hotspots.clear()
    food_button_ids.clear()
    food_sprites.clear()
    food_auras.clear()

func _set_scene(path: String) -> void:
    if scene_tween and scene_tween.is_running():
        scene_tween.kill()
    background.texture = load(path)
    background.modulate.a = 0.72
    background.scale = Vector2(1.035, 1.035)
    background.pivot_offset = Vector2(270, 480)
    scene_tween = create_tween().set_parallel(true)
    scene_tween.tween_property(background, "modulate:a", 1.0, 0.42).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
    scene_tween.tween_property(background, "scale", Vector2.ONE, 1.1).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

func _panel(parent: Control, rect: Rect2, color := Color(0.055, 0.045, 0.055, 0.91), radius := 18) -> Panel:
    var p := Panel.new()
    p.position = rect.position
    p.size = rect.size
    var style := StyleBoxFlat.new()
    style.bg_color = color
    style.corner_radius_top_left = radius
    style.corner_radius_top_right = radius
    style.corner_radius_bottom_left = radius
    style.corner_radius_bottom_right = radius
    style.border_width_left = 2
    style.border_width_right = 2
    style.border_width_top = 2
    style.border_width_bottom = 2
    style.border_color = Color(0.92, 0.72, 0.49, 0.65)
    p.add_theme_stylebox_override("panel", style)
    parent.add_child(p)
    return p

func _make_button(text_value: String, rect: Rect2, callback: Callable, danger := false) -> Button:
    var b := Button.new()
    b.text = text_value
    b.position = rect.position
    b.size = rect.size
    b.add_theme_font_size_override("font_size", 21)
    var normal := StyleBoxFlat.new()
    normal.bg_color = Color("#a92f2b") if danger else Color("#315b55")
    normal.corner_radius_top_left = 14
    normal.corner_radius_top_right = 14
    normal.corner_radius_bottom_left = 14
    normal.corner_radius_bottom_right = 14
    normal.border_width_bottom = 4
    normal.border_color = Color("#211b20")
    b.add_theme_stylebox_override("normal", normal)
    b.add_theme_stylebox_override("hover", normal)
    b.add_theme_stylebox_override("pressed", normal)
    b.add_theme_color_override("font_color", Color("#fff5e7"))
    b.pressed.connect(callback)
    action_layer.add_child(b)
    return b

func _show_eat() -> void:
    phase = Phase.EAT
    selected_food.clear()
    poop_taps = 0
    fridge_stock.clear()
    _clear_layer()
    var available_backgrounds: Array[String] = []
    for filename in EAT_BACKGROUNDS:
        if ResourceLoader.exists("res://assets/" + filename):
            available_backgrounds.append(filename)
    var chosen_background := "eat.png"
    if not available_backgrounds.is_empty():
        var previous := str(get_meta("last_eat_background", ""))
        var choices := available_backgrounds.duplicate()
        if choices.size() > 1:
            choices.erase(previous)
        chosen_background = choices[rng.randi_range(0, choices.size() - 1)]
        set_meta("last_eat_background", chosen_background)
    var template_index := EAT_BACKGROUNDS.find(chosen_background)
    if template_index < 0:
        template_index = 0
    _set_scene("res://assets/" + chosen_background)
    title_label.text = "POOPMAN  /  ХОЛОДИЛЬНИК"
    timer_label.text = "ЦИКЛ %02d" % cycle
    status_label.text = "Коснись продуктов • выбери до 5"
    var regions: Array = EAT_HOTSPOTS[template_index]
    for slot in range(regions.size()):
        var region: Array = regions[slot]
        var rect := Rect2(Vector2(float(region[0]), float(region[1])), Vector2(float(region[2]), float(region[3])))
        var food_id := int(region[4])
        fridge_stock.append(food_id)
        var aura := Panel.new()
        aura.position = rect.position
        aura.size = rect.size
        var aura_style := StyleBoxFlat.new()
        aura_style.bg_color = Color(1.0, 0.68, 0.12, 0.10)
        aura_style.border_color = Color(1.0, 0.78, 0.28, 0.98)
        aura_style.set_border_width_all(3)
        aura_style.set_corner_radius_all(18)
        aura_style.shadow_color = Color(1.0, 0.58, 0.08, 0.9)
        aura_style.shadow_size = 22
        aura.add_theme_stylebox_override("panel", aura_style)
        aura.mouse_filter = Control.MOUSE_FILTER_IGNORE
        aura.visible = false
        action_layer.add_child(aura)
        food_auras.append(aura)
        var hot := Button.new()
        hot.position = rect.position
        hot.size = rect.size
        hot.text = ""
        hot.flat = true
        hot.toggle_mode = true
        hot.focus_mode = Control.FOCUS_NONE
        hot.mouse_filter = Control.MOUSE_FILTER_STOP
        var clear := StyleBoxFlat.new()
        clear.bg_color = Color(1, 0.83, 0.25, 0.0)
        clear.set_border_width_all(0)
        hot.add_theme_stylebox_override("normal", clear)
        hot.add_theme_stylebox_override("hover", clear)
        hot.add_theme_stylebox_override("pressed", clear)
        var captured_food_id := food_id
        var captured_slot := slot
        hot.toggled.connect(func(on: bool): _toggle_food(captured_food_id, on, captured_slot))
        action_layer.add_child(hot)
        food_hotspots.append(hot)
        food_button_ids.append(food_id)
    _make_button("СЪЕСТЬ ВЫБРАННОЕ", Rect2(62, 820, 416, 62), _eat_food, true)


func _eat_items_for_background(name: String) -> Array:
    # Coordinates are authored in the 540x960 game canvas, against each exact fridge image.
    match name:
        "eat2.png":
            return [
                [Vector2(77, 145), Vector2(78, 180), 0], [Vector2(235, 220), Vector2(150, 100), 4],
                [Vector2(205, 282), Vector2(112, 100), 14], [Vector2(280, 282), Vector2(75, 105), 14],
                [Vector2(336, 282), Vector2(92, 105), 14], [Vector2(394, 258), Vector2(90, 145), 3],
                [Vector2(432, 298), Vector2(92, 82), 7], [Vector2(130, 407), Vector2(130, 110), 5],
                [Vector2(295, 400), Vector2(145, 115), 8], [Vector2(255, 438), Vector2(100, 82), 7],
                [Vector2(330, 438), Vector2(100, 82), 7], [Vector2(430, 425), Vector2(125, 100), 14],
                [Vector2(130, 530), Vector2(105, 145), 1], [Vector2(285, 520), Vector2(180, 125), 8],
                [Vector2(430, 520), Vector2(125, 125), 6], [Vector2(145, 638), Vector2(140, 90), 8],
                [Vector2(265, 638), Vector2(105, 95), 12], [Vector2(400, 638), Vector2(150, 105), 6],
                [Vector2(150, 775), Vector2(170, 100), 6], [Vector2(390, 775), Vector2(170, 100), 14]
            ]
        "eat4.png":
            return [
                [Vector2(105, 235), Vector2(78, 170), 0], [Vector2(200, 270), Vector2(105, 105), 14],
                [Vector2(285, 250), Vector2(100, 105), 4], [Vector2(365, 265), Vector2(85, 130), 3],
                [Vector2(430, 260), Vector2(100, 160), 1], [Vector2(120, 415), Vector2(120, 110), 5],
                [Vector2(270, 410), Vector2(120, 115), 8], [Vector2(420, 415), Vector2(135, 110), 6],
                [Vector2(125, 520), Vector2(100, 130), 1], [Vector2(220, 520), Vector2(100, 130), 3],
                [Vector2(330, 520), Vector2(110, 120), 6], [Vector2(430, 520), Vector2(110, 135), 8],
                [Vector2(100, 650), Vector2(100, 100), 15], [Vector2(240, 650), Vector2(115, 100), 7],
                [Vector2(345, 650), Vector2(110, 100), 14], [Vector2(440, 650), Vector2(90, 100), 1],
                [Vector2(165, 775), Vector2(185, 95), 6], [Vector2(400, 775), Vector2(180, 95), 14],
                [Vector2(155, 875), Vector2(170, 75), 14], [Vector2(390, 875), Vector2(180, 75), 14]
            ]
        "eat5.png":
            return [
                [Vector2(105, 235), Vector2(82, 170), 0], [Vector2(195, 270), Vector2(100, 120), 3],
                [Vector2(270, 255), Vector2(125, 110), 4], [Vector2(415, 260), Vector2(120, 150), 8],
                [Vector2(300, 300), Vector2(105, 85), 14], [Vector2(145, 410), Vector2(110, 95), 14],
                [Vector2(285, 415), Vector2(125, 115), 6], [Vector2(420, 415), Vector2(150, 120), 8],
                [Vector2(145, 540), Vector2(100, 120), 15], [Vector2(275, 550), Vector2(120, 145), 1],
                [Vector2(410, 550), Vector2(110, 145), 11], [Vector2(120, 670), Vector2(115, 100), 14],
                [Vector2(275, 670), Vector2(165, 100), 6], [Vector2(430, 670), Vector2(120, 105), 13],
                [Vector2(160, 790), Vector2(180, 95), 6], [Vector2(390, 790), Vector2(170, 95), 14],
                [Vector2(175, 875), Vector2(190, 75), 14], [Vector2(400, 875), Vector2(170, 75), 14]
            ]
        "eat6.png":
            return [
                [Vector2(110, 235), Vector2(85, 175), 0], [Vector2(200, 270), Vector2(105, 120), 3],
                [Vector2(300, 255), Vector2(130, 130), 4], [Vector2(430, 260), Vector2(105, 160), 1],
                [Vector2(145, 410), Vector2(130, 115), 5], [Vector2(285, 410), Vector2(130, 130), 7],
                [Vector2(425, 410), Vector2(150, 115), 8], [Vector2(145, 545), Vector2(130, 115), 6],
                [Vector2(290, 545), Vector2(145, 120), 8], [Vector2(430, 545), Vector2(130, 115), 6],
                [Vector2(145, 670), Vector2(110, 105), 9], [Vector2(250, 670), Vector2(115, 105), 9],
                [Vector2(390, 670), Vector2(160, 105), 8], [Vector2(150, 790), Vector2(170, 100), 6],
                [Vector2(390, 790), Vector2(170, 100), 14], [Vector2(160, 880), Vector2(180, 75), 6]
            ]
        "eat7.png":
            return [
                [Vector2(105, 235), Vector2(85, 175), 0], [Vector2(210, 270), Vector2(100, 120), 3],
                [Vector2(335, 250), Vector2(95, 145), 4], [Vector2(430, 260), Vector2(105, 165), 9],
                [Vector2(150, 415), Vector2(145, 120), 6], [Vector2(290, 415), Vector2(150, 135), 8],
                [Vector2(420, 415), Vector2(130, 115), 7], [Vector2(145, 545), Vector2(115, 115), 15],
                [Vector2(280, 545), Vector2(130, 145), 1], [Vector2(430, 545), Vector2(130, 125), 6],
                [Vector2(145, 670), Vector2(120, 105), 14], [Vector2(285, 670), Vector2(115, 105), 14],
                [Vector2(420, 670), Vector2(125, 105), 8], [Vector2(150, 790), Vector2(170, 100), 6],
                [Vector2(390, 790), Vector2(175, 105), 14], [Vector2(280, 875), Vector2(250, 75), 6]
            ]
        "eat8.png":
            return [
                [Vector2(105, 235), Vector2(85, 175), 0], [Vector2(215, 270), Vector2(110, 120), 3],
                [Vector2(330, 270), Vector2(135, 130), 4], [Vector2(430, 260), Vector2(110, 160), 1],
                [Vector2(130, 415), Vector2(130, 110), 5], [Vector2(275, 415), Vector2(145, 120), 8],
                [Vector2(430, 415), Vector2(130, 115), 14], [Vector2(140, 545), Vector2(125, 125), 6],
                [Vector2(285, 545), Vector2(135, 130), 8], [Vector2(430, 545), Vector2(120, 130), 1],
                [Vector2(145, 670), Vector2(140, 105), 8], [Vector2(290, 670), Vector2(135, 105), 7],
                [Vector2(430, 670), Vector2(130, 105), 14], [Vector2(150, 790), Vector2(170, 100), 6],
                [Vector2(390, 790), Vector2(170, 100), 14], [Vector2(160, 875), Vector2(170, 75), 6]
            ]
        "eat9.png":
            return [
                [Vector2(110, 235), Vector2(90, 175), 9], [Vector2(230, 270), Vector2(135, 120), 14],
                [Vector2(335, 270), Vector2(110, 125), 7], [Vector2(430, 260), Vector2(115, 155), 3],
                [Vector2(140, 415), Vector2(120, 115), 5], [Vector2(290, 415), Vector2(140, 115), 6],
                [Vector2(430, 415), Vector2(135, 115), 14], [Vector2(140, 545), Vector2(120, 120), 1],
                [Vector2(280, 545), Vector2(150, 135), 13], [Vector2(430, 545), Vector2(110, 120), 9],
                [Vector2(145, 670), Vector2(140, 105), 8], [Vector2(290, 670), Vector2(135, 105), 14],
                [Vector2(430, 670), Vector2(130, 105), 14], [Vector2(150, 790), Vector2(170, 100), 6],
                [Vector2(390, 790), Vector2(170, 100), 14], [Vector2(160, 875), Vector2(180, 75), 6]
            ]
        "eat10.png":
            return [
                [Vector2(110, 235), Vector2(90, 175), 9], [Vector2(235, 270), Vector2(130, 120), 4],
                [Vector2(365, 270), Vector2(110, 130), 3], [Vector2(445, 270), Vector2(95, 140), 15],
                [Vector2(145, 415), Vector2(130, 115), 5], [Vector2(285, 415), Vector2(125, 120), 7],
                [Vector2(430, 415), Vector2(145, 115), 8], [Vector2(145, 545), Vector2(140, 120), 6],
                [Vector2(285, 545), Vector2(130, 120), 1], [Vector2(430, 545), Vector2(135, 120), 8],
                [Vector2(145, 670), Vector2(150, 105), 6], [Vector2(290, 670), Vector2(125, 105), 8],
                [Vector2(430, 670), Vector2(130, 105), 14], [Vector2(150, 790), Vector2(175, 100), 6],
                [Vector2(390, 790), Vector2(175, 100), 14], [Vector2(280, 875), Vector2(260, 75), 6]
            ]
        "eat11.png":
            return [
                [Vector2(110, 235), Vector2(90, 175), 9], [Vector2(230, 270), Vector2(135, 120), 14],
                [Vector2(350, 270), Vector2(110, 120), 7], [Vector2(445, 270), Vector2(110, 145), 10],
                [Vector2(145, 415), Vector2(135, 115), 5], [Vector2(290, 415), Vector2(150, 125), 8],
                [Vector2(435, 415), Vector2(145, 115), 6], [Vector2(145, 545), Vector2(120, 130), 8],
                [Vector2(280, 545), Vector2(135, 135), 1], [Vector2(430, 545), Vector2(130, 130), 6],
                [Vector2(145, 670), Vector2(145, 105), 6], [Vector2(290, 670), Vector2(135, 105), 11],
                [Vector2(430, 670), Vector2(130, 105), 11], [Vector2(150, 790), Vector2(175, 100), 6],
                [Vector2(390, 790), Vector2(175, 100), 14], [Vector2(280, 875), Vector2(260, 75), 8]
            ]
    return EAT_ITEM_MAP.get(name, EAT_ITEM_MAP["eat.png"])

func _toggle_food(index: int, on: bool, slot: int = -1) -> void:
    if on and selected_food.size() < 5:
        if not selected_food.has(index):
            selected_food.append(index)
    elif on:
        if slot >= 0 and slot < food_hotspots.size():
            food_hotspots[slot].button_pressed = false
        return
    else:
        selected_food.erase(index)
    if slot >= 0 and slot < food_auras.size():
        food_auras[slot].visible = on
        if on:
            food_auras[slot].scale = Vector2(0.96, 0.96)
            food_auras[slot].pivot_offset = food_auras[slot].size * 0.5
            var pulse := create_tween()
            pulse.tween_property(food_auras[slot], "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
    status_label.text = "Выбрано %d/5 • нажми «СЪЕСТЬ ВЫБРАННОЕ»" % selected_food.size()

func _eat_food() -> void:
    if selected_food.is_empty():
        status_label.text = "Сначала выбери хотя бы один продукт."
        return
    chosen_food = selected_food.duplicate()
    var combo := _combo_level()
    wait_total = clampi(8 + combo + rng.randi_range(-2, 3), 6, 22)
    feed_interval = clampf(3.8 - float(combo) * 0.22, 1.5, 3.8)
    required_taps = clampi(35 - combo * 2 + rng.randi_range(-2, 2), 12, 35)
    _show_wait()

func _combo_level() -> int:
    var s := {}
    for f in chosen_food:
        s[f] = true
    var score := 0
    if s.has(0) and s.has(1): score += 6
    if s.has(0) and s.has(12): score += 2
    if s.has(3) and s.has(12): score += 5
    if s.has(2) and s.has(8): score += 4
    if s.has(9) and s.has(10): score += 4
    if s.has(11) and s.has(8): score += 4
    if s.has(13) and s.has(9): score += 3
    if s.has(1) and s.has(13): score += 2
    if s.has(5) and s.has(4): score -= 2
    if s.has(6) and s.has(4): score -= 2
    if s.has(7) and s.has(6): score -= 1
    return clampi(score, 0, 10)

func _show_wait() -> void:
    phase = Phase.WAIT
    wait_left = float(wait_total)
    feed_count = 0
    feed_auto_left = feed_interval
    _clear_layer()
    _set_scene("res://assets/wait.png" if ResourceLoader.exists("res://assets/wait.png") else "res://assets/sofa_pov.svg")
    title_label.text = "POOPMAN  /  ЛЕНТА"
    timer_label.text = "ЛИСТАЙ • %02d сек" % wait_total
    status_label.text = "Свайп вверх — следующая новость"
    # Bounds align the UI to the actual glass display in the 468x832 source photo.
    var phone := Control.new()
    phone.position = Vector2(137, 176)
    phone.size = Vector2(326, 640)
    phone.clip_contents = true
    phone.mouse_filter = Control.MOUSE_FILTER_IGNORE
    action_layer.add_child(phone)
    var feed_header := Label.new()
    feed_header.position = Vector2(14, 12)
    feed_header.size = Vector2(298, 32)
    feed_header.text = "ЛЕНТА  •  СЕГОДНЯ"
    feed_header.add_theme_font_size_override("font_size", 15)
    feed_header.add_theme_color_override("font_color", Color("#e8edf4"))
    phone.add_child(feed_header)
    feed_column = VBoxContainer.new()
    feed_column.position = Vector2(12, 52)
    feed_column.size = Vector2(302, 570)
    feed_column.mouse_filter = Control.MOUSE_FILTER_IGNORE
    phone.add_child(feed_column)
    _append_news_card()
    _animate_news_entry()

func _next_news_card() -> void:
    if phase != Phase.WAIT or feed_column == null:
        return
    feed_auto_left = feed_interval
    for child in feed_column.get_children():
        child.queue_free()
    _append_news_card()
    _animate_news_entry()

func _animate_news_entry() -> void:
    if feed_column == null or feed_column.get_child_count() == 0:
        return
    var card: Control = feed_column.get_child(0)
    card.modulate.a = 0.0
    card.position.x = 38.0
    var t := create_tween().set_parallel(true)
    t.tween_property(card, "modulate:a", 1.0, 0.22)
    t.tween_property(card, "position:x", 0.0, 0.28).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

func _append_news_card() -> void:
    if feed_column == null:
        return
    var story: Dictionary = news.next_story()
    feed_count += 1
    var card := Panel.new()
    card.mouse_filter = Control.MOUSE_FILTER_IGNORE
    card.custom_minimum_size = Vector2(286, 566)
    var style := StyleBoxFlat.new()
    style.bg_color = Color("#18212c")
    style.bg_color.a = 0.96
    style.corner_radius_top_left = 12
    style.corner_radius_top_right = 12
    style.corner_radius_bottom_left = 12
    style.corner_radius_bottom_right = 12
    style.border_width_bottom = 2
    style.border_color = Color("#394655")
    card.add_theme_stylebox_override("panel", style)
    feed_column.add_child(card)
    var category := Label.new()
    category.position = Vector2(16, 16)
    category.size = Vector2(254, 26)
    category.text = str(story.category).to_upper() + "   •   " + str(story.date)
    category.add_theme_font_size_override("font_size", 11)
    category.add_theme_color_override("font_color", Color("#ffad78"))
    card.add_child(category)
    var headline := Label.new()
    headline.position = Vector2(16, 52)
    headline.size = Vector2(254, 142)
    headline.text = str(story.headline)
    headline.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    headline.add_theme_font_size_override("font_size", 17)
    headline.add_theme_color_override("font_color", Color("#f2f4f7"))
    headline.add_theme_constant_override("line_spacing", 4)
    card.add_child(headline)
    var separator := ColorRect.new()
    separator.position = Vector2(16, 204)
    separator.size = Vector2(254, 2)
    separator.color = Color("#465260")
    card.add_child(separator)
    var body := Label.new()
    body.position = Vector2(16, 222)
    body.size = Vector2(254, 218)
    body.text = str(story.body)
    body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    body.add_theme_font_size_override("font_size", 13)
    body.add_theme_color_override("font_color", Color("#cbd3dc"))
    body.add_theme_constant_override("line_spacing", 4)
    card.add_child(body)
    var footer := Label.new()
    footer.position = Vector2(16, 454)
    footer.size = Vector2(254, 24)
    footer.text = str(story.source) + "   •   " + str(story.tag)
    footer.add_theme_font_size_override("font_size", 10)
    footer.add_theme_color_override("font_color", Color("#9aa7b5"))
    card.add_child(footer)
    var counter := Label.new()
    counter.position = Vector2(16, 496)
    counter.size = Vector2(254, 22)
    counter.text = "НОВОСТЬ №%d  •  СВАЙП ДЛЯ ПРОДОЛЖЕНИЯ" % feed_count
    counter.add_theme_font_size_override("font_size", 9)
    counter.add_theme_color_override("font_color", Color("#ffad78"))
    card.add_child(counter)

func _start_alarm() -> void:
    phase = Phase.ALARM
    alarm_left = 3.0
    _clear_layer()
    _set_scene("res://assets/hall.svg")
    title_label.text = "!!!  ТРЕВОГА  !!!"
    timer_label.text = "3.0"
    status_label.text = "ТАПНИ ПО ЭКРАНУ, ЧТОБЫ РВАНУТЬ В ТУАЛЕТ"
    var flash := ColorRect.new()
    flash.color = Color(0.7, 0.02, 0.02, 0.28)
    flash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
    action_layer.add_child(flash)
    var alarm_tween := create_tween().set_loops()
    alarm_tween.tween_property(flash, "color:a", 0.08, 0.24)
    alarm_tween.tween_property(flash, "color:a", 0.34, 0.24)
    _make_button("БЕЖАТЬ!", Rect2(70, 770, 400, 100), _enter_toilet, true)

func _enter_toilet() -> void:
    if phase != Phase.ALARM:
        return
    phase = Phase.TOILET
    poop_taps = 0
    _clear_layer()
    _set_scene("res://assets/poop.png" if ResourceLoader.exists("res://assets/poop.png") else "res://assets/toilet_pov.svg")
    title_label.text = "POOPMAN  /  СРОЧНО"
    timer_label.text = "0 / %d" % required_taps
    status_label.text = "Нажимай. Не останавливайся."
    poop_button = _make_button("💩\nЖМИ", Rect2(180, 260, 180, 180), _poop_press, true)
    for state_name in ["normal", "hover", "pressed"]:
        var round_style := StyleBoxFlat.new()
        round_style.bg_color = Color("#d65a32") if state_name != "pressed" else Color("#a83d27")
        round_style.corner_radius_top_left = 90
        round_style.corner_radius_top_right = 90
        round_style.corner_radius_bottom_left = 90
        round_style.corner_radius_bottom_right = 90
        round_style.border_width_left = 7
        round_style.border_width_right = 7
        round_style.border_width_top = 7
        round_style.border_width_bottom = 10
        round_style.border_color = Color("#ffcf83")
        poop_button.add_theme_stylebox_override(state_name, round_style)
    poop_button.add_theme_font_size_override("font_size", 28)
    poop_button.pivot_offset = poop_button.size * 0.5
    poop_flash = ColorRect.new()
    poop_flash.color = Color(0.85, 0.04, 0.04, 0.0)
    poop_flash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    poop_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
    action_layer.add_child(poop_flash)
    poop_button.add_theme_color_override("font_shadow_color", Color("#5b2118"))
    poop_button.add_theme_constant_override("shadow_offset_y", 2)

func _poop_press() -> void:
    if phase != Phase.TOILET:
        return
    poop_taps += 1
    if is_instance_valid(poop_button):
        var punch := create_tween()
        punch.tween_property(poop_button, "scale", Vector2(0.91, 0.91), 0.045)
        punch.tween_property(poop_button, "scale", Vector2.ONE, 0.13).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
    background.position = Vector2(rng.randf_range(-5, 5), rng.randf_range(-4, 4))
    var shake := create_tween()
    shake.tween_property(background, "position", Vector2.ZERO, 0.12)
    Input.vibrate_handheld(35)
    if required_taps - poop_taps <= 2:
        var red := create_tween().set_loops(2)
        red.tween_property(poop_flash, "color:a", 0.20, 0.18)
        red.tween_property(poop_flash, "color:a", 0.04, 0.18)
        poop_button.modulate = Color("#ffb0a5")
    timer_label.text = "%d / %d" % [poop_taps, required_taps]
    if poop_taps >= required_taps:
        _show_cleaning()

func _show_cleaning() -> void:
    phase = Phase.CLEAN
    clean_tool = ""
    clean_tool_key = ""
    clean_progress = 0.0
    clean_swipe_active = false
    _clear_layer()
    _set_scene("res://assets/toilet_pov.svg")
    title_label.text = "ФИНАЛЬНЫЙ ЭТАП  /  CLEAN"
    timer_label.text = "ВЫБЕРИ ИНСТРУМЕНТ"
    status_label.text = "Выбери инструмент. У каждого свой способ очистки."
    _make_button("ЗУБНАЯ ЩЁТКА  •  ТОЧНО", Rect2(24, 650, 492, 48), func(): _choose_tool("Зубная щётка", "toothbrush"))
    _make_button("ЁРШИК  •  МОЩНО", Rect2(24, 704, 492, 48), func(): _choose_tool("Ёршик", "toilet_brush"))
    _make_button("ГУБКА  •  ШИРОКО", Rect2(24, 758, 492, 48), func(): _choose_tool("Губка", "sponge"))
    _make_button("ПЕРЧАТКА  •  ВРУЧНУЮ", Rect2(24, 812, 492, 48), func(): _choose_tool("Перчатка", "glove"))
    var secret := _make_button("?", Rect2(474, 92, 42, 42), func(): _choose_tool("Вилка", "fork"))
    secret.add_theme_font_size_override("font_size", 22)

func _add_dirt_overlay(tool_key: String) -> void:
    clean_tool_key = tool_key
    dirt_spots.clear()
    clean_spots_total = 0
    # Transparent dirt-only texture. The toilet background remains untouched.
    dirt_image = Image.create(540, 960, false, Image.FORMAT_RGBA8)
    dirt_image.fill(Color(0, 0, 0, 0))
    dirt_total_pixels = 0
    dirt_removed_pixels = 0
    var stain_rng := RandomNumberGenerator.new()
    stain_rng.randomize()
    for cluster in range(34):
        var cx := stain_rng.randf_range(210.0, 330.0)
        var cy := stain_rng.randf_range(675.0, 815.0)
        var rx := stain_rng.randf_range(8.0, 27.0)
        var ry := stain_rng.randf_range(7.0, 23.0)
        for py in range(maxi(0, int(cy - ry)), mini(960, int(cy + ry) + 1)):
            for px in range(maxi(0, int(cx - rx)), mini(540, int(cx + rx) + 1)):
                var dx := (float(px) - cx) / rx
                var dy := (float(py) - cy) / ry
                var d := dx * dx + dy * dy
                if d <= 1.0:
                    var alpha := clampf((1.0 - d) * stain_rng.randf_range(0.35, 0.85), 0.08, 0.78)
                    var old := dirt_image.get_pixel(px, py)
                    old = Color(0.28, 0.12, 0.045, maxf(old.a, alpha))
                    dirt_image.set_pixel(px, py, old)
    for py in range(960):
        for px in range(540):
            if dirt_image.get_pixel(px, py).a > 0.02:
                dirt_total_pixels += 1
    dirt_texture = ImageTexture.create_from_image(dirt_image)
    dirt_canvas = TextureRect.new()
    dirt_canvas.texture = dirt_texture
    dirt_canvas.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    dirt_canvas.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    dirt_canvas.stretch_mode = TextureRect.STRETCH_SCALE
    dirt_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
    action_layer.add_child(dirt_canvas)
    # No hand/brush cursor sprite: cleaning is performed directly by touch.
    clean_cursor = null

func _choose_tool(tool: String, tool_key: String) -> void:
    clean_tool = tool
    clean_tool_key = tool_key
    clean_progress = 0.0
    clean_swipe_active = false
    _clear_layer()
    _set_scene("res://assets/toilet_pov.svg")
    _add_dirt_overlay(tool_key)
    title_label.text = "CLEAN  /  " + tool.to_upper()
    timer_label.text = "ЧИСТОТА  0%"
    var instruction := "Проводи пальцем по пятнам, чтобы убрать их."
    if tool == "Вилка":
        instruction = "СЕКРЕТНАЯ ВИЛКА! Не спрашивай, почему она работает."
    status_label.text = instruction
    var tool_hint := Label.new()
    tool_hint.position = Vector2(30, 690)
    tool_hint.size = Vector2(480, 36)
    tool_hint.text = "ИНСТРУМЕНТ: " + tool.to_upper() + "  •  ВОДИ ПО ПЯТНАМ"
    tool_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    tool_hint.add_theme_font_size_override("font_size", 16)
    tool_hint.add_theme_color_override("font_color", Color("#fff0d5"))
    action_layer.add_child(tool_hint)
    _make_button("СМЕНИТЬ ИНСТРУМЕНТ", Rect2(70, 790, 400, 68), _show_cleaning)

func _erase_dirt(point: Vector2, radius: float) -> int:
    if dirt_image == null or dirt_canvas == null:
        return 0
    var w := dirt_image.get_width()
    var h := dirt_image.get_height()
    var px := int(point.x / maxf(size.x, 1.0) * w)
    var py := int(point.y / maxf(size.y, 1.0) * h)
    var rx := maxi(2, int(radius / maxf(size.x, 1.0) * w))
    var ry := maxi(2, int(radius / maxf(size.y, 1.0) * h))
    var removed := 0
    for y in range(maxi(0, py - ry), mini(h, py + ry + 1)):
        for x in range(maxi(0, px - rx), mini(w, px + rx + 1)):
            var dx := float(x - px) / float(rx)
            var dy := float(y - py) / float(ry)
            if dx * dx + dy * dy <= 1.0:
                var c := dirt_image.get_pixel(x, y)
                if c.a > 0.02:
                    c.a = 0.0
                    dirt_image.set_pixel(x, y, c)
                    removed += 1
    if removed > 0:
        dirt_removed_pixels += removed
        dirt_texture.update(dirt_image)
    return removed

func _clean_scrub(point: Vector2) -> void:
    if phase != Phase.CLEAN or clean_tool == "":
        return
    var radius := 36.0
    match clean_tool_key:
        "toothbrush":
            radius = 24.0
        "sponge":
            radius = 52.0
        "glove":
            radius = 32.0
        "fork":
            radius = 19.0
    var removed := _erase_dirt(point, radius)
    if removed > 0:
        clean_progress = float(dirt_removed_pixels) / float(maxi(dirt_total_pixels, 1))
        timer_label.text = "ЧИСТОТА  %d%%" % int(clean_progress * 100.0)
        if clean_progress >= 0.985:
            if clean_tool == "Вилка":
                status_label.text = "СЕКРЕТ РАСКРЫТ. Вилкой тоже можно..."
            _cycle_complete()

func _cycle_complete() -> void:
    cycle += 1
    _clear_layer()
    _set_scene("res://assets/hall.svg")
    title_label.text = "ЦИКЛ ПРОЙДЕН"
    timer_label.text = "ДЕНЬ %02d" % cycle
    status_label.text = "Возвращаемся к холодильнику."
    _make_button("ДАЛЬШЕ", Rect2(70, 770, 400, 90), _show_eat)

func _game_over(reason: String) -> void:
    phase = Phase.GAME_OVER
    _clear_layer()
    _set_scene("res://assets/hall.svg")
    title_label.text = "GAME OVER"
    timer_label.text = "ЦИКЛ %02d" % cycle
    status_label.text = reason
    _make_button("НАЧАТЬ ЗАНОВО", Rect2(70, 770, 400, 90), _restart, true)

func _restart() -> void:
    cycle = 1
    poop_taps = 0
    _show_eat()const DEFAULT_FOOD_POS := [Vector2(105,210),Vector2(230,240),Vector2(315,250),Vector2(405,215),Vector2(110,390),Vector2(250,390),Vector2(400,390),Vector2(155,550),Vector2(310,550),Vector2(430,550),Vector2(165,770),Vector2(390,770)]
const EAT_LAYOUTS := {
    "eat.png": {"ids":[0,8,7,1,13,10,9,15,3,14,12,5], "pos":[Vector2(105,210),Vector2(230,240),Vector2(315,250),Vector2(405,215),Vector2(110,390),Vector2(250,390),Vector2(400,390),Vector2(155,550),Vector2(310,550),Vector2(430,550),Vector2(165,770),Vector2(390,770)]},
    "eat1.webp": {"ids":[0,4,14,7,8,1,10,13,12,9,6,5], "pos":[Vector2(105,210),Vector2(230,240),Vector2(315,250),Vector2(405,215),Vector2(110,390),Vector2(250,390),Vector2(400,390),Vector2(155,550),Vector2(310,550),Vector2(430,550),Vector2(165,770),Vector2(390,770)]},
    "eat2.png": {"ids":[0,4,14,7,8,1,10,13,12,9,6,5], "pos":[Vector2(125,265),Vector2(285,255),Vector2(330,295),Vector2(430,300),Vector2(150,445),Vector2(300,440),Vector2(425,450),Vector2(125,540),Vector2(280,560),Vector2(430,560),Vector2(150,690),Vector2(380,820)]},
    "eat4.png": {"ids":[0,4,7,1,14,8,10,12,13,3,5,9], "pos":[Vector2(105,245),Vector2(285,255),Vector2(330,290),Vector2(440,260),Vector2(150,440),Vector2(300,445),Vector2(415,440),Vector2(120,555),Vector2(300,555),Vector2(425,555),Vector2(180,730),Vector2(390,730)]},
    "eat5.png": {"ids":[0,3,4,7,8,1,9,12,13,10,14,5], "pos":[Vector2(105,245),Vector2(205,290),Vector2(285,260),Vector2(360,300),Vector2(440,290),Vector2(145,445),Vector2(300,445),Vector2(420,445),Vector2(145,600),Vector2(300,600),Vector2(420,600),Vector2(390,760)]},
    "eat6.png": {"ids":[0,3,4,7,8,1,10,9,11,13,5,6], "pos":[Vector2(125,265),Vector2(205,285),Vector2(285,255),Vector2(405,270),Vector2(150,440),Vector2(300,440),Vector2(420,440),Vector2(145,600),Vector2(300,600),Vector2(420,600),Vector2(165,800),Vector2(390,800)]},
    "eat7.png": {"ids":[0,3,4,9,14,7,8,1,12,10,13,5], "pos":[Vector2(125,265),Vector2(210,300),Vector2(290,265),Vector2(420,270),Vector2(150,445),Vector2(300,445),Vector2(420,445),Vector2(150,600),Vector2(300,600),Vector2(420,600),Vector2(165,800),Vector2(390,800)]},
    "eat8.png": {"ids":[0,3,4,7,1,8,10,11,13,5,6,14], "pos":[Vector2(125,265),Vector2(210,300),Vector2(290,265),Vector2(420,270),Vector2(150,445),Vector2(300,445),Vector2(420,445),Vector2(150,600),Vector2(300,600),Vector2(420,600),Vector2(165,800),Vector2(390,800)]},
    "eat9.png": {"ids":[2,7,8,6,1,10,13,9,8,14,11,5], "pos":[Vector2(125,265),Vector2(240,300),Vector2(345,300),Vector2(430,300),Vector2(150,445),Vector2(300,445),Vector2(420,445),Vector2(145,600),Vector2(300,600),Vector2(435,600),Vector2(165,800),Vector2(390,800)]},
    "eat10.png": {"ids":[2,4,3,15,7,8,1,9,13,10,11,5], "pos":[Vector2(125,265),Vector2(240,300),Vector2(345,300),Vector2(430,300),Vector2(150,445),Vector2(300,445),Vector2(420,445),Vector2(145,600),Vector2(300,600),Vector2(435,600),Vector2(165,800),Vector2(390,800)]},
    "eat11.png": {"ids":[2,7,8,10,1,9,11,13,5,14,6,8], "pos":[Vector2(125,265),Vector2(240,300),Vector2(345,300),Vector2(430,300),Vector2(150,445),Vector2(300,445),Vector2(420,445),Vector2(145,600),Vector2(300,600),Vector2(435,600),Vector2(165,800),Vector2(390,800)]}
}
const EAT_BACKGROUNDS := ["eat.png", "eat1.webp", "eat2.png", "eat4.png", "eat5.png", "eat6.png", "eat7.png", "eat8.png", "eat9.png", "eat10.png", "eat11.png"]
const EAT_ITEM_MAP := {
    "eat.png": [
        [Vector2(116, 238), Vector2(72, 170), 0], [Vector2(235, 265), Vector2(128, 120), 8],
        [Vector2(309, 292), Vector2(94, 112), 7], [Vector2(414, 255), Vector2(104, 170), 1],
        [Vector2(136, 420), Vector2(112, 122), 6], [Vector2(282, 430), Vector2(112, 132), 10],
        [Vector2(412, 420), Vector2(132, 132), 13], [Vector2(143, 590), Vector2(112, 150), 5],
        [Vector2(304, 592), Vector2(112, 150), 11], [Vector2(426, 590), Vector2(98, 150), 9],
        [Vector2(184, 748), Vector2(170, 118), 6], [Vector2(404, 748), Vector2(150, 118), 14]
    ],
    "eat1.webp": [
        [Vector2(116, 238), Vector2(72, 170), 0], [Vector2(235, 265), Vector2(128, 120), 8],
        [Vector2(309, 292), Vector2(94, 112), 7], [Vector2(414, 255), Vector2(104, 170), 1],
        [Vector2(136, 420), Vector2(112, 122), 6], [Vector2(282, 430), Vector2(112, 132), 10],
        [Vector2(412, 420), Vector2(132, 132), 13], [Vector2(143, 590), Vector2(112, 150), 5],
        [Vector2(304, 592), Vector2(112, 150), 11], [Vector2(426, 590), Vector2(98, 150), 9],
        [Vector2(184, 748), Vector2(170, 118), 6], [Vector2(404, 748), Vector2(150, 118), 14]
    ],
    "eat2.png": [
        [Vector2(116, 245), Vector2(92, 180), 2], [Vector2(245, 245), Vector2(140, 115), 4],
        [Vector2(218, 295), Vector2(108, 110), 14], [Vector2(290, 295), Vector2(80, 105), 14],
        [Vector2(386, 270), Vector2(110, 170), 3], [Vector2(450, 300), Vector2(110, 100), 7],
        [Vector2(140, 430), Vector2(120, 130), 5], [Vector2(280, 435), Vector2(130, 120), 8],
        [Vector2(420, 440), Vector2(130, 120), 14], [Vector2(145, 585), Vector2(120, 145), 1],
        [Vector2(310, 585), Vector2(160, 150), 8], [Vector2(430, 585), Vector2(100, 145), 6]
    ],
    "eat4.png": [
        [Vector2(120, 245), Vector2(82, 170), 0], [Vector2(205, 270), Vector2(105, 120), 14],
        [Vector2(285, 245), Vector2(125, 120), 4], [Vector2(355, 270), Vector2(100, 120), 7],
        [Vector2(430, 265), Vector2(100, 170), 1], [Vector2(140, 440), Vector2(110, 130), 5],
        [Vector2(280, 450), Vector2(130, 120), 8], [Vector2(420, 450), Vector2(130, 130), 6],
        [Vector2(140, 590), Vector2(100, 145), 1], [Vector2(280, 590), Vector2(120, 140), 3],
        [Vector2(420, 590), Vector2(125, 140), 8], [Vector2(300, 745), Vector2(190, 130), 14]
    ],
    "eat5.png": [
        [Vector2(120, 245), Vector2(80, 170), 0], [Vector2(200, 275), Vector2(95, 125), 3],
        [Vector2(300, 250), Vector2(135, 120), 4], [Vector2(420, 260), Vector2(135, 170), 8],
        [Vector2(150, 430), Vector2(115, 130), 14], [Vector2(285, 435), Vector2(120, 120), 5],
        [Vector2(425, 435), Vector2(140, 130), 8], [Vector2(140, 590), Vector2(100, 145), 12],
        [Vector2(270, 590), Vector2(110, 150), 1], [Vector2(415, 590), Vector2(110, 150), 9],
        [Vector2(170, 745), Vector2(150, 120), 6], [Vector2(410, 745), Vector2(150, 120), 14]
    ],
    "eat6.png": [
        [Vector2(120, 245), Vector2(85, 175), 0], [Vector2(205, 280), Vector2(100, 125), 3],
        [Vector2(300, 260), Vector2(130, 135), 4], [Vector2(430, 260), Vector2(105, 170), 1],
        [Vector2(145, 435), Vector2(125, 125), 5], [Vector2(285, 435), Vector2(120, 130), 7],
        [Vector2(425, 435), Vector2(140, 130), 8], [Vector2(145, 590), Vector2(140, 130), 6],
        [Vector2(290, 590), Vector2(145, 125), 8], [Vector2(430, 590), Vector2(120, 130), 6],
        [Vector2(170, 755), Vector2(180, 120), 6], [Vector2(405, 755), Vector2(170, 120), 1]
    ],
    "eat7.png": [
        [Vector2(120, 245), Vector2(85, 175), 0], [Vector2(225, 280), Vector2(130, 125), 4],
        [Vector2(350, 250), Vector2(95, 150), 2], [Vector2(425, 300), Vector2(110, 115), 5],
        [Vector2(150, 435), Vector2(135, 125), 6], [Vector2(290, 435), Vector2(145, 135), 8],
        [Vector2(425, 435), Vector2(130, 125), 7], [Vector2(145, 590), Vector2(100, 140), 12],
        [Vector2(280, 590), Vector2(130, 150), 1], [Vector2(430, 590), Vector2(120, 140), 6],
        [Vector2(170, 745), Vector2(160, 125), 14], [Vector2(410, 745), Vector2(170, 125), 1]
    ],
    "eat8.png": [
        [Vector2(120, 245), Vector2(85, 175), 0], [Vector2(225, 280), Vector2(130, 125), 3],
        [Vector2(330, 280), Vector2(130, 130), 4], [Vector2(430, 280), Vector2(110, 170), 1],
        [Vector2(140, 440), Vector2(115, 125), 5], [Vector2(280, 440), Vector2(145, 130), 8],
        [Vector2(430, 440), Vector2(140, 130), 14], [Vector2(140, 590), Vector2(120, 145), 6],
        [Vector2(285, 590), Vector2(130, 140), 8], [Vector2(430, 590), Vector2(110, 145), 14],
        [Vector2(170, 745), Vector2(170, 125), 6], [Vector2(405, 745), Vector2(170, 125), 14]
    ],
    "eat9.png": [
        [Vector2(120, 245), Vector2(85, 175), 2], [Vector2(235, 275), Vector2(130, 135), 14],
        [Vector2(330, 280), Vector2(120, 130), 7], [Vector2(430, 270), Vector2(120, 170), 3],
        [Vector2(145, 440), Vector2(120, 130), 5], [Vector2(290, 440), Vector2(135, 130), 8],
        [Vector2(430, 440), Vector2(140, 130), 6], [Vector2(145, 590), Vector2(110, 140), 1],
        [Vector2(280, 590), Vector2(150, 150), 13], [Vector2(430, 590), Vector2(105, 145), 9],
        [Vector2(180, 745), Vector2(180, 125), 6], [Vector2(405, 745), Vector2(175, 125), 14]
    ],
    "eat10.png": [
        [Vector2(120, 245), Vector2(85, 175), 2], [Vector2(235, 275), Vector2(140, 145), 4],
        [Vector2(365, 275), Vector2(120, 150), 3], [Vector2(445, 275), Vector2(100, 150), 15],
        [Vector2(145, 440), Vector2(130, 130), 5], [Vector2(285, 440), Vector2(120, 130), 7],
        [Vector2(430, 440), Vector2(140, 130), 8], [Vector2(145, 590), Vector2(140, 140), 6],
        [Vector2(285, 590), Vector2(120, 130), 1], [Vector2(430, 590), Vector2(140, 140), 8],
        [Vector2(175, 745), Vector2(170, 125), 6], [Vector2(405, 745), Vector2(170, 125), 14]
    ],
    "eat11.png": [
        [Vector2(120, 245), Vector2(85, 175), 2], [Vector2(235, 275), Vector2(130, 140), 14],
        [Vector2(345, 275), Vector2(100, 130), 7], [Vector2(445, 275), Vector2(115, 160), 10],
        [Vector2(145, 440), Vector2(120, 135), 5], [Vector2(290, 440), Vector2(150, 140), 8],
        [Vector2(435, 440), Vector2(145, 135), 6], [Vector2(145, 590), Vector2(120, 145), 8],
        [Vector2(280, 590), Vector2(130, 150), 1], [Vector2(430, 590), Vector2(130, 145), 6],
        [Vector2(180, 745), Vector2(180, 125), 6], [Vector2(405, 745), Vector2(180, 125), 8]
    ]
}

var phase: Phase = Phase.EAT
var selected_food: Array[int] = []
var fridge_stock: Array[int] = []
var chosen_food: Array[int] = []
var wait_left := 0.0
var wait_total := 0
var alarm_left := 3.0
var poop_taps := 0
var required_taps := 18
var clean_progress := 0.0
var clean_tool := ""
var cycle := 1
var news = NewsGeneratorScript.new()
var feed_scroll: ScrollContainer
var feed_column: VBoxContainer
var timer_label: Label
var status_label: Label
var title_label: Label
var action_layer: Control
var background: TextureRect
var food_hotspots: Array[Button] = []
var food_button_ids: Array[int] = []
var food_sprites: Array[TextureRect] = []
var food_auras: Array[Panel] = []
const FOOD_SPRITES := ["milk", "pickles", "coffee", "prunes", "banana", "rice", "oatmeal", "cheese"]
var rng := RandomNumberGenerator.new()
var feed_count := 0
var feed_auto_left := 0.0
var feed_interval := 2.8
var poop_button: Button
var poop_flash: ColorRect
var dirt_image: Image
var dirt_texture: ImageTexture
var dirt_canvas: TextureRect
var dirt_total_pixels := 0
var dirt_removed_pixels := 0
var swipe_start := Vector2.ZERO
var swipe_tracking := false
var scene_tween: Tween
var dirt_overlay: TextureRect
var clean_swipe_active := false
var clean_last_point := Vector2.ZERO
var clean_tool_key := ""
var clean_cursor: TextureRect
var dirt_spots: Array[TextureRect] = []
var clean_spots_total := 0

func _ready() -> void:
    rng.randomize()
    _build_base()
    _show_eat()

func _input(event: InputEvent) -> void:
    if phase == Phase.CLEAN and clean_tool != "":
        if event is InputEventScreenTouch:
            if event.pressed:
                clean_swipe_active = true
                clean_last_point = event.position
                _clean_scrub(event.position)
            else:
                clean_swipe_active = false
        elif event is InputEventScreenDrag and clean_swipe_active:
            clean_last_point = event.position
            _clean_scrub(event.position)
        elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
            clean_swipe_active = event.pressed
            clean_last_point = event.position
            if event.pressed:
                _clean_scrub(event.position)
        elif event is InputEventMouseMotion and clean_swipe_active and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
            clean_last_point = event.position
            _clean_scrub(event.position)
        return
    if phase != Phase.WAIT:
        return
    if event is InputEventScreenTouch:
        if event.pressed:
            swipe_start = event.position
            swipe_tracking = true
        elif swipe_tracking:
            var swipe_delta: Vector2 = event.position - swipe_start
            swipe_tracking = false
            if swipe_delta.y < -48.0 and absf(swipe_delta.y) > absf(swipe_delta.x) * 1.15:
                _next_news_card()
    elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
        if event.pressed:
            swipe_start = event.position
            swipe_tracking = true
        elif swipe_tracking:
            var swipe_delta: Vector2 = event.position - swipe_start
            swipe_tracking = false
            if swipe_delta.y < -48.0 and absf(swipe_delta.y) > absf(swipe_delta.x) * 1.15:
                _next_news_card()

func _process(delta: float) -> void:
    if phase == Phase.WAIT:
        wait_left -= delta
        feed_auto_left -= delta
        if feed_auto_left <= 0.0 and wait_left > 0.0:
            _next_news_card()
            feed_auto_left = feed_interval
        timer_label.text = "ЛЕНТА • %02d:%02d" % [int(maxf(wait_left, 0.0)) / 60, int(maxf(wait_left, 0.0)) % 60]
        if wait_left <= 0.0:
            _start_alarm()
    elif phase == Phase.ALARM:
        alarm_left -= delta
        timer_label.text = "!!!  %.1f" % maxf(alarm_left, 0.0)
        if alarm_left <= 0.0:
            _game_over("Ты не успел добежать. Мама открыла дверь.")
    elif phase == Phase.TOILET:
        timer_label.text = "%d / %d" % [poop_taps, required_taps]
    elif phase == Phase.CLEAN:
        timer_label.text = "ЧИСТОТА  %d%%" % int(clean_progress * 100.0)

func _build_base() -> void:
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    background = TextureRect.new()
    background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    background.stretch_mode = TextureRect.STRETCH_SCALE
    background.mouse_filter = Control.MOUSE_FILTER_IGNORE
    add_child(background)
    var vignette := ColorRect.new()
    vignette.color = Color(0.02, 0.015, 0.02, 0.18)
    vignette.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    vignette.mouse_filter = Control.MOUSE_FILTER_IGNORE
    add_child(vignette)
    action_layer = Control.new()
    action_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    action_layer.mouse_filter = Control.MOUSE_FILTER_PASS
    add_child(action_layer)
    title_label = Label.new()
    title_label.position = Vector2(22, 22)
    title_label.size = Vector2(496, 44)
    title_label.add_theme_font_size_override("font_size", 25)
    title_label.add_theme_color_override("font_color", Color("#fff0d5"))
    title_label.add_theme_color_override("font_shadow_color", Color("#160e12"))
    title_label.add_theme_constant_override("shadow_offset_x", 2)
    title_label.add_theme_constant_override("shadow_offset_y", 3)
    title_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
    action_layer.add_child(title_label)
    timer_label = Label.new()
    timer_label.position = Vector2(22, 70)
    timer_label.size = Vector2(496, 32)
    timer_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
    timer_label.add_theme_font_size_override("font_size", 18)
    timer_label.add_theme_color_override("font_color", Color("#ffe2a5"))
    timer_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
    action_layer.add_child(timer_label)
    status_label = Label.new()
    status_label.position = Vector2(22, 900)
    status_label.size = Vector2(496, 38)
    status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    status_label.add_theme_font_size_override("font_size", 16)
    status_label.add_theme_color_override("font_color", Color("#fff0d5"))
    status_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
    action_layer.add_child(status_label)

func _clear_layer() -> void:
    for child in action_layer.get_children():
        if child != title_label and child != timer_label and child != status_label:
            child.queue_free()
    food_hotspots.clear()
    food_button_ids.clear()
    food_sprites.clear()
    food_auras.clear()

func _set_scene(path: String) -> void:
    if scene_tween and scene_tween.is_running():
        scene_tween.kill()
    background.texture = load(path)
    background.modulate.a = 0.72
    background.scale = Vector2(1.035, 1.035)
    background.pivot_offset = Vector2(270, 480)
    scene_tween = create_tween().set_parallel(true)
    scene_tween.tween_property(background, "modulate:a", 1.0, 0.42).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
    scene_tween.tween_property(background, "scale", Vector2.ONE, 1.1).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

func _panel(parent: Control, rect: Rect2, color := Color(0.055, 0.045, 0.055, 0.91), radius := 18) -> Panel:
    var p := Panel.new()
    p.position = rect.position
    p.size = rect.size
    var style := StyleBoxFlat.new()
    style.bg_color = color
    style.corner_radius_top_left = radius
    style.corner_radius_top_right = radius
    style.corner_radius_bottom_left = radius
    style.corner_radius_bottom_right = radius
    style.border_width_left = 2
    style.border_width_right = 2
    style.border_width_top = 2
    style.border_width_bottom = 2
    style.border_color = Color(0.92, 0.72, 0.49, 0.65)
    p.add_theme_stylebox_override("panel", style)
    parent.add_child(p)
    return p

func _make_button(text_value: String, rect: Rect2, callback: Callable, danger := false) -> Button:
    var b := Button.new()
    b.text = text_value
    b.position = rect.position
    b.size = rect.size
    b.add_theme_font_size_override("font_size", 21)
    var normal := StyleBoxFlat.new()
    normal.bg_color = Color("#a92f2b") if danger else Color("#315b55")
    normal.corner_radius_top_left = 14
    normal.corner_radius_top_right = 14
    normal.corner_radius_bottom_left = 14
    normal.corner_radius_bottom_right = 14
    normal.border_width_bottom = 4
    normal.border_color = Color("#211b20")
    b.add_theme_stylebox_override("normal", normal)
    b.add_theme_stylebox_override("hover", normal)
    b.add_theme_stylebox_override("pressed", normal)
    b.add_theme_color_override("font_color", Color("#fff5e7"))
    b.pressed.connect(callback)
    action_layer.add_child(b)
    return b

func _show_eat() -> void:
    phase = Phase.EAT
    selected_food.clear()
    poop_taps = 0
    fridge_stock.clear()
    _clear_layer()
    var available_backgrounds: Array[String] = []
    for filename in EAT_BACKGROUNDS:
        if ResourceLoader.exists("res://assets/" + filename):
            available_backgrounds.append(filename)
    var chosen_background := "eat.png"
    if not available_backgrounds.is_empty():
        var previous := str(get_meta("last_eat_background", ""))
        var choices := available_backgrounds.duplicate()
        if choices.size() > 1:
            choices.erase(previous)
        chosen_background = choices[rng.randi_range(0, choices.size() - 1)]
        set_meta("last_eat_background", chosen_background)
    var template_index := EAT_BACKGROUNDS.find(chosen_background)
    if template_index < 0:
        template_index = 0
    _set_scene("res://assets/" + chosen_background)
    title_label.text = "POOPMAN  /  ХОЛОДИЛЬНИК"
    timer_label.text = "ЦИКЛ %02d" % cycle
    status_label.text = "Коснись продуктов • выбери до 5"
    var regions: Array = EAT_HOTSPOTS[template_index]
    for slot in range(regions.size()):
        var region: Array = regions[slot]
        var rect := Rect2(Vector2(float(region[0]), float(region[1])), Vector2(float(region[2]), float(region[3])))
        var food_id := int(region[4])
        fridge_stock.append(food_id)
        var aura := Panel.new()
        aura.position = rect.position
        aura.size = rect.size
        var aura_style := StyleBoxFlat.new()
        aura_style.bg_color = Color(1.0, 0.68, 0.12, 0.10)
        aura_style.border_color = Color(1.0, 0.78, 0.28, 0.98)
        aura_style.set_border_width_all(3)
        aura_style.set_corner_radius_all(18)
        aura_style.shadow_color = Color(1.0, 0.58, 0.08, 0.9)
        aura_style.shadow_size = 22
        aura.add_theme_stylebox_override("panel", aura_style)
        aura.mouse_filter = Control.MOUSE_FILTER_IGNORE
        aura.visible = false
        action_layer.add_child(aura)
        food_auras.append(aura)
        var hot := Button.new()
        hot.position = rect.position
        hot.size = rect.size
        hot.text = ""
        hot.flat = true
        hot.toggle_mode = true
        hot.focus_mode = Control.FOCUS_NONE
        hot.mouse_filter = Control.MOUSE_FILTER_STOP
        var clear := StyleBoxFlat.new()
        clear.bg_color = Color(1, 0.83, 0.25, 0.0)
        clear.set_border_width_all(0)
        hot.add_theme_stylebox_override("normal", clear)
        hot.add_theme_stylebox_override("hover", clear)
        hot.add_theme_stylebox_override("pressed", clear)
        var captured_food_id := food_id
        var captured_slot := slot
        hot.toggled.connect(func(on: bool): _toggle_food(captured_food_id, on, captured_slot))
        action_layer.add_child(hot)
        food_hotspots.append(hot)
        food_button_ids.append(food_id)
    _make_button("СЪЕСТЬ ВЫБРАННОЕ", Rect2(62, 820, 416, 62), _eat_food, true)

func _toggle_food(index: int, on: bool, slot: int = -1) -> void:
    if on and selected_food.size() < 5:
        if not selected_food.has(index):
            selected_food.append(index)
    elif on:
        if slot >= 0 and slot < food_hotspots.size():
            food_hotspots[slot].button_pressed = false
        return
    else:
        selected_food.erase(index)
    if slot >= 0 and slot < food_auras.size():
        food_auras[slot].visible = on
        if on:
            food_auras[slot].scale = Vector2(0.96, 0.96)
            food_auras[slot].pivot_offset = food_auras[slot].size * 0.5
            var pulse := create_tween()
            pulse.tween_property(food_auras[slot], "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
    status_label.text = "Выбрано %d/5 • нажми «СЪЕСТЬ ВЫБРАННОЕ»" % selected_food.size()

func _eat_food() -> void:
    if selected_food.is_empty():
        status_label.text = "Сначала выбери хотя бы один продукт."
        return
    chosen_food = selected_food.duplicate()
    var combo := _combo_level()
    wait_total = clampi(8 + combo + rng.randi_range(-2, 3), 6, 22)
    feed_interval = clampf(3.8 - float(combo) * 0.22, 1.5, 3.8)
    required_taps = clampi(35 - combo * 2 + rng.randi_range(-2, 2), 12, 35)
    _show_wait()

func _combo_level() -> int:
    var s := {}
    for f in chosen_food:
        s[f] = true
    var score := 0
    if s.has(0) and s.has(1): score += 6
    if s.has(0) and s.has(12): score += 2
    if s.has(3) and s.has(12): score += 5
    if s.has(2) and s.has(8): score += 4
    if s.has(9) and s.has(10): score += 4
    if s.has(11) and s.has(8): score += 4
    if s.has(13) and s.has(9): score += 3
    if s.has(1) and s.has(13): score += 2
    if s.has(5) and s.has(4): score -= 2
    if s.has(6) and s.has(4): score -= 2
    if s.has(7) and s.has(6): score -= 1
    return clampi(score, 0, 10)

func _show_wait() -> void:
    phase = Phase.WAIT
    wait_left = float(wait_total)
    feed_count = 0
    feed_auto_left = feed_interval
    _clear_layer()
    _set_scene("res://assets/wait.png" if ResourceLoader.exists("res://assets/wait.png") else "res://assets/sofa_pov.svg")
    title_label.text = "POOPMAN  /  ЛЕНТА"
    timer_label.text = "ЛИСТАЙ • %02d сек" % wait_total
    status_label.text = "Свайп вверх — следующая новость"
    # Bounds align the UI to the actual glass display in the 468x832 source photo.
    var phone := Control.new()
    phone.position = Vector2(137, 176)
    phone.size = Vector2(326, 640)
    phone.clip_contents = true
    phone.mouse_filter = Control.MOUSE_FILTER_IGNORE
    action_layer.add_child(phone)
    var feed_header := Label.new()
    feed_header.position = Vector2(14, 12)
    feed_header.size = Vector2(298, 32)
    feed_header.text = "ЛЕНТА  •  СЕГОДНЯ"
    feed_header.add_theme_font_size_override("font_size", 15)
    feed_header.add_theme_color_override("font_color", Color("#e8edf4"))
    phone.add_child(feed_header)
    feed_column = VBoxContainer.new()
    feed_column.position = Vector2(12, 52)
    feed_column.size = Vector2(302, 570)
    feed_column.mouse_filter = Control.MOUSE_FILTER_IGNORE
    phone.add_child(feed_column)
    _append_news_card()
    _animate_news_entry()

func _next_news_card() -> void:
    if phase != Phase.WAIT or feed_column == null:
        return
    feed_auto_left = feed_interval
    for child in feed_column.get_children():
        child.queue_free()
    _append_news_card()
    _animate_news_entry()

func _animate_news_entry() -> void:
    if feed_column == null or feed_column.get_child_count() == 0:
        return
    var card: Control = feed_column.get_child(0)
    card.modulate.a = 0.0
    card.position.x = 38.0
    var t := create_tween().set_parallel(true)
    t.tween_property(card, "modulate:a", 1.0, 0.22)
    t.tween_property(card, "position:x", 0.0, 0.28).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

func _append_news_card() -> void:
    if feed_column == null:
        return
    var story: Dictionary = news.next_story()
    feed_count += 1
    var card := Panel.new()
    card.mouse_filter = Control.MOUSE_FILTER_IGNORE
    card.custom_minimum_size = Vector2(286, 566)
    var style := StyleBoxFlat.new()
    style.bg_color = Color("#18212c")
    style.bg_color.a = 0.96
    style.corner_radius_top_left = 12
    style.corner_radius_top_right = 12
    style.corner_radius_bottom_left = 12
    style.corner_radius_bottom_right = 12
    style.border_width_bottom = 2
    style.border_color = Color("#394655")
    card.add_theme_stylebox_override("panel", style)
    feed_column.add_child(card)
    var category := Label.new()
    category.position = Vector2(16, 16)
    category.size = Vector2(254, 26)
    category.text = str(story.category).to_upper() + "   •   " + str(story.date)
    category.add_theme_font_size_override("font_size", 11)
    category.add_theme_color_override("font_color", Color("#ffad78"))
    card.add_child(category)
    var headline := Label.new()
    headline.position = Vector2(16, 52)
    headline.size = Vector2(254, 142)
    headline.text = str(story.headline)
    headline.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    headline.add_theme_font_size_override("font_size", 17)
    headline.add_theme_color_override("font_color", Color("#f2f4f7"))
    headline.add_theme_constant_override("line_spacing", 4)
    card.add_child(headline)
    var separator := ColorRect.new()
    separator.position = Vector2(16, 204)
    separator.size = Vector2(254, 2)
    separator.color = Color("#465260")
    card.add_child(separator)
    var body := Label.new()
    body.position = Vector2(16, 222)
    body.size = Vector2(254, 218)
    body.text = str(story.body)
    body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    body.add_theme_font_size_override("font_size", 13)
    body.add_theme_color_override("font_color", Color("#cbd3dc"))
    body.add_theme_constant_override("line_spacing", 4)
    card.add_child(body)
    var footer := Label.new()
    footer.position = Vector2(16, 454)
    footer.size = Vector2(254, 24)
    footer.text = str(story.source) + "   •   " + str(story.tag)
    footer.add_theme_font_size_override("font_size", 10)
    footer.add_theme_color_override("font_color", Color("#9aa7b5"))
    card.add_child(footer)
    var counter := Label.new()
    counter.position = Vector2(16, 496)
    counter.size = Vector2(254, 22)
    counter.text = "НОВОСТЬ №%d  •  СВАЙП ДЛЯ ПРОДОЛЖЕНИЯ" % feed_count
    counter.add_theme_font_size_override("font_size", 9)
    counter.add_theme_color_override("font_color", Color("#ffad78"))
    card.add_child(counter)

func _start_alarm() -> void:
    phase = Phase.ALARM
    alarm_left = 3.0
    _clear_layer()
    _set_scene("res://assets/hall.svg")
    title_label.text = "!!!  ТРЕВОГА  !!!"
    timer_label.text = "3.0"
    status_label.text = "ТАПНИ ПО ЭКРАНУ, ЧТОБЫ РВАНУТЬ В ТУАЛЕТ"
    var flash := ColorRect.new()
    flash.color = Color(0.7, 0.02, 0.02, 0.28)
    flash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
    action_layer.add_child(flash)
    var alarm_tween := create_tween().set_loops()
    alarm_tween.tween_property(flash, "color:a", 0.08, 0.24)
    alarm_tween.tween_property(flash, "color:a", 0.34, 0.24)
    _make_button("БЕЖАТЬ!", Rect2(70, 770, 400, 100), _enter_toilet, true)

func _enter_toilet() -> void:
    if phase != Phase.ALARM:
        return
    phase = Phase.TOILET
    poop_taps = 0
    _clear_layer()
    _set_scene("res://assets/poop.png" if ResourceLoader.exists("res://assets/poop.png") else "res://assets/toilet_pov.svg")
    title_label.text = "POOPMAN  /  СРОЧНО"
    timer_label.text = "0 / %d" % required_taps
    status_label.text = "Нажимай. Не останавливайся."
    poop_button = _make_button("💩\nЖМИ", Rect2(180, 260, 180, 180), _poop_press, true)
    for state_name in ["normal", "hover", "pressed"]:
        var round_style := StyleBoxFlat.new()
        round_style.bg_color = Color("#d65a32") if state_name != "pressed" else Color("#a83d27")
        round_style.corner_radius_top_left = 90
        round_style.corner_radius_top_right = 90
        round_style.corner_radius_bottom_left = 90
        round_style.corner_radius_bottom_right = 90
        round_style.border_width_left = 7
        round_style.border_width_right = 7
        round_style.border_width_top = 7
        round_style.border_width_bottom = 10
        round_style.border_color = Color("#ffcf83")
        poop_button.add_theme_stylebox_override(state_name, round_style)
    poop_button.add_theme_font_size_override("font_size", 28)
    poop_button.pivot_offset = poop_button.size * 0.5
    poop_flash = ColorRect.new()
    poop_flash.color = Color(0.85, 0.04, 0.04, 0.0)
    poop_flash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    poop_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
    action_layer.add_child(poop_flash)
    poop_button.add_theme_color_override("font_shadow_color", Color("#5b2118"))
    poop_button.add_theme_constant_override("shadow_offset_y", 2)

func _poop_press() -> void:
    if phase != Phase.TOILET:
        return
    poop_taps += 1
    if is_instance_valid(poop_button):
        var punch := create_tween()
        punch.tween_property(poop_button, "scale", Vector2(0.91, 0.91), 0.045)
        punch.tween_property(poop_button, "scale", Vector2.ONE, 0.13).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
    background.position = Vector2(rng.randf_range(-5, 5), rng.randf_range(-4, 4))
    var shake := create_tween()
    shake.tween_property(background, "position", Vector2.ZERO, 0.12)
    Input.vibrate_handheld(35)
    if required_taps - poop_taps <= 2:
        var red := create_tween().set_loops(2)
        red.tween_property(poop_flash, "color:a", 0.20, 0.18)
        red.tween_property(poop_flash, "color:a", 0.04, 0.18)
        poop_button.modulate = Color("#ffb0a5")
    timer_label.text = "%d / %d" % [poop_taps, required_taps]
    if poop_taps >= required_taps:
        _show_cleaning()

func _show_cleaning() -> void:
    phase = Phase.CLEAN
    clean_tool = ""
    clean_tool_key = ""
    clean_progress = 0.0
    clean_swipe_active = false
    _clear_layer()
    _set_scene("res://assets/toilet_pov.svg")
    title_label.text = "ФИНАЛЬНЫЙ ЭТАП  /  CLEAN"
    timer_label.text = "ВЫБЕРИ ИНСТРУМЕНТ"
    status_label.text = "Выбери инструмент. У каждого свой способ очистки."
    _make_button("ЗУБНАЯ ЩЁТКА  •  ТОЧНО", Rect2(24, 650, 492, 48), func(): _choose_tool("Зубная щётка", "toothbrush"))
    _make_button("ЁРШИК  •  МОЩНО", Rect2(24, 704, 492, 48), func(): _choose_tool("Ёршик", "toilet_brush"))
    _make_button("ГУБКА  •  ШИРОКО", Rect2(24, 758, 492, 48), func(): _choose_tool("Губка", "sponge"))
    _make_button("ПЕРЧАТКА  •  ВРУЧНУЮ", Rect2(24, 812, 492, 48), func(): _choose_tool("Перчатка", "glove"))
    var secret := _make_button("?", Rect2(474, 92, 42, 42), func(): _choose_tool("Вилка", "fork"))
    secret.add_theme_font_size_override("font_size", 22)

func _add_dirt_overlay(tool_key: String) -> void:
    clean_tool_key = tool_key
    dirt_spots.clear()
    clean_spots_total = 0
    # Transparent dirt-only texture. The toilet background remains untouched.
    dirt_image = Image.create(540, 960, false, Image.FORMAT_RGBA8)
    dirt_image.fill(Color(0, 0, 0, 0))
    dirt_total_pixels = 0
    dirt_removed_pixels = 0
    var stain_rng := RandomNumberGenerator.new()
    stain_rng.randomize()
    for cluster in range(34):
        var cx := stain_rng.randf_range(210.0, 330.0)
        var cy := stain_rng.randf_range(675.0, 815.0)
        var rx := stain_rng.randf_range(8.0, 27.0)
        var ry := stain_rng.randf_range(7.0, 23.0)
        for py in range(maxi(0, int(cy - ry)), mini(960, int(cy + ry) + 1)):
            for px in range(maxi(0, int(cx - rx)), mini(540, int(cx + rx) + 1)):
                var dx := (float(px) - cx) / rx
                var dy := (float(py) - cy) / ry
                var d := dx * dx + dy * dy
                if d <= 1.0:
                    var alpha := clampf((1.0 - d) * stain_rng.randf_range(0.35, 0.85), 0.08, 0.78)
                    var old := dirt_image.get_pixel(px, py)
                    old = Color(0.28, 0.12, 0.045, maxf(old.a, alpha))
                    dirt_image.set_pixel(px, py, old)
    for py in range(960):
        for px in range(540):
            if dirt_image.get_pixel(px, py).a > 0.02:
                dirt_total_pixels += 1
    dirt_texture = ImageTexture.create_from_image(dirt_image)
    dirt_canvas = TextureRect.new()
    dirt_canvas.texture = dirt_texture
    dirt_canvas.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    dirt_canvas.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    dirt_canvas.stretch_mode = TextureRect.STRETCH_SCALE
    dirt_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
    action_layer.add_child(dirt_canvas)
    # No hand/brush cursor sprite: cleaning is performed directly by touch.
    clean_cursor = null

func _choose_tool(tool: String, tool_key: String) -> void:
    clean_tool = tool
    clean_tool_key = tool_key
    clean_progress = 0.0
    clean_swipe_active = false
    _clear_layer()
    _set_scene("res://assets/toilet_pov.svg")
    _add_dirt_overlay(tool_key)
    title_label.text = "CLEAN  /  " + tool.to_upper()
    timer_label.text = "ЧИСТОТА  0%"
    var instruction := "Проводи пальцем по пятнам, чтобы убрать их."
    if tool == "Вилка":
        instruction = "СЕКРЕТНАЯ ВИЛКА! Не спрашивай, почему она работает."
    status_label.text = instruction
    var tool_hint := Label.new()
    tool_hint.position = Vector2(30, 690)
    tool_hint.size = Vector2(480, 36)
    tool_hint.text = "ИНСТРУМЕНТ: " + tool.to_upper() + "  •  ВОДИ ПО ПЯТНАМ"
    tool_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    tool_hint.add_theme_font_size_override("font_size", 16)
    tool_hint.add_theme_color_override("font_color", Color("#fff0d5"))
    action_layer.add_child(tool_hint)
    _make_button("СМЕНИТЬ ИНСТРУМЕНТ", Rect2(70, 790, 400, 68), _show_cleaning)

func _erase_dirt(point: Vector2, radius: float) -> int:
    if dirt_image == null or dirt_canvas == null:
        return 0
    var w := dirt_image.get_width()
    var h := dirt_image.get_height()
    var px := int(point.x / maxf(size.x, 1.0) * w)
    var py := int(point.y / maxf(size.y, 1.0) * h)
    var rx := maxi(2, int(radius / maxf(size.x, 1.0) * w))
    var ry := maxi(2, int(radius / maxf(size.y, 1.0) * h))
    var removed := 0
    for y in range(maxi(0, py - ry), mini(h, py + ry + 1)):
        for x in range(maxi(0, px - rx), mini(w, px + rx + 1)):
            var dx := float(x - px) / float(rx)
            var dy := float(y - py) / float(ry)
            if dx * dx + dy * dy <= 1.0:
                var c := dirt_image.get_pixel(x, y)
                if c.a > 0.02:
                    c.a = 0.0
                    dirt_image.set_pixel(x, y, c)
                    removed += 1
    if removed > 0:
        dirt_removed_pixels += removed
        dirt_texture.update(dirt_image)
    return removed

func _clean_scrub(point: Vector2) -> void:
    if phase != Phase.CLEAN or clean_tool == "":
        return
    var radius := 36.0
    match clean_tool_key:
        "toothbrush":
            radius = 24.0
        "sponge":
            radius = 52.0
        "glove":
            radius = 32.0
        "fork":
            radius = 19.0
    var removed := _erase_dirt(point, radius)
    if removed > 0:
        clean_progress = float(dirt_removed_pixels) / float(maxi(dirt_total_pixels, 1))
        timer_label.text = "ЧИСТОТА  %d%%" % int(clean_progress * 100.0)
        if clean_progress >= 0.985:
            if clean_tool == "Вилка":
                status_label.text = "СЕКРЕТ РАСКРЫТ. Вилкой тоже можно..."
            _cycle_complete()

func _cycle_complete() -> void:
    cycle += 1
    _clear_layer()
    _set_scene("res://assets/hall.svg")
    title_label.text = "ЦИКЛ ПРОЙДЕН"
    timer_label.text = "ДЕНЬ %02d" % cycle
    status_label.text = "Возвращаемся к холодильнику."
    _make_button("ДАЛЬШЕ", Rect2(70, 770, 400, 90), _show_eat)

func _game_over(reason: String) -> void:
    phase = Phase.GAME_OVER
    _clear_layer()
    _set_scene("res://assets/hall.svg")
    title_label.text = "GAME OVER"
    timer_label.text = "ЦИКЛ %02d" % cycle
    status_label.text = reason
    _make_button("НАЧАТЬ ЗАНОВО", Rect2(70, 770, 400, 90), _restart, true)

func _restart() -> void:
    cycle = 1
    poop_taps = 0
    _show_eat()
