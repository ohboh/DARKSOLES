@tool
extends Control

@export var frame_texture: Texture2D = preload("res://art/icons/CoMiGoFantasyIcons/PNG_White/Frame_03.png"):
	set(value):
		frame_texture = value
		queue_redraw()

@export var source_margin: float = 76.0:
	set(value):
		source_margin = value
		queue_redraw()

@export var max_corner_size: float = 15.0:
	set(value):
		max_corner_size = value
		queue_redraw()

@export var tint: Color = Color(0.88, 0.85, 0.78, 0.92):
	set(value):
		tint = value
		queue_redraw()

func _ready():
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR

func _draw():
	if frame_texture == null or size.x <= 2.0 or size.y <= 2.0:
		return
	var ts: Vector2 = frame_texture.get_size()
	if ts.x <= 0.0 or ts.y <= 0.0:
		return
	var sm: float = minf(source_margin, minf(ts.x, ts.y) * 0.45)
	var m: float = minf(max_corner_size, minf(size.x, size.y) * 0.34)
	var src_mid_w: float = maxf(1.0, ts.x - sm * 2.0)
	var src_mid_h: float = maxf(1.0, ts.y - sm * 2.0)
	var mid_w: float = size.x - m * 2.0
	var mid_h: float = size.y - m * 2.0
	# Corners
	draw_texture_rect_region(frame_texture, Rect2(0.0, 0.0, m, m), Rect2(0.0, 0.0, sm, sm), tint)
	draw_texture_rect_region(frame_texture, Rect2(size.x - m, 0.0, m, m), Rect2(ts.x - sm, 0.0, sm, sm), tint)
	draw_texture_rect_region(frame_texture, Rect2(0.0, size.y - m, m, m), Rect2(0.0, ts.y - sm, sm, sm), tint)
	draw_texture_rect_region(frame_texture, Rect2(size.x - m, size.y - m, m, m), Rect2(ts.x - sm, ts.y - sm, sm, sm), tint)
	# Edges (center kept transparent)
	if mid_w > 0.5:
		draw_texture_rect_region(frame_texture, Rect2(m, 0.0, mid_w, m), Rect2(sm, 0.0, src_mid_w, sm), tint)
		draw_texture_rect_region(frame_texture, Rect2(m, size.y - m, mid_w, m), Rect2(sm, ts.y - sm, src_mid_w, sm), tint)
	if mid_h > 0.5:
		draw_texture_rect_region(frame_texture, Rect2(0.0, m, m, mid_h), Rect2(0.0, sm, sm, src_mid_h), tint)
		draw_texture_rect_region(frame_texture, Rect2(size.x - m, m, m, mid_h), Rect2(ts.x - sm, sm, sm, src_mid_h), tint)
