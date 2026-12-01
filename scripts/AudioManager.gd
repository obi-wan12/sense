extends Node

var voz_id: String = ""
var ultimo_texto: String = ""

var _is_web: bool = OS.has_feature("web")
var _web_audio_unlocked: bool = not OS.has_feature("web")
var _texto_pendente: String = ""
var _interromper_pendente: bool = true


func _ready() -> void:
	if _is_web and get_viewport() != null:
		get_viewport().size_changed.connect(_on_viewport_size_changed)

	await get_tree().create_timer(0.5).timeout
	_configurar_voz()


func _on_viewport_size_changed() -> void:
	if not _is_web:
		return

	if _esta_em_retrato():
		call_deferred("_falar_pendente")
	else:
		DisplayServer.tts_stop()


func _esta_em_retrato() -> bool:
	var viewport := get_viewport()
	if viewport == null:
		return true

	var viewport_size := viewport.get_visible_rect().size
	return viewport_size.x <= viewport_size.y


func _pode_tocar_na_web() -> bool:
	if not _is_web:
		return true

	if not _web_audio_unlocked:
		return false

	return _esta_em_retrato()


func _input(event: InputEvent) -> void:
	if not _is_web or _web_audio_unlocked:
		return

	var is_gesture: bool = (
		(event is InputEventMouseButton and event.pressed)
		or (event is InputEventScreenTouch and event.pressed)
		or (event is InputEventKey and event.pressed and not event.echo)
	)
	if is_gesture:
		_web_audio_unlocked = true
		call_deferred("_falar_pendente")


func _falar_pendente() -> void:
	if _texto_pendente.is_empty():
		return

	if not _pode_tocar_na_web():
		return

	var texto := _texto_pendente
	var interromper := _interromper_pendente
	_texto_pendente = ""
	falar(texto, interromper)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_WM_GO_BACK_REQUEST:
		DisplayServer.tts_stop()
	elif what == NOTIFICATION_APPLICATION_PAUSED:
		DisplayServer.tts_stop()


func _configurar_voz() -> void:
	var voz_pt := _obter_voz_portugues_id()
	if not voz_pt.is_empty():
		voz_id = voz_pt


func _obter_voz_portugues_id() -> String:
	var vozes_pt_br := DisplayServer.tts_get_voices_for_language("pt-BR")
	if not vozes_pt_br.is_empty():
		return vozes_pt_br[0]

	var vozes_pt := DisplayServer.tts_get_voices_for_language("pt")
	if not vozes_pt.is_empty():
		return vozes_pt[0]

	var todas_vozes := DisplayServer.tts_get_voices()
	for voz in todas_vozes:
		var lang := str(voz.get("language", "")).to_lower().replace("_", "-")
		if lang.begins_with("pt-br"):
			var id_br := str(voz.get("id", ""))
			if not id_br.is_empty():
				return id_br

	for voz in todas_vozes:
		var lang := str(voz.get("language", "")).to_lower()
		if lang.begins_with("pt"):
			var id := str(voz.get("id", ""))
			if not id.is_empty():
				return id

	return ""


func _obter_voz_para_fala() -> String:
	if not voz_id.is_empty():
		return voz_id

	_configurar_voz()
	if not voz_id.is_empty():
		return voz_id

	var todas_vozes := DisplayServer.tts_get_voices()
	if not todas_vozes.is_empty():
		return str(todas_vozes[0].get("id", ""))

	return ""


func falar(texto: String, interromper: bool = true) -> void:
	if not AcessibilityManager.audio_ativo:
		return

	if not AcessibilityManager.voz_guiada:
		return

	if texto.strip_edges().is_empty():
		return

	ultimo_texto = texto

	if not _pode_tocar_na_web():
		_texto_pendente = texto
		_interromper_pendente = interromper
		return

	if interromper and DisplayServer.tts_is_speaking():
		DisplayServer.tts_stop()

	var voz_atual := _obter_voz_para_fala()
	if voz_atual.is_empty() and not _is_web:
		push_warning("Nenhuma voz em português foi encontrada no sistema.")
		return

	var volume_tts := int(AcessibilityManager.volume * 100.0)

	DisplayServer.tts_speak(
		texto,
		voz_atual,
		volume_tts
	)


func atualizar_volume() -> void:
	if ultimo_texto.is_empty():
		return

	if not _pode_tocar_na_web():
		_texto_pendente = ultimo_texto
		return

	DisplayServer.tts_stop()
	falar(ultimo_texto)


func repetir() -> void:
	if ultimo_texto.is_empty():
		return

	falar(ultimo_texto)


func parar() -> void:
	_texto_pendente = ""
	DisplayServer.tts_stop()
