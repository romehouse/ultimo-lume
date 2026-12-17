class_name WorkshopWorld
extends Node3D
## Costruisce la bottega chiusa con mesh primitive: pavimento, pareti, luci, segnaletica e stazioni.
## Le coordinate sono in metri; il pavimento calpestabile è a y = 0.

const HALF: float = 6.0
const HEIGHT: float = 3.6

var sales_counter: SalesCounter
var kit: WorldKit


func _ready() -> void:
	kit = WorldKit.new()
	_build_room()
	_build_lighting()
	_build_recipe_board()
	_build_workbench()
	_build_cabinet()
	_build_packaging()
	_build_sales_counter()
	_build_front_area()
	_build_decor()


func _build_room() -> void:
	kit.collider(self, Vector3(12.8, 0.3, 12.8), Vector3(0.0, -0.15, 0.0), 0.0, "FloorCollider")

	# Pavimento a scacchiera di piastrelle di legno.
	var tile: float = 1.5
	for ix in range(8):
		for iz in range(8):
			var x: float = -HALF + tile * 0.5 + float(ix) * tile
			var z: float = -HALF + tile * 0.5 + float(iz) * tile
			var floor_key: String = "floor_a" if (ix + iz) % 2 == 0 else "floor_b"
			kit.box(self, Vector3(tile, 0.03, tile), Vector3(x, -0.015, z), floor_key, 0.0, "FloorTile")

	# Muri visivi e involucro solido.
	kit.box(self, Vector3(12.5, HEIGHT, 0.25), Vector3(0.0, HEIGHT * 0.5, -HALF - 0.125), "wall", 0.0, "BackWall")
	kit.box(self, Vector3(12.5, HEIGHT, 0.25), Vector3(0.0, HEIGHT * 0.5, HALF + 0.125), "wall", 0.0, "FrontWall")
	kit.box(self, Vector3(0.25, HEIGHT, 12.5), Vector3(-HALF - 0.125, HEIGHT * 0.5, 0.0), "wall", 0.0, "LeftWall")
	kit.box(self, Vector3(0.25, HEIGHT, 12.5), Vector3(HALF + 0.125, HEIGHT * 0.5, 0.0), "wall", 0.0, "RightWall")
	kit.box(self, Vector3(12.5, 0.25, 12.5), Vector3(0.0, HEIGHT + 0.125, 0.0), "ceiling", 0.0, "Ceiling")

	kit.collider(self, Vector3(12.84, HEIGHT, 0.4), Vector3(0.0, HEIGHT * 0.5, -HALF - 0.13), 0.0, "BackWallCollider")
	kit.collider(self, Vector3(12.84, HEIGHT, 0.4), Vector3(0.0, HEIGHT * 0.5, HALF + 0.13), 0.0, "FrontWallCollider")
	kit.collider(self, Vector3(0.4, HEIGHT, 12.84), Vector3(-HALF - 0.13, HEIGHT * 0.5, 0.0), 0.0, "LeftWallCollider")
	kit.collider(self, Vector3(0.4, HEIGHT, 12.84), Vector3(HALF + 0.13, HEIGHT * 0.5, 0.0), 0.0, "RightWallCollider")

	# Boiserie: pannello inferiore, battiscopa, fascia superiore e listelli verticali.
	var panel_z: float = HALF - 0.028
	var rail_z: float = HALF - 0.045
	var base_z: float = HALF - 0.032
	var batten_z: float = HALF - 0.07
	kit.box(self, Vector3(11.9, 1.02, 0.05), Vector3(0.0, 0.51, -panel_z), "wood_mid", 0.0, "WainscotBack")
	kit.box(self, Vector3(11.9, 1.02, 0.05), Vector3(0.0, 0.51, panel_z), "wood_mid", 0.0, "WainscotFront")
	kit.box(self, Vector3(0.05, 1.02, 11.9), Vector3(-panel_z, 0.51, 0.0), "wood_mid", 0.0, "WainscotLeft")
	kit.box(self, Vector3(0.05, 1.02, 11.9), Vector3(panel_z, 0.51, 0.0), "wood_mid", 0.0, "WainscotRight")

	kit.box(self, Vector3(11.9, 0.07, 0.08), Vector3(0.0, 1.055, -rail_z), "wood_top", 0.0, "RailBack")
	kit.box(self, Vector3(11.9, 0.07, 0.08), Vector3(0.0, 1.055, rail_z), "wood_top", 0.0, "RailFront")
	kit.box(self, Vector3(0.08, 0.07, 11.9), Vector3(-rail_z, 1.055, 0.0), "wood_top", 0.0, "RailLeft")
	kit.box(self, Vector3(0.08, 0.07, 11.9), Vector3(rail_z, 1.055, 0.0), "wood_top", 0.0, "RailRight")

	kit.box(self, Vector3(11.9, 0.14, 0.06), Vector3(0.0, 0.07, -base_z), "wood_dark", 0.0, "BaseboardBack")
	kit.box(self, Vector3(11.9, 0.14, 0.06), Vector3(0.0, 0.07, base_z), "wood_dark", 0.0, "BaseboardFront")
	kit.box(self, Vector3(0.06, 0.14, 11.9), Vector3(-base_z, 0.07, 0.0), "wood_dark", 0.0, "BaseboardLeft")
	kit.box(self, Vector3(0.06, 0.14, 11.9), Vector3(base_z, 0.07, 0.0), "wood_dark", 0.0, "BaseboardRight")

	for i in range(10):
		var offset: float = -5.4 + float(i) * 1.2
		kit.box(self, Vector3(0.055, 1.0, 0.035), Vector3(offset, 0.51, -batten_z), "wood_dark", 0.0, "BattenBack")
		kit.box(self, Vector3(0.055, 1.0, 0.035), Vector3(offset, 0.51, batten_z), "wood_dark", 0.0, "BattenFront")
		kit.box(self, Vector3(0.035, 1.0, 0.055), Vector3(-batten_z, 0.51, offset), "wood_dark", 0.0, "BattenLeft")
		kit.box(self, Vector3(0.035, 1.0, 0.055), Vector3(batten_z, 0.51, offset), "wood_dark", 0.0, "BattenRight")

	# Tappeto al centro della stanza, con bordura dorata.
	kit.box(self, Vector3(3.8, 0.014, 2.7), Vector3(0.0, 0.007, 1.0), "rug", 0.0, "Rug")
	kit.box(self, Vector3(3.42, 0.006, 0.045), Vector3(0.0, 0.017, 1.0 - 1.16), "rug_gold", 0.0, "RugBorder")
	kit.box(self, Vector3(3.42, 0.006, 0.045), Vector3(0.0, 0.017, 1.0 + 1.16), "rug_gold", 0.0, "RugBorder")
	kit.box(self, Vector3(0.045, 0.006, 2.18), Vector3(-1.72, 0.017, 1.0), "rug_gold", 0.0, "RugBorder")
	kit.box(self, Vector3(0.045, 0.006, 2.18), Vector3(1.72, 0.017, 1.0), "rug_gold", 0.0, "RugBorder")

	# Travi del soffitto.
	for i in range(5):
		var beam_z: float = -4.8 + float(i) * 2.4
		kit.box(self, Vector3(12.0, 0.16, 0.22), Vector3(0.0, HEIGHT - 0.08, beam_z), "wood_dark", 0.0, "CeilingBeam")


