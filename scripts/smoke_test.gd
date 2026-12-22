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
    if game.get("food_hotspots").size() != 12:
        push_error("SMOKE TEST FAILED: expected 8 interactive food hotspots")
        quit(1)
        return

    print("SMOKE TEST PASSED: main scene, script, background and 12 food hotspots loaded")
    quit(0)
