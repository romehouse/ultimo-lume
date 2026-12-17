class_name GameHUD
extends CanvasLayer
## HUD costruita interamente in codice con controlli Godot: pannelli, prompt, overlay e riepilogo.

signal start_requested
signal next_day_requested
signal resume_requested
signal quit_requested

const TEXT := Color(0.97, 0.93, 0.87)
const MUTED := Color(0.66, 0.73, 0.72)
const MUTED_DIM := Color(0.52, 0.59, 0.59, 0.55)
const GOLD := Color(0.96, 0.77, 0.42)
const GOLD_BRIGHT := Color(1.0, 0.86, 0.56)
const MINT := Color(0.64, 0.93, 0.73)
const CORAL := Color(1.0, 0.6, 0.52)
const CYAN := Color(0.56, 0.91, 0.93)
const LIME := Color(0.79, 0.94, 0.54)
const RAW_COLOR := Color(0.76, 0.84, 0.83)
const PANEL_BG := Color(0.045, 0.08, 0.09, 0.92)
const PANEL_BORDER := Color(0.96, 0.8, 0.55, 0.18)
const CARD_BG := Color(0.055, 0.095, 0.11, 0.98)
const CARD_BORDER := Color(0.96, 0.8, 0.55, 0.22)
const DARK_TEXT := Color(0.06, 0.12, 0.13)
const SOFT_BG := Color(1.0, 1.0, 1.0, 0.045)

const SUMMARY_STATS := [
	["sold_today", "LUMI VENDUTI"],
	["served_today", "CLIENTI SERVITI"],
	["lost_today", "CLIENTI PERSI"],
	["crafted_today", "LUMI ASSEMBLATI"],
	["packed_today", "LUMI CONFEZIONATI"],
	["unsold_lamp", "LUMI INVENDUTI"],
]

var _root: Control
var _gameplay: Control
var _title_overlay: Control
var _pause_overlay: Control
var _summary_overlay: Control
var _font_bold: FontVariation
var _font_black: FontVariation

var _money_label: Label
var _earned_label: Label
var _day_label: Label
var _timer_label: Label
var _day_bar: ProgressBar
var _inv_count_labels: Dictionary = {}
var _inv_name_labels: Dictionary = {}
var _inv_colors: Dictionary = {}
var _stock_label: Label

var _prompt_panel: PanelContainer
var _prompt_label: Label
var _prompt_caption: Label
var _keycap_panel: PanelContainer
var _keycap_label: Label
var _prompt_text: String = ""
var _prompt_available: bool = true
var _prompt_visible: bool = false

var _toast_panel: PanelContainer
var _toast_label: Label
var _toast_tween: Tween

var _summary_eyebrow: Label
var _summary_title: Label
var _summary_rating: Label
var _summary_earned: Label
var _summary_cash: Label
var _summary_next_button: Button
var _summary_stat_labels: Dictionary = {}

var _timer_low: bool = false


func _ready() -> void:
	_font_bold = FontVariation.new()
	_font_bold.base_font = ThemeDB.fallback_font
	_font_bold.variation_embolden = 0.55
	_font_black = FontVariation.new()
	_font_black.base_font = ThemeDB.fallback_font
	_font_black.variation_embolden = 0.9
	_build_ui()
	show_title()


func _build_ui() -> void:
	_root = Control.new()
	_root.name = "Root"
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)
	_set_rect(_root, 0.0, 0.0, 1.0, 1.0, 0.0, 0.0, 0.0, 0.0)

	_build_gameplay()
	_build_title_overlay()
	_build_pause_overlay()
	_build_summary_overlay()