func _build_lighting() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.03, 0.055, 0.065)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(1.0, 0.86, 0.7)
	env.ambient_light_energy = 0.5
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 1.05
	env.tonemap_white = 1.25
	env.adjustment_enabled = true
	env.adjustment_brightness = 1.0
	env.adjustment_contrast = 1.05
	env.adjustment_saturation = 1.08

	var world_env := WorldEnvironment.new()
	world_env.name = "WorldEnvironment"
	world_env.environment = env
	add_child(world_env)

	# Luce centrale con ombre; le altre lampade sono di riempimento, senza ombre.
	# Le lampade sono spostate di lato rispetto ai cartelli per non coprirli.
	kit.add_pendant(self, Vector2(0.0, 0.6), 0.93, 2.25, 10.0, Color(1.0, 0.84, 0.63), true)
	kit.add_pendant(self, Vector2(-4.4, -3.4), 1.05, 1.8, 5.2, Color(1.0, 0.82, 0.6), false)
	kit.add_pendant(self, Vector2(4.45, -3.4), 0.95, 1.45, 4.8, Color(0.78, 0.9, 1.0), false)
	kit.add_pendant(self, Vector2(-3.75, 0.75), 1.0, 1.6, 4.6, Color(1.0, 0.84, 0.64), false)
	kit.add_pendant(self, Vector2(4.9, 3.1), 0.85, 1.05, 4.4, Color(1.0, 0.8, 0.54), false)


