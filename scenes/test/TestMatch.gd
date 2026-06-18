extends Node2D

enum State { FREE, MENU, RESULT }

var attacker_shot = 80
var attacker_dribble = 70
var defender_tackle = 60
var defender_intercept = 65

const MOVE_SPEED = 80.0
const TOUCH_DISTANCE = 30.0
const KNOCKBACK_DISTANCE = 40.0

var state = State.FREE
var menu_selection = 0
var menu_options = ["shot", "dribble", "close"]
var menu_names = ["射  门", "过  人", "取  消"]

var result_text = ""

@onready var attacker = $Attacker
@onready var defender = $Defender
@onready var result_label = $ResultLabel
@onready var battle_result_label = $BattleResultLabel
@onready var menu_panel = $MenuPanel
@onready var menu_labels = [
	$MenuPanel/VBoxContainer/ShotLabel,
	$MenuPanel/VBoxContainer/DribbleLabel,
	$MenuPanel/VBoxContainer/CloseLabel
]

func _ready():
	menu_panel.visible = false
	battle_result_label.visible = false
	result_label.text = "WASD 控制进攻队员（蓝）靠近防守队员（红）"

func _process(delta):
	match state:
		State.MENU:
			process_menu_input()
		State.RESULT:
			process_result_input()
		State.FREE:
			process_free_move(delta)

func process_free_move(delta):
	var input_dir = Input.get_vector("nav_left", "nav_right", "nav_up", "nav_down")
	attacker.position += input_dir * MOVE_SPEED * delta
	attacker.position = attacker.position.clamp(Vector2(8, 8), Vector2(248, 216))

	var dist = attacker.position.distance_to(defender.position)
	if dist < TOUCH_DISTANCE:
		show_command_menu()

func process_menu_input():
	if Input.is_action_just_pressed("nav_up"):
		menu_selection = (menu_selection - 1 + menu_options.size()) % menu_options.size()
		update_menu_highlight()
	elif Input.is_action_just_pressed("nav_down"):
		menu_selection = (menu_selection + 1) % menu_options.size()
		update_menu_highlight()
	elif Input.is_action_just_pressed("confirm"):
		execute_selection()

func process_result_input():
	if Input.is_action_just_pressed("confirm"):
		battle_result_label.visible = false
		state = State.FREE

func show_command_menu():
	state = State.MENU
	menu_selection = 0
	menu_panel.visible = true
	update_menu_highlight()
	result_label.text = "选择指令：[↑↓] 切换  [K] 确认"

func hide_command_menu():
	state = State.FREE
	menu_panel.visible = false

func update_menu_highlight():
	for i in range(menu_labels.size()):
		if i == menu_selection:
			menu_labels[i].text = "▶ " + menu_names[i]
			menu_labels[i].modulate = Color.YELLOW
		else:
			menu_labels[i].text = "  " + menu_names[i]
			menu_labels[i].modulate = Color.WHITE

func execute_selection():
	var action = menu_options[menu_selection]
	if action == "close":
		var dir = (attacker.position - defender.position).normalized()
		attacker.position = defender.position + dir * KNOCKBACK_DISTANCE
		attacker.position = attacker.position.clamp(Vector2(8, 8), Vector2(248, 216))
		hide_command_menu()
		result_label.text = "取消了指令，远离防守方"
		return

	hide_command_menu()
	resolve_combat(action)

func resolve_combat(action: String):
	var attack_power = 0
	var defense_power = 0
	var action_name = ""

	if action == "shot":
		attack_power = attacker_shot + randi() % 26
		defense_power = defender_intercept + randi() % 26
		action_name = "射门"
	elif action == "dribble":
		attack_power = attacker_dribble + randi() % 26
		defense_power = defender_tackle + randi() % 26
		action_name = "过人"

	var success = attack_power > defense_power
	var result_line = action_name + "成功！" if success else action_name + "失败！"
	var color = Color.GREEN if success else Color.RED
	var detail_line = "[ " + str(attack_power) + " vs " + str(defense_power) + " ]"

	battle_result_label.text = result_line + "\n" + detail_line
	battle_result_label.modulate = color
	battle_result_label.visible = true
	result_label.text = "按 [K] 键继续"

	state = State.RESULT