func _build_gameplay() -> void:
	_gameplay = Control.new()
	_gameplay.name = "Gameplay"
	_gameplay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_gameplay)
	_set_rect(_gameplay, 0.0, 0.0, 1.0, 1.0, 0.0, 0.0, 0.0, 0.0)

	# --- Cassa e incasso di oggi (in alto a sinistra) ---
	var money_parts: Array = _make_panel(_style(PANEL_BG, PANEL_BORDER, 16, 1), 18, 13, 6)
	var money_panel: PanelContainer = money_parts[0] as PanelContainer
	var money_box: VBoxContainer = money_parts[1] as VBoxContainer
	_gameplay.add_child(money_panel)
	_set_rect(money_panel, 0.0, 0.0, 0.0, 0.0, 22.0, 20.0, 356.0, 150.0)
	money_box.add_child(_label("L'ULTIMO LUME  ·  BOTTEGA", 12, GOLD, true))
	var money_row := HBoxContainer.new()
	money_row.add_theme_constant_override("separation", 12)
	money_box.add_child(money_row)
	var money_left := VBoxContainer.new()
	money_left.add_theme_constant_override("separation", 0)
	money_left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	money_row.add_child(money_left)
	money_left.add_child(_label("CASSA", 11, MUTED, true))
	_money_label = _label("€ 0", 36, TEXT, false, true)
	money_left.add_child(_money_label)
	var money_right := VBoxContainer.new()
	money_right.add_theme_constant_override("separation", 0)
	money_row.add_child(money_right)
	var today_caption := _label("INCASSO DI OGGI", 11, MUTED, true)
	today_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	money_right.add_child(today_caption)
	_earned_label = _label("+€ 0", 22, MINT, true)
	_earned_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	money_right.add_child(_earned_label)

	# --- Giorno e timer (in alto al centro) ---
	var day_parts: Array = _make_panel(_style(PANEL_BG, PANEL_BORDER, 16, 1), 16, 11, 8)
	var day_panel: PanelContainer = day_parts[0] as PanelContainer
	var day_box: VBoxContainer = day_parts[1] as VBoxContainer
	_gameplay.add_child(day_panel)
	_set_rect(day_panel, 0.5, 0.0, 0.5, 0.0, -150.0, 20.0, 150.0, 94.0)
	var day_row := HBoxContainer.new()
	day_box.add_child(day_row)
	_day_label = _label("GIORNO 1", 13, GOLD, true)
	_day_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	day_row.add_child(_day_label)
	_timer_label = _label("02:00", 26, TEXT, false, true)
	_timer_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	day_row.add_child(_timer_label)
	_day_bar = ProgressBar.new()
	_day_bar.min_value = 0.0
	_day_bar.max_value = 100.0
	_day_bar.value = 100.0
	_day_bar.show_percentage = false
	_day_bar.custom_minimum_size = Vector2(0.0, 8.0)
	_day_bar.add_theme_stylebox_override("background", _style(Color(1.0, 1.0, 1.0, 0.09), Color(0.0, 0.0, 0.0, 0.0), 4, 0))
	_day_bar.add_theme_stylebox_override("fill", _style(GOLD, GOLD, 4, 0))
	day_box.add_child(_day_bar)

	# --- Inventario e scorte (in alto a destra) ---
	var inv_parts: Array = _make_panel(_style(PANEL_BG, PANEL_BORDER, 16, 1), 16, 13, 8)
	var inv_panel: PanelContainer = inv_parts[0] as PanelContainer
	var inv_box: VBoxContainer = inv_parts[1] as VBoxContainer
	_gameplay.add_child(inv_panel)
	_set_rect(inv_panel, 1.0, 0.0, 1.0, 0.0, -308.0, 20.0, -22.0, 246.0)
	inv_box.add_child(_label("INVENTARIO", 12, GOLD, true))
	var entries := [
		["crystal", "Cristallo grezzo", CYAN],
		["essence", "Essenza di lucciole", LIME],
		["raw_lamp", "Lume grezzo", RAW_COLOR],
		["packed_lamp", "Lume confezionato", GOLD],
	]
	for entry in entries:
		var key: String = entry[0]
		var display_name: String = entry[1]
		var item_color: Color = entry[2]
		var item_row := HBoxContainer.new()
		item_row.add_theme_constant_override("separation", 9)
		inv_box.add_child(item_row)
		var swatch := ColorRect.new()
		swatch.color = item_color
		swatch.custom_minimum_size = Vector2(10.0, 10.0)
		swatch.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		swatch.mouse_filter = Control.MOUSE_FILTER_IGNORE
		item_row.add_child(swatch)
		var name_label := _label(display_name, 16, TEXT)
		name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		item_row.add_child(name_label)
		var count_label := _label("× 0", 17, item_color, true)
		item_row.add_child(count_label)
		_inv_count_labels[key] = count_label
		_inv_name_labels[key] = name_label
		_inv_colors[key] = item_color
	var divider := ColorRect.new()
	divider.color = Color(1.0, 1.0, 1.0, 0.08)
	divider.custom_minimum_size = Vector2(0.0, 1.0)
	divider.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inv_box.add_child(divider)
	var stock_row := HBoxContainer.new()
	inv_box.add_child(stock_row)
	var stock_caption := _label("Scorte armadio", 14, MUTED)
	stock_caption.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stock_row.add_child(stock_caption)
	_stock_label = _label("8 / 8", 15, TEXT, true)
	stock_row.add_child(_stock_label)

	# --- Mirino ---
	var crosshair := Control.new()
	crosshair.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_gameplay.add_child(crosshair)
	_set_rect(crosshair, 0.5, 0.5, 0.5, 0.5, -12.0, -12.0, 12.0, 12.0)
	var dot_shadow := ColorRect.new()
	dot_shadow.color = Color(0.02, 0.04, 0.05, 0.45)
	dot_shadow.position = Vector2(7.0, 7.0)
	dot_shadow.size = Vector2(10.0, 10.0)
	dot_shadow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	crosshair.add_child(dot_shadow)
	var dot := ColorRect.new()
	dot.color = Color(0.97, 0.93, 0.87, 0.9)
	dot.position = Vector2(9.0, 9.0)
	dot.size = Vector2(6.0, 6.0)
	dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	crosshair.add_child(dot)

	# --- Promemoria comandi (in basso a sinistra) ---
	var controls_hint := _label("WASD muovi  ·  Shift corri  ·  Spazio salta  ·  E interagisci  ·  Esc pausa", 13, Color(0.8, 0.86, 0.85, 0.92))
	controls_hint.add_theme_color_override("font_outline_color", Color(0.02, 0.045, 0.055, 0.9))
	controls_hint.add_theme_constant_override("outline_size", 4)
	controls_hint.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_gameplay.add_child(controls_hint)
	_set_rect(controls_hint, 0.0, 1.0, 0.0, 1.0, 24.0, -42.0, 760.0, -14.0)

	# --- Prompt di interazione (in basso al centro) ---
	_prompt_panel = PanelContainer.new()
	_prompt_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_prompt_panel.add_theme_stylebox_override("panel", _style(PANEL_BG, GOLD, 18, 1))
	_gameplay.add_child(_prompt_panel)
	_set_rect(_prompt_panel, 0.5, 1.0, 0.5, 1.0, -340.0, -106.0, 340.0, -34.0)
	var prompt_margin := MarginContainer.new()
	prompt_margin.add_theme_constant_override("margin_left", 16)
	prompt_margin.add_theme_constant_override("margin_right", 20)
	prompt_margin.add_theme_constant_override("margin_top", 10)
	prompt_margin.add_theme_constant_override("margin_bottom", 10)
	_prompt_panel.add_child(prompt_margin)
	var prompt_row := HBoxContainer.new()
	prompt_row.alignment = BoxContainer.ALIGNMENT_CENTER
	prompt_row.add_theme_constant_override("separation", 12)
	prompt_margin.add_child(prompt_row)
	_keycap_panel = PanelContainer.new()
	_keycap_panel.custom_minimum_size = Vector2(38.0, 38.0)
	_keycap_panel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_keycap_panel.add_theme_stylebox_override("panel", _style(GOLD, GOLD, 9, 0))
	prompt_row.add_child(_keycap_panel)
	_keycap_label = _label("E", 21, DARK_TEXT, false, true)
	_keycap_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_keycap_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_keycap_panel.add_child(_keycap_label)
	var prompt_text_box := VBoxContainer.new()
	prompt_text_box.add_theme_constant_override("separation", 0)
	prompt_text_box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	prompt_row.add_child(prompt_text_box)
	_prompt_caption = _label("INTERAGISCI", 11, GOLD, true)
	prompt_text_box.add_child(_prompt_caption)
	_prompt_label = _label(" ", 19, TEXT, true)
	prompt_text_box.add_child(_prompt_label)
	_prompt_panel.visible = false

	# --- Messaggio temporaneo (in alto al centro, sotto il timer) ---
	_toast_panel = PanelContainer.new()
	_toast_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toast_panel.add_theme_stylebox_override("panel", _style(Color(0.045, 0.08, 0.09, 0.96), CARD_BORDER, 20, 1))
	_gameplay.add_child(_toast_panel)
	_set_rect(_toast_panel, 0.5, 0.0, 0.5, 0.0, -340.0, 110.0, 340.0, 154.0)
	var toast_margin := MarginContainer.new()
	toast_margin.add_theme_constant_override("margin_left", 20)
	toast_margin.add_theme_constant_override("margin_right", 20)
	toast_margin.add_theme_constant_override("margin_top", 8)
	toast_margin.add_theme_constant_override("margin_bottom", 8)
	_toast_panel.add_child(toast_margin)
	_toast_label = _label(" ", 18, TEXT, true)
	_toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	toast_margin.add_child(_toast_label)
	_toast_panel.visible = false