func _build_recipe_board() -> void:
	kit.box(self, Vector3(2.7, 1.3, 0.09), Vector3(0.0, 2.1, -5.955), "wood_dark", 0.0, "RecipeFrame")
	kit.box(self, Vector3(2.46, 1.08, 0.035), Vector3(0.0, 2.1, -5.9), "chalkboard", 0.0, "RecipeBoard")
	kit.box(self, Vector3(2.2, 0.035, 0.085), Vector3(0.0, 1.385, -5.86), "wood_mid", 0.0, "ChalkTray")
	kit.cylinder(self, 0.012, 0.12, Vector3(-0.25, 1.42, -5.83), "trim_cream", 0.012, Vector3(0.0, 0.0, PI * 0.5), 8, "Chalk")
	kit.cylinder(self, 0.012, 0.1, Vector3(0.12, 1.42, -5.84), "ribbon", 0.012, Vector3(0.0, 0.0, PI * 0.5), 8, "ChalkCoral")
	kit.label3d(self, "LA RICETTA DEL LUME", Vector3(0.0, 2.5, -5.875), 46, "#f4c56a", 0.0, 0.0036, 8, "RecipeTitle")
	var recipe: String = "Cristallo + Essenza  »  Lume grezzo\nLume grezzo  »  Lume confezionato\nLume confezionato  »  € 24"
	kit.label3d(self, recipe, Vector3(0.0, 2.1, -5.875), 34, "#f6ecd9", 0.0, 0.0034, 6, "RecipeText")


func _build_workbench() -> void:
	var station := WorkbenchStation.new()
	station.name = "Workbench"
	station.title = "Banco da lavoro"
	station.interaction_radius = 2.05
	station.position = Vector3(-3.3, 0.0, -4.0)
	add_child(station)

	kit.collider(station, Vector3(2.4, 1.0, 1.05), Vector3(0.0, 0.5, -0.85), 0.0, "WorkbenchCollider")

	# Tavolo massiccio con ripiano inferiore.
	kit.box(station, Vector3(2.5, 0.12, 1.1), Vector3(0.0, 0.94, -0.85), "wood_top", 0.0, "WorkbenchTop")
	kit.box(station, Vector3(2.26, 0.12, 0.04), Vector3(0.0, 0.83, -0.31), "wood_mid", 0.0, "WorkbenchApron")
	kit.box(station, Vector3(0.04, 0.12, 0.92), Vector3(-1.16, 0.83, -0.85), "wood_mid", 0.0, "WorkbenchApron")
	kit.box(station, Vector3(0.04, 0.12, 0.92), Vector3(1.16, 0.83, -0.85), "wood_mid", 0.0, "WorkbenchApron")
	for lx in [-1.05, 1.05]:
		for lz in [-1.27, -0.43]:
			kit.box(station, Vector3(0.14, 0.88, 0.14), Vector3(float(lx), 0.44, float(lz)), "wood_dark", 0.0, "WorkbenchLeg")
	kit.box(station, Vector3(2.1, 0.06, 0.82), Vector3(0.0, 0.3, -0.85), "wood_mid", 0.0, "WorkbenchLowerShelf")
	kit.box(station, Vector3(0.6, 0.3, 0.45), Vector3(-0.55, 0.48, -0.85), "cardboard", 0.06, "WorkbenchCrate")
	kit.box(station, Vector3(0.62, 0.035, 0.08), Vector3(-0.55, 0.635, -0.85), "tape", 0.06, "WorkbenchCrateTape")

	# Pannello porta attrezzi sulla parete di fondo.
	kit.box(station, Vector3(2.48, 0.96, 0.05), Vector3(0.0, 2.0, -1.95), "pegboard", 0.0, "Pegboard")
	kit.box(station, Vector3(2.6, 0.08, 0.08), Vector3(0.0, 2.52, -1.92), "wood_dark", 0.0, "PegboardFrame")
	kit.box(station, Vector3(2.6, 0.08, 0.08), Vector3(0.0, 1.48, -1.92), "wood_dark", 0.0, "PegboardFrame")
	kit.box(station, Vector3(0.08, 1.12, 0.08), Vector3(-1.26, 2.0, -1.92), "wood_dark", 0.0, "PegboardFrame")
	kit.box(station, Vector3(0.08, 1.12, 0.08), Vector3(1.26, 2.0, -1.92), "wood_dark", 0.0, "PegboardFrame")

	# Attrezzi appesi: martello, chiave, righello e una lanterna di ricambio.
	kit.cylinder(station, 0.025, 0.45, Vector3(-0.78, 1.92, -1.9), "wood_light", 0.022, Vector3.ZERO, 10, "HammerHandle")
	kit.box(station, Vector3(0.22, 0.09, 0.08), Vector3(-0.78, 2.15, -1.88), "metal", 0.0, "HammerHead")
	kit.box(station, Vector3(0.055, 0.5, 0.03), Vector3(-0.28, 1.9, -1.9), "metal", 0.0, "Wrench")
	kit.torus(station, 0.04, 0.075, Vector3(-0.28, 2.17, -1.9), "metal", Vector3(PI * 0.5, 0.0, 0.0), "WrenchRing")
	kit.box(station, Vector3(0.05, 0.62, 0.03), Vector3(0.25, 1.92, -1.9), "wood_top", 0.0, "Ruler")
	kit.add_lantern(station, Vector3(0.85, 1.72, -1.84), 0.65, false)

	# Oggetti sul piano di lavoro (piano a y = 1.0).
	kit.cylinder(station, 0.15, 0.16, Vector3(-0.8, 1.08, -0.9), "brass_dark", 0.2, Vector3.ZERO, 20, "Mortar")
	kit.cylinder(station, 0.04, 0.34, Vector3(-0.7, 1.24, -0.84), "wood_light", 0.03, Vector3(0.0, 0.0, -0.55), 10, "Pestle")
	kit.add_crystal_cluster(station, Vector3(0.05, 1.0, -1.08), 1.0)
	kit.cylinder(station, 0.06, 0.22, Vector3(0.36, 1.11, -0.7), "crystal", 0.0, Vector3(0.0, 0.0, -0.25), 6, "LooseCrystal")
	kit.add_lantern(station, Vector3(0.84, 1.0, -0.95), 0.95, false)

	var glow := OmniLight3D.new()
	glow.name = "CrystalGlow"
	glow.position = Vector3(0.05, 1.36, -0.8)
	glow.light_color = Color(0.55, 0.9, 1.0)
	glow.light_energy = 0.8
	glow.omni_range = 1.9
	glow.omni_attenuation = 1.3
	station.add_child(glow)

	kit.label3d(station, "BANCO DA LAVORO", Vector3(0.0, 2.95, -1.86), 68, "#f4c56a", 0.0, 0.004, 8, "WorkbenchSign")
	kit.box(station, Vector3(2.3, 0.035, 0.035), Vector3(0.0, 2.73, -1.87), "brass", 0.0, "WorkbenchUnderline")
	kit.focus_ring(station, Vector3(0.0, 1.55, -0.3))


