if GetLocale() ~= "deDE" then return end
local _, ns = ...

local L = {
	TXT_LEVEL = "Level %d", TXT_LEFT = "Noch %s EP", TXT_SESSION = "Zeit in dieser Sitzung: %s", TXT_LEVELTIME = "Zeit auf diesem Level: %s", TXT_TOTAL = "Spielzeit: %s",
	TXT_ETA = "Levelaufstieg in: %s", TXT_RATE = "%s EP/Stunde", TXT_ETARATE = "Levelaufstieg in: %s (%s EP/Stunde)", TXT_QUEST = "Abgeschlossen: %s", TXT_RESTED = "Erholt: %s",
	TXT_GAINS = "Noch %s Mal wie zuletzt", TXT_GAINED = "Verdient: %s EP", GAIN = "+%s EP",
	TIME_DHM = "%dT %dh %dm", TIME_HM = "%dh %dm", TIME_M = "%dm", TIME_LESS = "< 1m",
	DRAG = "Ziehen zum Verschieben", MIDDLE = "Mitte", GUIDES_HINT = "Umschalt: frei verschieben",
	TIP_XP = "Erfahrung", TIP_LEFT = "Bis zum nächsten Level", TIP_QUEST = "Abgeschlossene Quests (%d)", TIP_QUESTALL = "Alle Quests im Log", TIP_RESTED = "Erholt", TIP_RATE = "Pro Stunde", TIP_GAINED = "In dieser Sitzung", TIP_ETA = "Nächstes Level in",
	TIP_CLICK = "Klick: Studio öffnen", TIP_RIGHT = "Rechtsklick: Leiste sperren oder entsperren",

	PAGE_themes = "Designs", PAGE_shape = "Form", PAGE_color = "Farben", PAGE_material = "Material", PAGE_frame = "Rahmen und Leuchten", PAGE_figure = "Figuren", PAGE_own = "Eigene Bilder", PAGE_motion = "Animationen", PAGE_text = "Texte", PAGE_share = "Speichern und teilen", PAGE_gear = "Einstellungen", PAGE_news = "Neuigkeiten",
	UNDO = "Rückgängig", TEST_XP = "EP testen", TEST_LEVEL = "Aufstieg testen", CANCEL = "Abbrechen",
	HINT_themes = "Ein Design ändert die Optik. Deine Größe und deine Texte bleiben, wie sie sind.",

	THEME_aurora = "Polarlicht", THEME_classic = "Klassisch", THEME_minimal = "Minimal", THEME_dragon = "Drachenfeuer", THEME_frost = "Frost", THEME_slime = "Schleim", THEME_royal = "Königlich", THEME_neon = "Neon", THEME_storm = "Gewitter", THEME_night = "Sternennacht", THEME_candy = "Bonbon", THEME_forest = "Wald", THEME_shadow = "Schatten", THEME_engine = "Werkstatt", THEME_arcade = "Arcade", THEME_rainbow = "Regenbogen",
	THEME_lava = "Vulkan", THEME_ocean = "Ozean", THEME_sakura = "Kirschblüte", THEME_halloween = "Halloween", THEME_honey = "Honig", THEME_galaxy = "Galaxie", THEME_cyber = "Schaltkreis", THEME_treasure = "Piratenschatz", THEME_wolf = "Wolfsrudel", THEME_castle = "Burg", THEME_arcane = "Arkan", THEME_unicorn = "Einhorn", THEME_party = "Party", THEME_alien = "Invasion", THEME_desert = "Wüste", THEME_winter = "Winterfest", THEME_panda = "Panda",

	SHAPE = "Form", SHAPE_square = "Eckig", SHAPE_round = "Rund", SHAPE_cut = "Schräg", SHAPE_scoop = "Gewölbt", SHAPE_point = "Spitz",
	SIZE = "Größe", ROUNDING = "Stärke der Form", WIDTH = "Breite", HEIGHT = "Höhe", TICKS = "In Abschnitte teilen",

	PALETTES = "Farbsets", OWN_COLORS = "Eigene Farben", FILL1 = "Erfahrung, Anfang", FILL2 = "Erfahrung, Ende", QUEST = "Abgeschlossene Quests", RESTED = "Erholt", BG = "Hintergrund", TEXTCOLOR = "Text", OPACITY = "Deckkraft", CLASSCOLOR = "Meine Klassenfarbe verwenden",

	MATERIAL = "Material", FILL_flat = "Glatt", FILL_smooth = "Weich", FILL_gloss = "Glanz", FILL_glass = "Glas", FILL_satin = "Satin", FILL_metal = "Metall", FILL_liquid = "Flüssig", FILL_clouds = "Nebel", FILL_stars = "Sterne", FILL_plasma = "Blitze", FILL_crystal = "Kristall", FILL_scales = "Drachenschuppen", FILL_stripes = "Streifen", FILL_carbon = "Carbon", FILL_pixel = "Pixel",
	FILL_lava = "Lava", FILL_waves = "Wellen", FILL_honey = "Waben", FILL_wood = "Holz", FILL_marble = "Marmor", FILL_bricks = "Ziegel", FILL_circuit = "Schaltkreis", FILL_zigzag = "Zickzack", FILL_dots = "Punkte", FILL_nebula = "Galaxie",
	SHEEN = "Glanz oben", SPARK = "Licht an der Spitze",

	BORDER = "Rahmen", THICKNESS = "Dicke", COLOR = "Farbe", SHADOW = "Schatten", STRENGTH = "Stärke", MOVE_Y = "Hoch oder runter", GLOW = "Leuchten",

	SLOT_figL = "Links", SLOT_figR = "Rechts", SLOT_figRun = "Läuft mit", SLOT_fill = "Leiste füllen", DRAWN = "Gezeichnete Figuren", MODELS = "3D-Figuren aus dem Spiel", NONE = "Keine", MYSELF = "Mein Charakter", MYPET = "Mein Begleiter",
	FIG_SIZE = "Größe", FIG_X = "Links oder rechts", FIG_Y = "Hoch oder runter", FIG_FLIP = "Spiegeln", FIG_MOVE = "Bewegung",
	OWN_MODEL = "Eigene 3D-Figur", OWN_MODEL_1 = "1. Kopier den Link, füg ihn im Browser ein und such dir eine Kreatur aus. „View in 3D“ zeigt, wie sie aussieht.",
	OWN_MODEL_2 = "2. Füg den Link der Kreatur hier ein oder tipp ihre NPC-Nummer. Im Spiel kannst du auch einfach eine Kreatur anvisieren. Bleibt die Figur leer, gibt es sie in dieser Spielversion nicht.",
	DATABASE = "https://www.wowhead.com/forever/de/npcs", COPY = "Link kopieren", COPY_NOW = "Jetzt Strg+C drücken", USE = "Übernehmen", USE_DISPLAY = "Ist eine Display-ID", USE_DISPLAY_DESC = "Manche Datenbanken zeigen Display-IDs statt NPC-Nummern.", USE_TARGET = "Mein Ziel nehmen",
	MODEL_OK = "Übernommen. Bis die Figur geladen ist, kann es kurz dauern.", MODEL_BAD = "In diesem Text steht keine Kreaturen-Nummer.", NO_TARGET = "Visier zuerst eine Kreatur an, keinen Spieler.",
	OWN_HOW = "Eigene Bilder und GIFs hinzufügen", OWN_1 = "1. Öffne den Konverter: Kopier den Link und füg ihn in Chrome oder Edge ein.", OWN_PATH = "Seite nicht gefunden? Dann liegt WoW in einem anderen Ordner. Füg den Pfad hier ein, zum Beispiel D:\\Spiele\\World of Warcraft:", OWN_PATH_OK = "Der Link oben passt jetzt zu deinem Ordner. Kopier ihn noch einmal.", OWN_PATH_BAD = "Das ist kein vollständiger Pfad. Er beginnt mit einem Laufwerk, zum Beispiel D:\\", OWN_2 = "2. Zieh Bilder, GIFs oder 3D-Modelle (GLB) auf die Seite und klick auf „In WoW speichern“.", OWN_3 = "3. Lade die Oberfläche neu. Danach stehen deine Bilder hier unten.", RELOAD = "Neu laden (/reload)",
	OWN_PICK = "Deine Bilder verwenden", OWN_EMPTY = "Noch keine Bilder. Auch GIFs aus dem Add-on GifStrike erscheinen hier.", NONE_OWN = "Keins", OWN_SHARE = "Codes zum Teilen enthalten deine Bilder nicht. Freunde sehen stattdessen ein schlichtes Material.",
	FIT = "In die Leiste einpassen", FIT_tile = "Nebeneinander", FIT_cover = "Zuschneiden", FIT_stretch = "Strecken", FIT_POS = "Bildausschnitt",
	MOVE_none = "Keine", MOVE_bob = "Schweben", MOVE_breathe = "Atmen", MOVE_wiggle = "Wiegen", MOVE_spin = "Drehen", MOVE_jump = "Hüpfen",
	MOVE_swing = "Schaukeln", MOVE_flip = "Wenden", MOVE_dance = "Tanzen", MOVE_circle = "Kreisen", MOVE_heartbeat = "Herzschlag", MOVE_shake = "Zittern",

	MOTION = "Die Leiste", FLOW = "Fließendes Material", SHINE = "Lichtstreifen", PULSE = "Pulsierendes Leuchten", RAINBOW = "Regenbogen", PARTICLES = "Partikel",
	ORBIT = "Licht am Rand entlang", TRAIL = "Funken am Ende", FLICKER = "Flackerndes Leuchten", QUESTPULSE = "Pulsierende Quests",
	PARTICLE_none = "Keine", PARTICLE_bubble = "Blasen", PARTICLE_dot = "Funken", PARTICLE_spark4 = "Glitzer", PARTICLE_star = "Sterne", PARTICLE_heart = "Herzen", PARTICLE_snow = "Schnee", PARTICLE_leaf = "Blätter",
	PARTICLE_petal = "Blüten", PARTICLE_flame = "Flammen", PARTICLE_rain = "Regen", PARTICLE_note = "Noten", PARTICLE_confetti = "Konfetti", PARTICLE_bat = "Fledermäuse", PARTICLE_rune = "Runen", PARTICLE_smoke = "Rauch",
	AMOUNT = "Menge", SPEED = "Tempo", EVENTS = "Wenn du Erfahrung bekommst", GAINTEXT = "Menge über der Leiste zeigen", GAINFLASH = "Aufleuchten", LEVELBURST = "Feuerwerk beim Levelaufstieg",

	WHAT = "Ein- und ausblenden", NO_PLACE = "Alle neun Stellen sind belegt. Stell zuerst eine davon auf „Nichts“.",
	INFO_level = "Level", INFO_xp = "Erfahrung", INFO_percent = "Prozent", INFO_left = "Fehlende Erfahrung", INFO_quest = "Abgeschlossene Quests", INFO_rested = "Erholt", INFO_eta = "Zeit bis zum Aufstieg", INFO_rate = "Erfahrung pro Stunde", INFO_session = "Zeit in dieser Sitzung", INFO_levelTime = "Zeit auf diesem Level", INFO_total = "Gesamte Spielzeit", INFO_gained = "Verdient in dieser Sitzung", INFO_gains = "Wie oft noch wie zuletzt",
	WHERE = "Was wo steht", POS_tl = "Oben links", POS_tc = "Oben Mitte", POS_tr = "Oben rechts", POS_il = "In der Leiste links", POS_ic = "In der Leiste Mitte", POS_ir = "In der Leiste rechts", POS_bl = "Unten links", POS_bc = "Unten Mitte", POS_br = "Unten rechts",
	SHOW_none = "Nichts", SHOW_level = "Level", SHOW_xp = "Erfahrung (fehlend)", SHOW_xpShort = "Erfahrung, kurz", SHOW_percent = "Prozent", SHOW_percentQuest = "Prozent (mit fertigen Quests)", SHOW_left = "Fehlende Erfahrung", SHOW_session = "Zeit in dieser Sitzung", SHOW_levelTime = "Zeit auf diesem Level", SHOW_total = "Gesamte Spielzeit", SHOW_eta = "Zeit bis zum Aufstieg", SHOW_rate = "Erfahrung pro Stunde", SHOW_etaRate = "Zeit bis zum Aufstieg und EP/Stunde", SHOW_quest = "Abgeschlossene Quests", SHOW_rested = "Erholt", SHOW_questRested = "Abgeschlossen und erholt", SHOW_gains = "Wie oft noch wie zuletzt", SHOW_gained = "Verdient in dieser Sitzung",
	FONT = "Schrift", FONTSIZE = "Schriftgröße", OUTLINE = "Umrandung", OUTLINE_none = "Keine", OUTLINE_shadow = "Schatten", OUTLINE_thin = "Dünn", OUTLINE_thick = "Dick", TEXTHOVER = "Nur zeigen, wenn die Maus auf der Leiste ist",
	FONT_default = "Standard",

	MYDESIGNS = "Meine Designs", MYDESIGNS_EMPTY = "Noch nichts gespeichert.", DESIGN_NAME = "Name", SAVE = "Speichern", LOAD = "Laden", DELETE = "Löschen", TOO_MANY = "Du kannst bis zu %d Designs speichern.",
	CODE = "Design teilen", CODE_DESC = "Klick ins Feld und kopier den Code mit Strg+C.", IMPORT = "Code verwenden", IMPORT_DESC = "Füg einen Code mit Strg+V ein. Er ersetzt dein aktuelles Design, du kannst es rückgängig machen.", IMPORT_OK = "Design geladen.", IMPORT_BAD = "Das ist kein gültiger XP-Atelier-Code.",

	BAR = "Leiste", LOCK = "Leiste sperren", LOCK_DESC = "Gesperrt lässt sie sich nicht verschieben und lässt Klicks durch.", TOOLTIP = "Details, wenn die Maus auf der Leiste ist", HIDEGAME = "Standard-EP-Leiste von WoW ausblenden", HIDEGAME_DESC = "Das blendet auch die Rufleiste aus, weil beide im Spiel zusammengehören.", ATMAX = "Auch auf dem höchsten Level zeigen", OWNCHAR = "Eigenes Design für diesen Charakter", OWNCHAR_DESC = "Sonst teilen sich alle Charaktere ein Design.",
	GUIDES = "Hilfslinien beim Verschieben", GUIDES_DESC = "Die Leiste rastet an Mitte, Bildschirmrand und anderen Teilen der Oberfläche ein. Umschalt setzt das kurz aus.",
	POSITION = "Position", POS_X = "Links oder rechts", POS_Y = "Hoch oder runter", CENTER = "Zentrieren", RESET_POS = "Zurücksetzen",
	TIMES = "Zeit und Tempo", RATE = "EP pro Stunde messen über", RATE_0 = "die ganze Sitzung", RATE_15 = "die letzten 15 Minuten", RATE_30 = "die letzten 30 Minuten", RATE_60 = "die letzte Stunde", RESET_RELOAD = "Nach /reload eine neue Sitzung starten", RESET_SESSION = "Jetzt neue Sitzung starten", MINIMAP = "Knopf an der Minikarte", RESET_ALL = "Design zurücksetzen",

	SLASH_HELP = "Befehle:", SLASH_OPEN = "öffnet das Studio", SLASH_LOCK = "sperrt oder entsperrt die Leiste", SLASH_RESET = "startet eine neue Sitzung", LOCKED = "Die Leiste ist gesperrt.", UNLOCKED = "Die Leiste lässt sich jetzt verschieben.", SESSION_RESET = "Eine neue Sitzung läuft.",
}
for k, v in pairs(L) do ns.L[k] = v end
