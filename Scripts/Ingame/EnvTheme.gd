class_name EnvTheme
extends RefCounted
## Environment themes of the battlefield. Chapters: 1 meadow, 2 ice, 3 lava, 4 graveyard, 5 desert, 6 swamp, 7 junkyard, 8 neon,
## 9 space, 10 hive, 11 toxic, 12 crystal, 13 pirate, 14 ghost ship, 15 deep sea, 16 void (levels 1-80).
## A chapter without a THEMES entry keeps the plain look: of() returns {}.
## Add a theme: drop its glb folder in Assets/Ingame/Env/ and add an entry to THEMES.
##
## Prop entry keys (all props are glb files "<dir>/<prefix><n>.glb"):
##   n  file stem            w  pick weight           s  [min, max] scale
##   r  footprint radius (m, at scale 1; keeps props from overlapping)
##   x  closest |x| to the lane centre (the real minimum is also pushed out by the radius)
## "runs" are rows of one piece laid end to end along the road (len = piece length along z).
## "landmarks" are big props, 2-4 per side per level.

const DIR := "res://Assets/Ingame/Env/"
const LAST_THEMED_CHAPTER := 16

const THEMES := {
	1: {
		"dir": "r1_meadow", "prefix": "env_r1_", "backdrop": "backdrop_day",
		"ground": Color(0.435, 0.690, 0.310), "ground_alt": Color(0.540, 0.700, 0.290),
		"fill": [
			{"n": "tree_pine", "w": 3.0, "s": [0.8, 1.3], "r": 1.2, "x": 9.0},
			{"n": "tree_round", "w": 3.0, "s": [0.8, 1.3], "r": 1.5, "x": 9.0},
			{"n": "bush", "w": 3.0, "s": [0.8, 1.4], "r": 0.7, "x": 8.8},
			{"n": "rock_small", "w": 2.0, "s": [0.8, 1.4], "r": 0.6, "x": 8.8},
			{"n": "rock_cluster", "w": 1.0, "s": [0.8, 1.3], "r": 1.5, "x": 10.0},
			{"n": "hay_bale", "w": 1.5, "s": [0.9, 1.2], "r": 0.65, "x": 9.0},
			{"n": "crate_stack", "w": 0.6, "s": [0.9, 1.1], "r": 0.9, "x": 9.5},
		],
		"decals": [{"n": "flower_patch", "w": 1.0, "s": [0.8, 1.5], "x": 9.0}],
		"runs": [
			{"n": "fence", "len": 3.0, "x": 10.0},
			{"n": "sandbag_wall", "len": 2.6, "x": 9.8},
		],
		"landmarks": [
			{"n": "windmill", "r": 1.9, "x": 15.0},
			{"n": "watchtower", "r": 1.3, "x": 13.0},
			{"n": "army_tent", "r": 2.2, "x": 14.0},
		],
	},
	2: {
		"dir": "r2_ice", "prefix": "env_r2_", "backdrop": "backdrop_ice",
		"ground": Color(0.950, 0.970, 0.980), "ground_alt": Color(0.800, 0.880, 0.960),
		"fill": [
			{"n": "pine_snow_tall", "w": 3.0, "s": [0.8, 1.3], "r": 1.4, "x": 9.0},
			{"n": "pine_snow_small", "w": 3.0, "s": [0.8, 1.3], "r": 0.9, "x": 9.0},
			{"n": "dead_tree", "w": 1.5, "s": [0.8, 1.2], "r": 1.1, "x": 9.0},
			{"n": "snow_mound", "w": 2.5, "s": [0.8, 1.5], "r": 1.3, "x": 9.0},
			{"n": "ice_boulder", "w": 2.0, "s": [0.8, 1.4], "r": 0.8, "x": 9.0},
			{"n": "ice_crystal_cluster", "w": 1.0, "s": [0.8, 1.3], "r": 1.1, "x": 9.5},
			{"n": "snowman", "w": 0.4, "s": [0.9, 1.1], "r": 0.6, "x": 9.5},
			{"n": "broken_sled", "w": 0.4, "s": [0.9, 1.1], "r": 1.1, "x": 9.5},
		],
		"decals": [{"n": "frozen_pond", "w": 1.0, "s": [0.7, 1.3], "x": 11.5}],
		"runs": [{"n": "lamp_post", "len": 14.0, "x": 9.4}],
		"landmarks": [
			{"n": "igloo", "r": 1.8, "x": 13.0},
			{"n": "log_cabin", "r": 2.3, "x": 14.0},
			{"n": "icicle_rock_arch", "r": 3.0, "x": 16.0},
		],
	},
	3: {
		"dir": "r3_lava", "prefix": "env_r3_", "backdrop": "backdrop_lava",
		"ground": Color(0.230, 0.180, 0.210), "ground_alt": Color(0.300, 0.150, 0.130),
		"fill": [
			{"n": "charred_tree", "w": 3.0, "s": [0.8, 1.3], "r": 1.0, "x": 9.0},
			{"n": "basalt_rock", "w": 3.0, "s": [0.8, 1.4], "r": 0.9, "x": 9.0},
			{"n": "basalt_columns", "w": 1.5, "s": [0.8, 1.2], "r": 1.9, "x": 10.0},
			{"n": "ember_crystal", "w": 1.5, "s": [0.8, 1.3], "r": 0.8, "x": 9.0},
			{"n": "scrap_pile", "w": 1.2, "s": [0.8, 1.3], "r": 1.3, "x": 9.5},
			{"n": "anvil", "w": 0.4, "s": [0.9, 1.1], "r": 0.7, "x": 9.5},
			{"n": "gear_large", "w": 0.5, "s": [0.8, 1.2], "r": 1.6, "x": 10.0},
		],
		"decals": [
			{"n": "lava_cracks", "w": 2.0, "s": [0.8, 1.5], "x": 9.0},
			{"n": "lava_pool", "w": 1.0, "s": [0.7, 1.3], "x": 11.5},
		],
		"runs": [{"n": "pipe_run", "len": 4.0, "x": 9.6}],
		"landmarks": [
			{"n": "mini_volcano", "r": 4.6, "x": 20.0},
			{"n": "smokestack", "r": 1.2, "x": 13.0},
			{"n": "furnace", "r": 1.8, "x": 14.0},
		],
	},
	4: {
		"dir": "r4_graveyard", "prefix": "env_r4_", "backdrop": "backdrop_graveyard",
		"ground": Color(0.240, 0.220, 0.270), "ground_alt": Color(0.300, 0.260, 0.300),
		"fill": [
			{"n": "bare_tree", "w": 3.0, "s": [0.8, 1.2], "r": 1.2, "x": 9.5},
			{"n": "thorn_bush", "w": 3.0, "s": [0.8, 1.3], "r": 0.8, "x": 9.0},
			{"n": "tombstone_cross", "w": 3.0, "s": [0.8, 1.3], "r": 0.6, "x": 9.0},
			{"n": "tombstone_round", "w": 3.0, "s": [0.8, 1.3], "r": 0.6, "x": 9.0},
			{"n": "bone_pile", "w": 1.0, "s": [0.8, 1.3], "r": 0.8, "x": 9.0},
			{"n": "stone_urn", "w": 1.0, "s": [0.8, 1.3], "r": 0.5, "x": 9.0},
			{"n": "jack_o_lantern", "w": 0.5, "s": [0.8, 1.3], "r": 0.6, "x": 9.0},
			{"n": "upright_coffin", "w": 0.4, "s": [0.8, 1.3], "r": 0.5, "x": 9.0},
		],
		"decals": [
			{"n": "grave_mound", "w": 1.0, "s": [0.8, 1.5], "x": 9.0},
			{"n": "purple_moss_patch", "w": 1.0, "s": [0.8, 1.5], "x": 9.0},
		],
		"runs": [
			{"n": "iron_fence", "len": 3.0, "x": 10.0},
		],
		"landmarks": [
			{"n": "crypt", "r": 2.2, "x": 13.5},
			{"n": "ruined_chapel", "r": 2.5, "x": 14.0},
			{"n": "giant_dead_tree", "r": 2.2, "x": 13.5},
		],
	},
	5: {
		"dir": "r5_desert", "prefix": "env_r5_", "backdrop": "backdrop_desert",
		"ground": Color(0.860, 0.720, 0.430), "ground_alt": Color(0.800, 0.620, 0.340),
		"fill": [
			{"n": "cactus_tall", "w": 2.0, "s": [0.8, 1.2], "r": 0.7, "x": 9.0},
			{"n": "cactus_round", "w": 3.0, "s": [0.8, 1.3], "r": 0.6, "x": 9.0},
			{"n": "sandstone_rock", "w": 3.0, "s": [0.8, 1.3], "r": 0.9, "x": 9.0},
			{"n": "sand_dune_small", "w": 2.5, "s": [0.8, 1.3], "r": 1.5, "x": 9.5},
			{"n": "palm_tree", "w": 1.5, "s": [0.8, 1.2], "r": 1.4, "x": 9.5},
			{"n": "broken_column", "w": 1.0, "s": [0.8, 1.3], "r": 0.6, "x": 9.0},
			{"n": "bull_skull", "w": 0.5, "s": [0.8, 1.3], "r": 0.8, "x": 9.0},
			{"n": "clay_pot", "w": 0.5, "s": [0.8, 1.3], "r": 0.5, "x": 9.0},
		],
		"decals": [
			{"n": "sand_ripples", "w": 1.0, "s": [0.8, 1.5], "x": 9.0},
			{"n": "oasis_pond", "w": 1.0, "s": [0.7, 1.3], "x": 11.5},
		],
		"runs": [
			{"n": "sandstone_wall", "len": 3.0, "x": 10.0},
		],
		"landmarks": [
			{"n": "pyramid", "r": 3.0, "x": 14.5},
			{"n": "sphinx_statue", "r": 3.0, "x": 14.5},
			{"n": "obelisk", "r": 0.9, "x": 11.5},
		],
	},
	6: {
		"dir": "r6_swamp", "prefix": "env_r6_", "backdrop": "backdrop_swamp",
		"ground": Color(0.270, 0.330, 0.200), "ground_alt": Color(0.330, 0.360, 0.180),
		"fill": [
			{"n": "mangrove_tree", "w": 2.5, "s": [0.8, 1.2], "r": 1.7, "x": 10.0},
			{"n": "swamp_willow", "w": 2.5, "s": [0.8, 1.2], "r": 1.5, "x": 9.5},
			{"n": "swamp_stump", "w": 2.0, "s": [0.8, 1.3], "r": 0.6, "x": 9.0},
			{"n": "mossy_boulder", "w": 2.0, "s": [0.8, 1.3], "r": 0.9, "x": 9.0},
			{"n": "reed_clump", "w": 3.0, "s": [0.8, 1.3], "r": 0.7, "x": 9.0},
			{"n": "rotten_log", "w": 1.5, "s": [0.8, 1.3], "r": 1.2, "x": 9.5},
			{"n": "toadstool_cluster", "w": 2.0, "s": [0.8, 1.3], "r": 0.9, "x": 9.0},
			{"n": "toadstool_red", "w": 1.5, "s": [0.8, 1.3], "r": 0.6, "x": 9.0},
		],
		"decals": [
			{"n": "bog_pool", "w": 1.0, "s": [0.7, 1.3], "x": 11.5},
			{"n": "lily_pad_patch", "w": 1.0, "s": [0.8, 1.5], "x": 9.0},
		],
		"runs": [
			{"n": "rickety_rail", "len": 3.0, "x": 10.0},
		],
		"landmarks": [
			{"n": "witch_hut", "r": 2.2, "x": 13.5},
			{"n": "giant_toadstool_house", "r": 2.1, "x": 13.0},
			{"n": "hollow_giant_tree", "r": 2.5, "x": 14.0},
		],
	},
	7: {
		"dir": "r7_junkyard", "prefix": "env_r7_", "backdrop": "backdrop_junkyard",
		"ground": Color(0.360, 0.330, 0.300), "ground_alt": Color(0.420, 0.360, 0.300),
		"fill": [
			{"n": "oil_barrel", "w": 3.0, "s": [0.8, 1.3], "r": 0.5, "x": 9.0},
			{"n": "tire_stack", "w": 2.5, "s": [0.8, 1.3], "r": 0.7, "x": 9.0},
			{"n": "pallet_stack", "w": 2.0, "s": [0.8, 1.3], "r": 0.8, "x": 9.0},
			{"n": "crushed_car", "w": 1.5, "s": [0.8, 1.3], "r": 1.2, "x": 9.5},
			{"n": "metal_junk_heap", "w": 2.0, "s": [0.8, 1.3], "r": 1.3, "x": 9.5},
			{"n": "old_fridge", "w": 1.0, "s": [0.8, 1.3], "r": 0.6, "x": 9.0},
			{"n": "rusty_engine", "w": 1.0, "s": [0.8, 1.3], "r": 0.8, "x": 9.0},
			{"n": "cone_group", "w": 1.2, "s": [0.8, 1.3], "r": 0.6, "x": 9.0},
		],
		"decals": [
			{"n": "oil_stain", "w": 1.0, "s": [0.8, 1.5], "x": 9.0},
			{"n": "scrap_plate_patch", "w": 1.0, "s": [0.8, 1.5], "x": 9.0},
		],
		"runs": [
			{"n": "chain_link_fence", "len": 3.0, "x": 10.0},
		],
		"landmarks": [
			{"n": "car_tower", "r": 1.7, "x": 12.5},
			{"n": "junkyard_crane", "r": 2.2, "x": 13.5},
			{"n": "container_shack", "r": 2.7, "x": 14.0},
		],
	},
	8: {
		"dir": "r8_neon", "prefix": "env_r8_", "backdrop": "backdrop_neon",
		"ground": Color(0.120, 0.110, 0.200), "ground_alt": Color(0.180, 0.120, 0.260),
		"fill": [
			{"n": "neon_sign", "w": 1.5, "s": [0.8, 1.3], "r": 0.8, "x": 9.0},
			{"n": "vending_machine", "w": 1.5, "s": [0.8, 1.3], "r": 0.6, "x": 9.0},
			{"n": "arcade_cabinet", "w": 1.0, "s": [0.8, 1.3], "r": 0.6, "x": 9.0},
			{"n": "data_cube", "w": 2.0, "s": [0.8, 1.3], "r": 0.6, "x": 9.0},
			{"n": "neon_planter", "w": 2.0, "s": [0.8, 1.3], "r": 0.8, "x": 9.0},
			{"n": "rooftop_ac_unit", "w": 2.0, "s": [0.8, 1.3], "r": 0.8, "x": 9.0},
			{"n": "speaker_stack", "w": 1.5, "s": [0.8, 1.3], "r": 0.7, "x": 9.0},
			{"n": "traffic_light", "w": 1.5, "s": [0.8, 1.2], "r": 0.5, "x": 9.0},
		],
		"decals": [
			{"n": "circuit_pad", "w": 1.0, "s": [0.8, 1.5], "x": 9.0},
			{"n": "crosswalk_neon", "w": 1.0, "s": [0.7, 1.3], "x": 11.5},
		],
		"runs": [
			{"n": "neon_barrier", "len": 3.0, "x": 10.0},
		],
		"landmarks": [
			{"n": "neon_tower", "r": 1.9, "x": 13.0},
			{"n": "giant_billboard", "r": 3.0, "x": 14.5},
			{"n": "pagoda_shop", "r": 2.3, "x": 13.5},
		],
	},
	9: {
		"dir": "r9_space", "prefix": "env_r9_", "backdrop": "backdrop_space",
		"ground": Color(0.400, 0.420, 0.460), "ground_alt": Color(0.330, 0.360, 0.420),
		"fill": [
			{"n": "cargo_crate", "w": 3.0, "s": [0.8, 1.3], "r": 0.7, "x": 9.0},
			{"n": "control_console", "w": 1.0, "s": [0.8, 1.3], "r": 0.8, "x": 9.0},
			{"n": "floor_vent_block", "w": 2.0, "s": [0.8, 1.3], "r": 0.7, "x": 9.0},
			{"n": "fuel_tank", "w": 2.0, "s": [0.8, 1.3], "r": 0.6, "x": 9.0},
			{"n": "oxygen_tank_cluster", "w": 2.0, "s": [0.8, 1.3], "r": 0.8, "x": 9.0},
			{"n": "satellite_debris", "w": 1.5, "s": [0.8, 1.3], "r": 0.9, "x": 9.0},
			{"n": "small_dish", "w": 1.5, "s": [0.8, 1.3], "r": 0.8, "x": 9.0},
			{"n": "solar_panel", "w": 1.5, "s": [0.8, 1.3], "r": 1.2, "x": 9.5},
		],
		"decals": [
			{"n": "hazard_plate", "w": 1.0, "s": [0.8, 1.5], "x": 9.0},
			{"n": "landing_marker", "w": 1.0, "s": [0.7, 1.3], "x": 11.5},
		],
		"runs": [
			{"n": "guard_rail", "len": 3.0, "x": 10.0},
		],
		"landmarks": [
			{"n": "mini_rocket", "r": 1.7, "x": 12.5},
			{"n": "radar_dish", "r": 2.4, "x": 13.5},
			{"n": "reactor_dome", "r": 2.6, "x": 14.0},
		],
	},
	10: {
		"dir": "r10_hive", "prefix": "env_r10_", "backdrop": "backdrop_hive",
		"ground": Color(0.550, 0.620, 0.220), "ground_alt": Color(0.700, 0.600, 0.200),
		"fill": [
			{"n": "grass_blades", "w": 3.5, "s": [0.8, 1.3], "r": 0.7, "x": 9.0},
			{"n": "big_flower", "w": 2.5, "s": [0.8, 1.3], "r": 0.9, "x": 9.0},
			{"n": "giant_leaf", "w": 2.0, "s": [0.8, 1.3], "r": 1.3, "x": 9.5},
			{"n": "pebble_cluster", "w": 2.0, "s": [0.8, 1.3], "r": 0.9, "x": 9.0},
			{"n": "tan_mushroom", "w": 2.0, "s": [0.8, 1.3], "r": 0.6, "x": 9.0},
			{"n": "twig_pile", "w": 1.5, "s": [0.8, 1.3], "r": 1.1, "x": 9.0},
			{"n": "acorn_big", "w": 1.5, "s": [0.8, 1.3], "r": 0.6, "x": 9.0},
			{"n": "anthill", "w": 1.0, "s": [0.8, 1.3], "r": 1.1, "x": 9.0},
		],
		"decals": [
			{"n": "clover_patch", "w": 1.0, "s": [0.8, 1.5], "x": 9.0},
			{"n": "honey_puddle", "w": 1.0, "s": [0.8, 1.5], "x": 9.0},
		],
		"runs": [
			{"n": "twig_fence", "len": 3.0, "x": 10.0},
		],
		"landmarks": [
			{"n": "beehive_tower", "r": 2.0, "x": 13.0},
			{"n": "giant_sunflower", "r": 1.6, "x": 12.5},
			{"n": "hollow_stump", "r": 2.4, "x": 13.5},
		],
	},
	11: {
		"dir": "r11_toxic", "prefix": "env_r11_", "backdrop": "backdrop_toxic",
		"ground": Color(0.300, 0.360, 0.170), "ground_alt": Color(0.380, 0.400, 0.140),
		"fill": [
			{"n": "toxic_barrel", "w": 3.0, "s": [0.8, 1.3], "r": 0.5, "x": 9.0},
			{"n": "sludge_rock", "w": 2.5, "s": [0.8, 1.3], "r": 0.9, "x": 9.0},
			{"n": "mutant_mushroom", "w": 2.0, "s": [0.8, 1.3], "r": 0.8, "x": 9.0},
			{"n": "slime_stump", "w": 2.0, "s": [0.8, 1.3], "r": 0.6, "x": 9.0},
			{"n": "barrel_stack", "w": 1.5, "s": [0.8, 1.3], "r": 1.0, "x": 9.0},
			{"n": "drain_pipe_stub", "w": 1.5, "s": [0.8, 1.3], "r": 0.7, "x": 9.0},
			{"n": "toxic_crystal", "w": 1.5, "s": [0.8, 1.3], "r": 0.6, "x": 9.0},
			{"n": "hazard_sign", "w": 1.0, "s": [0.8, 1.3], "r": 0.5, "x": 9.0},
		],
		"decals": [
			{"n": "slime_puddle", "w": 1.0, "s": [0.7, 1.3], "x": 11.5},
			{"n": "toxic_splat", "w": 1.0, "s": [0.8, 1.5], "x": 9.0},
		],
		"runs": [
			{"n": "hazard_barrier", "len": 3.0, "x": 10.0},
		],
		"landmarks": [
			{"n": "chemical_tank", "r": 2.3, "x": 13.5},
			{"n": "cooling_tower", "r": 2.6, "x": 14.0},
			{"n": "leaking_water_tower", "r": 1.9, "x": 13.0},
		],
	},
	12: {
		"dir": "r12_crystal", "prefix": "env_r12_", "backdrop": "backdrop_crystal",
		"ground": Color(0.200, 0.170, 0.300), "ground_alt": Color(0.260, 0.200, 0.360),
		"fill": [
			{"n": "dark_boulder", "w": 3.0, "s": [0.8, 1.3], "r": 0.9, "x": 9.0},
			{"n": "crystal_spike", "w": 2.5, "s": [0.8, 1.3], "r": 0.5, "x": 9.0},
			{"n": "stalagmite", "w": 2.5, "s": [0.8, 1.2], "r": 0.7, "x": 9.0},
			{"n": "crystal_cluster_purple", "w": 2.0, "s": [0.8, 1.3], "r": 0.9, "x": 9.0},
			{"n": "crystal_cluster_teal", "w": 2.0, "s": [0.8, 1.3], "r": 0.9, "x": 9.0},
			{"n": "geode_rock", "w": 2.0, "s": [0.8, 1.3], "r": 0.8, "x": 9.0},
			{"n": "glow_mushroom", "w": 2.0, "s": [0.8, 1.3], "r": 0.6, "x": 9.0},
			{"n": "mine_cart", "w": 0.5, "s": [0.8, 1.3], "r": 0.9, "x": 9.0},
		],
		"decals": [
			{"n": "crystal_shards", "w": 1.0, "s": [0.8, 1.5], "x": 9.0},
			{"n": "mineral_vein_patch", "w": 1.0, "s": [0.7, 1.3], "x": 11.5},
		],
		"runs": [
			{"n": "crystal_post_row", "len": 3.0, "x": 10.0},
		],
		"landmarks": [
			{"n": "giant_crystal_formation", "r": 2.5, "x": 14.0},
			{"n": "mine_entrance", "r": 2.5, "x": 14.0},
			{"n": "stalagmite_arch", "r": 3.0, "x": 14.5},
		],
	},
	13: {
		"dir": "r13_pirate", "prefix": "env_r13_", "backdrop": "backdrop_pirate",
		"ground": Color(0.800, 0.700, 0.480), "ground_alt": Color(0.720, 0.600, 0.400),
		"fill": [
			{"n": "small_palm", "w": 2.5, "s": [0.8, 1.2], "r": 1.2, "x": 9.5},
			{"n": "pirate_crates", "w": 2.0, "s": [0.8, 1.3], "r": 0.8, "x": 9.0},
			{"n": "rum_barrel", "w": 2.0, "s": [0.8, 1.3], "r": 0.5, "x": 9.0},
			{"n": "rope_coil", "w": 1.5, "s": [0.8, 1.3], "r": 0.5, "x": 9.0},
			{"n": "cannon", "w": 1.0, "s": [0.8, 1.3], "r": 0.8, "x": 9.0},
			{"n": "cannonball_pyramid", "w": 1.0, "s": [0.8, 1.3], "r": 0.5, "x": 9.0},
			{"n": "small_anchor", "w": 1.0, "s": [0.8, 1.3], "r": 0.6, "x": 9.0},
			{"n": "treasure_chest", "w": 0.4, "s": [0.8, 1.3], "r": 0.6, "x": 9.0},
		],
		"decals": [
			{"n": "tide_puddle", "w": 1.0, "s": [0.8, 1.5], "x": 9.0},
			{"n": "treasure_x", "w": 1.0, "s": [0.8, 1.5], "x": 9.0},
		],
		"runs": [
			{"n": "rope_railing", "len": 3.0, "x": 10.0},
		],
		"landmarks": [
			{"n": "beached_ship", "r": 4.0, "x": 16.0},
			{"n": "lighthouse", "r": 1.6, "x": 12.5},
			{"n": "skull_rock", "r": 2.5, "x": 14.0},
		],
	},
	14: {
		"dir": "r14_ghostship", "prefix": "env_r14_", "backdrop": "backdrop_ghostship",
		"ground": Color(0.200, 0.300, 0.300), "ground_alt": Color(0.160, 0.260, 0.300),
		"fill": [
			{"n": "barnacle_rock", "w": 2.5, "s": [0.8, 1.3], "r": 0.9, "x": 9.0},
			{"n": "seaweed_clump", "w": 2.5, "s": [0.8, 1.3], "r": 0.6, "x": 9.0},
			{"n": "dead_coral", "w": 2.0, "s": [0.8, 1.3], "r": 0.8, "x": 9.0},
			{"n": "driftwood_pile", "w": 2.0, "s": [0.8, 1.3], "r": 1.1, "x": 9.0},
			{"n": "rotten_barrel", "w": 2.0, "s": [0.8, 1.3], "r": 0.5, "x": 9.0},
			{"n": "broken_mast", "w": 1.5, "s": [0.8, 1.2], "r": 0.7, "x": 9.0},
			{"n": "ghost_lantern", "w": 1.5, "s": [0.8, 1.3], "r": 0.5, "x": 9.0},
			{"n": "tattered_flag", "w": 1.0, "s": [0.8, 1.2], "r": 0.6, "x": 9.0},
		],
		"decals": [
			{"n": "ectoplasm_puddle", "w": 1.0, "s": [0.7, 1.3], "x": 11.5},
			{"n": "plank_patch", "w": 1.0, "s": [0.8, 1.5], "x": 9.0},
		],
		"runs": [
			{"n": "broken_ship_rail", "len": 3.0, "x": 10.0},
		],
		"landmarks": [
			{"n": "sunken_ship_bow", "r": 2.8, "x": 14.0},
			{"n": "tall_ghost_mast", "r": 1.8, "x": 12.5},
			{"n": "giant_anchor_arch", "r": 3.0, "x": 14.5},
		],
	},
	15: {
		"dir": "r15_deepsea", "prefix": "env_r15_", "backdrop": "backdrop_deepsea",
		"ground": Color(0.700, 0.620, 0.580), "ground_alt": Color(0.550, 0.580, 0.620),
		"fill": [
			{"n": "kelp_clump", "w": 3.0, "s": [0.8, 1.2], "r": 0.8, "x": 9.0},
			{"n": "brain_coral", "w": 2.5, "s": [0.8, 1.3], "r": 0.8, "x": 9.0},
			{"n": "branch_coral", "w": 2.5, "s": [0.8, 1.3], "r": 0.9, "x": 9.0},
			{"n": "sea_anemone", "w": 2.0, "s": [0.8, 1.3], "r": 0.7, "x": 9.0},
			{"n": "seashell", "w": 2.0, "s": [0.8, 1.3], "r": 0.6, "x": 9.0},
			{"n": "urchin_rock", "w": 2.0, "s": [0.8, 1.3], "r": 0.6, "x": 9.0},
			{"n": "bubble_vent", "w": 1.0, "s": [0.8, 1.3], "r": 0.8, "x": 9.0},
			{"n": "clam_pearl", "w": 0.8, "s": [0.8, 1.3], "r": 0.7, "x": 9.0},
		],
		"decals": [
			{"n": "sand_ripple_patch", "w": 1.0, "s": [0.7, 1.3], "x": 11.5},
			{"n": "starfish_patch", "w": 1.0, "s": [0.8, 1.5], "x": 9.0},
		],
		"runs": [
			{"n": "reef_fence", "len": 3.0, "x": 10.0},
		],
		"landmarks": [
			{"n": "giant_clam", "r": 2.5, "x": 14.0},
			{"n": "temple_arch_ruin", "r": 3.0, "x": 14.5},
			{"n": "whale_rib_arch", "r": 3.0, "x": 14.5},
		],
	},
	16: {
		"dir": "r16_void", "prefix": "env_r16_", "backdrop": "backdrop_void",
		"ground": Color(0.110, 0.090, 0.170), "ground_alt": Color(0.180, 0.120, 0.260),
		"fill": [
			{"n": "obsidian_shard", "w": 3.0, "s": [0.8, 1.3], "r": 0.8, "x": 9.0},
			{"n": "meteor_chunk", "w": 2.5, "s": [0.8, 1.3], "r": 0.9, "x": 9.0},
			{"n": "hovering_rock", "w": 2.0, "s": [0.8, 1.3], "r": 0.8, "x": 9.0},
			{"n": "void_crystal", "w": 2.0, "s": [0.8, 1.3], "r": 0.8, "x": 9.0},
			{"n": "void_spike_cluster", "w": 2.0, "s": [0.8, 1.3], "r": 0.9, "x": 9.0},
			{"n": "broken_obelisk", "w": 1.5, "s": [0.8, 1.3], "r": 0.7, "x": 9.0},
			{"n": "rune_stone", "w": 1.5, "s": [0.8, 1.3], "r": 0.6, "x": 9.0},
			{"n": "star_fragment", "w": 1.0, "s": [0.8, 1.3], "r": 0.6, "x": 9.0},
		],
		"decals": [
			{"n": "cracked_obsidian", "w": 1.0, "s": [0.8, 1.5], "x": 9.0},
			{"n": "void_rune_circle", "w": 1.0, "s": [0.7, 1.3], "x": 11.5},
		],
		"runs": [
			{"n": "obsidian_spike_row", "len": 3.0, "x": 10.0},
		],
		"landmarks": [
			{"n": "eclipse_monolith", "r": 2.3, "x": 13.5},
			{"n": "obsidian_spire", "r": 2.2, "x": 13.5},
			{"n": "void_portal", "r": 3.0, "x": 14.5},
		],
	},
}


## Theme of a 1-based level, or {} when its chapter has no env art yet.
static func of(level: int) -> Dictionary:
	var chapter := LevelDB.chapter_of(level)
	if chapter > LAST_THEMED_CHAPTER:
		return {}
	return THEMES.get(chapter, {})


## Mountain backdrop scene path for a level (the day backdrop when the chapter has no theme).
static func backdrop_path(level: int) -> String:
	var t := of(level)
	var stem: String = t["backdrop"] if not t.is_empty() else "backdrop_day"
	return DIR + stem + ".glb"


## Path of a theme prop, no extension: "<DIR>/<dir>/<prefix><name>".
static func prop_base(theme: Dictionary, prop_name: String) -> String:
	return "%s%s/%s%s" % [DIR, theme["dir"], theme["prefix"], prop_name]