func _build_cabinet() -> void:
	var station := IngredientCabinet.new()
	station.name = "Cabinet"
	station.title = "Armadio forniture"
	station.interaction_radius = 2.1
	station.position = Vector3(3.2, 0.0, -4.35)
	add_child(station)

	kit.collider(station, Vector3(1.95, 2.48, 0.7), Vector3(0.0, 1.24, -1.25), 0.0, "CabinetCollider")
	kit.box(station, Vector3(1.9, 2.36, 0.06), Vector3(0.0, 1.19, -1.56), "wood_dark", 0.0, "CabinetBack")
	kit.box(station, Vector3(0.08, 2.38, 0.64), Vector3(-0.91, 1.19, -1.25), "wood_mid", 0.0, "CabinetSide")
	kit.box(station, Vector3(0.08, 2.38, 0.64), Vector3(0.91, 1.19, -1.25), "wood_mid", 0.0, "CabinetSide")
	kit.box(station, Vector3(2.0, 0.1, 0.72), Vector3(0.0, 2.43, -1.25), "wood_dark", 0.0, "CabinetTop")
	kit.box(station, Vector3(2.0, 0.16, 0.72), Vector3(0.0, 0.08, -1.25), "wood_dark", 0.0, "CabinetPlinth")
	kit.box(station, Vector3(1.76, 0.05, 0.58), Vector3(0.0, 0.72, -1.25), "wood_mid", 0.0, "CabinetShelf")
	kit.box(station, Vector3(1.76, 0.05, 0.58), Vector3(0.0, 1.34, -1.25), "wood_mid", 0.0, "CabinetShelf")
	kit.box(station, Vector3(1.76, 0.05, 0.58), Vector3(0.0, 1.96, -1.25), "wood_mid", 0.0, "CabinetShelf")
	kit.box(station, Vector3(0.04, 2.2, 0.56), Vector3(0.0, 1.28, -1.25), "wood_dark", 0.0, "CabinetDivider")
	kit.box(station, Vector3(1.7, 0.025, 0.04), Vector3(0.0, 2.37, -0.96), "glow_soft", 0.0, "CabinetLightStrip")

	# Tre ripiani di cristalli a sinistra e boccette di essenza a destra.
	for row in range(3):
		var top_y: float = 0.745 + float(row) * 0.62
		kit.add_crystal_cluster(station, Vector3(-0.45, top_y, -1.15), 0.85)
		for bottle in range(3):
			var bottle_x: float = 0.23 + float(bottle) * 0.22
			kit.add_essence_bottle(station, Vector3(bottle_x, top_y, -1.14), 0.95)

	# Scorte impacchettate sul fondo.
	kit.add_parcel(station, Vector3(-0.44, 0.16, -1.2), Vector3(0.62, 0.3, 0.46), 0.04)
	kit.add_parcel(station, Vector3(0.44, 0.16, -1.2), Vector3(0.5, 0.26, 0.4), -0.05)

	var glow := OmniLight3D.new()
	glow.name = "CabinetGlow"
	glow.position = Vector3(0.0, 1.8, -0.72)
	glow.light_color = Color(0.72, 0.9, 1.0)
	glow.light_energy = 1.1
	glow.omni_range = 3.0
	glow.omni_attenuation = 1.2
	station.add_child(glow)

	kit.label3d(station, "CRISTALLI", Vector3(-0.45, 2.58, -0.87), 28, "#8fe7ee", 0.0, 0.0032, 6, "CrystalLabel")
	kit.label3d(station, "ESSENZE", Vector3(0.45, 2.58, -0.87), 28, "#c9f08a", 0.0, 0.0032, 6, "EssenceLabel")
	kit.label3d(station, "ARMADIO FORNITURE", Vector3(0.0, 2.97, -1.61), 64, "#f4c56a", 0.0, 0.004, 8, "CabinetSign")
	kit.box(station, Vector3(2.45, 0.035, 0.035), Vector3(0.0, 2.77, -1.62), "brass", 0.0, "CabinetUnderline")
	kit.focus_ring(station, Vector3(0.0, 1.6, -0.45))


