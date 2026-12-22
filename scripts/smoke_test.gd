extends SceneTree

func _initialize() -> void:
    call_deferred("_run_smoke_test")

func _run_smoke_test() -> void:
    var packed = load("res://scenes/main.tscn")
    if packed == null or not (packed is PackedScene):
        push_error("SMOKE TEST FAILED: main scene could not be loaded")
        quit(1)
        return

    var game = packed.instantiate()
    if game == null:
        push_error("SMOKE TEST FAILED: main scene could not be instantiated")
        quit(1)
        return

    root.add_child(game)
    await process_frame

    if not game.has_method("_show_eat"):
        push_error("SMOKE TEST FAILED: main.gd did not attach or compile")
        quit(1)
        return
    if game.get("background") == null or game.get("background").texture == null:
        push_error("SMOKE TEST FAILED: opening fridge background was not loaded")
        quit(1)
        return
    if game.get("food_hotspots").size() < 12:
        push_error("SMOKE TEST FAILED: expected 8 interactive food hotspots")
        quit(1)
        return

    # Stage 2 regression check: the feed must remain inside the phone glass
    # in wait.png (logical 540x960 coordinates), not cover the full canvas.
    game.set("wait_total", 45)
    game.call("_show_wait")
    var feed = game.get("feed_viewport")
    if feed == null:
        push_error("SMOKE TEST FAILED: stage 2 feed viewport was not created")
        quit(1)
        return
    var feed_rect: Rect2 = feed.get_rect()
    if feed_rect.position.x < 150 or feed_rect.position.y < 190 or feed_rect.end.x > 450 or feed_rect.end.y > 805:
        push_error("SMOKE TEST FAILED: stage 2 feed escaped the phone screen: " + str(feed_rect))
        quit(1)
        return
    var column = game.get("feed_column")
    if column == null or column.get_child_count() != 1:
        push_error("SMOKE TEST FAILED: stage 2 did not render exactly one current news card")
        quit(1)
        return
    var card = column.get_child(0)
    if card.size.x > 276 or card.size.y > 562:
        push_error("SMOKE TEST FAILED: news card exceeds phone content bounds")
        quit(1)
        return

    # Transition regression checks: the edits to stage 2 must not break later stages.
    game.call("_start_alarm")
    if int(game.get("phase")) != 2:
        push_error("SMOKE TEST FAILED: WAIT -> ALARM transition")
        quit(1)
        return
    game.call("_enter_toilet")
    if int(game.get("phase")) != 3:
        push_error("SMOKE TEST FAILED: ALARM -> TOILET transition")
        quit(1)
        return
    game.call("_show_cleaning")
    if int(game.get("phase")) != 4:
        push_error("SMOKE TEST FAILED: TOILET -> CLEAN transition")
        quit(1)
        return

    print("SMOKE TEST PASSED: EAT, phone-bounded WAIT feed, ALARM, TOILET and CLEAN transitions")
    quit(0)
