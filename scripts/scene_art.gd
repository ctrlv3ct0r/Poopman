extends Control

var kind := "fridge"

func _draw() -> void:
	var w := size.x
	var h := size.y
	draw_rect(Rect2(Vector2.ZERO, size), Color("#1e293b"), true)
	match kind:
		"news":
			draw_rect(Rect2(w * 0.12, h * 0.12, w * 0.76, h * 0.76), Color("#334155"), true)
			draw_circle(Vector2(w * 0.32, h * 0.42), h * 0.12, Color("#f59e0b"))
			draw_rect(Rect2(w * 0.52, h * 0.28, w * 0.25, h * 0.34), Color("#38bdf8"), true)
			draw_line(Vector2(w * 0.2, h * 0.72), Vector2(w * 0.8, h * 0.72), Color("#e2e8f0"), 5)
			draw_circle(Vector2(w * 0.7, h * 0.2), h * 0.045, Color("#f472b6"))
		"news_tech":
			draw_rect(Rect2(w * 0.28, h * 0.2, w * 0.44, h * 0.58), Color("#1e293b"), true)
			draw_rect(Rect2(w * 0.36, h * 0.3, w * 0.28, h * 0.34), Color("#38bdf8"), true)
			for i in range(4):
				draw_line(Vector2(w * 0.18, h * (0.28 + i * 0.14)), Vector2(w * 0.28, h * (0.28 + i * 0.14)), Color("#f59e0b"), 3)
				draw_line(Vector2(w * 0.72, h * (0.28 + i * 0.14)), Vector2(w * 0.82, h * (0.28 + i * 0.14)), Color("#f59e0b"), 3)
		"news_science":
			draw_circle(Vector2(w * 0.5, h * 0.5), h * 0.27, Color("#0f766e"))
			draw_arc(Vector2(w * 0.5, h * 0.5), h * 0.32, 0, TAU, 32, Color("#99f6e4"), 3)
			draw_arc(Vector2(w * 0.5, h * 0.5), h * 0.18, 0, TAU, 32, Color("#fef08a"), 3)
			draw_circle(Vector2(w * 0.5, h * 0.5), h * 0.07, Color("#fef3c7"))
		"news_economy":
			draw_rect(Rect2(w * 0.18, h * 0.65, w * 0.16, h * 0.2), Color("#fbbf24"), true)
			draw_rect(Rect2(w * 0.42, h * 0.42, w * 0.16, h * 0.43), Color("#34d399"), true)
			draw_rect(Rect2(w * 0.66, h * 0.22, w * 0.16, h * 0.63), Color("#60a5fa"), true)
			draw_line(Vector2(w * 0.12, h * 0.86), Vector2(w * 0.88, h * 0.86), Color("#e2e8f0"), 3)
		"news_transport":
			draw_rect(Rect2(w * 0.12, h * 0.28, w * 0.76, h * 0.46), Color("#2563eb"), true)
			draw_rect(Rect2(w * 0.2, h * 0.36, w * 0.24, h * 0.18), Color("#bae6fd"), true)
			draw_rect(Rect2(w * 0.5, h * 0.36, w * 0.24, h * 0.18), Color("#bae6fd"), true)
			draw_circle(Vector2(w * 0.3, h * 0.76), h * 0.09, Color("#111827"))
			draw_circle(Vector2(w * 0.7, h * 0.76), h * 0.09, Color("#111827"))
		"news_culture":
			draw_circle(Vector2(w * 0.37, h * 0.42), h * 0.2, Color("#f59e0b"))
			draw_circle(Vector2(w * 0.65, h * 0.42), h * 0.2, Color("#c084fc"))
			draw_arc(Vector2(w * 0.37, h * 0.48), h * 0.12, 0.2, 2.9, 20, Color("#422006"), 3)
			draw_arc(Vector2(w * 0.65, h * 0.48), h * 0.12, 0.2, 2.9, 20, Color("#3b0764"), 3)
		"news_city":
			draw_rect(Rect2(w * 0.16, h * 0.42, w * 0.2, h * 0.44), Color("#64748b"), true)
			draw_rect(Rect2(w * 0.4, h * 0.22, w * 0.22, h * 0.64), Color("#475569"), true)
			draw_rect(Rect2(w * 0.68, h * 0.34, w * 0.17, h * 0.52), Color("#94a3b8"), true)
			for x in [0.22, 0.46, 0.54, 0.73]:
				for y in [0.52, 0.66]:
					draw_rect(Rect2(w * x, h * y, w * 0.05, h * 0.07), Color("#fde68a"), true)
		"fridge":
			draw_rect(Rect2(w * 0.25, h * 0.08, w * 0.5, h * 0.82), Color("#991b1b"), true)
			draw_rect(Rect2(w * 0.29, h * 0.12, w * 0.42, h * 0.74), Color("#fee2e2"), true)
			draw_line(Vector2(w * 0.5, h * 0.12), Vector2(w * 0.5, h * 0.86), Color("#7f1d1d"), 5)
			for j in range(3):
				draw_line(Vector2(w * 0.31, h * (0.34 + j * 0.2)), Vector2(w * 0.69, h * (0.34 + j * 0.2)), Color("#94a3b8"), 4)
			draw_circle(Vector2(w * 0.46, h * 0.25), 15, Color("#facc15"))
			draw_circle(Vector2(w * 0.58, h * 0.25), 15, Color("#86efac"))
		"sofa":
			draw_rect(Rect2(w * 0.12, h * 0.48, w * 0.76, h * 0.32), Color("#7c3aed"), true)
			draw_rect(Rect2(w * 0.08, h * 0.42, w * 0.84, h * 0.18), Color("#8b5cf6"), true)
			draw_rect(Rect2(w * 0.2, h * 0.8, 12, h * 0.1), Color("#c4b5fd"), true)
			draw_rect(Rect2(w * 0.72, h * 0.8, 12, h * 0.1), Color("#c4b5fd"), true)
			draw_rect(Rect2(w * 0.4, h * 0.18, w * 0.2, h * 0.18), Color("#0f172a"), true)
			draw_rect(Rect2(w * 0.42, h * 0.2, w * 0.16, h * 0.14), Color("#38bdf8"), true)
		"alarm":
			draw_colored_polygon(PackedVector2Array([Vector2(w * 0.5, h * 0.05), Vector2(w * 0.12, h * 0.8), Vector2(w * 0.88, h * 0.8)]), Color("#dc2626"))
			draw_string(ThemeDB.fallback_font, Vector2(w * 0.44, h * 0.58), "!", HORIZONTAL_ALIGNMENT_LEFT, -1, 86, Color.WHITE)
		"toilet":
			draw_rect(Rect2(w * 0.32, h * 0.18, w * 0.36, h * 0.52), Color("#e2e8f0"), true)
			draw_rect(Rect2(w * 0.27, h * 0.14, w * 0.46, h * 0.13), Color("#f8fafc"), true)
			draw_rect(Rect2(w * 0.36, h * 0.52, w * 0.28, h * 0.22), Color("#94a3b8"), true)
			draw_rect(Rect2(w * 0.2, h * 0.82, w * 0.22, h * 0.12), Color("#fbbf24"), true)
			draw_rect(Rect2(w * 0.58, h * 0.82, w * 0.22, h * 0.12), Color("#fbbf24"), true)
		"clean":
			draw_rect(Rect2(w * 0.2, h * 0.2, w * 0.6, h * 0.58), Color("#cbd5e1"), true)
			draw_arc(Vector2(w * 0.5, h * 0.45), w * 0.22, 0, TAU, 48, Color("#64748b"), 8)
			draw_line(Vector2(w * 0.3, h * 0.7), Vector2(w * 0.7, h * 0.7), Color("#38bdf8"), 7)
		"hall":
			draw_rect(Rect2(w * 0.2, h * 0.05, w * 0.6, h * 0.9), Color("#334155"), true)
			draw_rect(Rect2(w * 0.28, h * 0.13, w * 0.44, h * 0.72), Color("#64748b"), true)
			draw_circle(Vector2(w * 0.65, h * 0.5), 7, Color("#facc15"))
		"gameover":
			draw_circle(Vector2(w * 0.5, h * 0.46), h * 0.28, Color("#7f1d1d"))
			draw_line(Vector2(w * 0.36, h * 0.34), Vector2(w * 0.64, h * 0.62), Color.WHITE, 12)
			draw_line(Vector2(w * 0.64, h * 0.34), Vector2(w * 0.36, h * 0.62), Color.WHITE, 12)