func _build_title_overlay() -> void:
	var made: Array = _make_overlay("TitleOverlay", 0.02, 0.045, 0.055, 0.82)
	_title_overlay = made[0] as Control
	var center: CenterContainer = made[1] as CenterContainer
	var card_parts: Array = _make_panel(_style(CARD_BG, CARD_BORDER, 24, 1), 38, 28, 10)
	var card: PanelContainer = card_parts[0] as PanelContainer
	var box: VBoxContainer = card_parts[1] as VBoxContainer
	card.custom_minimum_size = Vector2(840.0, 0.0)
	center.add_child(card)

	var eyebrow := _label("PROTOTIPO INTERATTIVO  ·  GODOT 4.8", 12, GOLD, true)
	eyebrow.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(eyebrow)
	var title := _label("L'ULTIMO LUME", 58, GOLD_BRIGHT, false, true)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)
	var subtitle := _label("Una bottega di lanterne, una sola notte. Due minuti per fare fortuna.", 19, TEXT)
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(subtitle)
	box.add_child(_divider())

	box.add_child(_label("COME SI GIOCA", 12, GOLD, true))
	box.add_child(_step_row("1", "Prendi Cristallo + Essenza dall'armadio in fondo a destra."))
	box.add_child(_step_row("2", "Assembla il Lume grezzo al banco da lavoro."))
	box.add_child(_step_row("3", "Confezionalo alla stazione d'imballaggio."))
	box.add_child(_step_row("4", "Consegnalo al cliente al banco vendita prima della chiusura."))
	box.add_child(_info_strip("WASD muovi  ·  Mouse guarda  ·  Spazio salta  ·  Shift corri  ·  E interagisci  ·  Esc pausa"))

	var start_button := _make_button("Apri la bottega  ›", true)
	start_button.pressed.connect(_on_start_pressed)
	box.add_child(start_button)
	var hint := _label("oppure premi Invio", 13, MUTED)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(hint)


