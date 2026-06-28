extends Node

var score: float = 0.0
var score_per_click: float = 1.0
var score_per_second: float = 0.0

var upgrades: Array = [
	{"name": "Cursor",   "base_cost": 15.0,     "sps": 0.1,   "count": 0},
	{"name": "Fazenda",  "base_cost": 100.0,    "sps": 0.5,   "count": 0},
	{"name": "Mina",     "base_cost": 1100.0,   "sps": 5.0,   "count": 0},
	{"name": "Fabrica",  "base_cost": 12000.0,  "sps": 47.0,  "count": 0},
	{"name": "Banco",    "base_cost": 130000.0, "sps": 260.0, "count": 0},
]

@onready var score_label      := $UI/HBox/ClickPanel/ScoreLabel
@onready var sps_label        := $UI/HBox/ClickPanel/SPSLabel
@onready var click_power_label := $UI/HBox/ClickPanel/ClickPowerLabel
@onready var click_button     := $UI/HBox/ClickPanel/ClickButton
@onready var upgrade_panel    := $UI/HBox/UpgradePanel

func _ready() -> void:
	click_button.pressed.connect(_on_click_button_pressed)
	for i in range(upgrades.size()):
		var btn: Button = upgrade_panel.get_node("Upgrade%d" % i)
		btn.pressed.connect(_on_upgrade_pressed.bind(i))
	update_all()

func _process(delta: float) -> void:
	score += score_per_second * delta
	update_score_display()
	_refresh_upgrade_buttons()

func _on_click_button_pressed() -> void:
	score += score_per_click
	click_button.scale = Vector2(0.9, 0.9)
	var tween := create_tween()
	tween.tween_property(click_button, "scale", Vector2(1.0, 1.0), 0.12).set_ease(Tween.EASE_OUT)

func _on_upgrade_pressed(index: int) -> void:
	var u: Dictionary = upgrades[index]
	var cost := _get_cost(u)
	if score >= cost:
		score -= cost
		u.count += 1
		_recalculate_sps()
		update_all()

func _get_cost(u: Dictionary) -> float:
	return floor(u.base_cost * pow(1.15, u.count))

func _recalculate_sps() -> void:
	score_per_second = 0.0
	for u in upgrades:
		score_per_second += u.sps * u.count

func update_all() -> void:
	update_score_display()
	_update_upgrade_text()
	_refresh_upgrade_buttons()

func update_score_display() -> void:
	score_label.text = _fmt(score) + " pontos"
	sps_label.text   = "%.1f por segundo" % score_per_second
	click_power_label.text = "+%.0f por clique" % score_per_click

func _update_upgrade_text() -> void:
	for i in range(upgrades.size()):
		var u: Dictionary = upgrades[i]
		var btn: Button = upgrade_panel.get_node("Upgrade%d" % i)
		btn.text = "%s [%d]\nCusto: %s  |  +%.1f/s" % [
			u.name, u.count, _fmt(_get_cost(u)), u.sps
		]

func _refresh_upgrade_buttons() -> void:
	for i in range(upgrades.size()):
		var u: Dictionary = upgrades[i]
		var btn: Button = upgrade_panel.get_node("Upgrade%d" % i)
		btn.disabled = score < _get_cost(u)

func _fmt(n: float) -> String:
	if n >= 1_000_000_000.0:
		return "%.2fB" % (n / 1_000_000_000.0)
	elif n >= 1_000_000.0:
		return "%.2fM" % (n / 1_000_000.0)
	elif n >= 1_000.0:
		return "%.2fK" % (n / 1_000.0)
	return "%.0f" % n