func _build_packaging() -> void:
	var station := PackagingStation.new()
	station.name = "Packaging"
	station.title = "Imballaggio"
	station.interaction_radius = 2.0
	station.position = Vector3(-4.15, 0.0, 0.25)
	add_child(station)

	kit.collider(station, Vector3(0.98, 1.0, 1.86), Vector3(-0.9, 0.5, 0.0), 0.0, "PackagingCollider")

	# Banco lungo il muro sinistro.
	kit.box(station, Vector3(1.04, 0.12, 1.9), Vector3(-0.9, 0.94, 0.0), "wood_top", 0.0, "PackagingTop")
	kit.box(station, Vector3(0.04, 0.12, 1.7), Vector3(-0.44, 0.83, 0.0), "wood_mid", 0.0, "PackagingApron")
	kit.box(station, Vector3(0.8, 0.12, 0.04), Vector3(-0.9, 0.83, -0.86), "wood_mid", 0.0, "PackagingApron")
	kit.box(station, Vector3(0.8, 0.12, 0.04), Vector3(-0.9, 0.83, 0.86), "wood_mid", 0.0, "PackagingApron")
	for lx in [-1.3, -0.5]:
		for lz in [-0.78, 0.78]:
			kit.box(station, Vector3(0.12, 0.88, 0.12), Vector3(float(lx), 0.44, float(lz)), "wood_dark", 0.0, "PackagingLeg")
	kit.box(station, Vector3(0.9, 0.05, 1.6), Vector3(-0.9, 0.3, 0.0), "wood_mid", 0.0, "PackagingLowerShelf")
	kit.add_parcel(station, Vector3(-0.9, 0.325, -0.38), Vector3(0.62, 0.26, 0.44), 0.05)
	kit.add_parcel(station, Vector3(-0.9, 0.325, 0.32), Vector3(0.56, 0.22, 0.42), -0.06)

	# Mensola a muro con rotoli di fettuccia.
	kit.box(station, Vector3(0.22, 0.05, 1.5), Vector3(-1.74, 1.78, 0.0), "wood_mid", 0.0, "RollShelf")
	kit.box(station, Vector3(0.16, 0.18, 0.04), Vector3(-1.73, 1.69, -0.55), "wood_dark", 0.0, "RollShelfBracket")
	kit.box(station, Vector3(0.16, 0.18, 0.04), Vector3(-1.73, 1.69, 0.55), "wood_dark", 0.0, "RollShelfBracket")
	kit.torus(station, 0.06, 0.105, Vector3(-1.72, 1.905, -0.45), "ribbon", Vector3(0.0, 0.0, PI * 0.5), "RibbonRoll")
	kit.torus(station, 0.06, 0.105, Vector3(-1.72, 1.905, 0.0), "tape", Vector3(0.0, 0.0, PI * 0.5), "TapeRoll")
	kit.torus(station, 0.06, 0.105, Vector3(-1.72, 1.905, 0.45), "crystal_dark", Vector3(0.0, 0.0, PI * 0.5), "TealRoll")

	# Piano di lavoro: scatola aperta con Lume acceso, pacchetti impilati e nastro.
	kit.add_open_box_with_lantern(station, Vector3(-1.04, 1.0, -0.48), 0.08)
	kit.add_parcel(station, Vector3(-1.06, 1.0, 0.5), Vector3(0.46, 0.3, 0.38), 0.12)
	kit.add_parcel(station, Vector3(-1.07, 1.3, 0.5), Vector3(0.36, 0.2, 0.3), -0.15)
	kit.add_parcel(station, Vector3(-0.73, 1.0, 0.58), Vector3(0.3, 0.16, 0.26), -0.2)
	kit.torus(station, 0.06, 0.1, Vector3(-0.8, 1.02, 0.02), "tape", Vector3.ZERO, "WorkTapeRoll")
	kit.cylinder(station, 0.055, 0.11, Vector3(-0.76, 1.055, 0.22), "ribbon", 0.055, Vector3(0.0, 0.0, PI * 0.5), 16, "RibbonSpool")

	# Insegna sul muro sinistro, rivolta verso il centro stanza.
	kit.label3d(station, "IMBALLAGGIO", Vector3(-1.79, 2.75, 0.0), 68, "#f4c56a", PI * 0.5, 0.004, 8, "PackagingSign")
	kit.box(station, Vector3(0.035, 0.035, 1.85), Vector3(-1.8, 2.54, 0.0), "brass", 0.0, "PackagingUnderline")
	kit.label3d(station, "Lume grezzo  »  Lume confezionato", Vector3(-1.79, 2.36, 0.0), 32, "#f6ecd9", PI * 0.5, 0.0034, 6, "PackagingSubtitle")
	kit.focus_ring(station, Vector3(-0.25, 1.55, 0.0))


