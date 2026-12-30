-- Start-up, the bar on the screen, slash commands, minimap button.
local ADDON, ns = ...

local D, S = ns.Design, ns.Stats
local bar, ready
local HOME = { x = 0, y = -300 } -- from the middle of the screen

local function say(text) print("|cffb07dffXP Atelier:|r " .. text) end
ns.Say = say

--------------------------------------------------------------------------------
-- Saved data
--------------------------------------------------------------------------------

local SETTINGS = { locked = true, guides = true, tooltip = true, hideGameBar = true, atMax = false, rateWindow = 0, resetReload = false, minimap = true, minimapAngle = 215, wowFolder = "" }

local function number(v, default) return type(v) == "number" and v == v and v or default end

local function load()
	ns.Own:Load()
	ns.firstRun = type(XPAtelierDB) ~= "table"
	if ns.firstRun then XPAtelierDB = {} end
	if type(XPAtelierCharDB) ~= "table" then XPAtelierCharDB = {} end
	ns.db, ns.char = XPAtelierDB, XPAtelierCharDB
	for k, v in pairs(SETTINGS) do if type(ns.db[k]) ~= type(v) then ns.db[k] = v end end
	ns.db.hideGame = nil -- up to 1.2.0, off unless changed
	local p = type(ns.db.pos) == "table" and ns.db.pos or {}
	ns.db.pos = { x = number(p.x, HOME.x), y = number(p.y, HOME.y) }
	ns.db.design = D:Clean(ns.db.design or { shape = "round", glow = 8, glowColor = "8a5cff80", shine = 30 })
	if type(ns.char.design) == "table" then ns.char.design = D:Clean(ns.char.design) else ns.char.design = nil end
	local saved = {}
	for _, s in ipairs(type(ns.db.saved) == "table" and ns.db.saved or {}) do
		if type(s) == "table" and type(s.name) == "string" then saved[#saved + 1] = { name = s.name, design = D:Clean(s.design) } end
	end
	ns.db.saved = saved
	D.current = ns.char.design or ns.db.design
	local s = ns.char.session
	if type(s) ~= "table" or not number(s.start) or not number(s.gained) or type(s.log) ~= "table" or s.start > GetServerTime() then S:NewSession() end
end

function ns.OwnDesign(on)
	if on then
		ns.char.design = D:Clean(D.current)
		D.current = ns.char.design
	else
		ns.char.design = nil
		D.current = ns.db.design
	end
	ns.Touch()
end

--------------------------------------------------------------------------------
-- The bar
--------------------------------------------------------------------------------

local function tooltip(owner, anchor, clicks)
	local d, L = S:Tick(), ns.L
	GameTooltip:SetOwner(owner, anchor)
	GameTooltip:SetText(clicks and "XP Atelier" or L.TXT_LEVEL:format(d.level or 0), 1, 1, 1)
	local function line(a, b) GameTooltip:AddDoubleLine(a, b, 0.75, 0.75, 0.85, 1, 1, 1) end
	if d.xp and not d.atMax then
		line(L.TIP_XP, ns.Group(d.xp) .. " / " .. ns.Group(d.max))
		line(L.TIP_LEFT, ns.Group(d.left))
		line(L.TIP_QUEST:format(d.questReady or 0), ns.Group(d.quest))
		line(L.TIP_QUESTALL, ns.Group(d.questAll))
		line(L.TIP_RESTED, ns.Group(d.rested))
		line(L.TIP_GAINED, ns.Group(d.gained))
		line(L.TIP_RATE, ns.Group(d.rate))
		line(L.TIP_ETA, ns.Clock(d.eta))
	end
	if clicks then
		GameTooltip:AddLine(L.TIP_CLICK, 0.69, 0.49, 1)
		GameTooltip:AddLine(L.TIP_RIGHT, 0.69, 0.49, 1)
	end
	GameTooltip:Show()
end

local function place()
	bar:ClearAllPoints()
	bar:SetPoint("CENTER", UIParent, "CENTER", ns.db.pos.x, ns.db.pos.y)
end
function ns.Place(x, y)
	ns.db.pos.x, ns.db.pos.y = x or ns.db.pos.x, y or ns.db.pos.y
	place()
end
function ns.Home() ns.Place(HOME.x, HOME.y) end

-- Hides the bar of the game. Its frame may not be touched in combat.
local hidden, waiting
local function gameBar()
	local f = StatusTrackingBarManager
	if not f or (not ns.db.hideGameBar and not hidden) then return end
	if InCombatLockdown() then waiting = true return end
	if ns.db.hideGameBar then f:Hide() hidden = true else f:Show() hidden = false end
end

-- The bar can also be moved while the studio is open.
local function movable() return not ns.db.locked or ns.UI.IsOpen() end

function ns.UpdateSettings()
	if not bar then return end
	local locked = not movable()
	bar:SetShown(ns.db.atMax or not S.data.atMax or not locked)
	bar.handle:SetShown(not locked)
	-- Locked: the mouse is noticed, but clicks go through to the game.
	bar:EnableMouse(not locked)
	if locked and (ns.db.tooltip or D.current.textHover) and bar.SetMouseMotionEnabled then bar:SetMouseMotionEnabled(true) end
	gameBar()
end

local function createBar()
	bar = ns.CreateBar(UIParent)
	ns.bar = bar
	bar:SetFrameStrata("LOW")
	bar:SetClampedToScreen(true)
	bar:RegisterForDrag("LeftButton")
	bar.handle = ns.UI.Text(bar.front, 11, ns.UI.Colors.accent, "CENTER")
	bar.handle:SetText(ns.L.DRAG)
	bar:SetScript("OnDragStart", function(self) if movable() then ns.Guides:Start(self) end end)
	bar:SetScript("OnDragStop", function() ns.Guides:Stop() end)
	bar:SetScript("OnHide", function() ns.Guides:Stop() end)
	bar:SetScript("OnEnter", function(self)
		self.hover = true
		self:HoverTexts()
		if ns.db.tooltip and not ns.Guides.bar then tooltip(self, "ANCHOR_TOP") end
	end)
	bar:SetScript("OnLeave", function(self) self.hover = nil self:HoverTexts() GameTooltip:Hide() end)
	place()
end

local function draw()
	bar:Apply(D.current)
	bar.handle:ClearAllPoints()
	bar.handle:SetPoint("TOP", bar, "BOTTOM", 0, -(D.current.border + D.current.fontSize + 12))
	ns.UpdateSettings()
	if ns.UI.Refresh then ns.UI.Refresh() end
end

-- Many changes in one frame, for example while dragging a slider, are drawn once.
local dirty
function ns.Touch()
	if dirty or not ready then return end
	dirty = true
	C_Timer.After(0, function() dirty = nil draw() end)
end

local function update(instant)
	local gain, up = S:ReadXP()
	bar:SetData(S:Tick(), instant, up)
	if gain > 0 and not instant then bar:Gain(gain) end
	if up and not instant then bar:Burst() end
	bar:SetShown(ns.db.atMax or not S.data.atMax or movable())
end

function ns.NewSession()
	S:NewSession()
	update(true)
end

--------------------------------------------------------------------------------
-- Minimap button and the add-on list next to the minimap
--------------------------------------------------------------------------------

local function toggleLock()
	ns.db.locked = not ns.db.locked
	ns.UpdateSettings()
	say(ns.db.locked and ns.L.LOCKED or ns.L.UNLOCKED)
	if ns.UI.Refresh then ns.UI.Refresh() end
end
local function click(mouse) if mouse == "RightButton" then toggleLock() else ns.UI.ToggleWindow() end end

local button
function ns.UpdateMinimap()
	if not Minimap then return end
	local function set()
		local a, r = math.rad(ns.db.minimapAngle), Minimap:GetWidth() / 2 + 8
		button:ClearAllPoints()
		button:SetPoint("CENTER", Minimap, "CENTER", math.cos(a) * r, math.sin(a) * r)
	end
	if not button then
		if not ns.db.minimap then return end
		button = CreateFrame("Button", "XPAtelierMinimapButton", Minimap)
		button:SetSize(28, 28)
		button:SetFrameStrata("MEDIUM")
		button:SetFrameLevel(8)
		button:RegisterForClicks("LeftButtonUp", "RightButtonUp")
		button:RegisterForDrag("LeftButton")
		local icon = button:CreateTexture(nil, "ARTWORK")
		icon:SetTexture(ns.LOGO)
		icon:SetAllPoints()
		button:SetScript("OnClick", function(_, mouse) click(mouse) end)
		button:SetScript("OnEnter", function(self) tooltip(self, "ANCHOR_LEFT", true) end)
		button:SetScript("OnLeave", function() GameTooltip:Hide() end)
		button:SetScript("OnDragStart", function(self)
			self:SetScript("OnUpdate", function()
				local s, x, y = Minimap:GetEffectiveScale(), GetCursorPosition()
				local mx, my = Minimap:GetCenter()
				ns.db.minimapAngle = math.deg(math.atan2(y / s - my, x / s - mx)) % 360
				set()
			end)
		end)
		button:SetScript("OnDragStop", function(self) self:SetScript("OnUpdate", nil) end)
	end
	button:SetShown(ns.db.minimap)
	set()
end

function XPAtelier_OnCompartmentClick(_, mouse) click(mouse) end
function XPAtelier_OnCompartmentEnter(_, owner) tooltip(owner, "ANCHOR_LEFT", true) end
function XPAtelier_OnCompartmentLeave() GameTooltip:Hide() end

--------------------------------------------------------------------------------
-- Slash commands
--------------------------------------------------------------------------------

SLASH_XPATELIER1, SLASH_XPATELIER2 = "/xpa", "/xpatelier"
SlashCmdList.XPATELIER = function(input)
	local command = (input or ""):match("^%s*(%S*)"):lower()
	if command == "" then
		ns.UI.ToggleWindow()
	elseif command == "lock" then
		toggleLock()
	elseif command == "reset" then
		ns.NewSession()
		say(ns.L.SESSION_RESET)
	else
		say(ns.L.SLASH_HELP)
		for _, c in ipairs({ { "/xpa", ns.L.SLASH_OPEN }, { "/xpa lock", ns.L.SLASH_LOCK }, { "/xpa reset", ns.L.SLASH_RESET } }) do
			print("  |cffb07dff" .. c[1] .. "|r " .. c[2])
		end
	end
end

--------------------------------------------------------------------------------
-- Start
--------------------------------------------------------------------------------

-- Opens the studio once after the installation, and the news once after each update. Never in combat.
local function welcome()
	if ns.db.seen == ns.VERSION then return end
	if InCombatLockdown() then
		C_Timer.After(3, welcome)
		return
	end
	ns.db.seen = ns.VERSION
	ns.UI.Open(ns.firstRun and "themes" or "news")
end

local questsSoon
local function quests()
	if questsSoon then return end
	questsSoon = true
	C_Timer.After(0.5, function()
		questsSoon = nil
		S:ScanQuests()
		update()
	end)
end

local boot = CreateFrame("Frame")
boot:RegisterEvent("ADDON_LOADED")
boot:RegisterEvent("PLAYER_ENTERING_WORLD")
local events = {}
boot:SetScript("OnEvent", function(self, event, ...) events[event](self, ...) end)

function events.ADDON_LOADED(self, name)
	if name ~= ADDON then return end
	self:UnregisterEvent("ADDON_LOADED")
	load()
end

function events.PLAYER_ENTERING_WORLD(self, login, reload)
	if ready then -- a loading screen
		gameBar()
		bar:Reload()
		quests()
		return
	end
	ready = true
	if login or (reload and ns.db.resetReload) then S:NewSession() end
	createBar()
	S:ScanQuests()
	update(true)
	draw()
	ns.UpdateMinimap()
	for _, e in ipairs({ "PLAYER_XP_UPDATE", "PLAYER_LEVEL_UP", "UPDATE_EXHAUSTION", "QUEST_LOG_UPDATE", "TIME_PLAYED_MSG", "PLAYER_REGEN_ENABLED" }) do self:RegisterEvent(e) end
	self:RegisterUnitEvent("UNIT_MODEL_CHANGED", "player", "pet")
	S:AskPlayed()
	C_Timer.NewTicker(1, function() bar:SetData(S:Tick()) end)
	C_Timer.After(2, welcome)
end

function events.PLAYER_XP_UPDATE() update() end
function events.PLAYER_LEVEL_UP(_, level) S:LevelUp(level) update() end
function events.UPDATE_EXHAUSTION() update() end
function events.QUEST_LOG_UPDATE() quests() end
function events.TIME_PLAYED_MSG(_, total, level) S:Played(total, level) update() end
function events.UNIT_MODEL_CHANGED() bar:Reload() end
function events.PLAYER_REGEN_ENABLED() if waiting then waiting = nil gameBar() end end
