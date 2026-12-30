if GetLocale() ~= "koKR" then return end
local _, ns = ...

local L = {
	TXT_LEVEL = "레벨 %d", TXT_LEFT = "남은 경험치 %s", TXT_SESSION = "이번 접속 시간: %s", TXT_LEVELTIME = "현재 레벨 시간: %s", TXT_TOTAL = "플레이 시간: %s",
	TXT_ETA = "레벨 업까지: %s", TXT_RATE = "시간당 경험치 %s", TXT_ETARATE = "레벨 업까지: %s (시간당 경험치 %s)", TXT_QUEST = "완료: %s", TXT_RESTED = "휴식: %s",
	TXT_GAINS = "마지막과 같은 획득 %s번 남음", TXT_GAINED = "획득: 경험치 %s", GAIN = "경험치 +%s",
	TIME_DHM = "%d일 %d시간 %d분", TIME_HM = "%d시간 %d분", TIME_M = "%d분", TIME_LESS = "1분 미만",
	DRAG = "끌어서 이동", MIDDLE = "가운데", GUIDES_HINT = "Shift: 자유롭게 이동",
	TIP_XP = "경험치", TIP_LEFT = "다음 레벨까지", TIP_QUEST = "완료한 퀘스트 (%d)", TIP_QUESTALL = "퀘스트 목록 전체", TIP_RESTED = "휴식", TIP_RATE = "시간당", TIP_GAINED = "이번 접속", TIP_ETA = "다음 레벨까지 시간",
	TIP_CLICK = "클릭: 스튜디오 열기", TIP_RIGHT = "오른쪽 클릭: 바 잠금 또는 해제",

	PAGE_themes = "테마", PAGE_shape = "모양", PAGE_color = "색상", PAGE_material = "재질", PAGE_frame = "테두리와 빛", PAGE_figure = "장식", PAGE_own = "내 이미지", PAGE_motion = "애니메이션", PAGE_text = "텍스트", PAGE_share = "저장과 공유", PAGE_gear = "설정", PAGE_news = "새로운 소식",
	UNDO = "실행 취소", TEST_XP = "경험치 시험", TEST_LEVEL = "레벨 업 시험", CANCEL = "취소",
	HINT_themes = "테마는 겉모습만 바꿉니다. 크기와 텍스트는 그대로 유지됩니다.",

	THEME_aurora = "오로라", THEME_classic = "클래식", THEME_minimal = "미니멀", THEME_dragon = "용의 불꽃", THEME_frost = "서리", THEME_slime = "슬라임", THEME_royal = "왕실", THEME_neon = "네온", THEME_storm = "폭풍", THEME_night = "별밤", THEME_candy = "사탕", THEME_forest = "숲", THEME_shadow = "그림자", THEME_engine = "공방", THEME_arcade = "오락실", THEME_rainbow = "무지개",
	THEME_lava = "화산", THEME_ocean = "바다", THEME_sakura = "벚꽃", THEME_halloween = "할로윈", THEME_honey = "꿀", THEME_galaxy = "은하", THEME_cyber = "회로", THEME_treasure = "해적의 보물", THEME_wolf = "늑대 무리", THEME_castle = "성", THEME_arcane = "비전", THEME_unicorn = "유니콘", THEME_party = "파티", THEME_alien = "침공", THEME_desert = "사막", THEME_winter = "겨울 축제", THEME_panda = "판다",

	SHAPE = "모양", SHAPE_square = "사각", SHAPE_round = "둥근", SHAPE_cut = "깎인", SHAPE_scoop = "오목한", SHAPE_point = "뾰족한",
	SIZE = "크기", ROUNDING = "모양 강도", WIDTH = "너비", HEIGHT = "높이", TICKS = "구간 나누기",

	PALETTES = "색상 모음", OWN_COLORS = "내 색상", FILL1 = "경험치, 시작", FILL2 = "경험치, 끝", QUEST = "완료한 퀘스트", RESTED = "휴식", BG = "배경", TEXTCOLOR = "텍스트", OPACITY = "불투명도", CLASSCOLOR = "내 직업 색상 사용",

	MATERIAL = "재질", FILL_flat = "단색", FILL_smooth = "부드러움", FILL_gloss = "광택", FILL_glass = "유리", FILL_satin = "새틴", FILL_metal = "금속", FILL_liquid = "액체", FILL_clouds = "안개", FILL_stars = "별", FILL_plasma = "번개", FILL_crystal = "수정", FILL_scales = "용 비늘", FILL_stripes = "줄무늬", FILL_carbon = "카본", FILL_pixel = "픽셀",
	FILL_lava = "용암", FILL_waves = "파도", FILL_honey = "벌집", FILL_wood = "나무", FILL_marble = "대리석", FILL_bricks = "벽돌", FILL_circuit = "회로", FILL_zigzag = "지그재그", FILL_dots = "물방울", FILL_nebula = "은하",
	SHEEN = "위쪽 광택", SPARK = "끝부분 빛",

	BORDER = "테두리", THICKNESS = "두께", COLOR = "색상", SHADOW = "그림자", STRENGTH = "강도", MOVE_Y = "위 또는 아래", GLOW = "빛",

	SLOT_figL = "왼쪽", SLOT_figR = "오른쪽", SLOT_figRun = "함께 이동", SLOT_fill = "바 채우기", DRAWN = "그림 장식", MODELS = "게임 속 3D 모형", NONE = "없음", MYSELF = "내 캐릭터", MYPET = "내 소환수",
	FIG_SIZE = "크기", FIG_X = "왼쪽 또는 오른쪽", FIG_Y = "위 또는 아래", FIG_FLIP = "좌우 반전", FIG_MOVE = "움직임",
	OWN_MODEL = "나만의 3D 모형", OWN_MODEL_1 = "1. 링크를 복사해 브라우저에 붙여 넣고 생물을 고르세요. \"View in 3D\"로 모습을 볼 수 있습니다.",
	OWN_MODEL_2 = "2. 생물의 링크를 여기에 붙여 넣거나 NPC 번호를 입력하세요. 게임에서 생물을 대상으로 지정해도 됩니다. 모형이 비어 있으면 이 게임 버전에 없는 생물입니다.",
	DATABASE = "https://www.wowhead.com/forever/ko/npcs", COPY = "링크 복사", COPY_NOW = "이제 Ctrl+C를 누르세요", USE = "사용", USE_DISPLAY = "디스플레이 ID입니다", USE_DISPLAY_DESC = "일부 데이터베이스는 NPC 번호 대신 디스플레이 ID를 보여 줍니다.", USE_TARGET = "내 대상 사용",
	MODEL_OK = "완료되었습니다. 모형을 불러오는 데 잠시 걸릴 수 있습니다.", MODEL_BAD = "이 텍스트에는 생물 번호가 없습니다.", NO_TARGET = "플레이어가 아닌 생물을 먼저 대상으로 지정하세요.",
	OWN_HOW = "내 이미지와 GIF 추가", OWN_1 = "1. 변환기 열기: 링크를 복사해 Chrome이나 Edge에 붙여 넣으세요.", OWN_PATH = "페이지를 찾을 수 없나요? WoW가 다른 폴더에 있는 것입니다. 경로를 여기에 붙여넣으세요. 예: D:\\Games\\World of Warcraft", OWN_PATH_OK = "위 링크가 이제 폴더에 맞습니다. 다시 복사하세요.", OWN_PATH_BAD = "전체 경로가 아닙니다. 드라이브로 시작해야 합니다. 예: D:\\", OWN_2 = "2. 이미지, GIF 또는 3D 모델(GLB)을 페이지에 놓고 \"WoW에 저장\"을 클릭하세요.", OWN_3 = "3. 인터페이스를 다시 불러오세요. 이미지가 아래에 나타납니다.", RELOAD = "다시 불러오기 (/reload)",
	OWN_PICK = "내 이미지 사용", OWN_EMPTY = "아직 이미지가 없습니다. GifStrike 애드온의 GIF도 여기에 나타납니다.", NONE_OWN = "없음", OWN_SHARE = "공유 코드에는 내 이미지가 들어 있지 않습니다. 친구에게는 단순한 재질로 보입니다.",
	FIT = "바에 맞추기", FIT_tile = "나란히", FIT_cover = "자르기", FIT_stretch = "늘이기", FIT_POS = "이미지 위치",
	MOVE_none = "없음", MOVE_bob = "떠다니기", MOVE_breathe = "숨쉬기", MOVE_wiggle = "흔들리기", MOVE_spin = "돌기", MOVE_jump = "뛰기",
	MOVE_swing = "그네 타기", MOVE_flip = "뒤집기", MOVE_dance = "춤추기", MOVE_circle = "맴돌기", MOVE_heartbeat = "심장 박동", MOVE_shake = "떨기",

	MOTION = "바", FLOW = "흐르는 재질", SHINE = "지나가는 빛", PULSE = "깜박이는 빛", RAINBOW = "무지개", PARTICLES = "입자",
	ORBIT = "테두리를 도는 빛", TRAIL = "끝에서 튀는 불꽃", FLICKER = "일렁이는 빛", QUESTPULSE = "깜박이는 퀘스트",
	PARTICLE_none = "없음", PARTICLE_bubble = "거품", PARTICLE_dot = "불씨", PARTICLE_spark4 = "반짝임", PARTICLE_star = "별", PARTICLE_heart = "하트", PARTICLE_snow = "눈", PARTICLE_leaf = "잎",
	PARTICLE_petal = "꽃잎", PARTICLE_flame = "불꽃", PARTICLE_rain = "비", PARTICLE_note = "음표", PARTICLE_confetti = "색종이", PARTICLE_bat = "박쥐", PARTICLE_rune = "룬", PARTICLE_smoke = "연기",
	AMOUNT = "양", SPEED = "속도", EVENTS = "경험치를 얻을 때", GAINTEXT = "바 위에 획득량 표시", GAINFLASH = "번쩍이기", LEVELBURST = "레벨 업 불꽃놀이",

	WHAT = "표시 또는 숨기기", NO_PLACE = "아홉 자리가 모두 찼습니다. 먼저 한 곳을 \"표시 안 함\"으로 바꾸세요.",
	INFO_level = "레벨", INFO_xp = "경험치", INFO_percent = "퍼센트", INFO_left = "남은 경험치", INFO_quest = "완료한 퀘스트", INFO_rested = "휴식", INFO_eta = "레벨 업까지 시간", INFO_rate = "시간당 경험치", INFO_session = "이번 접속 시간", INFO_levelTime = "현재 레벨 시간", INFO_total = "전체 플레이 시간", INFO_gained = "이번 접속 획득량", INFO_gains = "레벨 업까지 횟수",
	WHERE = "표시할 내용과 위치", POS_tl = "위 왼쪽", POS_tc = "위 가운데", POS_tr = "위 오른쪽", POS_il = "바 안 왼쪽", POS_ic = "바 안 가운데", POS_ir = "바 안 오른쪽", POS_bl = "아래 왼쪽", POS_bc = "아래 가운데", POS_br = "아래 오른쪽",
	SHOW_none = "표시 안 함", SHOW_level = "레벨", SHOW_xp = "경험치 (남은 양)", SHOW_xpShort = "경험치, 짧게", SHOW_percent = "퍼센트", SHOW_percentQuest = "퍼센트 (완료한 퀘스트 포함)", SHOW_left = "남은 경험치", SHOW_session = "이번 접속 시간", SHOW_levelTime = "현재 레벨 시간", SHOW_total = "전체 플레이 시간", SHOW_eta = "레벨 업까지 시간", SHOW_rate = "시간당 경험치", SHOW_etaRate = "레벨 업까지 시간과 시간당 경험치", SHOW_quest = "완료한 퀘스트", SHOW_rested = "휴식", SHOW_questRested = "완료한 퀘스트와 휴식", SHOW_gains = "마지막과 같은 획득 횟수", SHOW_gained = "이번 접속 획득량",
	FONT = "글꼴", FONTSIZE = "글꼴 크기", OUTLINE = "외곽선", OUTLINE_none = "없음", OUTLINE_shadow = "그림자", OUTLINE_thin = "얇게", OUTLINE_thick = "두껍게", TEXTHOVER = "마우스를 바에 올렸을 때만 표시",
	FONT_default = "기본",

	MYDESIGNS = "내 디자인", MYDESIGNS_EMPTY = "아직 저장한 것이 없습니다.", DESIGN_NAME = "이름", SAVE = "저장", LOAD = "불러오기", DELETE = "삭제", TOO_MANY = "디자인을 %d개까지 저장할 수 있습니다.",
	CODE = "디자인 공유", CODE_DESC = "칸을 클릭하고 Ctrl+C로 코드를 복사하세요.", IMPORT = "코드 사용", IMPORT_DESC = "Ctrl+V로 코드를 붙여 넣으세요. 현재 모습이 바뀌며 실행 취소할 수 있습니다.", IMPORT_OK = "디자인을 불러왔습니다.", IMPORT_BAD = "올바른 XP Atelier 코드가 아닙니다.",

	BAR = "바", LOCK = "바 잠금", LOCK_DESC = "잠그면 바를 옮길 수 없고 클릭이 통과합니다.", TOOLTIP = "마우스를 바에 올리면 자세히 표시", HIDEGAME = "WoW 기본 경험치 바 숨기기", HIDEGAME_DESC = "게임에서 함께 묶여 있는 평판 바도 숨겨집니다.", ATMAX = "최고 레벨에서도 표시", OWNCHAR = "이 캐릭터만의 디자인", OWNCHAR_DESC = "사용하지 않으면 모든 캐릭터가 하나의 디자인을 공유합니다.",
	GUIDES = "이동할 때 안내선", GUIDES_DESC = "바가 가운데, 화면 가장자리, 다른 인터페이스 요소에 맞춰집니다. Shift를 누르면 잠시 꺼집니다.",
	POSITION = "위치", POS_X = "왼쪽 또는 오른쪽", POS_Y = "위 또는 아래", CENTER = "가운데로", RESET_POS = "초기화",
	TIMES = "시간과 속도", RATE = "시간당 경험치 측정 범위", RATE_0 = "이번 접속 전체", RATE_15 = "최근 15분", RATE_30 = "최근 30분", RATE_60 = "최근 1시간", RESET_RELOAD = "/reload 후 기록 새로 시작", RESET_SESSION = "지금 기록 새로 시작", MINIMAP = "미니맵 버튼", RESET_ALL = "디자인 초기화",

	SLASH_HELP = "명령어:", SLASH_OPEN = "스튜디오 열기", SLASH_LOCK = "바 잠금 또는 해제", SLASH_RESET = "기록 새로 시작", LOCKED = "바를 잠갔습니다.", UNLOCKED = "이제 바를 옮길 수 있습니다.", SESSION_RESET = "기록을 새로 시작했습니다.",
}
for k, v in pairs(L) do ns.L[k] = v end
