extends Panel

@onready var shine_anim: AnimatedSprite2D = $"Shine Animated"
@onready var shadow_anim: AnimatedSprite2D = $"Shadow Animated"


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if shine_anim != null and not shine_anim.is_playing():
		shine_anim.play()
	if shine_anim != null:
		shine_anim.frame = 0
		shine_anim.frame_progress = 0.0
	if shadow_anim != null:
		shadow_anim.stop()
		shadow_anim.frame = 0
		shadow_anim.frame_progress = 0.0
	_sync_shadow()


func _process(_delta: float) -> void:
	_sync_shadow()


func _sync_shadow() -> void:
	if shine_anim == null or shadow_anim == null:
		return
	shadow_anim.stop()
	shadow_anim.animation = shine_anim.animation
	shadow_anim.frame = shine_anim.frame
	shadow_anim.frame_progress = shine_anim.frame_progress