func _build_pause_overlay() -> void:
	var made: Array = _make_overlay("PauseOverlay", 0.02, 0.045, 0.055, 0.7)
	_pause_overlay = made[0] as Control
	var center: CenterContainer = made[1] as CenterContainer
	var card_parts: Array = _make_panel(_style(CARD_BG, CARD_BORDER, 24, 1), 34, 30, 12)
	var card: PanelContainer = card_parts[0] as PanelContainer
	var box: VBoxContainer = card_parts[1] as VBoxContainer
	card.custom_minimum_size = Vector2(500.0, 0.0)
	center.add_child(card)

	var eyebrow := _label("PAUSA", 13, GOLD, true)
	eyebrow.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(eyebrow)
	var title := _label("La bottega è ferma.", 36, TEXT, false, true)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)
	var body := _label("Il tempo non scorre. Prenditi un momento.", 17, MUTED)
	body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(body)
	box.add_child(_info_strip("WASD muovi  ·  Mouse guarda  ·  Spazio salta\nShift corri  ·  E interagisci  ·  Esc pausa"))
	box.add_child(_divider())
	var resume_button := _make_button("Riprendi  ·  Esc", true)
	resume_button.pressed.connect(_on_resume_pressed)
	box.add_child(resume_button)
	var quit_button := _make_button("Esci dal prototipo", false)
	quit_button.pressed.connect(_on_quit_pressed)
	box.add_child(quit_button)


