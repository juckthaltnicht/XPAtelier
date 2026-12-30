if GetLocale() ~= "ptBR" and GetLocale() ~= "ptPT" then return end
local _, ns = ...

local L = {
	TXT_LEVEL = "Nível %d", TXT_LEFT = "Faltam %s XP", TXT_SESSION = "Tempo nesta sessão: %s", TXT_LEVELTIME = "Tempo neste nível: %s", TXT_TOTAL = "Tempo jogado: %s",
	TXT_ETA = "Próximo nível em: %s", TXT_RATE = "%s XP/hora", TXT_ETARATE = "Próximo nível em: %s (%s XP/hora)", TXT_QUEST = "Concluídas: %s", TXT_RESTED = "Descanso: %s",
	TXT_GAINS = "Faltam %s ganhos como o último", TXT_GAINED = "Ganho: %s XP", GAIN = "+%s XP",
	TIME_DHM = "%dd %dh %dm", TIME_HM = "%dh %dm", TIME_M = "%dm", TIME_LESS = "< 1m",
	DRAG = "Arraste para mover", MIDDLE = "Centro", GUIDES_HINT = "Shift: mover livremente",
	TIP_XP = "Experiência", TIP_LEFT = "Até o próximo nível", TIP_QUEST = "Missões concluídas (%d)", TIP_QUESTALL = "Todas as missões do registro", TIP_RESTED = "Descanso", TIP_RATE = "Por hora", TIP_GAINED = "Nesta sessão", TIP_ETA = "Próximo nível em",
	TIP_CLICK = "Clique: abrir o estúdio", TIP_RIGHT = "Clique direito: travar ou destravar a barra",

	PAGE_themes = "Temas", PAGE_shape = "Forma", PAGE_color = "Cores", PAGE_material = "Material", PAGE_frame = "Borda e brilho", PAGE_figure = "Figuras", PAGE_own = "Suas imagens", PAGE_motion = "Animações", PAGE_text = "Textos", PAGE_share = "Salvar e compartilhar", PAGE_gear = "Configurações", PAGE_news = "Novidades",
	UNDO = "Desfazer", TEST_XP = "Testar XP", TEST_LEVEL = "Testar nível", CANCEL = "Cancelar",
	HINT_themes = "Um tema muda a aparência. Seu tamanho e seus textos ficam como estão.",

	THEME_aurora = "Aurora", THEME_classic = "Clássico", THEME_minimal = "Mínimo", THEME_dragon = "Fogo de dragão", THEME_frost = "Gelo", THEME_slime = "Gosma", THEME_royal = "Real", THEME_neon = "Neon", THEME_storm = "Tempestade", THEME_night = "Noite estrelada", THEME_candy = "Doce", THEME_forest = "Floresta", THEME_shadow = "Sombra", THEME_engine = "Oficina", THEME_arcade = "Arcade", THEME_rainbow = "Arco-íris",
	THEME_lava = "Vulcão", THEME_ocean = "Oceano", THEME_sakura = "Cerejeira", THEME_halloween = "Halloween", THEME_honey = "Mel", THEME_galaxy = "Galáxia", THEME_cyber = "Circuito", THEME_treasure = "Tesouro pirata", THEME_wolf = "Alcateia", THEME_castle = "Castelo", THEME_arcane = "Arcano", THEME_unicorn = "Unicórnio", THEME_party = "Festa", THEME_alien = "Invasão", THEME_desert = "Deserto", THEME_winter = "Inverno", THEME_panda = "Panda",

	SHAPE = "Forma", SHAPE_square = "Quadrada", SHAPE_round = "Arredondada", SHAPE_cut = "Cortada", SHAPE_scoop = "Côncava", SHAPE_point = "Pontuda",
	SIZE = "Tamanho", ROUNDING = "Intensidade da forma", WIDTH = "Largura", HEIGHT = "Altura", TICKS = "Dividir em seções",

	PALETTES = "Paletas", OWN_COLORS = "Suas cores", FILL1 = "Experiência, início", FILL2 = "Experiência, fim", QUEST = "Missões concluídas", RESTED = "Descanso", BG = "Fundo", TEXTCOLOR = "Texto", OPACITY = "Opacidade", CLASSCOLOR = "Usar a cor da minha classe",

	MATERIAL = "Material", FILL_flat = "Liso", FILL_smooth = "Suave", FILL_gloss = "Brilhante", FILL_glass = "Vidro", FILL_satin = "Cetim", FILL_metal = "Metal", FILL_liquid = "Líquido", FILL_clouds = "Névoa", FILL_stars = "Estrelas", FILL_plasma = "Raios", FILL_crystal = "Cristal", FILL_scales = "Escamas de dragão", FILL_stripes = "Listras", FILL_carbon = "Carbono", FILL_pixel = "Pixels",
	FILL_lava = "Lava", FILL_waves = "Ondas", FILL_honey = "Favo de mel", FILL_wood = "Madeira", FILL_marble = "Mármore", FILL_bricks = "Tijolos", FILL_circuit = "Circuito", FILL_zigzag = "Zigue-zague", FILL_dots = "Pontos", FILL_nebula = "Galáxia",
	SHEEN = "Brilho no topo", SPARK = "Luz na ponta",

	BORDER = "Borda", THICKNESS = "Espessura", COLOR = "Cor", SHADOW = "Sombra", STRENGTH = "Intensidade", MOVE_Y = "Para cima ou para baixo", GLOW = "Brilho",

	SLOT_figL = "Esquerda", SLOT_figR = "Direita", SLOT_figRun = "Avança junto", SLOT_fill = "Preencher a barra", DRAWN = "Figuras desenhadas", MODELS = "Figuras 3D do jogo", NONE = "Nenhuma", MYSELF = "Personagem", MYPET = "Meu ajudante",
	FIG_SIZE = "Tamanho", FIG_X = "Esquerda ou direita", FIG_Y = "Para cima ou para baixo", FIG_FLIP = "Espelhar", FIG_MOVE = "Movimento",
	OWN_MODEL = "Sua própria figura 3D", OWN_MODEL_1 = "1. Copie o link, cole no navegador e escolha uma criatura. \"View in 3D\" mostra como ela é.",
	OWN_MODEL_2 = "2. Cole aqui o link da criatura ou digite o número de PNJ. No jogo, você também pode simplesmente selecionar uma criatura como alvo. Se a figura ficar vazia, esta versão do jogo não tem essa criatura.",
	DATABASE = "https://www.wowhead.com/forever/pt/npcs", COPY = "Copiar link", COPY_NOW = "Agora pressione Ctrl+C", USE = "Usar", USE_DISPLAY = "É um ID de exibição", USE_DISPLAY_DESC = "Alguns bancos de dados mostram IDs de exibição em vez de números de PNJ.", USE_TARGET = "Usar meu alvo",
	MODEL_OK = "Pronto. A figura pode levar um momento para carregar.", MODEL_BAD = "Não há número de criatura neste texto.", NO_TARGET = "Selecione primeiro uma criatura, não um jogador.",
	OWN_HOW = "Adicionar suas imagens e GIFs", OWN_1 = "1. Abra o conversor: copie o link e cole no Chrome ou Edge.", OWN_PATH = "Página não encontrada? Então o WoW está em outra pasta. Cole o caminho aqui, por exemplo D:\\Jogos\\World of Warcraft:", OWN_PATH_OK = "O link acima agora corresponde à sua pasta. Copie-o de novo.", OWN_PATH_BAD = "O caminho não está completo. Ele começa com uma unidade, por exemplo D:\\", OWN_2 = "2. Solte imagens, GIFs ou modelos 3D (GLB) na página e clique em \"Salvar no WoW\".", OWN_3 = "3. Recarregue a interface. Suas imagens aparecem aqui embaixo.", RELOAD = "Recarregar (/reload)",
	OWN_PICK = "Usar suas imagens", OWN_EMPTY = "Ainda não há imagens. GIFs do add-on GifStrike também aparecem aqui.", NONE_OWN = "Nenhuma", OWN_SHARE = "Os códigos de compartilhamento não contêm suas imagens. Seus amigos veem um material simples.",
	FIT = "Ajustar à barra", FIT_tile = "Lado a lado", FIT_cover = "Recortar", FIT_stretch = "Esticar", FIT_POS = "Parte da imagem",
	MOVE_none = "Nenhum", MOVE_bob = "Flutuar", MOVE_breathe = "Respirar", MOVE_wiggle = "Balançar", MOVE_spin = "Girar", MOVE_jump = "Pular",
	MOVE_swing = "Pendular", MOVE_flip = "Virar", MOVE_dance = "Dançar", MOVE_circle = "Circular", MOVE_heartbeat = "Batimento", MOVE_shake = "Tremer",

	MOTION = "A barra", FLOW = "Material em movimento", SHINE = "Luz passando", PULSE = "Brilho pulsante", RAINBOW = "Arco-íris", PARTICLES = "Partículas",
	ORBIT = "Luz pela borda", TRAIL = "Faíscas no fim", FLICKER = "Brilho tremulante", QUESTPULSE = "Missões pulsantes",
	PARTICLE_none = "Nenhuma", PARTICLE_bubble = "Bolhas", PARTICLE_dot = "Brasas", PARTICLE_spark4 = "Faíscas", PARTICLE_star = "Estrelas", PARTICLE_heart = "Corações", PARTICLE_snow = "Neve", PARTICLE_leaf = "Folhas",
	PARTICLE_petal = "Pétalas", PARTICLE_flame = "Chamas", PARTICLE_rain = "Chuva", PARTICLE_note = "Notas", PARTICLE_confetti = "Confete", PARTICLE_bat = "Morcegos", PARTICLE_rune = "Runas", PARTICLE_smoke = "Fumaça",
	AMOUNT = "Quantidade", SPEED = "Velocidade", EVENTS = "Quando você ganha experiência", GAINTEXT = "Mostrar a quantidade acima da barra", GAINFLASH = "Iluminar", LEVELBURST = "Fogos de artifício ao subir de nível",

	WHAT = "Mostrar ou ocultar", NO_PLACE = "Os nove lugares estão ocupados. Primeiro mude um deles para \"Nada\".",
	INFO_level = "Nível", INFO_xp = "Experiência", INFO_percent = "Porcentagem", INFO_left = "Experiência restante", INFO_quest = "Missões concluídas", INFO_rested = "Descanso", INFO_eta = "Tempo até o nível", INFO_rate = "Experiência por hora", INFO_session = "Tempo nesta sessão", INFO_levelTime = "Tempo neste nível", INFO_total = "Tempo total jogado", INFO_gained = "Ganho nesta sessão", INFO_gains = "Ganhos até o nível",
	WHERE = "O que mostrar e onde", POS_tl = "Em cima, à esquerda", POS_tc = "Em cima, no centro", POS_tr = "Em cima, à direita", POS_il = "Na barra, à esquerda", POS_ic = "Na barra, no centro", POS_ir = "Na barra, à direita", POS_bl = "Embaixo, à esquerda", POS_bc = "Embaixo, no centro", POS_br = "Embaixo, à direita",
	SHOW_none = "Nada", SHOW_level = "Nível", SHOW_xp = "Experiência (restante)", SHOW_xpShort = "Experiência, abreviada", SHOW_percent = "Porcentagem", SHOW_percentQuest = "Porcentagem (com missões concluídas)", SHOW_left = "Experiência restante", SHOW_session = "Tempo nesta sessão", SHOW_levelTime = "Tempo neste nível", SHOW_total = "Tempo total jogado", SHOW_eta = "Tempo até o nível", SHOW_rate = "Experiência por hora", SHOW_etaRate = "Tempo até o nível e XP/hora", SHOW_quest = "Missões concluídas", SHOW_rested = "Descanso", SHOW_questRested = "Missões concluídas e descanso", SHOW_gains = "Ganhos como o último até o nível", SHOW_gained = "Ganho nesta sessão",
	FONT = "Fonte", FONTSIZE = "Tamanho da fonte", OUTLINE = "Contorno", OUTLINE_none = "Nenhum", OUTLINE_shadow = "Sombra", OUTLINE_thin = "Fino", OUTLINE_thick = "Grosso", TEXTHOVER = "Só com o mouse sobre a barra",
	FONT_default = "Padrão",

	MYDESIGNS = "Meus designs", MYDESIGNS_EMPTY = "Nada salvo ainda.", DESIGN_NAME = "Nome", SAVE = "Salvar", LOAD = "Carregar", DELETE = "Excluir", TOO_MANY = "Você pode salvar até %d designs.",
	CODE = "Compartilhar seu design", CODE_DESC = "Clique no campo e copie o código com Ctrl+C.", IMPORT = "Usar um código", IMPORT_DESC = "Cole um código com Ctrl+V. Ele substitui a aparência atual e pode ser desfeito.", IMPORT_OK = "Design carregado.", IMPORT_BAD = "Este não é um código válido do XP Atelier.",

	BAR = "Barra", LOCK = "Travar a barra", LOCK_DESC = "Travada, a barra não pode ser movida e deixa os cliques passarem.", TOOLTIP = "Detalhes com o mouse sobre a barra", HIDEGAME = "Ocultar a barra de experiência padrão do WoW", HIDEGAME_DESC = "Isso também oculta a barra de reputação, porque as duas ficam juntas no jogo.", ATMAX = "Mostrar no nível máximo", OWNCHAR = "Design próprio para este personagem", OWNCHAR_DESC = "Senão, todos os personagens compartilham um design.",
	GUIDES = "Guias ao mover", GUIDES_DESC = "A barra se encaixa no centro, nas bordas da tela e em outras partes da interface. Shift desativa isso por um momento.",
	POSITION = "Posição", POS_X = "Esquerda ou direita", POS_Y = "Para cima ou para baixo", CENTER = "Centralizar", RESET_POS = "Redefinir",
	TIMES = "Tempo e ritmo", RATE = "Medir XP por hora em", RATE_0 = "toda a sessão", RATE_15 = "os últimos 15 minutos", RATE_30 = "os últimos 30 minutos", RATE_60 = "a última hora", RESET_RELOAD = "Nova sessão após /reload", RESET_SESSION = "Começar uma nova sessão", MINIMAP = "Botão do minimapa", RESET_ALL = "Redefinir o design",

	SLASH_HELP = "Comandos:", SLASH_OPEN = "abre o estúdio", SLASH_LOCK = "trava ou destrava a barra", SLASH_RESET = "começa uma nova sessão", LOCKED = "A barra está travada.", UNLOCKED = "Agora a barra pode ser movida.", SESSION_RESET = "Uma nova sessão começou.",
}
for k, v in pairs(L) do ns.L[k] = v end
