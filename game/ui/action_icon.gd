extends Control

const ICONS := {
	"Greatsword Swing": preload("res://art/icons/CoMiGoFantasyIcons/PNG_White/Skill_10.png"),
	"Cleave": preload("res://art/icons/CoMiGoFantasyIcons/PNG_White/Skill_32.png"),
	"Greatsword Brace": preload("res://art/icons/CoMiGoFantasyIcons/PNG_White/Skill_20.png"),
	"Heavy Bolt": preload("res://art/icons/CoMiGoFantasyIcons/PNG_White/Arrow.png"),
	"Brace": preload("res://art/icons/CoMiGoFantasyIcons/PNG_White/Buckler.png"),
	"Fire": preload("res://art/icons/CoMiGoFantasyIcons/PNG_White/BowAndArrow.png"),
	"Swing": preload("res://art/icons/CoMiGoFantasyIcons/PNG_White/Log.png"),
	"Crush": preload("res://art/icons/CoMiGoFantasyIcons/PNG_White/Skill_30.png"),
	"Slash": preload("res://art/icons/CoMiGoFantasyIcons/PNG_White/Sword-1.png"),
	"Sword": preload("res://art/icons/CoMiGoFantasyIcons/PNG_White/Sword-1.png"),
	"Sword Parry": preload("res://art/icons/CoMiGoFantasyIcons/PNG_White/Skill_20.png"),
	"Parry": preload("res://art/icons/CoMiGoFantasyIcons/PNG_White/Skill_20.png"),
	"Shield": preload("res://art/icons/CoMiGoFantasyIcons/PNG_White/Buckler.png"),
	"Shield Bash": preload("res://art/icons/CoMiGoFantasyIcons/PNG_White/Skill_30.png"),
	"Shield Parry": preload("res://art/icons/CoMiGoFantasyIcons/PNG_White/Skill_23.png"),
	"Fireball": preload("res://art/icons/CoMiGoFantasyIcons/PNG_White/Flame.png"),
	"Mend": preload("res://art/icons/CoMiGoFantasyIcons/PNG_White/Skill_16.png"),
	"Banish": preload("res://art/icons/CoMiGoFantasyIcons/PNG_White/Skill_25.png"),
	"Prayer": preload("res://art/icons/CoMiGoFantasyIcons/PNG_White/Skill_04.png"),
	"Plead": preload("res://art/icons/CoMiGoFantasyIcons/PNG_White/Hand.png"),
	"Reason": preload("res://art/icons/CoMiGoFantasyIcons/PNG_White/Eye_Open.png"),
	"Threaten": preload("res://art/icons/CoMiGoFantasyIcons/PNG_White/Skull.png"),
}

const FALLBACK_ICON: Texture2D = preload("res://art/icons/CoMiGoFantasyIcons/PNG_White/Sparkles.png")

var action := "Sword":
	set(value):
		if action != value:
			action = value
			queue_redraw()

func _ready():
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR

func _draw():
	if action.is_empty():
		return
	var tex: Texture2D = ICONS.get(action, FALLBACK_ICON)
	if tex == null:
		return
	var ts: Vector2 = tex.get_size()
	if ts.x <= 0.0 or ts.y <= 0.0:
		return
	var avail := Vector2(maxf(1.0, size.x - 8.0), maxf(1.0, size.y - 8.0))
	var sc: float = minf(avail.x / ts.x, avail.y / ts.y)
	var draw_size: Vector2 = ts * sc
	var pos: Vector2 = (size - draw_size) * 0.5
	draw_texture_rect(tex, Rect2(pos + Vector2(1.5, 2.0), draw_size), false, Color(0.0, 0.0, 0.0, 0.55))
	draw_texture_rect(tex, Rect2(pos, draw_size), false, Color(0.98, 0.96, 0.91, 1.0))