func _build_summary_overlay() -> void:
	var made: Array = _make_overlay("SummaryOverlay", 0.02, 0.045, 0.055, 0.86)
	_summary_overlay = made[0] as Control
	var center: CenterContainer = made[1] as CenterContainer
	var card_parts: Array = _make_panel(_style(CARD_BG, CARD_BORDER, 24, 1), 32, 28, 8)
	var card: PanelContainer = card_parts[0] as PanelContainer
	var box: VBoxContainer = card_parts[1] as VBoxContainer
	card.custom_minimum_size = Vector2(760.0, 0.0)
	center.add_child(card)

	_summary_eyebrow = _label("GIORNATA 1  ·  CHIUSURA", 13, GOLD, true)
	_summary_eyebrow.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(_summary_eyebrow)
	_summary_title = _label("Si è fatto tardi.", 44, TEXT, false, true)
	_summary_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(_summary_title)
	_summary_rating = _label("Serata tranquilla in bottega.", 18, MINT, true)
	_summary_rating.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(_summary_rating)

	# Riquadro incasso della giornata.
	var earn_panel := PanelContainer.new()
	earn_panel.add_theme_stylebox_override("panel", _style(Color(0.96, 0.77, 0.42, 0.08), Color(0.96, 0.77, 0.42, 0.35), 14, 1))
	var earn_margin := MarginContainer.new()
	earn_margin.add_theme_constant_override("margin_left", 18)
	earn_margin.add_theme_constant_override("margin_right", 18)
	earn_margin.add_theme_constant_override("margin_top", 10)
	earn_margin.add_theme_constant_override("margin_bottom", 12)
	earn_panel.add_child(earn_margin)
	var earn_box := VBoxContainer.new()
	earn_box.add_theme_constant_override("separation", 0)
	earn_margin.add_child(earn_box)
	var earn_caption := _label("INCASSO DELLA GIORNATA", 12, MUTED, true)
	earn_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	earn_box.add_child(earn_caption)
	_summary_earned = _label("+€ 0", 50, GOLD_BRIGHT, false, true)
	_summary_earned.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	earn_box.add_child(_summary_earned)
	box.add_child(earn_panel)

	# Sei metriche in due righe da tre.
	var stats_grid := GridContainer.new()
	stats_grid.columns = 3
	stats_grid.add_theme_constant_override("h_separation", 10)
	stats_grid.add_theme_constant_override("v_separation", 10)
	box.add_child(stats_grid)
	for stat in SUMMARY_STATS:
		var stat_key: String = stat[0]
		var stat_caption: String = stat[1]
		var cell := PanelContainer.new()
		cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cell.add_theme_stylebox_override("panel", _style(SOFT_BG, Color(1.0, 1.0, 1.0, 0.06), 12, 1))
		var cell_margin := MarginContainer.new()
		cell_margin.add_theme_constant_override("margin_left", 12)
		cell_margin.add_theme_constant_override("margin_right", 12)
		cell_margin.add_theme_constant_override("margin_top", 9)
		cell_margin.add_theme_constant_override("margin_bottom", 9)
		cell.add_child(cell_margin)
		var cell_box := VBoxContainer.new()
		cell_box.add_theme_constant_override("separation", 1)
		cell_margin.add_child(cell_box)
		cell_box.add_child(_label(stat_caption, 11, MUTED, true))
		var value_label := _label("0", 24, TEXT, false, true)
		cell_box.add_child(value_label)
		_summary_stat_labels[stat_key] = value_label
		stats_grid.add_child(cell)

	var cash_row := HBoxContainer.new()
	box.add_child(cash_row)
	var cash_caption := _label("Cassa totale", 16, MUTED)
	cash_caption.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cash_row.add_child(cash_caption)
	_summary_cash = _label("€ 0", 28, GOLD_BRIGHT, false, true)
	cash_row.add_child(_summary_cash)
	box.add_child(_divider())

	_summary_next_button = _make_button("Inizia il giorno 2  ›", true)
	_summary_next_button.pressed.connect(_on_next_day_pressed)
	box.add_child(_summary_next_button)
	var hint := _label("oppure premi Invio", 13, MUTED)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(hint)


# ---------------------------------------------------------------------------
# API pubblica usata da main.gd
# ---------------------------------------------------------------------------

func show_title() -> void:
	_set_screen(true, false, false, false)
	_reset_prompt()
	_hide_toast()


func show_game() -> void:
	_set_screen(false, false, false, true)
	_reset_prompt()


