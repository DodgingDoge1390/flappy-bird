extends CanvasLayer

# autoload: fades the screen to black, changes scene, then fades back in.

const FADE_TIME := 0.4

var fade: ColorRect
var busy := false

func _ready():
	layer = 100   # draw on top of everything
	fade = ColorRect.new()
	fade.color = Color.BLACK
	fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fade.modulate.a = 0.0   # start see-through
	add_child(fade)

func change_scene(path: String):
	if busy:
		return
	busy = true
	# block clicks while fading
	fade.mouse_filter = Control.MOUSE_FILTER_STOP
	# fade to black
	var fade_out := create_tween()
	fade_out.tween_property(fade, "modulate:a", 1.0, FADE_TIME)
	await fade_out.finished
	get_tree().change_scene_to_file(path)
	# fade back in on the new scene
	var fade_in := create_tween()
	fade_in.tween_property(fade, "modulate:a", 0.0, FADE_TIME)
	await fade_in.finished
	fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	busy = false
