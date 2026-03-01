extends CanvasLayer
class_name PlayerUI
# PlayerUI.gd
# Pouze pasivně poslouchá GameManager a HealthComponent ponorky.
# Neobsahuje žádnou logiku hry, jen ukazuje čísla na obrazovku.

# Očekáváme napojení Label uzlů přes Inspector v Editoru
@export var depth_label: Label
@export var materials_label: Label
@export var hp_label: Label
@export var trades_label: Label

# Volitelně HealthComponent hráče - připojíme manuálně ve hře nebo v _ready získáme od hráče
var player_health: HealthComponent

# Nový label generovaný z kódu
var upgrades_label: Label

func _ready() -> void:
	GameManager.depth_changed.connect(_on_depth_changed)
	GameManager.allowed_depth_changed.connect(_on_allowed_depth_changed)
	GameManager.inventory_capacity_changed.connect(_on_inventory_changed)
	GameManager.completed_trades_changed.connect(_on_trades_changed)
	GameManager.upgrades_changed.connect(_on_upgrades_changed)
	
	_create_upgrades_ui()
	
	# Prvotní zobrazení
	_on_depth_changed(GameManager.current_depth)
	_on_inventory_changed(0, 20) # Výchozí
	_on_trades_changed(GameManager.completed_trades_count)
	_on_upgrades_changed()
	
	# Napojení na hráče pro HP
	call_deferred("_connect_to_player")

func _create_upgrades_ui() -> void:
	# Kontejner ukotvený vpravo nahoře
	var margin_container = MarginContainer.new()
	margin_container.set_anchors_preset(Control.PRESET_TOP_RIGHT, true)
	margin_container.anchor_left = 1.0
	margin_container.anchor_right = 1.0
	margin_container.anchor_top = 0.0
	margin_container.anchor_bottom = 0.0
	margin_container.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	margin_container.grow_vertical = Control.GROW_DIRECTION_END
	margin_container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	
	# Odsazení od okrajů
	margin_container.add_theme_constant_override("margin_top", 20)
	margin_container.add_theme_constant_override("margin_right", 20)
	
	upgrades_label = Label.new()
	var font = preload("res://assets/Peaberry-Base.otf")
	if font:
		upgrades_label.add_theme_font_override("font", font)
	
	upgrades_label.add_theme_font_size_override("font_size", 24)
	upgrades_label.add_theme_constant_override("outline_size", 4)
	upgrades_label.add_theme_color_override("font_outline_color", Color.BLACK)
	upgrades_label.add_theme_constant_override("line_spacing", 4)
	upgrades_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	
	margin_container.add_child(upgrades_label)
	add_child(margin_container)

func _connect_to_player() -> void:
	var players = get_tree().get_nodes_in_group("player")
	if players.size() > 0:
		var player = players[0]
		if player.health_component:
			setup_health_connection(player.health_component)

func setup_health_connection(health_comp: HealthComponent) -> void:
	player_health = health_comp
	player_health.hp_changed.connect(_on_hp_changed)
	
	# První zapsání HP
	_on_hp_changed(player_health.current_hp, player_health.max_hp)

# Callbacky signálů - aktualizují text v Labels
func _on_depth_changed(new_depth: float) -> void:
	if depth_label:
		depth_label.text = "Depth: %dm / %dm" % [int(new_depth), int(GameManager.current_allowed_depth)]

func _on_allowed_depth_changed(new_allowed: float) -> void:
	if depth_label:
		depth_label.text = "Depth: %dm / %dm" % [int(GameManager.current_depth), int(new_allowed)]

func _on_inventory_changed(current: int, max_cap: int) -> void:
	if materials_label:
		materials_label.text = "Inventory: %d/%d" % [current, max_cap]
		
		# Vynucení updatu pravého štítku při změně batohu
		_on_upgrades_changed()
		
func _on_hp_changed(current_hp: int, max_hp: int) -> void:
	if hp_label:
		hp_label.text = "HP: %d/%d" % [current_hp, max_hp]
		
		# Vynucení updatu pravého štítku při změně max HP
		_on_upgrades_changed()

func _on_trades_changed(count: int) -> void:
	if trades_label:
		trades_label.text = "Trades completed: %d/8" % count

func _on_upgrades_changed() -> void:
	if upgrades_label:
		var speed_val = GameManager.get_speed_multiplier()
		var inv_val = GameManager.bonus_inventory_capacity
		var hp_val = GameManager.bonus_health_capacity
		
		upgrades_label.text = "SpeedBoost: %.1fx\nInventoryBoost: +%d\nHPBoost: +%d" % [speed_val, inv_val, hp_val]

