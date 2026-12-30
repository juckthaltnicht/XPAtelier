if GetLocale() ~= "zhCN" then return end
local _, ns = ...

local L = {
	TXT_LEVEL = "等级 %d", TXT_LEFT = "还差 %s 经验", TXT_SESSION = "本次在线：%s", TXT_LEVELTIME = "本级用时：%s", TXT_TOTAL = "游戏时间：%s",
	TXT_ETA = "距离升级：%s", TXT_RATE = "%s 经验/小时", TXT_ETARATE = "距离升级：%s（%s 经验/小时）", TXT_QUEST = "已完成：%s", TXT_RESTED = "休息：%s",
	TXT_GAINS = "还需 %s 次同样的经验", TXT_GAINED = "已获得：%s 经验", GAIN = "+%s 经验",
	TIME_DHM = "%d天%d小时%d分", TIME_HM = "%d小时%d分", TIME_M = "%d分", TIME_LESS = "不到1分",
	DRAG = "拖动以移动", MIDDLE = "中心", GUIDES_HINT = "Shift：自由移动",
	TIP_XP = "经验", TIP_LEFT = "距离下一级", TIP_QUEST = "已完成的任务（%d）", TIP_QUESTALL = "日志中的全部任务", TIP_RESTED = "休息", TIP_RATE = "每小时", TIP_GAINED = "本次在线", TIP_ETA = "下一级还需",
	TIP_CLICK = "点击：打开工作室", TIP_RIGHT = "右键：锁定或解锁经验条",

	PAGE_themes = "主题", PAGE_shape = "形状", PAGE_color = "颜色", PAGE_material = "材质", PAGE_frame = "边框与光晕", PAGE_figure = "小装饰", PAGE_own = "我的图片", PAGE_motion = "动画", PAGE_text = "文字", PAGE_share = "保存与分享", PAGE_gear = "设置", PAGE_news = "更新内容",
	UNDO = "撤销", TEST_XP = "测试经验", TEST_LEVEL = "测试升级", CANCEL = "取消",
	HINT_themes = "主题只改变外观，你的大小和文字保持不变。",

	THEME_aurora = "极光", THEME_classic = "经典", THEME_minimal = "极简", THEME_dragon = "龙焰", THEME_frost = "冰霜", THEME_slime = "软泥", THEME_royal = "皇家", THEME_neon = "霓虹", THEME_storm = "风暴", THEME_night = "星夜", THEME_candy = "糖果", THEME_forest = "森林", THEME_shadow = "暗影", THEME_engine = "工坊", THEME_arcade = "街机", THEME_rainbow = "彩虹",
	THEME_lava = "火山", THEME_ocean = "海洋", THEME_sakura = "樱花", THEME_halloween = "万圣节", THEME_honey = "蜂蜜", THEME_galaxy = "银河", THEME_cyber = "电路", THEME_treasure = "海盗宝藏", THEME_wolf = "狼群", THEME_castle = "城堡", THEME_arcane = "奥术", THEME_unicorn = "独角兽", THEME_party = "派对", THEME_alien = "入侵", THEME_desert = "沙漠", THEME_winter = "冬日节庆", THEME_panda = "熊猫",

	SHAPE = "形状", SHAPE_square = "方形", SHAPE_round = "圆角", SHAPE_cut = "切角", SHAPE_scoop = "内凹", SHAPE_point = "尖角",
	SIZE = "大小", ROUNDING = "形状强度", WIDTH = "宽度", HEIGHT = "高度", TICKS = "分段",

	PALETTES = "配色", OWN_COLORS = "自定义颜色", FILL1 = "经验，起点", FILL2 = "经验，终点", QUEST = "已完成的任务", RESTED = "休息", BG = "背景", TEXTCOLOR = "文字", OPACITY = "不透明度", CLASSCOLOR = "使用我的职业颜色",

	MATERIAL = "材质", FILL_flat = "纯色", FILL_smooth = "柔和", FILL_gloss = "光泽", FILL_glass = "玻璃", FILL_satin = "缎面", FILL_metal = "金属", FILL_liquid = "液体", FILL_clouds = "薄雾", FILL_stars = "星星", FILL_plasma = "闪电", FILL_crystal = "水晶", FILL_scales = "龙鳞", FILL_stripes = "条纹", FILL_carbon = "碳纤维", FILL_pixel = "像素",
	FILL_lava = "熔岩", FILL_waves = "波浪", FILL_honey = "蜂巢", FILL_wood = "木材", FILL_marble = "大理石", FILL_bricks = "砖块", FILL_circuit = "电路", FILL_zigzag = "锯齿", FILL_dots = "圆点", FILL_nebula = "银河",
	SHEEN = "顶部光泽", SPARK = "末端亮光",

	BORDER = "边框", THICKNESS = "粗细", COLOR = "颜色", SHADOW = "阴影", STRENGTH = "强度", MOVE_Y = "上下位置", GLOW = "光晕",

	SLOT_figL = "左侧", SLOT_figR = "右侧", SLOT_figRun = "随进度移动", SLOT_fill = "填充经验条", DRAWN = "手绘装饰", MODELS = "游戏中的 3D 模型", NONE = "无", MYSELF = "我的角色", MYPET = "我的宠物",
	FIG_SIZE = "大小", FIG_X = "左右位置", FIG_Y = "上下位置", FIG_FLIP = "镜像", FIG_MOVE = "动作",
	OWN_MODEL = "自选 3D 模型", OWN_MODEL_1 = "1. 复制链接，粘贴到浏览器中，然后选择一个生物。“View in 3D”可以查看它的样子。",
	OWN_MODEL_2 = "2. 把生物的链接粘贴到这里，或输入它的 NPC 编号。在游戏中也可以直接选中一个生物。如果模型是空的，说明当前游戏版本中没有它。",
	DATABASE = "https://www.wowhead.com/forever/cn/npcs", COPY = "复制链接", COPY_NOW = "现在按 Ctrl+C", USE = "使用", USE_DISPLAY = "这是显示 ID", USE_DISPLAY_DESC = "有些数据库显示的是显示 ID，而不是 NPC 编号。", USE_TARGET = "使用我的目标",
	MODEL_OK = "完成。加载模型可能需要一点时间。", MODEL_BAD = "这段文字中没有生物编号。", NO_TARGET = "请先选中一个生物，而不是玩家。",
	OWN_HOW = "添加自己的图片和 GIF", OWN_1 = "1. 打开转换器：复制链接并粘贴到 Chrome 或 Edge 中。", OWN_PATH = "找不到页面？说明魔兽世界在其他文件夹中。请在此粘贴路径，例如 D:\\Games\\World of Warcraft：", OWN_PATH_OK = "上面的链接现在与你的文件夹一致。请重新复制。", OWN_PATH_BAD = "路径不完整。路径应以盘符开头，例如 D:\\", OWN_2 = "2. 把图片、GIF 或 3D 模型（GLB）拖到页面上，然后点击“保存到魔兽世界”。", OWN_3 = "3. 重新加载界面。之后你的图片会显示在下方。", RELOAD = "重新加载（/reload）",
	OWN_PICK = "使用我的图片", OWN_EMPTY = "还没有图片。GifStrike 插件中的 GIF 也会显示在这里。", NONE_OWN = "无", OWN_SHARE = "分享代码不包含你的图片。朋友看到的是普通材质。",
	FIT = "适应经验条", FIT_tile = "平铺", FIT_cover = "裁剪", FIT_stretch = "拉伸", FIT_POS = "显示部分",
	MOVE_none = "无", MOVE_bob = "漂浮", MOVE_breathe = "呼吸", MOVE_wiggle = "摇摆", MOVE_spin = "旋转", MOVE_jump = "跳跃",
	MOVE_swing = "摆荡", MOVE_flip = "翻转", MOVE_dance = "跳舞", MOVE_circle = "绕圈", MOVE_heartbeat = "心跳", MOVE_shake = "颤抖",

	MOTION = "经验条", FLOW = "流动的材质", SHINE = "掠过的光", PULSE = "脉动光晕", RAINBOW = "彩虹", PARTICLES = "粒子",
	ORBIT = "环绕边缘的光", TRAIL = "末端的火花", FLICKER = "摇曳的光晕", QUESTPULSE = "脉动的任务",
	PARTICLE_none = "无", PARTICLE_bubble = "气泡", PARTICLE_dot = "火花", PARTICLE_spark4 = "闪光", PARTICLE_star = "星星", PARTICLE_heart = "爱心", PARTICLE_snow = "雪花", PARTICLE_leaf = "树叶",
	PARTICLE_petal = "花瓣", PARTICLE_flame = "火焰", PARTICLE_rain = "雨", PARTICLE_note = "音符", PARTICLE_confetti = "彩纸", PARTICLE_bat = "蝙蝠", PARTICLE_rune = "符文", PARTICLE_smoke = "烟雾",
	AMOUNT = "数量", SPEED = "速度", EVENTS = "获得经验时", GAINTEXT = "在经验条上方显示数值", GAINFLASH = "闪亮", LEVELBURST = "升级时放烟花",

	WHAT = "显示或隐藏", NO_PLACE = "九个位置都已占用。请先把其中一个设为“不显示”。",
	INFO_level = "等级", INFO_xp = "经验", INFO_percent = "百分比", INFO_left = "剩余经验", INFO_quest = "已完成的任务", INFO_rested = "休息", INFO_eta = "升级所需时间", INFO_rate = "每小时经验", INFO_session = "本次在线时间", INFO_levelTime = "本级用时", INFO_total = "总游戏时间", INFO_gained = "本次获得", INFO_gains = "升级所需次数",
	WHERE = "显示内容与位置", POS_tl = "上方左侧", POS_tc = "上方中间", POS_tr = "上方右侧", POS_il = "条内左侧", POS_ic = "条内中间", POS_ir = "条内右侧", POS_bl = "下方左侧", POS_bc = "下方中间", POS_br = "下方右侧",
	SHOW_none = "不显示", SHOW_level = "等级", SHOW_xp = "经验（剩余）", SHOW_xpShort = "经验，简短", SHOW_percent = "百分比", SHOW_percentQuest = "百分比（含已完成任务）", SHOW_left = "剩余经验", SHOW_session = "本次在线时间", SHOW_levelTime = "本级用时", SHOW_total = "总游戏时间", SHOW_eta = "升级所需时间", SHOW_rate = "每小时经验", SHOW_etaRate = "升级所需时间和每小时经验", SHOW_quest = "已完成的任务", SHOW_rested = "休息", SHOW_questRested = "已完成的任务和休息", SHOW_gains = "同样经验所需次数", SHOW_gained = "本次获得",
	FONT = "字体", FONTSIZE = "字号", OUTLINE = "描边", OUTLINE_none = "无", OUTLINE_shadow = "阴影", OUTLINE_thin = "细", OUTLINE_thick = "粗", TEXTHOVER = "仅在鼠标悬停时显示",
	FONT_default = "默认",

	MYDESIGNS = "我的设计", MYDESIGNS_EMPTY = "还没有保存任何内容。", DESIGN_NAME = "名称", SAVE = "保存", LOAD = "载入", DELETE = "删除", TOO_MANY = "最多可以保存 %d 个设计。",
	CODE = "分享你的设计", CODE_DESC = "点击输入框，用 Ctrl+C 复制代码。", IMPORT = "使用代码", IMPORT_DESC = "用 Ctrl+V 粘贴代码。它会替换当前外观，可以撤销。", IMPORT_OK = "设计已载入。", IMPORT_BAD = "这不是有效的 XP Atelier 代码。",

	BAR = "经验条", LOCK = "锁定经验条", LOCK_DESC = "锁定后无法移动，并且点击会穿透。", TOOLTIP = "鼠标悬停时显示详情", HIDEGAME = "隐藏魔兽世界默认经验条", HIDEGAME_DESC = "声望条也会一起隐藏，因为它们在游戏中是一体的。", ATMAX = "满级时也显示", OWNCHAR = "为此角色使用单独设计", OWNCHAR_DESC = "否则所有角色共用一个设计。",
	GUIDES = "移动时显示参考线", GUIDES_DESC = "经验条会吸附到中心、屏幕边缘和其他界面元素。按住 Shift 可暂时关闭。",
	POSITION = "位置", POS_X = "左右位置", POS_Y = "上下位置", CENTER = "居中", RESET_POS = "重置",
	TIMES = "时间与速度", RATE = "每小时经验的统计范围", RATE_0 = "本次在线", RATE_15 = "最近 15 分钟", RATE_30 = "最近 30 分钟", RATE_60 = "最近 1 小时", RESET_RELOAD = "/reload 后重新统计", RESET_SESSION = "立即重新统计", MINIMAP = "小地图按钮", RESET_ALL = "重置设计",

	SLASH_HELP = "命令：", SLASH_OPEN = "打开工作室", SLASH_LOCK = "锁定或解锁经验条", SLASH_RESET = "重新开始统计", LOCKED = "经验条已锁定。", UNLOCKED = "现在可以移动经验条。", SESSION_RESET = "已重新开始统计。",
}
for k, v in pairs(L) do ns.L[k] = v end
