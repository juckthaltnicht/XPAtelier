if GetLocale() ~= "zhTW" then return end
local _, ns = ...

local L = {
	TXT_LEVEL = "等級 %d", TXT_LEFT = "還差 %s 經驗", TXT_SESSION = "本次上線：%s", TXT_LEVELTIME = "本級用時：%s", TXT_TOTAL = "遊戲時間：%s",
	TXT_ETA = "距離升級：%s", TXT_RATE = "%s 經驗/小時", TXT_ETARATE = "距離升級：%s（%s 經驗/小時）", TXT_QUEST = "已完成：%s", TXT_RESTED = "休息：%s",
	TXT_GAINS = "還需 %s 次同樣的經驗", TXT_GAINED = "已獲得：%s 經驗", GAIN = "+%s 經驗",
	TIME_DHM = "%d天%d小時%d分", TIME_HM = "%d小時%d分", TIME_M = "%d分", TIME_LESS = "不到1分",
	DRAG = "拖曳以移動", MIDDLE = "中心", GUIDES_HINT = "Shift：自由移動",
	TIP_XP = "經驗", TIP_LEFT = "距離下一級", TIP_QUEST = "已完成的任務（%d）", TIP_QUESTALL = "日誌中的所有任務", TIP_RESTED = "休息", TIP_RATE = "每小時", TIP_GAINED = "本次上線", TIP_ETA = "下一級還需",
	TIP_CLICK = "點擊：開啟工作室", TIP_RIGHT = "右鍵：鎖定或解鎖經驗條",

	PAGE_themes = "主題", PAGE_shape = "形狀", PAGE_color = "顏色", PAGE_material = "材質", PAGE_frame = "邊框與光暈", PAGE_figure = "小裝飾", PAGE_own = "我的圖片", PAGE_motion = "動畫", PAGE_text = "文字", PAGE_share = "儲存與分享", PAGE_gear = "設定", PAGE_news = "更新內容",
	UNDO = "復原", TEST_XP = "測試經驗", TEST_LEVEL = "測試升級", CANCEL = "取消",
	HINT_themes = "主題只改變外觀，你的大小和文字維持不變。",

	THEME_aurora = "極光", THEME_classic = "經典", THEME_minimal = "極簡", THEME_dragon = "龍焰", THEME_frost = "冰霜", THEME_slime = "軟泥", THEME_royal = "皇家", THEME_neon = "霓虹", THEME_storm = "風暴", THEME_night = "星夜", THEME_candy = "糖果", THEME_forest = "森林", THEME_shadow = "暗影", THEME_engine = "工坊", THEME_arcade = "街機", THEME_rainbow = "彩虹",
	THEME_lava = "火山", THEME_ocean = "海洋", THEME_sakura = "櫻花", THEME_halloween = "萬聖節", THEME_honey = "蜂蜜", THEME_galaxy = "銀河", THEME_cyber = "電路", THEME_treasure = "海盜寶藏", THEME_wolf = "狼群", THEME_castle = "城堡", THEME_arcane = "秘法", THEME_unicorn = "獨角獸", THEME_party = "派對", THEME_alien = "入侵", THEME_desert = "沙漠", THEME_winter = "冬日節慶", THEME_panda = "熊貓",

	SHAPE = "形狀", SHAPE_square = "方形", SHAPE_round = "圓角", SHAPE_cut = "切角", SHAPE_scoop = "內凹", SHAPE_point = "尖角",
	SIZE = "大小", ROUNDING = "形狀強度", WIDTH = "寬度", HEIGHT = "高度", TICKS = "分段",

	PALETTES = "配色", OWN_COLORS = "自訂顏色", FILL1 = "經驗，起點", FILL2 = "經驗，終點", QUEST = "已完成的任務", RESTED = "休息", BG = "背景", TEXTCOLOR = "文字", OPACITY = "不透明度", CLASSCOLOR = "使用我的職業顏色",

	MATERIAL = "材質", FILL_flat = "純色", FILL_smooth = "柔和", FILL_gloss = "光澤", FILL_glass = "玻璃", FILL_satin = "緞面", FILL_metal = "金屬", FILL_liquid = "液體", FILL_clouds = "薄霧", FILL_stars = "星星", FILL_plasma = "閃電", FILL_crystal = "水晶", FILL_scales = "龍鱗", FILL_stripes = "條紋", FILL_carbon = "碳纖維", FILL_pixel = "像素",
	FILL_lava = "熔岩", FILL_waves = "波浪", FILL_honey = "蜂巢", FILL_wood = "木材", FILL_marble = "大理石", FILL_bricks = "磚塊", FILL_circuit = "電路", FILL_zigzag = "鋸齒", FILL_dots = "圓點", FILL_nebula = "銀河",
	SHEEN = "頂部光澤", SPARK = "末端亮光",

	BORDER = "邊框", THICKNESS = "粗細", COLOR = "顏色", SHADOW = "陰影", STRENGTH = "強度", MOVE_Y = "上下位置", GLOW = "光暈",

	SLOT_figL = "左側", SLOT_figR = "右側", SLOT_figRun = "隨進度移動", SLOT_fill = "填滿經驗條", DRAWN = "手繪裝飾", MODELS = "遊戲中的 3D 模型", NONE = "無", MYSELF = "我的角色", MYPET = "我的寵物",
	FIG_SIZE = "大小", FIG_X = "左右位置", FIG_Y = "上下位置", FIG_FLIP = "鏡像", FIG_MOVE = "動作",
	OWN_MODEL = "自選 3D 模型", OWN_MODEL_1 = "1. 複製連結，貼到瀏覽器中，然後選擇一個生物。「View in 3D」可以查看它的樣子。",
	OWN_MODEL_2 = "2. 把生物的連結貼到這裡，或輸入它的 NPC 編號。在遊戲中也可以直接選取一個生物。如果模型是空的，表示目前的遊戲版本中沒有它。",
	DATABASE = "https://www.wowhead.com/forever/tw/npcs", COPY = "複製連結", COPY_NOW = "現在按 Ctrl+C", USE = "使用", USE_DISPLAY = "這是顯示 ID", USE_DISPLAY_DESC = "有些資料庫顯示的是顯示 ID，而不是 NPC 編號。", USE_TARGET = "使用我的目標",
	MODEL_OK = "完成。載入模型可能需要一點時間。", MODEL_BAD = "這段文字中沒有生物編號。", NO_TARGET = "請先選取一個生物，而不是玩家。",
	OWN_HOW = "新增自己的圖片和 GIF", OWN_1 = "1. 開啟轉換器：複製連結並貼到 Chrome 或 Edge 中。", OWN_PATH = "找不到頁面？表示魔獸世界在其他資料夾中。請在此貼上路徑，例如 D:\\Games\\World of Warcraft：", OWN_PATH_OK = "上面的連結現在與你的資料夾一致。請重新複製。", OWN_PATH_BAD = "路徑不完整。路徑應以磁碟機代號開頭，例如 D:\\", OWN_2 = "2. 把圖片、GIF 或 3D 模型（GLB）拖到頁面上，然後點擊「儲存到魔獸世界」。", OWN_3 = "3. 重新載入介面。之後你的圖片會顯示在下方。", RELOAD = "重新載入（/reload）",
	OWN_PICK = "使用我的圖片", OWN_EMPTY = "還沒有圖片。GifStrike 插件中的 GIF 也會顯示在這裡。", NONE_OWN = "無", OWN_SHARE = "分享代碼不包含你的圖片。朋友看到的是普通材質。",
	FIT = "配合經驗條", FIT_tile = "並排", FIT_cover = "裁切", FIT_stretch = "拉伸", FIT_POS = "顯示部分",
	MOVE_none = "無", MOVE_bob = "漂浮", MOVE_breathe = "呼吸", MOVE_wiggle = "搖擺", MOVE_spin = "旋轉", MOVE_jump = "跳躍",
	MOVE_swing = "擺盪", MOVE_flip = "翻轉", MOVE_dance = "跳舞", MOVE_circle = "繞圈", MOVE_heartbeat = "心跳", MOVE_shake = "顫抖",

	MOTION = "經驗條", FLOW = "流動的材質", SHINE = "掠過的光", PULSE = "脈動光暈", RAINBOW = "彩虹", PARTICLES = "粒子",
	ORBIT = "環繞邊緣的光", TRAIL = "末端的火花", FLICKER = "搖曳的光暈", QUESTPULSE = "脈動的任務",
	PARTICLE_none = "無", PARTICLE_bubble = "氣泡", PARTICLE_dot = "火花", PARTICLE_spark4 = "閃光", PARTICLE_star = "星星", PARTICLE_heart = "愛心", PARTICLE_snow = "雪花", PARTICLE_leaf = "樹葉",
	PARTICLE_petal = "花瓣", PARTICLE_flame = "火焰", PARTICLE_rain = "雨", PARTICLE_note = "音符", PARTICLE_confetti = "彩紙", PARTICLE_bat = "蝙蝠", PARTICLE_rune = "符文", PARTICLE_smoke = "煙霧",
	AMOUNT = "數量", SPEED = "速度", EVENTS = "獲得經驗時", GAINTEXT = "在經驗條上方顯示數值", GAINFLASH = "閃亮", LEVELBURST = "升級時放煙火",

	WHAT = "顯示或隱藏", NO_PLACE = "九個位置都已佔用。請先把其中一個設為「不顯示」。",
	INFO_level = "等級", INFO_xp = "經驗", INFO_percent = "百分比", INFO_left = "剩餘經驗", INFO_quest = "已完成的任務", INFO_rested = "休息", INFO_eta = "升級所需時間", INFO_rate = "每小時經驗", INFO_session = "本次上線時間", INFO_levelTime = "本級用時", INFO_total = "總遊戲時間", INFO_gained = "本次獲得", INFO_gains = "升級所需次數",
	WHERE = "顯示內容與位置", POS_tl = "上方左側", POS_tc = "上方中間", POS_tr = "上方右側", POS_il = "條內左側", POS_ic = "條內中間", POS_ir = "條內右側", POS_bl = "下方左側", POS_bc = "下方中間", POS_br = "下方右側",
	SHOW_none = "不顯示", SHOW_level = "等級", SHOW_xp = "經驗（剩餘）", SHOW_xpShort = "經驗，簡短", SHOW_percent = "百分比", SHOW_percentQuest = "百分比（含已完成任務）", SHOW_left = "剩餘經驗", SHOW_session = "本次上線時間", SHOW_levelTime = "本級用時", SHOW_total = "總遊戲時間", SHOW_eta = "升級所需時間", SHOW_rate = "每小時經驗", SHOW_etaRate = "升級所需時間和每小時經驗", SHOW_quest = "已完成的任務", SHOW_rested = "休息", SHOW_questRested = "已完成的任務和休息", SHOW_gains = "同樣經驗所需次數", SHOW_gained = "本次獲得",
	FONT = "字型", FONTSIZE = "字型大小", OUTLINE = "外框", OUTLINE_none = "無", OUTLINE_shadow = "陰影", OUTLINE_thin = "細", OUTLINE_thick = "粗", TEXTHOVER = "僅在滑鼠停留時顯示",
	FONT_default = "預設",

	MYDESIGNS = "我的設計", MYDESIGNS_EMPTY = "還沒有儲存任何內容。", DESIGN_NAME = "名稱", SAVE = "儲存", LOAD = "載入", DELETE = "刪除", TOO_MANY = "最多可以儲存 %d 個設計。",
	CODE = "分享你的設計", CODE_DESC = "點擊欄位，用 Ctrl+C 複製代碼。", IMPORT = "使用代碼", IMPORT_DESC = "用 Ctrl+V 貼上代碼。它會取代目前的外觀，可以復原。", IMPORT_OK = "設計已載入。", IMPORT_BAD = "這不是有效的 XP Atelier 代碼。",

	BAR = "經驗條", LOCK = "鎖定經驗條", LOCK_DESC = "鎖定後無法移動，而且點擊會穿透。", TOOLTIP = "滑鼠停留時顯示詳情", HIDEGAME = "隱藏魔獸世界預設經驗條", HIDEGAME_DESC = "聲望條也會一起隱藏，因為它們在遊戲中是一體的。", ATMAX = "滿級時也顯示", OWNCHAR = "為此角色使用單獨設計", OWNCHAR_DESC = "否則所有角色共用一個設計。",
	GUIDES = "移動時顯示輔助線", GUIDES_DESC = "經驗條會吸附到中心、螢幕邊緣和其他介面元素。按住 Shift 可暫時關閉。",
	POSITION = "位置", POS_X = "左右位置", POS_Y = "上下位置", CENTER = "置中", RESET_POS = "重設",
	TIMES = "時間與速度", RATE = "每小時經驗的統計範圍", RATE_0 = "本次上線", RATE_15 = "最近 15 分鐘", RATE_30 = "最近 30 分鐘", RATE_60 = "最近 1 小時", RESET_RELOAD = "/reload 後重新統計", RESET_SESSION = "立即重新統計", MINIMAP = "小地圖按鈕", RESET_ALL = "重設設計",

	SLASH_HELP = "指令：", SLASH_OPEN = "開啟工作室", SLASH_LOCK = "鎖定或解鎖經驗條", SLASH_RESET = "重新開始統計", LOCKED = "經驗條已鎖定。", UNLOCKED = "現在可以移動經驗條。", SESSION_RESET = "已重新開始統計。",
}
for k, v in pairs(L) do ns.L[k] = v end
