-- A design is a flat table: every look and layout option of the bar with its limits.
local ADDON, ns = ...

ns.MEDIA = "Interface\\AddOns\\XPAtelier\\Media\\"
ns.TEX = ns.MEDIA .. "ui\\"
ns.LOGO = ns.MEDIA .. "logo.tga"
ns.VERSION = C_AddOns.GetAddOnMetadata(ADDON, "Version") or "?"

ns.SHAPES = { "square", "round", "cut", "scoop", "point" }
ns.FILLS = { "flat", "smooth", "gloss", "glass", "satin", "metal", "liquid", "clouds", "stars", "plasma", "crystal", "scales", "stripes", "carbon", "pixel", "lava", "waves", "honey", "wood", "marble", "bricks", "circuit", "zigzag", "dots", "nebula" }
ns.PARTICLES = { "none", "bubble", "dot", "spark4", "star", "heart", "snow", "leaf", "petal", "flame", "rain", "note", "confetti", "bat", "rune", "smoke" }
ns.BURSTS = { "spark4", "star", "heart", "confetti", "petal", "flame", "snow", "note" } -- what flies at a new level
ns.FIGURES = {
	"dragon", "owl", "cat", "fox", "wolf", "bear", "panda", "bunny", "unicorn", "frog", "penguin", "turtle", "octopus", "fish", "bee", "butterfly", "bat", "slime", "ghost", "alien", "robot", "mushroom", "cactus", "pumpkin",
	"sword", "axe", "hammer", "shield", "wand", "book", "orb", "potion", "crown", "gem", "coin", "chest", "gift", "anchor", "rocket", "planet", "sun", "moon", "star", "snowflake", "blossom", "flame", "bolt", "heart", "skull", "wing",
}
-- 3D figures: models that are already part of the game client, by display number.
ns.MODELS = { 4088, 1773, 1267, 7975, 9584, 9806, 7552, 9567, 10193, 5126, 13589, 2450, 4735, 1816, 7271, 4256, 9929, 1131, 12162, 12292, 12389, 7288, 6915, 6980 }
ns.SLOTS = { "tl", "tc", "tr", "il", "ic", "ir", "bl", "bc", "br" }
ns.TEXTS = { "none", "level", "xp", "xpShort", "percent", "percentQuest", "left", "session", "levelTime", "total", "eta", "rate", "etaRate", "quest", "rested", "questRested", "gains", "gained" }
-- What the texts can tell, each with a switch. The first text of an entry is used when it is switched on and not placed yet.
ns.INFOS = {
	{ "level", "level" }, { "xp", "xp", "xpShort" }, { "percent", "percentQuest", "percent" }, { "left", "left" },
	{ "quest", "quest", "questRested" }, { "rested", "rested", "questRested" }, { "eta", "eta", "etaRate" }, { "rate", "rate", "etaRate" },
	{ "session", "session" }, { "levelTime", "levelTime" }, { "total", "total" }, { "gained", "gained" }, { "gains", "gains" },
}
ns.MOVES = { "none", "bob", "breathe", "wiggle", "swing", "spin", "flip", "jump", "dance", "circle", "heartbeat", "shake" }
ns.FONTS = { "default", "friz", "arial", "morpheus", "skurri" }

