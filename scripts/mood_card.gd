extends PanelContainer

const FALAS := {
	"happy": [
		"Estou me sentindo feliz!",
		"Que bom! Hoje estou feliz.",
		"Meu coração está alegre e feliz.",
		"Estou com um sentimento muito bom de felicidade."
	],
	"calm": [
		"Estou me sentindo calmo.",
		"Estou tranquilo e em paz agora.",
		"Minha mente e meu corpo estão calmos.",
		"Que sensação boa de calma."
	],
	"nauseous": [
		"Estou me sentindo enjoado.",
		"Meu estômago não está muito bem, sinto enjoo.",
		"Estou com um pouco de enjoo agora.",
		"Não estou me sentindo bem, estou enjoado."
	],
	"sad": [
		"Estou me sentindo triste.",
		"Hoje estou um pouco triste, e tudo bem sentir isso.",
		"Meu coração está tristinho agora.",
		"Estou passando por um momento de tristeza."
	],
	"anxious": [
		"Estou me sentindo ansioso!",
		"Estou um pouco agitado e ansioso agora.",
		"Sinto uma ansiedade por dentro. Vamos respirar fundo.",
		"Estou com o coração acelerado e ansioso."
	]
}

var _ultimo_indice := {}


func _falar_variacao(chave: String) -> void:
	var opcoes: Array = FALAS.get(chave, [])
	if opcoes.is_empty():
		return

	var ultimo: int = _ultimo_indice.get(chave, -1)
	var indice := randi() % opcoes.size()
	if opcoes.size() > 1 and indice == ultimo:
		indice = (indice + 1 + randi() % (opcoes.size() - 1)) % opcoes.size()

	_ultimo_indice[chave] = indice
	AudioManager.falar(opcoes[indice])


func _on_btn_happy_pressed() -> void:
	_falar_variacao("happy")


func _on_btn_calm_pressed() -> void:
	_falar_variacao("calm")


func _on_btn_nauseous_pressed() -> void:
	_falar_variacao("nauseous")


func _on_btn_sad_pressed() -> void:
	_falar_variacao("sad")


func _on_btn_anxious_pressed() -> void:
	_falar_variacao("anxious")
