if GetLocale() ~= "ruRU" then return end
local _, ns = ...

local L = {
	TXT_LEVEL = "Уровень %d", TXT_LEFT = "Осталось опыта: %s", TXT_SESSION = "Время в этом сеансе: %s", TXT_LEVELTIME = "Время на этом уровне: %s", TXT_TOTAL = "Время в игре: %s",
	TXT_ETA = "Новый уровень через: %s", TXT_RATE = "%s опыта/час", TXT_ETARATE = "Новый уровень через: %s (%s опыта/час)", TXT_QUEST = "Выполнено: %s", TXT_RESTED = "Отдых: %s",
	TXT_GAINS = "Осталось наград, как последняя: %s", TXT_GAINED = "Получено опыта: %s", GAIN = "+%s опыта",
	TIME_DHM = "%dд %dч %dм", TIME_HM = "%dч %dм", TIME_M = "%dм", TIME_LESS = "< 1м",
	DRAG = "Перетащите, чтобы сдвинуть", MIDDLE = "Центр", GUIDES_HINT = "Shift: двигать свободно",
	TIP_XP = "Опыт", TIP_LEFT = "До нового уровня", TIP_QUEST = "Выполненные задания (%d)", TIP_QUESTALL = "Все задания в журнале", TIP_RESTED = "Отдых", TIP_RATE = "В час", TIP_GAINED = "За этот сеанс", TIP_ETA = "Новый уровень через",
	TIP_CLICK = "Щелчок: открыть студию", TIP_RIGHT = "Правый щелчок: закрепить или открепить полосу",

	PAGE_themes = "Темы", PAGE_shape = "Форма", PAGE_color = "Цвета", PAGE_material = "Материал", PAGE_frame = "Рамка и свечение", PAGE_figure = "Фигурки", PAGE_own = "Свои картинки", PAGE_motion = "Анимация", PAGE_text = "Тексты", PAGE_share = "Сохранить и поделиться", PAGE_gear = "Настройки", PAGE_news = "Что нового",
	UNDO = "Вернуть", TEST_XP = "Проверить опыт", TEST_LEVEL = "Проверить уровень", CANCEL = "Отмена",
	HINT_themes = "Тема меняет внешний вид. Размер и тексты остаются прежними.",

	THEME_aurora = "Сияние", THEME_classic = "Классика", THEME_minimal = "Минимализм", THEME_dragon = "Пламя дракона", THEME_frost = "Мороз", THEME_slime = "Слизь", THEME_royal = "Королевская", THEME_neon = "Неон", THEME_storm = "Гроза", THEME_night = "Звездная ночь", THEME_candy = "Конфета", THEME_forest = "Лес", THEME_shadow = "Тень", THEME_engine = "Мастерская", THEME_arcade = "Аркада", THEME_rainbow = "Радуга",
	THEME_lava = "Вулкан", THEME_ocean = "Океан", THEME_sakura = "Сакура", THEME_halloween = "Хеллоуин", THEME_honey = "Мед", THEME_galaxy = "Галактика", THEME_cyber = "Микросхема", THEME_treasure = "Клад пиратов", THEME_wolf = "Волчья стая", THEME_castle = "Замок", THEME_arcane = "Тайная магия", THEME_unicorn = "Единорог", THEME_party = "Вечеринка", THEME_alien = "Вторжение", THEME_desert = "Пустыня", THEME_winter = "Зимний праздник", THEME_panda = "Панда",

	SHAPE = "Форма", SHAPE_square = "Прямая", SHAPE_round = "Круглая", SHAPE_cut = "Срезанная", SHAPE_scoop = "Вогнутая", SHAPE_point = "Острая",
	SIZE = "Размер", ROUNDING = "Сила формы", WIDTH = "Ширина", HEIGHT = "Высота", TICKS = "Разделить на части",

	PALETTES = "Наборы цветов", OWN_COLORS = "Свои цвета", FILL1 = "Опыт, начало", FILL2 = "Опыт, конец", QUEST = "Выполненные задания", RESTED = "Отдых", BG = "Фон", TEXTCOLOR = "Текст", OPACITY = "Непрозрачность", CLASSCOLOR = "Цвет моего класса",

	MATERIAL = "Материал", FILL_flat = "Гладкий", FILL_smooth = "Мягкий", FILL_gloss = "Глянец", FILL_glass = "Стекло", FILL_satin = "Атлас", FILL_metal = "Металл", FILL_liquid = "Жидкость", FILL_clouds = "Туман", FILL_stars = "Звезды", FILL_plasma = "Молнии", FILL_crystal = "Кристалл", FILL_scales = "Чешуя дракона", FILL_stripes = "Полосы", FILL_carbon = "Карбон", FILL_pixel = "Пиксели",
	FILL_lava = "Лава", FILL_waves = "Волны", FILL_honey = "Соты", FILL_wood = "Дерево", FILL_marble = "Мрамор", FILL_bricks = "Кирпичи", FILL_circuit = "Микросхема", FILL_zigzag = "Зигзаг", FILL_dots = "Точки", FILL_nebula = "Галактика",
	SHEEN = "Блеск сверху", SPARK = "Свет на конце",

	BORDER = "Рамка", THICKNESS = "Толщина", COLOR = "Цвет", SHADOW = "Тень", STRENGTH = "Сила", MOVE_Y = "Вверх или вниз", GLOW = "Свечение",

	SLOT_figL = "Слева", SLOT_figR = "Справа", SLOT_figRun = "Бежит следом", SLOT_fill = "Заполнить полосу", DRAWN = "Нарисованные фигурки", MODELS = "3D-фигурки из игры", NONE = "Нет", MYSELF = "Мой персонаж", MYPET = "Мой питомец",
	FIG_SIZE = "Размер", FIG_X = "Влево или вправо", FIG_Y = "Вверх или вниз", FIG_FLIP = "Отразить", FIG_MOVE = "Движение",
	OWN_MODEL = "Своя 3D-фигурка", OWN_MODEL_1 = "1. Скопируйте ссылку, вставьте ее в браузер и выберите существо. «View in 3D» показывает, как оно выглядит.",
	OWN_MODEL_2 = "2. Вставьте сюда ссылку на существо или введите его номер NPC. В игре можно просто взять существо в цель. Если фигурка пустая, в этой версии игры такого существа нет.",
	DATABASE = "https://www.wowhead.com/forever/ru/npcs", COPY = "Копировать ссылку", COPY_NOW = "Теперь нажмите Ctrl+C", USE = "Применить", USE_DISPLAY = "Это ID модели", USE_DISPLAY_DESC = "Некоторые базы данных показывают ID моделей вместо номеров NPC.", USE_TARGET = "Взять мою цель",
	MODEL_OK = "Готово. Загрузка фигурки может занять немного времени.", MODEL_BAD = "В этом тексте нет номера существа.", NO_TARGET = "Сначала возьмите в цель существо, а не игрока.",
	OWN_HOW = "Добавить свои картинки и GIF", OWN_1 = "1. Откройте конвертер: скопируйте ссылку и вставьте ее в Chrome или Edge.", OWN_PATH = "Страница не найдена? Значит, WoW в другой папке. Вставьте путь сюда, например D:\\Games\\World of Warcraft:", OWN_PATH_OK = "Ссылка выше теперь подходит к вашей папке. Скопируйте её ещё раз.", OWN_PATH_BAD = "Это неполный путь. Он начинается с диска, например D:\\", OWN_2 = "2. Перетащите на страницу картинки, GIF или 3D-модели (GLB) и нажмите «Сохранить в WoW».", OWN_3 = "3. Перезагрузите интерфейс. Картинки появятся ниже.", RELOAD = "Перезагрузить (/reload)",
	OWN_PICK = "Использовать свои картинки", OWN_EMPTY = "Картинок пока нет. GIF из аддона GifStrike тоже появляются здесь.", NONE_OWN = "Нет", OWN_SHARE = "Коды для друзей не содержат ваших картинок. Вместо них друзья видят простой материал.",
	FIT = "Как вписать в полосу", FIT_tile = "Рядом", FIT_cover = "Обрезать", FIT_stretch = "Растянуть", FIT_POS = "Часть картинки",
	MOVE_none = "Нет", MOVE_bob = "Парить", MOVE_breathe = "Дышать", MOVE_wiggle = "Качаться", MOVE_spin = "Вращаться", MOVE_jump = "Прыгать",
	MOVE_swing = "Раскачиваться", MOVE_flip = "Переворот", MOVE_dance = "Танцевать", MOVE_circle = "Кружить", MOVE_heartbeat = "Сердцебиение", MOVE_shake = "Дрожать",

	MOTION = "Полоса", FLOW = "Движущийся материал", SHINE = "Пробегающий свет", PULSE = "Пульсирующее свечение", RAINBOW = "Радуга", PARTICLES = "Частицы",
	ORBIT = "Свет по краю", TRAIL = "Искры на конце", FLICKER = "Мерцающее свечение", QUESTPULSE = "Пульсация заданий",
	PARTICLE_none = "Нет", PARTICLE_bubble = "Пузыри", PARTICLE_dot = "Искры", PARTICLE_spark4 = "Блестки", PARTICLE_star = "Звезды", PARTICLE_heart = "Сердца", PARTICLE_snow = "Снег", PARTICLE_leaf = "Листья",
	PARTICLE_petal = "Лепестки", PARTICLE_flame = "Пламя", PARTICLE_rain = "Дождь", PARTICLE_note = "Ноты", PARTICLE_confetti = "Конфетти", PARTICLE_bat = "Летучие мыши", PARTICLE_rune = "Руны", PARTICLE_smoke = "Дым",
	AMOUNT = "Количество", SPEED = "Скорость", EVENTS = "Когда вы получаете опыт", GAINTEXT = "Показывать количество над полосой", GAINFLASH = "Вспышка", LEVELBURST = "Фейерверк при новом уровне",

	WHAT = "Показать или скрыть", NO_PLACE = "Все девять мест заняты. Сначала выберите для одного из них «Ничего».",
	INFO_level = "Уровень", INFO_xp = "Опыт", INFO_percent = "Проценты", INFO_left = "Осталось опыта", INFO_quest = "Выполненные задания", INFO_rested = "Отдых", INFO_eta = "Время до уровня", INFO_rate = "Опыт в час", INFO_session = "Время в этом сеансе", INFO_levelTime = "Время на этом уровне", INFO_total = "Общее время в игре", INFO_gained = "Получено за сеанс", INFO_gains = "Наград до уровня",
	WHERE = "Что где показывать", POS_tl = "Сверху слева", POS_tc = "Сверху в центре", POS_tr = "Сверху справа", POS_il = "В полосе слева", POS_ic = "В полосе в центре", POS_ir = "В полосе справа", POS_bl = "Снизу слева", POS_bc = "Снизу в центре", POS_br = "Снизу справа",
	SHOW_none = "Ничего", SHOW_level = "Уровень", SHOW_xp = "Опыт (осталось)", SHOW_xpShort = "Опыт, кратко", SHOW_percent = "Проценты", SHOW_percentQuest = "Проценты (с выполненными заданиями)", SHOW_left = "Осталось опыта", SHOW_session = "Время в этом сеансе", SHOW_levelTime = "Время на этом уровне", SHOW_total = "Общее время в игре", SHOW_eta = "Время до уровня", SHOW_rate = "Опыт в час", SHOW_etaRate = "Время до уровня и опыт/час", SHOW_quest = "Выполненные задания", SHOW_rested = "Отдых", SHOW_questRested = "Выполненные задания и отдых", SHOW_gains = "Наград, как последняя, до уровня", SHOW_gained = "Получено за сеанс",
	FONT = "Шрифт", FONTSIZE = "Размер шрифта", OUTLINE = "Обводка", OUTLINE_none = "Нет", OUTLINE_shadow = "Тень", OUTLINE_thin = "Тонкая", OUTLINE_thick = "Толстая", TEXTHOVER = "Только при наведении мыши на полосу",
	FONT_default = "Стандартный",

	MYDESIGNS = "Мои дизайны", MYDESIGNS_EMPTY = "Пока ничего не сохранено.", DESIGN_NAME = "Название", SAVE = "Сохранить", LOAD = "Загрузить", DELETE = "Удалить", TOO_MANY = "Можно сохранить дизайнов: %d.",
	CODE = "Поделиться дизайном", CODE_DESC = "Щелкните по полю и скопируйте код (Ctrl+C).", IMPORT = "Применить код", IMPORT_DESC = "Вставьте код (Ctrl+V). Он заменит текущий вид, это можно отменить.", IMPORT_OK = "Дизайн загружен.", IMPORT_BAD = "Это недействительный код XP Atelier.",

	BAR = "Полоса", LOCK = "Закрепить полосу", LOCK_DESC = "Закрепленную полосу нельзя сдвинуть, и она пропускает щелчки.", TOOLTIP = "Подробности при наведении мыши", HIDEGAME = "Скрыть стандартную полосу опыта WoW", HIDEGAME_DESC = "Полоса репутации тоже скрывается: в игре они связаны.", ATMAX = "Показывать на максимальном уровне", OWNCHAR = "Свой дизайн для этого персонажа", OWNCHAR_DESC = "Иначе у всех персонажей один дизайн.",
	GUIDES = "Направляющие при перемещении", GUIDES_DESC = "Полоса прилипает к центру, краям экрана и другим частям интерфейса. Shift отключает это на время.",
	POSITION = "Положение", POS_X = "Влево или вправо", POS_Y = "Вверх или вниз", CENTER = "По центру", RESET_POS = "Сбросить",
	TIMES = "Время и темп", RATE = "Считать опыт в час за", RATE_0 = "весь сеанс", RATE_15 = "последние 15 минут", RATE_30 = "последние 30 минут", RATE_60 = "последний час", RESET_RELOAD = "Новый сеанс после /reload", RESET_SESSION = "Начать новый сеанс", MINIMAP = "Кнопка у миникарты", RESET_ALL = "Сбросить дизайн",

	SLASH_HELP = "Команды:", SLASH_OPEN = "открывает студию", SLASH_LOCK = "закрепляет или открепляет полосу", SLASH_RESET = "начинает новый сеанс", LOCKED = "Полоса закреплена.", UNLOCKED = "Теперь полосу можно двигать.", SESSION_RESET = "Начался новый сеанс.",
}
for k, v in pairs(L) do ns.L[k] = v end
