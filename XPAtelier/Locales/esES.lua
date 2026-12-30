if GetLocale() ~= "esES" and GetLocale() ~= "esMX" then return end
local _, ns = ...

local L = {
	TXT_LEVEL = "Nivel %d", TXT_LEFT = "Faltan %s de XP", TXT_SESSION = "Tiempo en esta sesión: %s", TXT_LEVELTIME = "Tiempo en este nivel: %s", TXT_TOTAL = "Tiempo jugado: %s",
	TXT_ETA = "Siguiente nivel en: %s", TXT_RATE = "%s XP/hora", TXT_ETARATE = "Siguiente nivel en: %s (%s XP/hora)", TXT_QUEST = "Completadas: %s", TXT_RESTED = "Descanso: %s",
	TXT_GAINS = "Faltan %s ganancias como la última", TXT_GAINED = "Ganado: %s XP", GAIN = "+%s XP",
	TIME_DHM = "%dd %dh %dm", TIME_HM = "%dh %dm", TIME_M = "%dm", TIME_LESS = "< 1m",
	DRAG = "Arrastra para mover", MIDDLE = "Centro", GUIDES_HINT = "Mayús: mover libremente",
	TIP_XP = "Experiencia", TIP_LEFT = "Para el siguiente nivel", TIP_QUEST = "Misiones completadas (%d)", TIP_QUESTALL = "Todas las misiones del registro", TIP_RESTED = "Descanso", TIP_RATE = "Por hora", TIP_GAINED = "Esta sesión", TIP_ETA = "Siguiente nivel en",
	TIP_CLICK = "Clic: abrir el estudio", TIP_RIGHT = "Clic derecho: bloquear o desbloquear la barra",

	PAGE_themes = "Temas", PAGE_shape = "Forma", PAGE_color = "Colores", PAGE_material = "Material", PAGE_frame = "Borde y brillo", PAGE_figure = "Figuras", PAGE_own = "Tus imágenes", PAGE_motion = "Animaciones", PAGE_text = "Textos", PAGE_share = "Guardar y compartir", PAGE_gear = "Ajustes", PAGE_news = "Novedades",
	UNDO = "Deshacer", TEST_XP = "Probar XP", TEST_LEVEL = "Probar subida", CANCEL = "Cancelar",
	HINT_themes = "Un tema cambia el aspecto. Tu tamaño y tus textos se quedan como están.",

	THEME_aurora = "Aurora", THEME_classic = "Clásico", THEME_minimal = "Mínimo", THEME_dragon = "Fuego de dragón", THEME_frost = "Escarcha", THEME_slime = "Moco", THEME_royal = "Real", THEME_neon = "Neón", THEME_storm = "Tormenta", THEME_night = "Noche estrellada", THEME_candy = "Caramelo", THEME_forest = "Bosque", THEME_shadow = "Sombra", THEME_engine = "Taller", THEME_arcade = "Arcade", THEME_rainbow = "Arcoíris",
	THEME_lava = "Volcán", THEME_ocean = "Océano", THEME_sakura = "Cerezo en flor", THEME_halloween = "Halloween", THEME_honey = "Miel", THEME_galaxy = "Galaxia", THEME_cyber = "Circuito", THEME_treasure = "Tesoro pirata", THEME_wolf = "Manada", THEME_castle = "Castillo", THEME_arcane = "Arcano", THEME_unicorn = "Unicornio", THEME_party = "Fiesta", THEME_alien = "Invasión", THEME_desert = "Desierto", THEME_winter = "Invierno", THEME_panda = "Panda",

	SHAPE = "Forma", SHAPE_square = "Cuadrada", SHAPE_round = "Redondeada", SHAPE_cut = "Cortada", SHAPE_scoop = "Cóncava", SHAPE_point = "En punta",
	SIZE = "Tamaño", ROUNDING = "Intensidad de la forma", WIDTH = "Anchura", HEIGHT = "Altura", TICKS = "Dividir en secciones",

	PALETTES = "Paletas", OWN_COLORS = "Tus colores", FILL1 = "Experiencia, inicio", FILL2 = "Experiencia, final", QUEST = "Misiones completadas", RESTED = "Descanso", BG = "Fondo", TEXTCOLOR = "Texto", OPACITY = "Opacidad", CLASSCOLOR = "Usar el color de mi clase",

	MATERIAL = "Material", FILL_flat = "Liso", FILL_smooth = "Suave", FILL_gloss = "Brillante", FILL_glass = "Cristal liso", FILL_satin = "Satén", FILL_metal = "Metal", FILL_liquid = "Líquido", FILL_clouds = "Niebla", FILL_stars = "Estrellas", FILL_plasma = "Rayos", FILL_crystal = "Cristal tallado", FILL_scales = "Escamas de dragón", FILL_stripes = "Rayas", FILL_carbon = "Carbono", FILL_pixel = "Píxeles",
	FILL_lava = "Lava", FILL_waves = "Olas", FILL_honey = "Panal", FILL_wood = "Madera", FILL_marble = "Mármol", FILL_bricks = "Ladrillos", FILL_circuit = "Circuito", FILL_zigzag = "Zigzag", FILL_dots = "Puntos", FILL_nebula = "Galaxia",
	SHEEN = "Brillo superior", SPARK = "Luz en la punta",

	BORDER = "Borde", THICKNESS = "Grosor", COLOR = "Color", SHADOW = "Sombra", STRENGTH = "Intensidad", MOVE_Y = "Arriba o abajo", GLOW = "Brillo",

	SLOT_figL = "Izquierda", SLOT_figR = "Derecha", SLOT_figRun = "Avanza contigo", SLOT_fill = "Rellenar la barra", DRAWN = "Figuras dibujadas", MODELS = "Figuras 3D del juego", NONE = "Ninguna", MYSELF = "Mi personaje", MYPET = "Mi mascota",
	FIG_SIZE = "Tamaño", FIG_X = "Izquierda o derecha", FIG_Y = "Arriba o abajo", FIG_FLIP = "Reflejar", FIG_MOVE = "Movimiento",
	OWN_MODEL = "Tu propia figura 3D", OWN_MODEL_1 = "1. Copia el enlace, pégalo en el navegador y elige una criatura. «View in 3D» muestra cómo es.",
	OWN_MODEL_2 = "2. Pega aquí el enlace de la criatura o escribe su número de PNJ. En el juego también puedes seleccionar una criatura como objetivo. Si la figura queda vacía, esta versión del juego no la tiene.",
	DATABASE = "https://www.wowhead.com/forever/es/npcs", COPY = "Copiar enlace", COPY_NOW = "Ahora pulsa Ctrl+C", USE = "Usar", USE_DISPLAY = "Es un ID de visualización", USE_DISPLAY_DESC = "Algunas bases de datos muestran ID de visualización en lugar de números de PNJ.", USE_TARGET = "Usar mi objetivo",
	MODEL_OK = "Listo. La figura puede tardar un momento en cargarse.", MODEL_BAD = "En este texto no hay ningún número de criatura.", NO_TARGET = "Selecciona primero una criatura, no un jugador.",
	OWN_HOW = "Añadir tus imágenes y GIF", OWN_1 = "1. Abre el conversor: copia el enlace y pégalo en Chrome o Edge.", OWN_PATH = "¿No se encuentra la página? Entonces WoW está en otra carpeta. Pega aquí su ruta, por ejemplo D:\\Juegos\\World of Warcraft:", OWN_PATH_OK = "El enlace de arriba ya corresponde a tu carpeta. Cópialo otra vez.", OWN_PATH_BAD = "La ruta no está completa. Empieza con una unidad, por ejemplo D:\\", OWN_2 = "2. Suelta imágenes, GIF o modelos 3D (GLB) en la página y haz clic en «Guardar en WoW».", OWN_3 = "3. Vuelve a cargar la interfaz. Tus imágenes aparecerán aquí abajo.", RELOAD = "Recargar (/reload)",
	OWN_PICK = "Usar tus imágenes", OWN_EMPTY = "Aún no hay imágenes. Los GIF del add-on GifStrike también aparecen aquí.", NONE_OWN = "Ninguna", OWN_SHARE = "Los códigos para compartir no contienen tus imágenes. Tus amigos verán un material sencillo.",
	FIT = "Ajustar a la barra", FIT_tile = "Una junto a otra", FIT_cover = "Recortar", FIT_stretch = "Estirar", FIT_POS = "Parte de la imagen",
	MOVE_none = "Ninguno", MOVE_bob = "Flotar", MOVE_breathe = "Respirar", MOVE_wiggle = "Balancear", MOVE_spin = "Girar", MOVE_jump = "Saltar",
	MOVE_swing = "Columpiar", MOVE_flip = "Voltear", MOVE_dance = "Bailar", MOVE_circle = "Dar vueltas", MOVE_heartbeat = "Latido", MOVE_shake = "Temblar",

	MOTION = "La barra", FLOW = "Material en movimiento", SHINE = "Luz que pasa", PULSE = "Brillo pulsante", RAINBOW = "Arcoíris", PARTICLES = "Partículas",
	ORBIT = "Luz por el borde", TRAIL = "Chispas al final", FLICKER = "Brillo vacilante", QUESTPULSE = "Misiones pulsantes",
	PARTICLE_none = "Ninguna", PARTICLE_bubble = "Burbujas", PARTICLE_dot = "Ascuas", PARTICLE_spark4 = "Destellos", PARTICLE_star = "Estrellas", PARTICLE_heart = "Corazones", PARTICLE_snow = "Nieve", PARTICLE_leaf = "Hojas",
	PARTICLE_petal = "Pétalos", PARTICLE_flame = "Llamas", PARTICLE_rain = "Lluvia", PARTICLE_note = "Notas", PARTICLE_confetti = "Confeti", PARTICLE_bat = "Murciélagos", PARTICLE_rune = "Runas", PARTICLE_smoke = "Humo",
	AMOUNT = "Cantidad", SPEED = "Velocidad", EVENTS = "Cuando ganas experiencia", GAINTEXT = "Mostrar la cantidad sobre la barra", GAINFLASH = "Iluminarse", LEVELBURST = "Fuegos artificiales al subir de nivel",

	WHAT = "Mostrar u ocultar", NO_PLACE = "Los nueve lugares están ocupados. Pon primero uno de ellos en «Nada».",
	INFO_level = "Nivel", INFO_xp = "Experiencia", INFO_percent = "Porcentaje", INFO_left = "Experiencia restante", INFO_quest = "Misiones completadas", INFO_rested = "Descanso", INFO_eta = "Tiempo hasta el nivel", INFO_rate = "Experiencia por hora", INFO_session = "Tiempo en esta sesión", INFO_levelTime = "Tiempo en este nivel", INFO_total = "Tiempo total jugado", INFO_gained = "Ganado en esta sesión", INFO_gains = "Ganancias hasta el nivel",
	WHERE = "Qué se muestra y dónde", POS_tl = "Arriba a la izquierda", POS_tc = "Arriba en el centro", POS_tr = "Arriba a la derecha", POS_il = "En la barra, izquierda", POS_ic = "En la barra, centro", POS_ir = "En la barra, derecha", POS_bl = "Abajo a la izquierda", POS_bc = "Abajo en el centro", POS_br = "Abajo a la derecha",
	SHOW_none = "Nada", SHOW_level = "Nivel", SHOW_xp = "Experiencia (restante)", SHOW_xpShort = "Experiencia, abreviada", SHOW_percent = "Porcentaje", SHOW_percentQuest = "Porcentaje (con misiones completadas)", SHOW_left = "Experiencia restante", SHOW_session = "Tiempo en esta sesión", SHOW_levelTime = "Tiempo en este nivel", SHOW_total = "Tiempo total jugado", SHOW_eta = "Tiempo hasta el nivel", SHOW_rate = "Experiencia por hora", SHOW_etaRate = "Tiempo hasta el nivel y XP/hora", SHOW_quest = "Misiones completadas", SHOW_rested = "Descanso", SHOW_questRested = "Misiones completadas y descanso", SHOW_gains = "Ganancias como la última hasta el nivel", SHOW_gained = "Ganado en esta sesión",
	FONT = "Fuente", FONTSIZE = "Tamaño de fuente", OUTLINE = "Contorno", OUTLINE_none = "Ninguno", OUTLINE_shadow = "Sombra", OUTLINE_thin = "Fino", OUTLINE_thick = "Grueso", TEXTHOVER = "Solo con el ratón sobre la barra",
	FONT_default = "Predeterminada",

	MYDESIGNS = "Mis diseños", MYDESIGNS_EMPTY = "Aún no hay nada guardado.", DESIGN_NAME = "Nombre", SAVE = "Guardar", LOAD = "Cargar", DELETE = "Eliminar", TOO_MANY = "Puedes guardar hasta %d diseños.",
	CODE = "Compartir tu diseño", CODE_DESC = "Haz clic en el campo y copia el código con Ctrl+C.", IMPORT = "Usar un código", IMPORT_DESC = "Pega un código con Ctrl+V. Sustituye tu aspecto actual y se puede deshacer.", IMPORT_OK = "Diseño cargado.", IMPORT_BAD = "Este no es un código válido de XP Atelier.",

	BAR = "Barra", LOCK = "Bloquear la barra", LOCK_DESC = "Bloqueada, la barra no se puede mover y deja pasar los clics.", TOOLTIP = "Detalles con el ratón sobre la barra", HIDEGAME = "Ocultar la barra de experiencia estándar de WoW", HIDEGAME_DESC = "También oculta la barra de reputación, porque en el juego van juntas.", ATMAX = "Mostrar en el nivel máximo", OWNCHAR = "Diseño propio para este personaje", OWNCHAR_DESC = "Si no, todos los personajes comparten un diseño.",
	GUIDES = "Guías al mover", GUIDES_DESC = "La barra se ajusta al centro, a los bordes y a otras partes de la interfaz. Mayús lo desactiva un momento.",
	POSITION = "Posición", POS_X = "Izquierda o derecha", POS_Y = "Arriba o abajo", CENTER = "Centrar", RESET_POS = "Restablecer",
	TIMES = "Tiempo y ritmo", RATE = "Medir la XP por hora en", RATE_0 = "toda la sesión", RATE_15 = "los últimos 15 minutos", RATE_30 = "los últimos 30 minutos", RATE_60 = "la última hora", RESET_RELOAD = "Nueva sesión después de /reload", RESET_SESSION = "Empezar una nueva sesión", MINIMAP = "Botón del minimapa", RESET_ALL = "Restablecer el diseño",

	SLASH_HELP = "Comandos:", SLASH_OPEN = "abre el estudio", SLASH_LOCK = "bloquea o desbloquea la barra", SLASH_RESET = "empieza una nueva sesión", LOCKED = "La barra está bloqueada.", UNLOCKED = "Ahora puedes mover la barra.", SESSION_RESET = "Ha empezado una nueva sesión.",
}
for k, v in pairs(L) do ns.L[k] = v end