func _build_sales_counter() -> void:
	var station := SalesCounter.new()
	station.name = "SalesCounter"
	station.title = "Banco vendita"
	station.interaction_radius = 2.0
	station.position = Vector3(3.7, 0.0, 1.45)
	add_child(station)
	sales_counter = station
	sales_counter.setup(Vector3(3.7, 0.0, 5.45), Vector3(3.7, 0.0, 3.58), Vector3(3.7, 0.0, 2.4))

	kit.collider(station, Vector3(2.5, 1.05, 0.78), Vector3(0.0, 0.525, 0.95), 0.0, "SalesCounterCollider")
	kit.box(station, Vector3(2.36, 0.92, 0.68), Vector3(0.0, 0.48, 0.95), "teal_deep", 0.0, "CounterBody")
	kit.box(station, Vector3(2.3, 0.12, 0.62), Vector3(0.0, 0.06, 0.95), "wood_dark", 0.0, "CounterPlinth")
	kit.box(station, Vector3(2.56, 0.11, 0.84), Vector3(0.0, 0.995, 0.95), "wood_top", 0.0, "CounterTop")

	# Pannelli decorativi sul lato cliente e sul lato bottega.
	for px in [-0.74, 0.0, 0.74]:
		kit.box(station, Vector3(0.64, 0.58, 0.035), Vector3(float(px), 0.53, 1.305), "teal_accent", 0.0, "CounterFrontPanel")
		kit.box(station, Vector3(0.64, 0.58, 0.035), Vector3(float(px), 0.53, 0.592), "wood_mid", 0.0, "CounterBackPanel")

	kit.cylinder(station, 0.025, 2.1, Vector3(0.0, 0.2, 1.33), "brass", 0.025, Vector3(0.0, 0.0, PI * 0.5), 12, "FootRail")
	kit.box(station, Vector3(0.05, 0.1, 0.12), Vector3(-0.85, 0.24, 1.3), "brass_dark", 0.0, "FootRailBracket")
	kit.box(station, Vector3(0.05, 0.1, 0.12), Vector3(0.85, 0.24, 1.3), "brass_dark", 0.0, "FootRailBracket")

	# Targa con il prezzo rivolta al cliente.
	kit.box(station, Vector3(1.65, 0.34, 0.035), Vector3(0.0, 0.54, 1.34), "wood_dark", 0.0, "PricePlate")
	kit.label3d(station, "LUME CONFEZIONATO · € 24", Vector3(0.0, 0.54, 1.363), 32, "#f4cf86", 0.0, 0.003, 6, "PriceSign")

	# Campanello, lanterna in vetrina e un pacchetto sul banco.
	kit.cylinder(station, 0.17, 0.025, Vector3(-0.72, 1.0625, 0.95), "wood_dark", 0.17, Vector3.ZERO, 20, "BellTray")
	kit.cylinder(station, 0.085, 0.02, Vector3(-0.72, 1.08, 0.95), "brass_dark", 0.085, Vector3.ZERO, 20, "BellBase")
	kit.sphere(station, 0.08, Vector3(-0.72, 1.14, 0.95), "brass", Vector3.ZERO, Vector3(1.0, 0.75, 1.0), "BellDome", 16)
	kit.sphere(station, 0.022, Vector3(-0.72, 1.21, 0.95), "brass", Vector3.ZERO, Vector3.ONE, "BellKnob", 12)
	kit.add_lantern(station, Vector3(0.68, 1.05, 0.94), 0.95, true)
	kit.add_parcel(station, Vector3(0.16, 1.05, 0.95), Vector3(0.34, 0.18, 0.26), 0.1)

	# Insegna appesa sopra il banco, rivolta verso il giocatore.
	kit.box(station, Vector3(2.2, 0.64, 0.06), Vector3(0.0, 2.6, 0.55), "wood_dark", 0.0, "HangingSignBoard")
	kit.box(station, Vector3(2.24, 0.025, 0.075), Vector3(0.0, 2.92, 0.55), "brass_dark", 0.0, "HangingSignTrim")
	kit.box(station, Vector3(2.24, 0.025, 0.075), Vector3(0.0, 2.28, 0.55), "brass_dark", 0.0, "HangingSignTrim")
	kit.cylinder(station, 0.016, 0.68, Vector3(-0.85, 3.26, 0.55), "brass_dark", 0.016, Vector3.ZERO, 8, "SignRod")
	kit.cylinder(station, 0.016, 0.68, Vector3(0.85, 3.26, 0.55), "brass_dark", 0.016, Vector3.ZERO, 8, "SignRod")
	kit.label3d(station, "BANCO VENDITA", Vector3(0.0, 2.7, 0.513), 64, "#f4c56a", PI, 0.0038, 8, "SalesSign")
	kit.label3d(station, "Lume confezionato · € 24", Vector3(0.0, 2.465, 0.513), 32, "#f6ecd9", PI, 0.0032, 6, "SalesSubtitle")
	kit.focus_ring(station, Vector3(0.0, 1.36, 0.95))