local L = "layout" -- options that themes leave alone
local schema = {
	{ "width", "num", 720, 160, 1600, L }, { "height", "num", 34, 6, 80, L },
	{ "shape", ns.SHAPES, "round" }, { "rounding", "num", 100, 0, 100 }, { "ticks", "num", 0, 0, 20 },
	{ "fill1", "color", "5b5cffff" }, { "fill2", "color", "d65cffff" }, { "classColor", "bool", false },
	{ "quest", "color", "ff9a1fff" }, { "rested", "color", "3f8cff8c" }, { "bg", "color", "12101cd9" },
	{ "fill", "fill", "liquid" }, { "fillFit", { "tile", "cover", "stretch" }, "tile" }, { "fillPos", "num", 50, 0, 100 }, { "sheen", "num", 45, 0, 100 },
	{ "border", "num", 2, 0, 8 }, { "borderColor", "color", "2c2745ff" },
	{ "shadow", "num", 10, 0, 30 }, { "shadowAlpha", "num", 70, 0, 100 }, { "shadowY", "num", -3, -15, 15 },
	{ "glow", "num", 0, 0, 30 }, { "glowColor", "color", "a45cffff" },
	{ "spark", "num", 80, 0, 100 },
	{ "figL", "figure", "none" }, { "figR", "figure", "none" }, { "figRun", "figure", "none" },
	{ "figLSize", "num", 64, 16, 160 }, { "figRSize", "num", 64, 16, 160 }, { "figRunSize", "num", 44, 16, 160 },
	{ "figLX", "num", 0, -100, 100 }, { "figRX", "num", 0, -100, 100 }, { "figRunX", "num", 0, -100, 100 },
	{ "figLY", "num", 0, -100, 100 }, { "figRY", "num", 0, -100, 100 }, { "figRunY", "num", 0, -100, 100 },
	{ "figLFlip", "bool", false }, { "figRFlip", "bool", true }, { "figRunFlip", "bool", false },
	{ "figLMove", ns.MOVES, "breathe" }, { "figRMove", ns.MOVES, "breathe" }, { "figRunMove", ns.MOVES, "bob" },
	{ "flow", "num", 30, 0, 100 }, { "shine", "num", 0, 0, 100 }, { "pulse", "num", 0, 0, 100 }, { "rainbow", "num", 0, 0, 100 },
	{ "orbit", "num", 0, 0, 100 }, { "trail", "num", 0, 0, 100 }, { "flicker", "num", 0, 0, 100 }, { "questPulse", "num", 0, 0, 100 }, { "burst", ns.BURSTS, "spark4" },
	{ "particle", ns.PARTICLES, "none" }, { "particles", "num", 12, 1, 30 }, { "particleSpeed", "num", 40, 5, 100 }, { "particleColor", "color", "ffffffb3" },
	{ "gainText", "bool", true, nil, nil, L }, { "gainFlash", "bool", true, nil, nil, L }, { "levelBurst", "bool", true, nil, nil, L },
	{ "tl", ns.TEXTS, "levelTime", nil, nil, L }, { "tc", ns.TEXTS, "none", nil, nil, L }, { "tr", ns.TEXTS, "session", nil, nil, L },
	{ "il", ns.TEXTS, "level", nil, nil, L }, { "ic", ns.TEXTS, "xp", nil, nil, L }, { "ir", ns.TEXTS, "percentQuest", nil, nil, L },
	{ "bl", ns.TEXTS, "etaRate", nil, nil, L }, { "bc", ns.TEXTS, "none", nil, nil, L }, { "br", ns.TEXTS, "questRested", nil, nil, L },
	{ "font", "font", "default", nil, nil, L }, { "fontSize", "num", 14, 8, 32, L }, { "outline", { "shadow", "none", "thin", "thick" }, "thin", nil, nil, L },
	{ "textColor", "color", "ffffffff" }, { "textHover", "bool", false, nil, nil, L },
}

