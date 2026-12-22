extends SceneTree

func _initialize() -> void:
    call_deferred("_run_smoke_test")

func _fail(message: String) -> void:
    push_error("SMOKE TEST FAILED: " + message)
    quit(1)

func _run_smoke_test() -> void:
    var packed = load("res://scenes/main.tscn")
    if packed == null or not (packed is PackedScene):
        _fail("main scene could not be loaded")
        return

    var game = packed.instantiate()
    if game == null:
        _fail("main scene could not be instantiated")
        return
    root.add_child(game)
    await process_frame

    # Stage 1: EAT must load real art, expose selectable products and show selection aura.
    if not game.has_method("_show_eat") or game.get("background") == null or game.get("background").texture == null:
        _fail("EAT scene or script did not load")
        return
    if game.get("food_hotspots").size() < 12 or game.get("food_auras").size() != game.get("food_hotspots").size():
        _fail("EAT product hit areas or selection auras are missing")
        return
    game.call("_toggle_food", game.get("food_button_ids")[0], true, 0)
    if not game.get("food_auras")[0].visible:
        _fail("EAT selected product aura did not appear")
        return
    game.call("_toggle_food", game.get("food_button_ids")[0], false, 0)

    # Stage 2: feed is clipped to the phone glass; news cards advance and rewind.
    game.set("wait_total", 10)
    game.call("_show_wait")
    var feed = game.get("feed_viewport")
    if feed == null:
        _fail("WAIT feed viewport was not created")
        return
    var feed_rect: Rect2 = feed.get_rect()
    if feed_rect.position.x < 150 or feed_rect.position.y < 190 or feed_rect.end.x > 450 or feed_rect.end.y > 805:
        _fail("WAIT feed escaped phone display: " + str(feed_rect))
        return
    if game.get("title_label").visible or game.get("timer_label").visible or game.get("status_label").visible:
        _fail("WAIT has external UI outside the phone")
        return
    var column = game.get("feed_column")
    if column == null or column.get_child_count() != 1:
        _fail("WAIT must display exactly one news card")
        return
    game.call("_next_news_card", 1)
    await process_frame
    if game.get("feed_history_index") != 3 or game.get("feed_column").get_child_count() != 1:
        _fail("WAIT swipe-up did not advance exactly one story")
        return
    game.call("_next_news_card", -1)
    await process_frame
    if game.get("feed_history_index") != 2:
        _fail("WAIT swipe-down did not return to the previous story")
        return
    var generator = game.get("news")
    if generator.call("get_variant_count") < 50000:
        _fail("news generator has fewer than 50,000 possible variants")
        return
    for i in range(27):
        generator.call("next_story")
    var unique_headlines := {}
    for i in range(120):
        var story: Dictionary = generator.call("next_story")
        unique_headlines[story.headline] = true
    if unique_headlines.size() != 120:
        _fail("generated news repeated within the test sample")
        return

    # Stage 3: ALARM -> TOILET uses the toilet POV, not the CLEAN photograph.
    game.call("_start_alarm")
    if int(game.get("phase")) != 2:
        _fail("WAIT -> ALARM transition")
        return
    game.call("_enter_toilet")
    if int(game.get("phase")) != 3:
        _fail("ALARM -> TOILET transition")
        return
    var toilet_texture: Texture2D = game.get("background").texture
    if toilet_texture == null or not toilet_texture.resource_path.contains("poop.png"):
        _fail("TOILET is not using the dedicated poop.png first-person background")
        return
    if game.get("poop_button") == null or game.get("dirt_total_pixels") != 0:
        _fail("TOILET button is missing or CLEAN dirt leaked into POOP")
        return
    var taps: int = game.get("required_taps")
    for i in range(taps):
        game.call("_poop_press")
    if int(game.get("phase")) != 4:
        _fail("TOILET tap challenge did not enter CLEAN")
        return
    var clean_texture: Texture2D = game.get("background").texture
    if clean_texture == null or not clean_texture.resource_path.contains("clean1.webp"):
        _fail("CLEAN is not using its own clean1.webp background")
        return

    # Stage 4: CLEAN must have an actual transparent stain layer and erase pixels.
    for tool_key in ["toothbrush", "toilet_brush", "sponge", "glove", "fork"]:
        if not ResourceLoader.exists("res://assets/clean_cursor_%s.svg" % tool_key):
            _fail("missing CLEAN tool cursor: " + tool_key)
            return
    game.call("_choose_tool", "Ёршик", "toilet_brush")
    if int(game.get("dirt_total_pixels")) < 100:
        _fail("CLEAN stain layer is empty")
        return
    game.call("_clean_scrub", Vector2(270, 640))
    if int(game.get("dirt_removed_pixels")) <= 0:
        _fail("CLEAN finger scrub did not remove stain pixels")
        return
    # Sweep a grid across the bowl; the real completion threshold must be reachable.
    for y in range(520, 756, 28):
        for x in range(95, 446, 28):
            game.call("_clean_scrub", Vector2(x, y))
            if int(game.get("phase")) == 6:
                break
        if int(game.get("phase")) == 6:
            break
    if int(game.get("phase")) != 6 or str(game.get("clean_tool")) != "":
        _fail("CLEAN finger scrubbing could not complete the stain layer")
        return

    print("SMOKE TEST PASSED: EAT selection, phone feed, 53k news variants, ALARM, TOILET, CLEAN scrub and completion")
    quit(0)