func _build_front_area() -> void:
	var door_x: float = 3.7

	# Porta d'ingresso decorativa sulla parete davanti.
	kit.box(self, Vector3(0.14, 2.5, 0.16), Vector3(door_x - 0.66, 1.25, 5.92), "wood_dark", 0.0, "DoorPost")
	kit.box(self, Vector3(0.14, 2.5, 0.16), Vector3(door_x + 0.66, 1.25, 5.92), "wood_dark", 0.0, "DoorPost")
	kit.box(self, Vector3(1.46, 0.14, 0.16), Vector3(door_x, 2.5, 5.92), "wood_dark", 0.0, "DoorLintel")
	kit.box(self, Vector3(1.18, 2.38, 0.08), Vector3(door_x, 1.19, 5.95), "teal_accent", 0.0, "DoorPanel")
	kit.box(self, Vector3(0.56, 0.72, 0.035), Vector3(door_x, 1.72, 5.9), "glow_soft", 0.0, "DoorWindow")
	kit.box(self, Vector3(0.68, 0.07, 0.06), Vector3(door_x, 2.115, 5.875), "wood_dark", 0.0, "WindowFrame")
	kit.box(self, Vector3(0.68, 0.07, 0.06), Vector3(door_x, 1.325, 5.875), "wood_dark", 0.0, "WindowFrame")
	kit.box(self, Vector3(0.07, 0.79, 0.06), Vector3(door_x - 0.315, 1.72, 5.875), "wood_dark", 0.0, "WindowFrame")
	kit.box(self, Vector3(0.07, 0.79, 0.06), Vector3(door_x + 0.315, 1.72, 5.875), "wood_dark", 0.0, "WindowFrame")
	kit.box(self, Vector3(0.56, 0.035, 0.035), Vector3(door_x, 1.72, 5.875), "wood_dark", 0.0, "WindowMullion")
	for offset in [-0.36, -0.18, 0.0, 0.18, 0.36]:
		kit.box(self, Vector3(0.03, 0.62, 0.03), Vector3(door_x + float(offset), 0.62, 5.895), "wood_mid", 0.0, "DoorStrip")
	kit.box(self, Vector3(0.09, 0.2, 0.025), Vector3(door_x + 0.42, 1.08, 5.885), "brass_dark", 0.0, "KnobPlate")
	kit.sphere(self, 0.05, Vector3(door_x + 0.42, 1.08, 5.85), "brass", Vector3.ZERO, Vector3.ONE, "DoorKnob", 16)
	kit.box(self, Vector3(0.03, 0.06, 0.08), Vector3(door_x + 0.45, 2.67, 5.87), "brass_dark", 0.0, "DoorBellMount")
	kit.sphere(self, 0.05, Vector3(door_x + 0.45, 2.6, 5.84), "brass", Vector3.ZERO, Vector3.ONE, "DoorBell", 16)
	kit.label3d(self, "INGRESSO", Vector3(door_x, 2.88, 5.88), 36, "#e8d4b3", PI, 0.0032, 6, "DoorSign")

	# Orologio da parete sopra la porta.
	var clock_x: float = door_x
	var clock_y: float = 3.24
	kit.cylinder(self, 0.22, 0.05, Vector3(clock_x, clock_y, 5.91), "trim_cream", 0.22, Vector3(PI * 0.5, 0.0, 0.0), 28, "ClockFace")
	kit.torus(self, 0.2, 0.25, Vector3(clock_x, clock_y, 5.9), "wood_dark", Vector3(PI * 0.5, 0.0, 0.0), "ClockRim")
	var minute_hand: MeshInstance3D = kit.box(self, Vector3(0.024, 0.14, 0.016), Vector3(clock_x + 0.055, clock_y + 0.044, 5.877), "wood_dark", 0.0, "ClockMinuteHand")
	minute_hand.rotation.z = -0.9
	var hour_hand: MeshInstance3D = kit.box(self, Vector3(0.028, 0.095, 0.018), Vector3(clock_x - 0.036, clock_y - 0.031, 5.875), "wood_dark", 0.0, "ClockHourHand")
	hour_hand.rotation.z = 0.85
	kit.sphere(self, 0.025, Vector3(clock_x, clock_y, 5.862), "brass", Vector3.ZERO, Vector3.ONE, "ClockCap", 12)