for _, info in ipairs(ns.INFOS) do schema[#schema + 1] = { "show" .. info[1], "bool", true, nil, nil, L } end

local D = { current = {}, schema = {}, order = {} }
ns.Design = D
for _, s in ipairs(schema) do
	D.schema[s[1]] = { kind = s[2], default = s[3], min = s[4], max = s[5], layout = s[6] ~= nil }
	D.order[#D.order + 1] = s[1]
end

local function has(list, v)
	for _, x in ipairs(list) do if x == v then return true end end
	return false
end

-- Own pictures: "g:<id>", or "gs:<id>" from GifStrike
local function own(v) return type(v) == "string" and #v < 50 and v:match("^gs?:[a-z0-9_]+$") end

-- Figures: "none", "a:<drawing>", "m:<display number>", "c:<creature number>", "u:player", "u:pet", own pictures
local function figure(v)
	if type(v) ~= "string" then return end
	if v == "none" or v == "u:player" or v == "u:pet" or own(v) then return v end
	local art, kind, number = v:match("^a:(%w+)$"), v:match("^([mc]):(%d+)$")
	number = tonumber(number)
	if art and has(ns.FIGURES, art) then return v end
	if number and number > 0 and number < 10000000 then return ("%s:%d"):format(kind, number) end
end

-- The value if it is allowed, a number moved into its limits, or nil
function D:Check(key, v)
	local s = self.schema[key]
	if not s or v == nil then return end
	local kind = s.kind
	if type(kind) == "table" then return has(kind, v) and v or nil end
	if kind == "num" then
		v = tonumber(v)
		if not v or v ~= v then return end
		return math.max(s.min, math.min(s.max, math.floor(v + 0.5)))
	elseif kind == "bool" then
		if type(v) == "boolean" then return v end
	elseif kind == "color" then
		if type(v) == "string" and #v == 8 and v:match("^%x+$") then return v:lower() end
	elseif kind == "figure" then
		return figure(v)
	elseif kind == "fill" then
		if has(ns.FILLS, v) or own(v) then return v end
	elseif kind == "font" then
		if type(v) == "string" and #v < 100 and (has(ns.FONTS, v) or v:match("^lsm:.")) then return v end
	end
end

-- A complete, valid design made from whatever is in t
function D:Clean(t)
	local out = {}
	for key, s in pairs(self.schema) do
		local v
		if type(t) == "table" then v = self:Check(key, t[key]) end
		if v == nil then v = s.default end
		out[key] = v
	end
	return out
end

--------------------------------------------------------------------------------
-- Colours: "rrggbbaa"
--------------------------------------------------------------------------------

local cache = {}
function ns.RGBA(hex)
	local c = cache[hex]
	if not c then
		c = {}
		for i = 1, 4 do c[i] = tonumber(hex:sub(i * 2 - 1, i * 2), 16) / 255 end
		cache[hex] = c
	end
	return c[1], c[2], c[3], c[4]
end
function ns.Hex(r, g, b, a)
	local function n(v) return math.floor(math.max(0, math.min(1, v or 1)) * 255 + 0.5) end
	return ("%02x%02x%02x%02x"):format(n(r), n(g), n(b), n(a))
end

--------------------------------------------------------------------------------
-- Changing the design, with undo
--------------------------------------------------------------------------------

local undo, lastKey, lastTime = {}, nil, 0
local function copy(t)
	local out = {}
	for k, v in pairs(t) do out[k] = v end
	return out
end

function D:Remember(key)
	local now = GetTime()
	-- Dragging a slider counts as one step.
	if key and key == lastKey and now - lastTime < 1.5 then lastTime = now return end
	lastKey, lastTime = key, now
	undo[#undo + 1] = copy(self.current)
	if #undo > 30 then table.remove(undo, 1) end
end
function D:CanUndo() return #undo > 0 end
function D:Undo()
	local t = table.remove(undo)
	if t then self:Replace(t) end
	lastKey = nil
end

-- Keeps the same table: it is the one the game saves.
function D:Replace(t)
	local clean = self:Clean(t)
	for k in pairs(self.current) do self.current[k] = nil end
	for k, v in pairs(clean) do self.current[k] = v end
	ns.Touch()
end

function D:Set(key, v)
	v = self:Check(key, v)
	if v == nil or v == self.current[key] then return end
	self:Remember(key)
	self.current[key] = v
	ns.Touch()
end

-- Several options in one step
function D:Apply(values)
	self:Remember()
	for k, v in pairs(values) do
		v = self:Check(k, v)
		if v ~= nil then self.current[k] = v end
	end
	ns.Touch()
end

-- The texts: is this information visible somewhere?
local function find(list, v) for i = 2, #list do if list[i] == v then return true end end end
function D:Shows(info)
	if not self.current["show" .. info[1]] then return false end
	for _, slot in ipairs(ns.SLOTS) do if find(info, self.current[slot]) then return true end end
	return false
end
-- Switches it on or off. False if there is no free place for it.
function D:Show(info, on)
	local key = "show" .. info[1]
	if not on then self:Apply({ [key] = false }) return true end
	local free, unused
	for _, slot in ipairs({ "tl", "tr", "bl", "br", "tc", "bc", "il", "ir", "ic" }) do
		local text, visible = self.current[slot], false
		if find(info, text) then self:Apply({ [key] = true }) return true end
		if text == "none" then free = free or slot end
		for _, other in ipairs(ns.INFOS) do if find(other, text) and self.current["show" .. other[1]] then visible = true end end
		if not visible then unused = unused or slot end
	end
	free = free or unused
	if not free then return false end
	self:Apply({ [key] = true, [free] = info[2] })
	return true
end
-- Puts a text in a place. What it tells is switched on.
function D:Place(slot, text)
	local values = { [slot] = text }
	for _, info in ipairs(ns.INFOS) do if find(info, text) then values["show" .. info[1]] = true end end
	self:Apply(values)
end

-- A theme changes the look. Size and texts stay as the player set them.
function D:Themed(theme, base)
	local out = copy(base or self.current)
	for key, s in pairs(self.schema) do
		if not s.layout then
			local v = theme.look[key]
			if v == nil then v = s.default end
			out[key] = v
		end
	end
	return out
end
function D:UseTheme(theme)
	self:Remember()
	self:Replace(self:Themed(theme))
end

--------------------------------------------------------------------------------
-- Sharing: only what differs from the default, as plain text. Nothing in it is ever run as code.
--------------------------------------------------------------------------------

local HEAD = "XPA1:"
function D:Export(t)
	local out = {}
	for _, key in ipairs(self.order) do
		local v = (t or self.current)[key]
		if v ~= self.schema[key].default then
			v = tostring(v):gsub("[^%w%.%-:]", function(c) return ("%%%02x"):format(c:byte()) end)
			out[#out + 1] = key .. "=" .. v
		end
	end
	return HEAD .. table.concat(out, ";")
end

function D:Import(text)
	text = (text or ""):gsub("%s+", "")
	if text:sub(1, #HEAD) ~= HEAD or #text > 5000 then return end
	local out = {}
	for part in text:sub(#HEAD + 1):gmatch("[^;]+") do
		local key, v = part:match("^(%w+)=(.*)$")
		if not key then return end
		v = v:gsub("%%(%x%x)", function(h) return string.char(tonumber(h, 16)) end)
		local s = self.schema[key]
		if s and s.kind == "bool" then v = v == "true" end
		if s then out[key] = v end -- options of a newer version are skipped
	end
	return self:Clean(out)
end
