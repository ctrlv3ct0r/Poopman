extends Control

var kind := "fridge"

func _draw() -> void:
	var w := size.x
	var h := size.y
	draw_rect(Rect2(Vector2(0, 0), size), Color("#1e293b"), true)
	match kind:
		"news":\n\t\t\tdraw_rect(Rect2(w*.12,h*.12,w*.76,h*.76), Color("#334155"), true)\n\t\t\tdraw_circle(Vector2(w*.32,h*.42), h*.12, Color("#f59e0b"))\n\t\t\tdraw_rect(Rect2(w*.52,h*.28,w*.25,h*.34), Color("#38bdf8"), true)\n\t\t\tdraw_line(Vector2(w*.2,h*.72),Vector2(w*.8,h*.72),Color("#e2e8f0"),5)\n\t\t\tdraw_circle(Vector2(w*.7,h*.2), h*.045, Color("#f472b6"))\n\t\t"fridge":
			draw_rect(Rect2(w*0.25, h*0.08, w*0.5, h*0.82), Color("#991b1b"), true)
			draw_rect(Rect2(w*0.29, h*0.12, w*0.42, h*0.74), Color("#fee2e2"), true)
			draw_line(Vector2(w*0.5, h*0.12), Vector2(w*0.5, h*0.86), Color("#7f1d1d"), 5)
			for j in range(3):
				draw_line(Vector2(w*0.31, h*(0.34+j*0.2)), Vector2(w*0.69, h*(0.34+j*0.2)), Color("#94a3b8"), 4)
			draw_circle(Vector2(w*0.46, h*0.25), 15, Color("#facc15"))
			draw_circle(Vector2(w*0.58, h*0.25), 15, Color("#86efac"))
		"sofa":
			draw_rect(Rect2(w*0.12, h*0.48, w*0.76, h*0.32), Color("#7c3aed"), true)
			draw_rect(Rect2(w*0.08, h*0.42, w*0.84, h*0.18), Color("#8b5cf6"), true)
			draw_rect(Rect2(w*0.2, h*0.8, 12, h*0.1), Color("#c4b5fd"), true)
			draw_rect(Rect2(w*0.72, h*0.8, 12, h*0.1), Color("#c4b5fd"), true)
			draw_rect(Rect2(w*0.4, h*0.18, w*0.2, h*0.18), Color("#0f172a"), true)
			draw_rect(Rect2(w*0.42, h*0.2, w*0.16, h*0.14), Color("#38bdf8"), true)
		"alarm":
			draw_colored_polygon(PackedVector2Array([Vector2(w*.5,h*.05),Vector2(w*.12,h*.8),Vector2(w*.88,h*.8)]), Color("#dc2626"))
			draw_string(ThemeDB.fallback_font, Vector2(w*.44,h*.58), "!", HORIZONTAL_ALIGNMENT_LEFT, -1, 86, Color.WHITE)
		"toilet":
			draw_rect(Rect2(w*.32,h*.18,w*.36,h*.52), Color("#e2e8f0"), true)
			draw_rect(Rect2(w*.27,h*.14,w*.46,h*.13), Color("#f8fafc"), true)
			draw_rect(Rect2(w*.36,h*.52,w*.28,h*.22), Color("#94a3b8"), true)
			draw_rect(Rect2(w*.2,h*.82,w*.22,h*.12), Color("#fbbf24"), true)
			draw_rect(Rect2(w*.58,h*.82,w*.22,h*.12), Color("#fbbf24"), true)
		"clean":
			draw_rect(Rect2(w*.2,h*.2,w*.6,h*.58), Color("#cbd5e1"), true)
			draw_arc(Vector2(w*.5,h*.45),w*.22,0,TAU,48,Color("#64748b"),8)
			draw_line(Vector2(w*.3,h*.7),Vector2(w*.7,h*.7),Color("#38bdf8"),7)
		"hall":
			draw_rect(Rect2(w*.2,h*.05,w*.6,h*.9), Color("#334155"), true)
			draw_rect(Rect2(w*.28,h*.13,w*.44,h*.72), Color("#64748b"), true)
			draw_circle(Vector2(w*.65,h*.5),7,Color("#facc15"))
		"gameover":
			draw_circle(Vector2(w*.5,h*.46),h*.28,Color("#7f1d1d"))
			draw_line(Vector2(w*.36,h*.34),Vector2(w*.64,h*.62),Color.WHITE,12)
			draw_line(Vector2(w*.64,h*.34),Vector2(w*.36,h*.62),Color.WHITE,12)