func show_pause() -> void:
	_set_screen(false, true, false, false)
	_reset_prompt()


func show_summary(summary: Dictionary) -> void:
	var day: int = int(summary.get("day", 1))
	var earned: int = int(summary.get("earned_today", 0))
	var served: int = int(summary.get("served_today", 0))
	_summary_eyebrow.text = "GIORNATA %d  ·  CHIUSURA" % day
	_summary_earned.text = "+€ %d" % earned
	_summary_rating.text = _rating_for(served)
	for stat in SUMMARY_STATS:
		var key: String = stat[0]
		var value: int = int(summary.get(key, 0))
		var value_label: Label = _summary_stat_labels[key] as Label
		value_label.text = str(value)
	_summary_cash.text = "€ %d" % int(summary.get("money", 0))
	_summary_next_button.text = "Inizia il giorno %d  ›" % (day + 1)
	_set_screen(false, false, true, false)
	_reset_prompt()
	_hide_toast()


func refresh(state: GameState) -> void:
	_money_label.text = "€ %d" % state.money
	_earned_label.text = "+€ %d" % state.earned_today
	_day_label.text = "GIORNO %d" % state.day

	var counts := {
		"crystal": state.crystal,
		"essence": state.essence,
		"raw_lamp": state.raw_lamp,
		"packed_lamp": state.packed_lamp,
	}
	for key in ["crystal", "essence", "raw_lamp", "packed_lamp"]:
		var item_key: String = str(key)
		var count: int = int(counts[item_key])
		var count_label: Label = _inv_count_labels[item_key] as Label
		var name_label: Label = _inv_name_labels[item_key] as Label
		var item_color: Color = _inv_colors[item_key]
		count_label.text = "× %d" % count
		count_label.add_theme_color_override("font_color", item_color if count > 0 else MUTED_DIM)
		name_label.add_theme_color_override("font_color", TEXT if count > 0 else MUTED_DIM)

	_stock_label.text = "%d / %d" % [state.cabinet_stock, GameState.CABINET_STOCK_PER_DAY]
	if state.cabinet_stock <= 0:
		_stock_label.add_theme_color_override("font_color", CORAL)
	elif state.cabinet_stock <= 2:
		_stock_label.add_theme_color_override("font_color", GOLD)
	else:
		_stock_label.add_theme_color_override("font_color", TEXT)


func update_timer(time_left: float, duration: float) -> void:
	var safe_duration: float = maxf(duration, 0.001)
	var clamped_left: float = clampf(time_left, 0.0, safe_duration)
	var total_seconds: int = int(ceil(clamped_left))
	var minutes: int = int(floor(float(total_seconds) / 60.0))
	var seconds: int = total_seconds % 60
	_timer_label.text = "%02d:%02d" % [minutes, seconds]
	_day_bar.value = (clamped_left / safe_duration) * 100.0
	var low: bool = clamped_left <= GameState.LOW_TIME_SECONDS and clamped_left > 0.0
	if low != _timer_low:
		_timer_low = low
		var accent: Color = CORAL if low else GOLD
		_timer_label.add_theme_color_override("font_color", CORAL if low else TEXT)
		_day_bar.add_theme_stylebox_override("fill", _style(accent, accent, 4, 0))


func set_prompt(text: String, available: bool) -> void:
	if text.is_empty():
		if _prompt_visible:
			_prompt_panel.visible = false
			_prompt_visible = false
			_prompt_text = ""
		return
	if _prompt_visible and text == _prompt_text and available == _prompt_available:
		return
	_prompt_visible = true
	_prompt_text = text
	_prompt_available = available
	_prompt_panel.visible = true
	_prompt_label.text = text
	if available:
		_prompt_panel.add_theme_stylebox_override("panel", _style(PANEL_BG, Color(0.96, 0.8, 0.55, 0.8), 18, 1))
		_keycap_panel.add_theme_stylebox_override("panel", _style(GOLD, GOLD, 9, 0))
		_keycap_label.add_theme_color_override("font_color", DARK_TEXT)
		_prompt_caption.add_theme_color_override("font_color", GOLD)
		_prompt_label.add_theme_color_override("font_color", TEXT)
	else:
		_prompt_panel.add_theme_stylebox_override("panel", _style(PANEL_BG, Color(1.0, 1.0, 1.0, 0.12), 18, 1))
		_keycap_panel.add_theme_stylebox_override("panel", _style(Color(0.42, 0.48, 0.48, 0.8), Color(0.55, 0.6, 0.6, 0.5), 9, 0))
		_keycap_label.add_theme_color_override("font_color", Color(0.08, 0.13, 0.14))
		_prompt_caption.add_theme_color_override("font_color", MUTED)
		_prompt_label.add_theme_color_override("font_color", Color(0.8, 0.85, 0.84))


