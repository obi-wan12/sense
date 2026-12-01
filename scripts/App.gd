extends Control

@onready var screen_container: Control = $ScreenContainer

var current_screen: Control = null

var _is_web: bool = OS.has_feature("web")
var _orientation_lock_attempted: bool = false
var _orientation_layer: CanvasLayer = null
var _orientation_overlay: Control = null


func _ready() -> void:
	if _is_web:
		_criar_overlay_orientacao()
		resized.connect(_atualizar_orientacao_web)
		_atualizar_orientacao_web()

	show_menu()


func _input(event: InputEvent) -> void:
	if not _is_web or _orientation_lock_attempted:
		return

	if (event is InputEventScreenTouch and event.pressed) or (event is InputEventMouseButton and event.pressed):
		_orientation_lock_attempted = true
		_tentar_travar_retrato_web()


func _tentar_travar_retrato_web() -> void:
	JavaScriptBridge.eval("""
	(function() {
		if (window.matchMedia && window.matchMedia('(pointer: coarse)').matches) {
			var el = document.documentElement;
			var req = el.requestFullscreen || el.webkitRequestFullscreen;
			if (req) {
				Promise.resolve(req.call(el)).then(function() {
					if (screen.orientation && screen.orientation.lock) {
						screen.orientation.lock('portrait').catch(() => {});
					}
				}).catch(() => {
					if (screen.orientation && screen.orientation.lock) {
						screen.orientation.lock('portrait').catch(() => {});
					}
				});
			} else if (screen.orientation && screen.orientation.lock) {
				screen.orientation.lock('portrait').catch(() => {});
			}
		}
	})();
	""")


func _criar_overlay_orientacao() -> void:
	_orientation_layer = CanvasLayer.new()
	_orientation_layer.layer = 100
	add_child(_orientation_layer)

	var bg := ColorRect.new()
	bg.color = Color(0.12, 0.08, 0.18, 0.96)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_STOP
	_orientation_layer.add_child(bg)
	_orientation_overlay = bg

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bg.add_child(center)

	var vbox := VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 24)
	vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	center.add_child(vbox)

	var img := Image.new()
	img.load_svg_from_string("<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"24\" height=\"24\" viewBox=\"0 0 24 24\" fill=\"none\" stroke=\"#ffffff\" stroke-width=\"2.2\" stroke-linecap=\"round\" stroke-linejoin=\"round\"><path d=\"M21 12a9 9 0 1 1-3-6.7L21 8\"/><path d=\"M21 3v5h-5\"/></svg>", 4.0)
	var rotate_tex := ImageTexture.create_from_image(img)

	var icon_rect := TextureRect.new()
	icon_rect.texture = rotate_tex
	icon_rect.custom_minimum_size = Vector2(96, 96)
	icon_rect.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	icon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	vbox.add_child(icon_rect)

	var title_label := Label.new()
	title_label.text = "Gire o aparelho para a vertical"
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title_label.custom_minimum_size = Vector2(520, 0)
	title_label.add_theme_font_size_override("font_size", 42)
	title_label.add_theme_color_override("font_color", Color.WHITE)
	vbox.add_child(title_label)

	var subtitle_label := Label.new()
	subtitle_label.text = "Este aplicativo foi feito para funcionar no modo retrato."
	subtitle_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	subtitle_label.custom_minimum_size = Vector2(520, 0)
	subtitle_label.add_theme_font_size_override("font_size", 28)
	subtitle_label.add_theme_color_override("font_color", Color(0.85, 0.82, 0.92))
	vbox.add_child(subtitle_label)


func _atualizar_orientacao_web() -> void:
	if _orientation_layer == null:
		return

	var is_landscape := size.x > size.y
	_orientation_layer.visible = is_landscape
	if _orientation_overlay != null:
		_orientation_overlay.visible = is_landscape


func show_menu() -> void:
	load_screen("res://cenas/telas/Menu.tscn")


func load_screen(scene_path: String) -> void:
	if is_instance_valid(current_screen):
		if current_screen.get_parent() == screen_container:
			screen_container.remove_child(current_screen)

		current_screen.queue_free()
		current_screen = null

	var scene_resource: PackedScene = load(scene_path)

	if scene_resource == null:
		push_error("Não foi possível carregar: " + scene_path)
		return

	current_screen = scene_resource.instantiate()
	screen_container.add_child(current_screen)
	if current_screen is Control:
		current_screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
