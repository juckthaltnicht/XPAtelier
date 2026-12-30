if GetLocale() ~= "itIT" then return end
local _, ns = ...

local L = {
	TXT_LEVEL = "Livello %d", TXT_LEFT = "Mancano %s XP", TXT_SESSION = "Tempo in questa sessione: %s", TXT_LEVELTIME = "Tempo a questo livello: %s", TXT_TOTAL = "Tempo di gioco: %s",
	TXT_ETA = "Prossimo livello tra: %s", TXT_RATE = "%s XP/ora", TXT_ETARATE = "Prossimo livello tra: %s (%s XP/ora)", TXT_QUEST = "Completate: %s", TXT_RESTED = "Riposo: %s",
	TXT_GAINS = "Ancora %s guadagni come l'ultimo", TXT_GAINED = "Guadagnati: %s XP", GAIN = "+%s XP",
	TIME_DHM = "%dg %dh %dm", TIME_HM = "%dh %dm", TIME_M = "%dm", TIME_LESS = "< 1m",
	DRAG = "Trascina per spostare", MIDDLE = "Centro", GUIDES_HINT = "Maiusc: sposta liberamente",
	TIP_XP = "Esperienza", TIP_LEFT = "Al prossimo livello", TIP_QUEST = "Missioni completate (%d)", TIP_QUESTALL = "Tutte le missioni nel diario", TIP_RESTED = "Riposo", TIP_RATE = "All'ora", TIP_GAINED = "Questa sessione", TIP_ETA = "Prossimo livello tra",
	TIP_CLICK = "Clic: apri lo studio", TIP_RIGHT = "Clic destro: blocca o sblocca la barra",

	PAGE_themes = "Temi", PAGE_shape = "Forma", PAGE_color = "Colori", PAGE_material = "Materiale", PAGE_frame = "Bordo e bagliore", PAGE_figure = "Figure", PAGE_own = "Le tue immagini", PAGE_motion = "Animazioni", PAGE_text = "Testi", PAGE_share = "Salva e condividi", PAGE_gear = "Impostazioni", PAGE_news = "Novità",
	UNDO = "Annulla modifica", TEST_XP = "Prova XP", TEST_LEVEL = "Prova livello", CANCEL = "Annulla",
	HINT_themes = "Un tema cambia l'aspetto. Le tue dimensioni e i tuoi testi restano come sono.",

	THEME_aurora = "Aurora", THEME_classic = "Classico", THEME_minimal = "Minimale", THEME_dragon = "Fuoco di drago", THEME_frost = "Gelo", THEME_slime = "Melma", THEME_royal = "Reale", THEME_neon = "Neon", THEME_storm = "Tempesta", THEME_night = "Notte stellata", THEME_candy = "Caramella", THEME_forest = "Foresta", THEME_shadow = "Ombra", THEME_engine = "Officina", THEME_arcade = "Arcade", THEME_rainbow = "Arcobaleno",
	THEME_lava = "Vulcano", THEME_ocean = "Oceano", THEME_sakura = "Ciliegio", THEME_halloween = "Halloween", THEME_honey = "Miele", THEME_galaxy = "Galassia", THEME_cyber = "Circuito", THEME_treasure = "Tesoro pirata", THEME_wolf = "Branco", THEME_castle = "Castello", THEME_arcane = "Arcano", THEME_unicorn = "Unicorno", THEME_party = "Festa", THEME_alien = "Invasione", THEME_desert = "Deserto", THEME_winter = "Inverno", THEME_panda = "Panda",

	SHAPE = "Forma", SHAPE_square = "Squadrata", SHAPE_round = "Arrotondata", SHAPE_cut = "Tagliata", SHAPE_scoop = "Incavata", SHAPE_point = "A punta",
	SIZE = "Dimensioni", ROUNDING = "Intensità della forma", WIDTH = "Larghezza", HEIGHT = "Altezza", TICKS = "Dividi in sezioni",

	PALETTES = "Tavolozze", OWN_COLORS = "I tuoi colori", FILL1 = "Esperienza, inizio", FILL2 = "Esperienza, fine", QUEST = "Missioni completate", RESTED = "Riposo", BG = "Sfondo", TEXTCOLOR = "Testo", OPACITY = "Opacità", CLASSCOLOR = "Usa il colore della mia classe",

	MATERIAL = "Materiale", FILL_flat = "Liscio", FILL_smooth = "Morbido", FILL_gloss = "Lucido", FILL_glass = "Vetro", FILL_satin = "Raso", FILL_metal = "Metallo", FILL_liquid = "Liquido", FILL_clouds = "Nebbia", FILL_stars = "Stelle", FILL_plasma = "Fulmini", FILL_crystal = "Cristallo", FILL_scales = "Scaglie di drago", FILL_stripes = "Strisce", FILL_carbon = "Carbonio", FILL_pixel = "Pixel",
	FILL_lava = "Lava", FILL_waves = "Onde", FILL_honey = "Favo", FILL_wood = "Legno", FILL_marble = "Marmo", FILL_bricks = "Mattoni", FILL_circuit = "Circuito", FILL_zigzag = "Zigzag", FILL_dots = "Punti", FILL_nebula = "Galassia",
	SHEEN = "Riflesso in alto", SPARK = "Luce sulla punta",

	BORDER = "Bordo", THICKNESS = "Spessore", COLOR = "Colore", SHADOW = "Ombra", STRENGTH = "Intensità", MOVE_Y = "Su o giù", GLOW = "Bagliore",

	SLOT_figL = "Sinistra", SLOT_figR = "Destra", SLOT_figRun = "Avanza con te", SLOT_fill = "Riempi la barra", DRAWN = "Figure disegnate", MODELS = "Figure 3D del gioco", NONE = "Nessuna", MYSELF = "Personaggio", MYPET = "Il mio famiglio",
	FIG_SIZE = "Dimensioni", FIG_X = "Sinistra o destra", FIG_Y = "Su o giù", FIG_FLIP = "Specchia", FIG_MOVE = "Movimento",
	OWN_MODEL = "La tua figura 3D", OWN_MODEL_1 = "1. Copia il link, incollalo nel browser e scegli una creatura. \"View in 3D\" mostra che aspetto ha.",
	OWN_MODEL_2 = "2. Incolla qui il link della creatura o scrivi il suo numero PNG. Nel gioco puoi anche selezionare una creatura come bersaglio. Se la figura resta vuota, questa versione del gioco non la contiene.",
	DATABASE = "https://www.wowhead.com/forever/it/npcs", COPY = "Copia link", COPY_NOW = "Ora premi Ctrl+C", USE = "Usa", USE_DISPLAY = "È un ID di visualizzazione", USE_DISPLAY_DESC = "Alcuni database mostrano ID di visualizzazione invece dei numeri PNG.", USE_TARGET = "Usa il mio bersaglio",
	MODEL_OK = "Fatto. Il caricamento della figura può richiedere un momento.", MODEL_BAD = "In questo testo non c'è un numero di creatura.", NO_TARGET = "Seleziona prima una creatura, non un giocatore.",
	OWN_HOW = "Aggiungi le tue immagini e GIF", OWN_1 = "1. Apri il convertitore: copia il link e incollalo in Chrome o Edge.", OWN_PATH = "Pagina non trovata? Allora WoW è in un'altra cartella. Incolla qui il percorso, per esempio D:\\Giochi\\World of Warcraft:", OWN_PATH_OK = "Il link qui sopra ora corrisponde alla tua cartella. Copialo di nuovo.", OWN_PATH_BAD = "Il percorso non è completo. Inizia con un'unità, per esempio D:\\", OWN_2 = "2. Trascina immagini, GIF o modelli 3D (GLB) sulla pagina e fai clic su \"Salva in WoW\".", OWN_3 = "3. Ricarica l'interfaccia. Le tue immagini compariranno qui sotto.", RELOAD = "Ricarica (/reload)",
	OWN_PICK = "Usa le tue immagini", OWN_EMPTY = "Ancora nessuna immagine. Anche le GIF dell'add-on GifStrike compaiono qui.", NONE_OWN = "Nessuna", OWN_SHARE = "I codici di condivisione non contengono le tue immagini. Gli amici vedono un materiale semplice.",
	FIT = "Adatta alla barra", FIT_tile = "Affiancata", FIT_cover = "Ritaglia", FIT_stretch = "Allunga", FIT_POS = "Parte dell'immagine",
	MOVE_none = "Nessuno", MOVE_bob = "Fluttua", MOVE_breathe = "Respira", MOVE_wiggle = "Oscilla", MOVE_spin = "Ruota", MOVE_jump = "Salta",
	MOVE_swing = "Dondola", MOVE_flip = "Capovolgi", MOVE_dance = "Balla", MOVE_circle = "Gira in tondo", MOVE_heartbeat = "Battito", MOVE_shake = "Trema",

	MOTION = "La barra", FLOW = "Materiale in movimento", SHINE = "Luce che passa", PULSE = "Bagliore pulsante", RAINBOW = "Arcobaleno", PARTICLES = "Particelle",
	ORBIT = "Luce lungo il bordo", TRAIL = "Scintille alla fine", FLICKER = "Bagliore tremolante", QUESTPULSE = "Missioni pulsanti",
	PARTICLE_none = "Nessuna", PARTICLE_bubble = "Bolle", PARTICLE_dot = "Braci", PARTICLE_spark4 = "Scintille", PARTICLE_star = "Stelle", PARTICLE_heart = "Cuori", PARTICLE_snow = "Neve", PARTICLE_leaf = "Foglie",
	PARTICLE_petal = "Petali", PARTICLE_flame = "Fiamme", PARTICLE_rain = "Pioggia", PARTICLE_note = "Note", PARTICLE_confetti = "Coriandoli", PARTICLE_bat = "Pipistrelli", PARTICLE_rune = "Rune", PARTICLE_smoke = "Fumo",
	AMOUNT = "Quantità", SPEED = "Velocità", EVENTS = "Quando guadagni esperienza", GAINTEXT = "Mostra la quantità sopra la barra", GAINFLASH = "Illumina", LEVELBURST = "Fuochi d'artificio al nuovo livello",

	WHAT = "Mostra o nascondi", NO_PLACE = "Tutti i nove posti sono occupati. Imposta prima uno di essi su \"Niente\".",
	INFO_level = "Livello", INFO_xp = "Esperienza", INFO_percent = "Percentuale", INFO_left = "Esperienza mancante", INFO_quest = "Missioni completate", INFO_rested = "Riposo", INFO_eta = "Tempo al prossimo livello", INFO_rate = "Esperienza all'ora", INFO_session = "Tempo in questa sessione", INFO_levelTime = "Tempo a questo livello", INFO_total = "Tempo di gioco totale", INFO_gained = "Guadagnata in questa sessione", INFO_gains = "Guadagni al livello",
	WHERE = "Che cosa mostrare e dove", POS_tl = "In alto a sinistra", POS_tc = "In alto al centro", POS_tr = "In alto a destra", POS_il = "Nella barra, a sinistra", POS_ic = "Nella barra, al centro", POS_ir = "Nella barra, a destra", POS_bl = "In basso a sinistra", POS_bc = "In basso al centro", POS_br = "In basso a destra",
	SHOW_none = "Niente", SHOW_level = "Livello", SHOW_xp = "Esperienza (mancante)", SHOW_xpShort = "Esperienza, breve", SHOW_percent = "Percentuale", SHOW_percentQuest = "Percentuale (con missioni completate)", SHOW_left = "Esperienza mancante", SHOW_session = "Tempo in questa sessione", SHOW_levelTime = "Tempo a questo livello", SHOW_total = "Tempo di gioco totale", SHOW_eta = "Tempo al prossimo livello", SHOW_rate = "Esperienza all'ora", SHOW_etaRate = "Tempo al prossimo livello e XP/ora", SHOW_quest = "Missioni completate", SHOW_rested = "Riposo", SHOW_questRested = "Missioni completate e riposo", SHOW_gains = "Guadagni come l'ultimo al livello", SHOW_gained = "Guadagnata in questa sessione",
	FONT = "Carattere", FONTSIZE = "Dimensione del carattere", OUTLINE = "Contorno", OUTLINE_none = "Nessuno", OUTLINE_shadow = "Ombra", OUTLINE_thin = "Sottile", OUTLINE_thick = "Spesso", TEXTHOVER = "Solo con il mouse sulla barra",
	FONT_default = "Predefinito",

	MYDESIGNS = "I miei design", MYDESIGNS_EMPTY = "Ancora niente di salvato.", DESIGN_NAME = "Nome", SAVE = "Salva", LOAD = "Carica", DELETE = "Elimina", TOO_MANY = "Puoi salvare fino a %d design.",
	CODE = "Condividi il tuo design", CODE_DESC = "Fai clic sul campo e copia il codice con Ctrl+C.", IMPORT = "Usa un codice", IMPORT_DESC = "Incolla un codice con Ctrl+V. Sostituisce l'aspetto attuale e si può annullare.", IMPORT_OK = "Design caricato.", IMPORT_BAD = "Questo non è un codice XP Atelier valido.",

	BAR = "Barra", LOCK = "Blocca la barra", LOCK_DESC = "Da bloccata la barra non si sposta e lascia passare i clic.", TOOLTIP = "Dettagli con il mouse sulla barra", HIDEGAME = "Nascondi la barra dell'esperienza standard di WoW", HIDEGAME_DESC = "Nasconde anche la barra della reputazione, perché nel gioco sono unite.", ATMAX = "Mostra al livello massimo", OWNCHAR = "Design proprio per questo personaggio", OWNCHAR_DESC = "Altrimenti tutti i personaggi condividono un design.",
	GUIDES = "Guide durante lo spostamento", GUIDES_DESC = "La barra si aggancia al centro, ai bordi e ad altre parti dell'interfaccia. Maiusc lo disattiva per un momento.",
	POSITION = "Posizione", POS_X = "Sinistra o destra", POS_Y = "Su o giù", CENTER = "Centra", RESET_POS = "Ripristina",
	TIMES = "Tempo e ritmo", RATE = "Misura gli XP all'ora su", RATE_0 = "tutta la sessione", RATE_15 = "gli ultimi 15 minuti", RATE_30 = "gli ultimi 30 minuti", RATE_60 = "l'ultima ora", RESET_RELOAD = "Nuova sessione dopo /reload", RESET_SESSION = "Inizia una nuova sessione", MINIMAP = "Pulsante della minimappa", RESET_ALL = "Ripristina il design",

	SLASH_HELP = "Comandi:", SLASH_OPEN = "apre lo studio", SLASH_LOCK = "blocca o sblocca la barra", SLASH_RESET = "inizia una nuova sessione", LOCKED = "La barra è bloccata.", UNLOCKED = "Ora la barra si può spostare.", SESSION_RESET = "È iniziata una nuova sessione.",
}
for k, v in pairs(L) do ns.L[k] = v end