func show_toast(text: String, tone: String = "info") -> void:
	if text.is_empty():
		return
	_toast_label.text = text
	_toast_label.add_theme_color_override("font_color", _tone_color(tone))
	if _toast_tween != null and _toast_tween.is_running():
		_toast_tween.kill()
	_toast_panel.visible = true
	_toast_panel.modulate.a = 0.0
	_toast_tween = create_tween()
	_toast_tween.tween_property(_toast_panel, "modulate:a", 1.0, 0.14)
	_toast_tween.tween_interval(2.1)
	_toast_tween.tween_property(_toast_panel, "modulate:a", 0.0, 0.32)
	_toast_tween.tween_callback(_hide_toast)


# ---------------------------------------------------------------------------
# Costruttori di controlli
# ---------------------------------------------------------------------------

func _make_overlay(overlay_name: String, r: float, g: float, b: float, a: float) -> Array:
	var overlay := Control.new()
	overlay.name = overlay_name
	overlay.visible = false
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	_root.add_child(overlay)
	_set_rect(overlay, 0.0, 0.0, 1.0, 1.0, 0.0, 0.0, 0.0, 0.0)
	var dim := ColorRect.new()
	dim.color = Color(r, g, b, a)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.add_child(dim)
	_set_rect(dim, 0.0, 0.0, 1.0, 1.0, 0.0, 0.0, 0.0, 0.0)
	var center := CenterContainer.new()
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.add_child(center)
	_set_rect(center, 0.0, 0.0, 1.0, 1.0, 16.0, 16.0, -16.0, -16.0)
	return [overlay, center]


func _make_panel(panel_style: StyleBoxFlat, pad_h: int, pad_v: int, sep: int) -> Array:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", panel_style)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", pad_h)
	margin.add_theme_constant_override("margin_right", pad_h)
	margin.add_theme_constant_override("margin_top", pad_v)
	margin.add_theme_constant_override("margin_bottom", pad_v)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(margin)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", sep)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_child(box)
	return [panel, box]


func _step_row(number: String, text: String) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	var chip := PanelContainer.new()
	chip.custom_minimum_size = Vector2(28.0, 28.0)
	chip.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	chip.add_theme_stylebox_override("panel", _style(Color(0.96, 0.77, 0.42, 0.16), Color(0.96, 0.77, 0.42, 0.38), 8, 1))
	row.add_child(chip)
	var number_label := _label(number, 14, GOLD_BRIGHT, true)
	number_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	number_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	chip.add_child(number_label)
	var text_label := _label(text, 17, TEXT)
	text_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	row.add_child(text_label)
	return row


func _info_strip(text: String) -> PanelContainer:
	var strip := PanelContainer.new()
	strip.add_theme_stylebox_override("panel", _style(Color(1.0, 1.0, 1.0, 0.04), Color(1.0, 1.0, 1.0, 0.07), 12, 1))
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 14)
	margin.add_theme_constant_override("margin_right", 14)
	margin.add_theme_constant_override("margin_top", 9)
	margin.add_theme_constant_override("margin_bottom", 9)
	strip.add_child(margin)
	var caption := _label(text, 14, MUTED)
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	margin.add_child(caption)
	return strip


func _divider() -> ColorRect:
	var line := ColorRect.new()
	line.color = Color(1.0, 1.0, 1.0, 0.09)
	line.custom_minimum_size = Vector2(0.0, 1.0)
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return line


