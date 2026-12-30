if GetLocale() ~= "frFR" then return end
local _, ns = ...

local L = {
	TXT_LEVEL = "Niveau %d", TXT_LEFT = "%s XP restants", TXT_SESSION = "Temps de cette session : %s", TXT_LEVELTIME = "Temps à ce niveau : %s", TXT_TOTAL = "Temps de jeu : %s",
	TXT_ETA = "Niveau suivant dans : %s", TXT_RATE = "%s XP/heure", TXT_ETARATE = "Niveau suivant dans : %s (%s XP/heure)", TXT_QUEST = "Terminées : %s", TXT_RESTED = "Repos : %s",
	TXT_GAINS = "Encore %s gains comme le dernier", TXT_GAINED = "Gagné : %s XP", GAIN = "+%s XP",
	TIME_DHM = "%dj %dh %dm", TIME_HM = "%dh %dm", TIME_M = "%dm", TIME_LESS = "< 1m",
	DRAG = "Faites glisser pour déplacer", MIDDLE = "Centre", GUIDES_HINT = "Maj : déplacement libre",
	TIP_XP = "Expérience", TIP_LEFT = "Jusqu'au niveau suivant", TIP_QUEST = "Quêtes terminées (%d)", TIP_QUESTALL = "Toutes les quêtes du journal", TIP_RESTED = "Repos", TIP_RATE = "Par heure", TIP_GAINED = "Cette session", TIP_ETA = "Niveau suivant dans",
	TIP_CLICK = "Clic : ouvrir le studio", TIP_RIGHT = "Clic droit : verrouiller ou déverrouiller la barre",

	PAGE_themes = "Thèmes", PAGE_shape = "Forme", PAGE_color = "Couleurs", PAGE_material = "Matière", PAGE_frame = "Bordure et lueur", PAGE_figure = "Figurines", PAGE_own = "Vos images", PAGE_motion = "Animations", PAGE_text = "Textes", PAGE_share = "Enregistrer et partager", PAGE_gear = "Réglages", PAGE_news = "Nouveautés",
	UNDO = "Annuler l'action", TEST_XP = "Tester l'XP", TEST_LEVEL = "Tester le niveau", CANCEL = "Annuler",
	HINT_themes = "Un thème change l'apparence. Votre taille et vos textes restent tels quels.",

	THEME_aurora = "Aurore", THEME_classic = "Classique", THEME_minimal = "Minimal", THEME_dragon = "Feu de dragon", THEME_frost = "Givre", THEME_slime = "Gelée", THEME_royal = "Royal", THEME_neon = "Néon", THEME_storm = "Orage", THEME_night = "Nuit étoilée", THEME_candy = "Bonbon", THEME_forest = "Forêt", THEME_shadow = "Ombre", THEME_engine = "Atelier", THEME_arcade = "Arcade", THEME_rainbow = "Arc-en-ciel",
	THEME_lava = "Volcan", THEME_ocean = "Océan", THEME_sakura = "Cerisier", THEME_halloween = "Halloween", THEME_honey = "Miel", THEME_galaxy = "Galaxie", THEME_cyber = "Circuit", THEME_treasure = "Trésor pirate", THEME_wolf = "Meute", THEME_castle = "Château", THEME_arcane = "Arcanes", THEME_unicorn = "Licorne", THEME_party = "Fête", THEME_alien = "Invasion", THEME_desert = "Désert", THEME_winter = "Fête d'hiver", THEME_panda = "Panda",

	SHAPE = "Forme", SHAPE_square = "Carrée", SHAPE_round = "Arrondie", SHAPE_cut = "Biseautée", SHAPE_scoop = "Creusée", SHAPE_point = "Pointue",
	SIZE = "Taille", ROUNDING = "Intensité de la forme", WIDTH = "Largeur", HEIGHT = "Hauteur", TICKS = "Diviser en sections",

	PALETTES = "Palettes", OWN_COLORS = "Vos couleurs", FILL1 = "Expérience, début", FILL2 = "Expérience, fin", QUEST = "Quêtes terminées", RESTED = "Repos", BG = "Arrière-plan", TEXTCOLOR = "Texte", OPACITY = "Opacité", CLASSCOLOR = "Utiliser la couleur de ma classe",

	MATERIAL = "Matière", FILL_flat = "Uni", FILL_smooth = "Doux", FILL_gloss = "Brillant", FILL_glass = "Verre", FILL_satin = "Satin", FILL_metal = "Métal", FILL_liquid = "Liquide", FILL_clouds = "Brume", FILL_stars = "Étoiles", FILL_plasma = "Éclairs", FILL_crystal = "Cristal", FILL_scales = "Écailles de dragon", FILL_stripes = "Rayures", FILL_carbon = "Carbone", FILL_pixel = "Pixels",
	FILL_lava = "Lave", FILL_waves = "Vagues", FILL_honey = "Alvéoles", FILL_wood = "Bois", FILL_marble = "Marbre", FILL_bricks = "Briques", FILL_circuit = "Circuit", FILL_zigzag = "Zigzag", FILL_dots = "Points", FILL_nebula = "Galaxie",
	SHEEN = "Reflet en haut", SPARK = "Lumière à la pointe",

	BORDER = "Bordure", THICKNESS = "Épaisseur", COLOR = "Couleur", SHADOW = "Ombre", STRENGTH = "Intensité", MOVE_Y = "Haut ou bas", GLOW = "Lueur",

	SLOT_figL = "Gauche", SLOT_figR = "Droite", SLOT_figRun = "Suit la barre", SLOT_fill = "Remplir la barre", DRAWN = "Figurines dessinées", MODELS = "Figurines 3D du jeu", NONE = "Aucune", MYSELF = "Mon personnage", MYPET = "Mon familier",
	FIG_SIZE = "Taille", FIG_X = "Gauche ou droite", FIG_Y = "Haut ou bas", FIG_FLIP = "Miroir", FIG_MOVE = "Mouvement",
	OWN_MODEL = "Votre propre figurine 3D", OWN_MODEL_1 = "1. Copiez le lien, collez-le dans votre navigateur et choisissez une créature. « View in 3D » montre à quoi elle ressemble.",
	OWN_MODEL_2 = "2. Collez ici le lien de la créature ou tapez son numéro de PNJ. En jeu, vous pouvez aussi simplement cibler une créature. Si la figurine reste vide, cette version du jeu ne la contient pas.",
	DATABASE = "https://www.wowhead.com/forever/fr/npcs", COPY = "Copier le lien", COPY_NOW = "Appuyez sur Ctrl+C", USE = "Utiliser", USE_DISPLAY = "C'est un ID d'affichage", USE_DISPLAY_DESC = "Certaines bases de données montrent des ID d'affichage au lieu des numéros de PNJ.", USE_TARGET = "Utiliser ma cible",
	MODEL_OK = "C'est fait. Le chargement de la figurine peut prendre un instant.", MODEL_BAD = "Ce texte ne contient pas de numéro de créature.", NO_TARGET = "Ciblez d'abord une créature, pas un joueur.",
	OWN_HOW = "Ajouter vos images et GIF", OWN_1 = "1. Ouvrez le convertisseur : copiez le lien et collez-le dans Chrome ou Edge.", OWN_PATH = "Page introuvable ? WoW est alors dans un autre dossier. Collez son chemin ici, par exemple D:\\Jeux\\World of Warcraft :", OWN_PATH_OK = "Le lien ci-dessus correspond maintenant à votre dossier. Copiez-le à nouveau.", OWN_PATH_BAD = "Ce chemin n'est pas complet. Il commence par un lecteur, par exemple D:\\", OWN_2 = "2. Déposez images, GIF ou modèles 3D (GLB) sur la page et cliquez sur « Enregistrer dans WoW ».", OWN_3 = "3. Rechargez l'interface. Vos images apparaissent ensuite ci-dessous.", RELOAD = "Recharger (/reload)",
	OWN_PICK = "Utiliser vos images", OWN_EMPTY = "Pas encore d'images. Les GIF de l'add-on GifStrike apparaissent aussi ici.", NONE_OWN = "Aucune", OWN_SHARE = "Les codes de partage ne contiennent pas vos images. Vos amis voient une matière simple à la place.",
	FIT = "Adapter à la barre", FIT_tile = "Côte à côte", FIT_cover = "Recadrer", FIT_stretch = "Étirer", FIT_POS = "Partie de l'image",
	MOVE_none = "Aucun", MOVE_bob = "Flotter", MOVE_breathe = "Respirer", MOVE_wiggle = "Balancer", MOVE_spin = "Tourner", MOVE_jump = "Sauter",
	MOVE_swing = "Pendule", MOVE_flip = "Retourner", MOVE_dance = "Danser", MOVE_circle = "Tourner en rond", MOVE_heartbeat = "Battement", MOVE_shake = "Trembler",

	MOTION = "La barre", FLOW = "Matière en mouvement", SHINE = "Lumière qui passe", PULSE = "Lueur pulsée", RAINBOW = "Arc-en-ciel", PARTICLES = "Particules",
	ORBIT = "Lumière sur le bord", TRAIL = "Étincelles au bout", FLICKER = "Lueur vacillante", QUESTPULSE = "Quêtes pulsées",
	PARTICLE_none = "Aucune", PARTICLE_bubble = "Bulles", PARTICLE_dot = "Braises", PARTICLE_spark4 = "Étincelles", PARTICLE_star = "Étoiles", PARTICLE_heart = "Cœurs", PARTICLE_snow = "Neige", PARTICLE_leaf = "Feuilles",
	PARTICLE_petal = "Pétales", PARTICLE_flame = "Flammes", PARTICLE_rain = "Pluie", PARTICLE_note = "Notes", PARTICLE_confetti = "Confettis", PARTICLE_bat = "Chauves-souris", PARTICLE_rune = "Runes", PARTICLE_smoke = "Fumée",
	AMOUNT = "Quantité", SPEED = "Vitesse", EVENTS = "Quand vous gagnez de l'expérience", GAINTEXT = "Afficher le montant au-dessus de la barre", GAINFLASH = "Éclat lumineux", LEVELBURST = "Feu d'artifice au changement de niveau",

	WHAT = "Afficher ou masquer", NO_PLACE = "Les neuf emplacements sont pris. Réglez d'abord l'un d'eux sur « Rien ».",
	INFO_level = "Niveau", INFO_xp = "Expérience", INFO_percent = "Pourcentage", INFO_left = "Expérience restante", INFO_quest = "Quêtes terminées", INFO_rested = "Repos", INFO_eta = "Temps avant le niveau", INFO_rate = "Expérience par heure", INFO_session = "Temps de cette session", INFO_levelTime = "Temps à ce niveau", INFO_total = "Temps de jeu total", INFO_gained = "Gagné cette session", INFO_gains = "Gains avant le niveau",
	WHERE = "Emplacement des textes", POS_tl = "En haut à gauche", POS_tc = "En haut au centre", POS_tr = "En haut à droite", POS_il = "Dans la barre, à gauche", POS_ic = "Dans la barre, au centre", POS_ir = "Dans la barre, à droite", POS_bl = "En bas à gauche", POS_bc = "En bas au centre", POS_br = "En bas à droite",
	SHOW_none = "Rien", SHOW_level = "Niveau", SHOW_xp = "Expérience (restante)", SHOW_xpShort = "Expérience, abrégée", SHOW_percent = "Pourcentage", SHOW_percentQuest = "Pourcentage (avec quêtes terminées)", SHOW_left = "Expérience restante", SHOW_session = "Temps de cette session", SHOW_levelTime = "Temps à ce niveau", SHOW_total = "Temps de jeu total", SHOW_eta = "Temps avant le niveau", SHOW_rate = "Expérience par heure", SHOW_etaRate = "Temps avant le niveau et XP/heure", SHOW_quest = "Quêtes terminées", SHOW_rested = "Repos", SHOW_questRested = "Quêtes terminées et repos", SHOW_gains = "Gains comme le dernier avant le niveau", SHOW_gained = "Gagné cette session",
	FONT = "Police", FONTSIZE = "Taille de police", OUTLINE = "Contour", OUTLINE_none = "Aucun", OUTLINE_shadow = "Ombre", OUTLINE_thin = "Fin", OUTLINE_thick = "Épais", TEXTHOVER = "Seulement quand la souris est sur la barre",
	FONT_default = "Par défaut",

	MYDESIGNS = "Mes designs", MYDESIGNS_EMPTY = "Rien d'enregistré pour l'instant.", DESIGN_NAME = "Nom", SAVE = "Enregistrer", LOAD = "Charger", DELETE = "Supprimer", TOO_MANY = "Vous pouvez enregistrer jusqu'à %d designs.",
	CODE = "Partager votre design", CODE_DESC = "Cliquez dans le champ et copiez le code avec Ctrl+C.", IMPORT = "Utiliser un code", IMPORT_DESC = "Collez un code avec Ctrl+V. Il remplace votre apparence actuelle, vous pouvez annuler.", IMPORT_OK = "Design chargé.", IMPORT_BAD = "Ce n'est pas un code XP Atelier valide.",

	BAR = "Barre", LOCK = "Verrouiller la barre", LOCK_DESC = "Verrouillée, la barre ne peut pas être déplacée et laisse passer les clics.", TOOLTIP = "Détails quand la souris est sur la barre", HIDEGAME = "Masquer la barre d'expérience standard de WoW", HIDEGAME_DESC = "Cela masque aussi la barre de réputation, car les deux vont ensemble dans le jeu.", ATMAX = "Afficher au niveau maximum", OWNCHAR = "Design propre à ce personnage", OWNCHAR_DESC = "Sinon, tous les personnages partagent un design.",
	GUIDES = "Repères pendant le déplacement", GUIDES_DESC = "La barre s'aligne sur le centre, les bords de l'écran et d'autres éléments de l'interface. Maj désactive cela un instant.",
	POSITION = "Position", POS_X = "Gauche ou droite", POS_Y = "Haut ou bas", CENTER = "Centrer", RESET_POS = "Réinitialiser",
	TIMES = "Temps et vitesse", RATE = "Mesurer l'XP par heure sur", RATE_0 = "toute la session", RATE_15 = "les 15 dernières minutes", RATE_30 = "les 30 dernières minutes", RATE_60 = "la dernière heure", RESET_RELOAD = "Nouvelle session après /reload", RESET_SESSION = "Commencer une nouvelle session", MINIMAP = "Bouton de la minicarte", RESET_ALL = "Réinitialiser le design",

	SLASH_HELP = "Commandes :", SLASH_OPEN = "ouvre le studio", SLASH_LOCK = "verrouille ou déverrouille la barre", SLASH_RESET = "commence une nouvelle session", LOCKED = "La barre est verrouillée.", UNLOCKED = "La barre peut maintenant être déplacée.", SESSION_RESET = "Une nouvelle session a commencé.",
}
for k, v in pairs(L) do ns.L[k] = v end
