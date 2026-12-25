class_name CoverBg
extends TextureRect

func _ready() -> void:
	expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	stretch_mode = TextureRect.STRETCH_SCALE
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	get_viewport().size_changed.connect(fit)
	fit()

func fit() -> void:
	if texture == null:
		return
	var canvas := _canvas_size()
	var base := get_viewport_rect().size
	var aspect := float(texture.get_width()) / texture.get_height()
	var w := canvas.x
	var h := w / aspect
	var x := (base.x - canvas.x) * 0.5
	var y := (base.y - canvas.y) * 0.5
	if h < canvas.y:
		h = canvas.y
		w = h * aspect
		x += (canvas.x - w) * 0.5
	position = Vector2(x, y)
	size = Vector2(w, h)

func _canvas_size() -> Vector2:
	var vp := get_viewport_rect().size
	var win := Vector2(DisplayServer.window_get_size())
	var base := Vector2(get_tree().root.content_scale_size)
	if win.x > 0.0 and win.y > 0.0:
		var derived := win / minf(win.x / base.x, win.y / base.y)
		if derived.x > vp.x + 1.0 or derived.y > vp.y + 1.0:
			return derived
	return vp