func _make_button(text: String, primary: bool) -> Button:
	var button := Button.new()
	button.text = text
	button.focus_mode = Control.FOCUS_NONE
	button.custom_minimum_size = Vector2(0.0, 52.0)
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.add_theme_font_override("font", _font_bold)
	button.add_theme_font_size_override("font_size", 19)
	if primary:
		button.add_theme_color_override("font_color", DARK_TEXT)
		button.add_theme_color_override("font_hover_color", DARK_TEXT)
		button.add_theme_color_override("font_pressed_color", DARK_TEXT)
		button.add_theme_stylebox_override("normal", _style(Color(0.96, 0.77, 0.42), Color(1.0, 0.88, 0.64), 13, 0, 24, 12))
		button.add_theme_stylebox_override("hover", _style(Color(1.0, 0.86, 0.56), Color(1.0, 0.93, 0.76), 13, 0, 24, 12))
		button.add_theme_stylebox_override("pressed", _style(Color(0.85, 0.66, 0.34), Color(0.96, 0.77, 0.42), 13, 0, 24, 12))
	else:
		button.add_theme_color_override("font_color", TEXT)
		button.add_theme_color_override("font_hover_color", GOLD_BRIGHT)
		button.add_theme_color_override("font_pressed_color", TEXT)
		button.add_theme_stylebox_override("normal", _style(Color(1.0, 1.0, 1.0, 0.04), Color(1.0, 1.0, 1.0, 0.14), 13, 1, 24, 12))
		button.add_theme_stylebox_override("hover", _style(Color(1.0, 1.0, 1.0, 0.08), Color(0.96, 0.77, 0.42, 0.6), 13, 1, 24, 12))
		button.add_theme_stylebox_override("pressed", _style(Color(1.0, 1.0, 1.0, 0.03), Color(1.0, 1.0, 1.0, 0.14), 13, 1, 24, 12))
	button.add_theme_stylebox_override("focus", _style(Color(0.0, 0.0, 0.0, 0.0), Color(0.0, 0.0, 0.0, 0.0), 13, 0))
	return button


func _label(text: String, font_size: int, color: Color, bold: bool = false, heavy: bool = false) -> Label:
	var label := Label.new()
	label.text = text
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	if heavy:
		label.add_theme_font_override("font", _font_black)
	elif bold:
		label.add_theme_font_override("font", _font_bold)
	return label


func _style(bg: Color, border: Color, radius: int, border_width: int = 1, pad_h: float = 0.0, pad_v: float = 0.0) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(border_width)
	sb.set_corner_radius_all(radius)
	sb.anti_aliasing = true
	if pad_h > 0.0 or pad_v > 0.0:
		sb.content_margin_left = pad_h
		sb.content_margin_right = pad_h
		sb.content_margin_top = pad_v
		sb.content_margin_bottom = pad_v
	return sb


func _set_rect(control: Control, anchor_left: float, anchor_top: float, anchor_right: float, anchor_bottom: float, off_l: float, off_t: float, off_r: float, off_b: float) -> void:
	control.anchor_left = anchor_left
	control.anchor_top = anchor_top
	control.anchor_right = anchor_right
	control.anchor_bottom = anchor_bottom
	control.offset_left = off_l
	control.offset_top = off_t
	control.offset_right = off_r
	control.offset_bottom = off_b


func _set_screen(title: bool, pause: bool, summary: bool, gameplay: bool) -> void:
	_title_overlay.visible = title
	_pause_overlay.visible = pause
	_summary_overlay.visible = summary
	_gameplay.visible = gameplay


func _reset_prompt() -> void:
	_prompt_panel.visible = false
	_prompt_visible = false
	_prompt_text = ""


func _hide_toast() -> void:
	if _toast_tween != null and _toast_tween.is_running():
		_toast_tween.kill()
	_toast_panel.visible = false


func _tone_color(tone: String) -> Color:
	match tone:
		"success":
			return MINT
		"error":
			return CORAL
		"gold":
			return GOLD_BRIGHT
		_:
			return TEXT


func _rating_for(served: int) -> String:
	if served <= 0:
		return "Nessuna vendita: domani andrà meglio."
	if served <= 2:
		return "Serata tranquilla in bottega."
	if served <= 5:
		return "Bella serata: i Lumi hanno incantato."
	return "Bottega in festa! Serata da record."


func _on_start_pressed() -> void:
	start_requested.emit()


func _on_next_day_pressed() -> void:
	next_day_requested.emit()


func _on_resume_pressed() -> void:
	resume_requested.emit()


func _on_quit_pressed() -> void:
	quit_requested.emit()