func _build_decor() -> void:
	# Pianta nel angolo vicino alla porta.
	kit.add_potted_plant(self, Vector3(-5.1, 0.0, 5.05))
	kit.collider(self, Vector3(0.64, 0.6, 0.64), Vector3(-5.1, 0.3, 5.05), 0.0, "PlantCollider")

	# Cassette di cartone vicino all'ingresso.
	var crates := Node3D.new()
	crates.name = "Crates"
	crates.position = Vector3(2.35, 0.0, 5.25)
	crates.rotation.y = 0.12
	add_child(crates)
	kit.box(crates, Vector3(0.72, 0.5, 0.56), Vector3(0.0, 0.25, 0.0), "cardboard", 0.0, "CrateLow")
	kit.box(crates, Vector3(0.52, 0.38, 0.42), Vector3(0.03, 0.69, -0.02), "cardboard_dark", 0.95, "CrateHigh")
	kit.box(crates, Vector3(0.74, 0.035, 0.08), Vector3(0.0, 0.505, 0.0), "tape", 0.0, "CrateTape")
	kit.collider(self, Vector3(0.86, 0.9, 0.68), Vector3(2.35, 0.45, 5.25), 0.12, "CratesCollider")

	# Appendiabiti con grembiule sulla parete destra.
	kit.box(self, Vector3(0.05, 0.07, 0.9), Vector3(5.95, 2.05, 4.9), "brass_dark", 0.0, "ApronRail")
	kit.box(self, Vector3(0.06, 0.95, 0.62), Vector3(5.9, 1.55, 4.75), "ribbon", 0.0, "Apron")
	kit.box(self, Vector3(0.06, 0.24, 0.34), Vector3(5.9, 1.59, 4.75), "tape", 0.0, "ApronPocket")
	kit.sphere(self, 0.04, Vector3(5.9, 2.07, 4.55), "brass", Vector3.ZERO, Vector3.ONE, "ApronHook", 12)
	kit.sphere(self, 0.04, Vector3(5.9, 2.07, 4.95), "brass", Vector3.ZERO, Vector3.ONE, "ApronHook", 12)
