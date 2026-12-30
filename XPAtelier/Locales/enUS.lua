local _, ns = ...

ns.L = {
	-- Bar
	TXT_LEVEL = "Level %d", TXT_LEFT = "%s XP left", TXT_SESSION = "Time this session: %s", TXT_LEVELTIME = "Time this level: %s", TXT_TOTAL = "Time played: %s",
	TXT_ETA = "Leveling in: %s", TXT_RATE = "%s XP/hour", TXT_ETARATE = "Leveling in: %s (%s XP/hour)", TXT_QUEST = "Completed: %s", TXT_RESTED = "Rested: %s",
	TXT_GAINS = "Gains to level: %s", TXT_GAINED = "Gained: %s XP", GAIN = "+%s XP",
	TIME_DHM = "%dd %dh %dm", TIME_HM = "%dh %dm", TIME_M = "%dm", TIME_LESS = "< 1m",
	DRAG = "Drag to move", MIDDLE = "Center", GUIDES_HINT = "Shift: move freely",
	TIP_XP = "Experience", TIP_LEFT = "To next level", TIP_QUEST = "Completed quests (%d)", TIP_QUESTALL = "All quests in the log", TIP_RESTED = "Rested", TIP_RATE = "Per hour", TIP_GAINED = "This session", TIP_ETA = "Next level in",
	TIP_CLICK = "Click: open the studio", TIP_RIGHT = "Right-click: lock or unlock the bar",

	-- Window
	PAGE_themes = "Themes", PAGE_shape = "Shape", PAGE_color = "Colors", PAGE_material = "Material", PAGE_frame = "Border and glow", PAGE_figure = "Figures", PAGE_own = "Your pictures", PAGE_motion = "Animations", PAGE_text = "Texts", PAGE_share = "Save and share", PAGE_gear = "Settings", PAGE_news = "What's new",
	UNDO = "Undo", TEST_XP = "Test XP", TEST_LEVEL = "Test level-up", CANCEL = "Cancel",
	HINT_themes = "A theme changes the look. Your size and texts stay as they are.",

	THEME_aurora = "Aurora", THEME_classic = "Classic", THEME_minimal = "Minimal", THEME_dragon = "Dragonfire", THEME_frost = "Frost", THEME_slime = "Slime", THEME_royal = "Royal", THEME_neon = "Neon", THEME_storm = "Storm", THEME_night = "Starry night", THEME_candy = "Candy", THEME_forest = "Forest", THEME_shadow = "Shadow", THEME_engine = "Workshop", THEME_arcade = "Arcade", THEME_rainbow = "Rainbow",
	THEME_lava = "Volcano", THEME_ocean = "Ocean", THEME_sakura = "Cherry blossom", THEME_halloween = "Halloween", THEME_honey = "Honey", THEME_galaxy = "Galaxy", THEME_cyber = "Circuit", THEME_treasure = "Pirate treasure", THEME_wolf = "Wolf pack", THEME_castle = "Castle", THEME_arcane = "Arcane", THEME_unicorn = "Unicorn", THEME_party = "Party", THEME_alien = "Invasion", THEME_desert = "Desert", THEME_winter = "Winter feast", THEME_panda = "Panda",

	SHAPE = "Shape", SHAPE_square = "Square", SHAPE_round = "Rounded", SHAPE_cut = "Cut", SHAPE_scoop = "Scooped", SHAPE_point = "Pointed",
	SIZE = "Size", ROUNDING = "Strength of the shape", WIDTH = "Width", HEIGHT = "Height", TICKS = "Divide into sections",

	PALETTES = "Color sets", OWN_COLORS = "Your own colors", FILL1 = "Experience, start", FILL2 = "Experience, end", QUEST = "Completed quests", RESTED = "Rested", BG = "Background", TEXTCOLOR = "Text", OPACITY = "Opacity", CLASSCOLOR = "Use my class color",

	MATERIAL = "Material", FILL_flat = "Plain", FILL_smooth = "Soft", FILL_gloss = "Gloss", FILL_glass = "Glass", FILL_satin = "Satin", FILL_metal = "Metal", FILL_liquid = "Liquid", FILL_clouds = "Mist", FILL_stars = "Stars", FILL_plasma = "Lightning", FILL_crystal = "Crystal", FILL_scales = "Dragon scales", FILL_stripes = "Stripes", FILL_carbon = "Carbon", FILL_pixel = "Pixels",
	FILL_lava = "Lava", FILL_waves = "Waves", FILL_honey = "Honeycomb", FILL_wood = "Wood", FILL_marble = "Marble", FILL_bricks = "Bricks", FILL_circuit = "Circuit", FILL_zigzag = "Zigzag", FILL_dots = "Dots", FILL_nebula = "Galaxy",
	SHEEN = "Shine on top", SPARK = "Light at the tip",

	BORDER = "Border", THICKNESS = "Thickness", COLOR = "Color", SHADOW = "Shadow", STRENGTH = "Strength", MOVE_Y = "Up or down", GLOW = "Glow",

	SLOT_figL = "Left", SLOT_figR = "Right", SLOT_figRun = "Runs along", SLOT_fill = "Fill the bar", DRAWN = "Drawn figures", MODELS = "3D figures from the game", NONE = "None", MYSELF = "My character", MYPET = "My pet",
	FIG_SIZE = "Size", FIG_X = "Left or right", FIG_Y = "Up or down", FIG_FLIP = "Mirror", FIG_MOVE = "Movement",
	OWN_MODEL = "Your own 3D figure", OWN_MODEL_1 = "1. Copy the link, paste it into your browser and choose a creature. \"View in 3D\" shows how it looks.",
	OWN_MODEL_2 = "2. Paste the link of the creature here, or type its NPC number. In the game you can also just target a creature. If a creature stays empty, this version of the game does not have it.",
	DATABASE = "https://www.wowhead.com/forever/npcs", COPY = "Copy link", COPY_NOW = "Now press Ctrl+C", USE = "Use", USE_DISPLAY = "It is a display ID", USE_DISPLAY_DESC = "Some databases show display IDs instead of NPC numbers.", USE_TARGET = "Use my target",
	MODEL_OK = "Done. Loading the figure can take a moment.", MODEL_BAD = "There is no creature number in this text.", NO_TARGET = "Target a creature first, not a player.",
	OWN_HOW = "Add your own pictures and GIFs", OWN_1 = "1. Open the converter: copy the link and paste it into Chrome or Edge.", OWN_PATH = "Page not found? Then WoW is in another folder. Paste its path here, for example D:\\Games\\World of Warcraft:", OWN_PATH_OK = "The link above now fits your folder. Copy it again.", OWN_PATH_BAD = "This is not a complete path. It starts with a drive, for example D:\\", OWN_2 = "2. Drop pictures, GIFs or 3D models (GLB) on the page and click \"Save to WoW\".", OWN_3 = "3. Load the interface again. Your pictures then show up below.", RELOAD = "Load again (/reload)",
	OWN_PICK = "Use your pictures", OWN_EMPTY = "No pictures yet. GIFs from the add-on GifStrike show up here as well.", NONE_OWN = "None", OWN_SHARE = "Share codes do not contain your pictures. Friends see a plain material instead.",
	FIT = "Fit into the bar", FIT_tile = "Side by side", FIT_cover = "Cut to size", FIT_stretch = "Stretched", FIT_POS = "Part of the picture",
	MOVE_none = "None", MOVE_bob = "Float", MOVE_breathe = "Breathe", MOVE_wiggle = "Sway", MOVE_spin = "Spin", MOVE_jump = "Jump",
	MOVE_swing = "Swing", MOVE_flip = "Turn over", MOVE_dance = "Dance", MOVE_circle = "Circle", MOVE_heartbeat = "Heartbeat", MOVE_shake = "Shiver",

	MOTION = "The bar", FLOW = "Moving material", SHINE = "Light passing over", PULSE = "Pulsing glow", RAINBOW = "Rainbow", PARTICLES = "Particles",
	ORBIT = "Light around the edge", TRAIL = "Sparks at the end", FLICKER = "Flickering glow", QUESTPULSE = "Pulsing quests",
	PARTICLE_none = "None", PARTICLE_bubble = "Bubbles", PARTICLE_dot = "Embers", PARTICLE_spark4 = "Sparkles", PARTICLE_star = "Stars", PARTICLE_heart = "Hearts", PARTICLE_snow = "Snow", PARTICLE_leaf = "Leaves",
	PARTICLE_petal = "Petals", PARTICLE_flame = "Flames", PARTICLE_rain = "Rain", PARTICLE_note = "Notes", PARTICLE_confetti = "Confetti", PARTICLE_bat = "Bats", PARTICLE_rune = "Runes", PARTICLE_smoke = "Smoke",
	AMOUNT = "Amount", SPEED = "Speed", EVENTS = "When you gain experience", GAINTEXT = "Show the amount above the bar", GAINFLASH = "Light up", LEVELBURST = "Fireworks at a new level",

	WHAT = "Show or hide", NO_PLACE = "All nine places are taken. Set one of them to \"Nothing\" first.",
	INFO_level = "Level", INFO_xp = "Experience", INFO_percent = "Percent", INFO_left = "Experience left", INFO_quest = "Completed quests", INFO_rested = "Rested", INFO_eta = "Time to next level", INFO_rate = "Experience per hour", INFO_session = "Time this session", INFO_levelTime = "Time this level", INFO_total = "Total time played", INFO_gained = "Gained this session", INFO_gains = "Gains to level",
	WHERE = "What is shown where", POS_tl = "Top left", POS_tc = "Top center", POS_tr = "Top right", POS_il = "In the bar, left", POS_ic = "In the bar, center", POS_ir = "In the bar, right", POS_bl = "Bottom left", POS_bc = "Bottom center", POS_br = "Bottom right",
	SHOW_none = "Nothing", SHOW_level = "Level", SHOW_xp = "Experience (remaining)", SHOW_xpShort = "Experience, short", SHOW_percent = "Percent", SHOW_percentQuest = "Percent (with completed quests)", SHOW_left = "Experience left", SHOW_session = "Time this session", SHOW_levelTime = "Time this level", SHOW_total = "Total time played", SHOW_eta = "Time to next level", SHOW_rate = "Experience per hour", SHOW_etaRate = "Time to next level and XP/hour", SHOW_quest = "Completed quests", SHOW_rested = "Rested", SHOW_questRested = "Completed quests and rested", SHOW_gains = "Gains like the last one to level", SHOW_gained = "Gained this session",
	FONT = "Font", FONTSIZE = "Font size", OUTLINE = "Outline", OUTLINE_none = "None", OUTLINE_shadow = "Shadow", OUTLINE_thin = "Thin", OUTLINE_thick = "Thick", TEXTHOVER = "Only when the mouse is over the bar",
	FONT_default = "Default", FONT_friz = "Friz Quadrata", FONT_arial = "Arial Narrow", FONT_morpheus = "Morpheus", FONT_skurri = "Skurri",

	MYDESIGNS = "My designs", MYDESIGNS_EMPTY = "Nothing saved yet.", DESIGN_NAME = "Name", SAVE = "Save", LOAD = "Load", DELETE = "Delete", TOO_MANY = "You can save up to %d designs.",
	CODE = "Share your design", CODE_DESC = "Click the field and copy the code with Ctrl+C.", IMPORT = "Use a code", IMPORT_DESC = "Paste a code with Ctrl+V. Your current look is replaced, you can undo it.", IMPORT_OK = "Design loaded.", IMPORT_BAD = "This is not a valid XP Atelier code.",

	BAR = "Bar", LOCK = "Lock the bar", LOCK_DESC = "Locked, the bar cannot be moved and lets clicks through.", TOOLTIP = "Details when the mouse is over the bar", HIDEGAME = "Hide the standard experience bar of WoW", HIDEGAME_DESC = "This also hides the reputation bar, because both belong together in the game.", ATMAX = "Show at the maximum level", OWNCHAR = "Own design for this character", OWNCHAR_DESC = "Otherwise all characters share one design.",
	GUIDES = "Guide lines while moving", GUIDES_DESC = "The bar snaps to the center, the screen edges and other parts of the interface. Shift turns it off for a moment.",
	POSITION = "Position", POS_X = "Left or right", POS_Y = "Up or down", CENTER = "Center", RESET_POS = "Reset position",
	TIMES = "Time and speed", RATE = "Measure XP per hour over", RATE_0 = "the whole session", RATE_15 = "the last 15 minutes", RATE_30 = "the last 30 minutes", RATE_60 = "the last hour", RESET_RELOAD = "Start a new session after /reload", RESET_SESSION = "Start a new session now", MINIMAP = "Minimap button", RESET_ALL = "Reset the design",

	SLASH_HELP = "Commands:", SLASH_OPEN = "opens the studio", SLASH_LOCK = "locks or unlocks the bar", SLASH_RESET = "starts a new session", LOCKED = "The bar is locked.", UNLOCKED = "The bar can be moved now.", SESSION_RESET = "A new session has started.",
}
