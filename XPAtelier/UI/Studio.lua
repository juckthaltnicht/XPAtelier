-- The studio: a live preview on top, pages with pictures below.
local _, ns = ...

local UI, D = ns.UI, ns.Design
local C = UI.Colors
local L -- set when the window is built
local W, H, NAV, TOP, STAGE = 940, 680, 190, 50, 176
local PW, PH = W - NAV, H - TOP - STAGE
local PAD, INNER = 20, W - NAV - 40 -- width of a page's content
local PAGES = { "themes", "shape", "color", "material", "frame", "figure", "own", "motion", "text", "share", "gear", "news" }

local window, stage
local pages, builders = {}, {}

local function get(key) return function() return D.current[key] end end
local function set(key) return function(v) D:Set(key, v) end end

function UI.IsOpen() return window ~= nil and window:IsShown() end

function UI.Refresh()
	if not UI.IsOpen() then return end
	window:Update()
	stage:Update()
	pages[UI.page]:Refresh()
end

--------------------------------------------------------------------------------
-- Pages: a scrolling column of rows; rows can hide themselves
--------------------------------------------------------------------------------

local function newPage()
	local page = CreateFrame("Frame", nil, window)
	page:SetSize(PW, PH)
	page:SetPoint("BOTTOMRIGHT")
	local area = UI.Scroll(page, PW - PAD - 6, PH - 14)
	area:SetPoint("TOPLEFT", PAD, -10)
	page.area = area
	local rows = {}
	page.rows = rows

	local function row(h, visible)
		local r = CreateFrame("Frame", nil, area.child)
		r:SetSize(INNER, h)
		r.visible, r.h, r.parts = visible, h, {}
		function r:Refresh() for _, p in ipairs(self.parts) do p:Refresh() end end
		rows[#rows + 1] = r
		return r
	end
	local function label(r, text, desc, right)
		local t = UI.Text(r, 12)
		t:SetPoint("LEFT", 0, desc and 9 or 0) t:SetPoint("RIGHT", -right, desc and 9 or 0)
		t:SetWordWrap(false)
		t:SetText(text)
		if desc then
			local s = UI.Text(r, 10.5, C.muted)
			s:SetPoint("LEFT", 0, -9) s:SetPoint("RIGHT", -right, -9)
			s:SetWordWrap(false)
			s:SetText(desc)
		end
	end
	local function part(r, p, point, x)
		p:SetPoint(point, x or 0, 0)
		r.parts[#r.parts + 1] = p
		return p
	end
	page.Row, page.Label, page.Part = function(_, ...) return row(...) end, label, part

	function page:Header(text, visible)
		local r = row(36, visible)
		local t = UI.Text(r, 11, C.accent)
		t:SetPoint("BOTTOMLEFT", 0, 8)
		t:SetWordWrap(false)
		t:SetText(text)
		local line = r:CreateTexture(nil, "ARTWORK")
		line:SetColorTexture(C.line[1], C.line[2], C.line[3])
		line:SetHeight(1)
		line:SetPoint("BOTTOMLEFT", t, "BOTTOMRIGHT", 10, 5) line:SetPoint("BOTTOMRIGHT", 0, 13)
	end
	function page:Note(text, visible, lines)
		local r = row(6 + (lines or 1) * 14, visible)
		local t = UI.Text(r, 10.5, C.muted)
		t:SetPoint("TOPLEFT", 0, -2)
		t:SetWidth(INNER)
		t:SetText(text)
		return t
	end
	function page:Slider(text, low, high, getter, setter, visible)
		local r = row(32, visible)
		label(r, text, nil, 330)
		part(r, UI.Slider(r, 270, low, high, getter, setter), "RIGHT", -46)
	end
	-- A slider for an option of the design, with the limits of the schema
	function page:Option(text, key, visible, low, high)
		local s = D.schema[key]
		self:Slider(text, low or s.min, high or s.max, get(key), set(key), visible)
	end
	function page:Toggle(text, desc, getter, setter, visible)
		local r = row(desc and 44 or 32, visible)
		label(r, text, desc, 60)
		part(r, UI.Toggle(r, getter, setter), "RIGHT")
	end
	function page:Dropdown(text, items, getter, setter, visible)
		local r = row(36, visible)
		label(r, text, nil, 330)
		part(r, UI.Dropdown(r, 316, items, getter, setter), "RIGHT")
	end
	-- Colour field, with opacity if asked for
	function page:Color(text, key, opacity, visible)
		local r = row(34, visible)
		label(r, text, nil, 400)
		part(r, UI.Swatch(r, get(key), function(hex)
			D:Set(key, opacity and hex or hex:sub(1, 6) .. D.current[key]:sub(7, 8))
		end), "RIGHT")
		if opacity then
			part(r, UI.Slider(r, 170, 0, 100, function()
				local _, _, _, a = ns.RGBA(D.current[key])
				return math.floor(a * 100 + 0.5)
			end, function(v)
				D:Set(key, D.current[key]:sub(1, 6) .. ("%02x"):format(math.floor(v * 2.55 + 0.5)))
			end), "RIGHT", -106)
			local t = UI.Text(r, 11, C.muted, "RIGHT")
			t:SetPoint("RIGHT", -286, 0)
			t:SetText(L.OPACITY)
		end
	end
	function page:Buttons(list, visible)
		local r, x = row(44, visible), 0
		for _, o in ipairs(list) do
			local b = UI.Button(r, o)
			b:SetPoint("LEFT", x, 0)
			x = x + b:GetWidth() + 8
		end
		return r
	end

	-- An address for the browser. The game lets no add-on open a page or fill the clipboard,
	-- so the button selects the text for Ctrl+C.
	function page:Link(address, name)
		local r = row(42)
		local e = UI.Edit(r, INNER - 208)
		e:SetPoint("LEFT")
		e:SetText(address)
		e:SetCursorPosition(0)
		e:SetScript("OnTextChanged", function(self, user) if user then self:SetText(address) self:HighlightText() end end)
		e:HookScript("OnEditFocusGained", function(self) self:HighlightText() end)
		local b
		b = UI.Button(r, { text = name or L.COPY, style = "primary", width = 200, click = function()
			e:SetFocus()
			e:HighlightText()
			b.label:SetText(L.COPY_NOW)
		end })
		b:SetPoint("RIGHT")
		e:HookScript("OnEditFocusLost", function() b.label:SetText(name or L.COPY) end)
		return function(new)
			address = new
			e:SetText(new)
			e:SetCursorPosition(0)
		end
	end

	-- Pictures to choose from. o: items, columns, height, text(item), draw(tile, item) once,
	-- update(tile, item) on every change, chosen(item), pick(item)
	function page:Tiles(o)
		local gap = 8
		local count = #o.items
		local wide = math.floor((INNER - gap * (o.columns - 1)) / o.columns)
		local r = row(math.ceil(count / o.columns) * (o.height + gap) + 4, o.visible)
		for i, item in ipairs(o.items) do
			local b = CreateFrame("Button", nil, r)
			b:SetSize(wide, o.height)
			b:SetPoint("TOPLEFT", ((i - 1) % o.columns) * (wide + gap), -math.floor((i - 1) / o.columns) * (o.height + gap))
			local fill, border = UI.Fill(b, C.card), UI.Border(b, C.line)
			local name = o.text and o.text(item)
			if name then
				b.label = UI.Text(b, 11, C.muted, "CENTER")
				b.label:SetPoint("BOTTOMLEFT", 4, 7) b.label:SetPoint("BOTTOMRIGHT", -4, 7)
				b.label:SetWordWrap(false)
				b.label:SetText(name)
				UI.Fit(b.label, wide - 8)
			end
			b.wide = wide
			o.draw(b, item)
			function b:Refresh()
				local on = o.chosen and o.chosen(item)
				border:SetVertexColor(unpack(on and C.accent or C.line))
				if self.label then self.label:SetTextColor(unpack(on and C.text or C.muted)) end
				if o.update then o.update(self, item) end
			end
			b:SetScript("OnEnter", function() fill:SetVertexColor(unpack(C.hover)) end)
			b:SetScript("OnLeave", function() fill:SetVertexColor(unpack(C.card)) end)
			b:SetScript("OnClick", function() UI.Click() o.pick(item) UI.Refresh() end)
			r.parts[#r.parts + 1] = b
		end
	end

	function page:Refresh()
		local y = 0
		for _, r in ipairs(rows) do
			local show = not r.visible or r.visible()
			r:SetShown(show and true or false)
			if show then
				r:ClearAllPoints()
				r:SetPoint("TOPLEFT", 0, -y)
				y = y + r.h
				r:Refresh()
			end
		end
		area:SetContentHeight(y + 14)
	end
	return page
end

-- A small still bar inside a tile
local function miniBar(tile, height, y, margin, demo)
	local bar = ns.CreateBar(tile, true)
	bar:SetPoint("CENTER", 0, y)
	bar.wide, bar.tall = tile.wide - margin * 2, height
	bar.data = demo or ns.DEMO
	tile.bar = bar
	return bar
end
local function drawMini(bar, design, figures)
	bar:Apply(design, bar.wide, bar.tall, figures)
	bar:SetData(bar.data, true)
end
-- The current design with a few other values
local function variant(values)
	local t = {}
	for k, v in pairs(D.current) do t[k] = values[k] == nil and v or values[k] end
	return t
end

--------------------------------------------------------------------------------
-- Themes, shape, colours, material
--------------------------------------------------------------------------------

function builders.themes(page)
	page:Note(L.HINT_themes)
	local base = D:Clean({ height = 34 })
	local designs = {}
	for _, t in ipairs(ns.THEMES) do designs[t] = D:Clean(D:Themed(t, base)) end
	page:Tiles({
		items = ns.THEMES, columns = 4, height = 92,
		text = function(t) return L["THEME_" .. t.id] end,
		draw = function(tile, t) drawMini(miniBar(tile, 19, 8, 26), designs[t], true) end,
		chosen = function(t)
			for key, s in pairs(D.schema) do if not s.layout and D.current[key] ~= designs[t][key] then return false end end
			return true
		end,
		pick = function(t) D:UseTheme(t) end,
	})
end

function builders.shape(page)
	page:Tiles({
		items = ns.SHAPES, columns = 5, height = 76,
		text = function(id) return L["SHAPE_" .. id] end,
		draw = function(tile) miniBar(tile, 24, 8, 16) end,
		update = function(tile, id) drawMini(tile.bar, variant({ shape = id, rounding = id == "scoop" and 50 or math.max(50, D.current.rounding), ticks = 0 })) end,
		chosen = function(id) return D.current.shape == id end,
		pick = function(id) D:Apply({ shape = id, rounding = id == "scoop" and math.min(50, math.max(20, D.current.rounding)) or D.current.rounding == 0 and 60 or D.current.rounding }) end,
	})
	page:Option(L.ROUNDING, "rounding", function() return D.current.shape ~= "square" end)
	page:Header(L.SIZE)
	page:Option(L.WIDTH, "width")
	page:Option(L.HEIGHT, "height")
	page:Option(L.TICKS, "ticks")
end

function builders.color(page)
	local keys = { "fill1", "fill2", "quest", "rested", "bg" }
	local function values(p)
		local t = { rainbow = 0, classColor = false }
		for i, key in ipairs(keys) do t[key] = p[i] end
		return t
	end
	page:Header(L.PALETTES)
	page:Tiles({
		items = ns.PALETTES, columns = 6, height = 46,
		draw = function(tile) miniBar(tile, 18, 0, 12) end,
		update = function(tile, p) drawMini(tile.bar, variant(values(p))) end,
		chosen = function(p)
			for i, key in ipairs(keys) do if D.current[key] ~= p[i] then return false end end
			return true
		end,
		pick = function(p) D:Apply(values(p)) end,
	})
	page:Header(L.OWN_COLORS)
	page:Toggle(L.CLASSCOLOR, nil, get("classColor"), set("classColor"))
	local own = function() return not D.current.classColor end
	page:Color(L.FILL1, "fill1", false, own)
	page:Color(L.FILL2, "fill2", false, own)
	page:Color(L.QUEST, "quest", true)
	page:Color(L.RESTED, "rested", true)
	page:Color(L.BG, "bg", true)
	page:Color(L.TEXTCOLOR, "textColor")
end

function builders.material(page)
	page:Tiles({
		items = ns.FILLS, columns = 5, height = 74,
		text = function(id) return L["FILL_" .. id] end,
		draw = function(tile) miniBar(tile, 26, 8, 14) end,
		update = function(tile, id) drawMini(tile.bar, variant({ fill = id, ticks = 0 })) end,
		chosen = function(id) return D.current.fill == id end,
		pick = function(id) D:Set("fill", id) end,
	})
	page:Option(L.SHEEN, "sheen")
	page:Option(L.SPARK, "spark")
end

--------------------------------------------------------------------------------
-- Border, shadow, glow
--------------------------------------------------------------------------------

function builders.frame(page)
	page:Header(L.BORDER)
	page:Option(L.THICKNESS, "border")
	page:Color(L.COLOR, "borderColor", true)
	page:Header(L.SHADOW)
	page:Option(L.SIZE, "shadow")
	page:Option(L.STRENGTH, "shadowAlpha")
	page:Option(L.MOVE_Y, "shadowY")
	page:Header(L.GLOW)
	page:Option(L.SIZE, "glow")
	page:Color(L.COLOR, "glowColor", true)
	page:Option(L.PULSE, "pulse")
end

--------------------------------------------------------------------------------
-- Figures
--------------------------------------------------------------------------------

local slot = "figL"
UI.Slot = function(id) slot = id UI.Refresh() end -- also used for the pictures of the CurseForge page

local function tabs(page, items, text, chosen, pick)
	local r, x = page:Row(42), 0
	for _, item in ipairs(items) do
		local b = CreateFrame("Button", nil, r)
		b:SetSize(math.floor((INNER - 8 * (#items - 1)) / #items), 32)
		b:SetPoint("LEFT", x, 0)
		x = x + b:GetWidth() + 8
		local fill = UI.Fill(b, C.card)
		local border = UI.Border(b, C.line)
		local t = UI.Text(b, 12, C.text, "CENTER")
		t:SetPoint("CENTER")
		t:SetText(text(item))
		function b:Refresh()
			local on = chosen(item)
			fill:SetVertexColor(unpack(on and C.accent or C.card))
			border:SetVertexColor(unpack(on and C.accent or C.line))
			t:SetTextColor(unpack(on and C.ink or C.text))
		end
		b:SetScript("OnClick", function() UI.Click() pick(item) end)
		r.parts[#r.parts + 1] = b
	end
end

function builders.figure(page)
	tabs(page, { "figL", "figR", "figRun" }, function(id) return L["SLOT_" .. id] end, function(id) return slot == id end, UI.Slot)
	local function value(suffix) return function() return D.current[slot .. (suffix or "")] end end
	local function change(suffix) return function(v) D:Set(slot .. (suffix or ""), v) end end
	local chosen = function(id) return D.current[slot] == id end
	local some = function() return D.current[slot] ~= "none" end

	local function draw(tile, id)
		if id == "none" then
			local t = UI.Icon(tile, "close", 18, C.muted)
			t:SetPoint("CENTER")
			return
		end
		local f = ns.CreateFigure(tile)
		f:SetPoint("CENTER")
		f:SetFrameLevel(tile:GetFrameLevel() + 1)
		tile.figure = f
	end
	-- 3D figures are loaded when the page is opened, not before.
	local function update(tile, id) if tile.figure and not tile.figure.on then tile.figure:Set(id, id:sub(1, 1) == "a" and 46 or 48, false) end end

	page:Slider(L.FIG_SIZE, 16, 160, value("Size"), change("Size"), some)
	page:Slider(L.FIG_X, -100, 100, value("X"), change("X"), some)
	page:Slider(L.FIG_Y, -100, 100, value("Y"), change("Y"), some)
	page:Dropdown(L.FIG_MOVE, function()
		local t = {}
		for i, id in ipairs(ns.MOVES) do t[i] = { id, L["MOVE_" .. id] } end
		return t
	end, value("Move"), change("Move"), some)
	page:Toggle(L.FIG_FLIP, nil, value("Flip"), change("Flip"), some)

	page:Header(L.DRAWN)
	local art, models = { "none" }, { "u:player", "u:pet" }
	for _, id in ipairs(ns.FIGURES) do art[#art + 1] = "a:" .. id end
	for _, id in ipairs(ns.MODELS) do models[#models + 1] = "m:" .. id end
	page:Tiles({ items = art, columns = 12, height = 54, draw = draw, update = update, chosen = chosen, pick = function(id) change()(id) end })
	page:Header(L.MODELS)
	page:Tiles({
		items = models, columns = 9, height = 78, update = update, chosen = chosen, pick = function(id) change()(id) end,
		text = function(id) return id == "u:player" and L.MYSELF or id == "u:pet" and L.MYPET or nil end,
		draw = draw,
	})
	page:Header(L.OWN_MODEL)
	page:Note(L.OWN_MODEL_1)
	page:Link(L.DATABASE)
	page:Note(L.OWN_MODEL_2, nil, 2)
	local r = page:Row(44)
	local edit = UI.Edit(r, 330)
	edit:SetPoint("LEFT")
	edit:SetMaxLetters(300)
	local result
	local function use(id)
		id = id and D:Check(slot, id)
		if id then D:Set(slot, id) end
		result:SetText(id and L.MODEL_OK or L.MODEL_BAD)
		result:SetTextColor(unpack(id and C.accent or C.danger))
	end
	-- A link of the database holds the number of the creature.
	local function number() return edit:GetText():match("npc=(%d+)") or edit:GetText():match("^%s*(%d+)%s*$") end
	local first = UI.Button(r, { text = L.USE, style = "primary", click = function() local n = number() use(n and "c:" .. n) end })
	first:SetPoint("LEFT", 338, 0)
	UI.Button(r, { text = L.USE_DISPLAY, tip = L.USE_DISPLAY_DESC, click = function() local n = number() use(n and "m:" .. n) end }):SetPoint("LEFT", first, "RIGHT", 8, 0)
	result = page:Note(" ")
	page:Buttons({ { text = L.USE_TARGET, click = function()
		local guid = UnitGUID("target")
		if issecretvalue and issecretvalue(guid) then guid = nil end
		local kind, n = (guid or ""):match("^(%a+)%-%d+%-%d+%-%d+%-%d+%-(%d+)%-")
		if kind == "Creature" or kind == "Vehicle" then use("c:" .. n) else
			result:SetText(L.NO_TARGET)
			result:SetTextColor(unpack(C.danger))
		end
	end } })
end

--------------------------------------------------------------------------------
-- Own pictures and GIFs
--------------------------------------------------------------------------------

local purpose = "figL"
function builders.own(page)
	page:Header(L.OWN_HOW)
	page:Note(L.OWN_1)
	local link = page:Link(ns.Own:Link())
	if not ns.Own.converter then
		page:Note(L.OWN_PATH)
		local r = page:Row(42)
		local edit = UI.Edit(r, INNER - 208)
		edit:SetPoint("LEFT")
		edit:SetMaxLetters(400)
		edit:SetText(ns.db.wowFolder ~= "" and ns.db.wowFolder or ns.Own.USUAL)
		edit:SetCursorPosition(0)
		local result
		local function use()
			local folder = ns.Own:Folder(edit:GetText())
			if folder then
				ns.db.wowFolder = folder:match("^%a:") and folder:gsub("/", "\\") or folder
				edit:SetText(ns.db.wowFolder)
				edit:SetCursorPosition(0)
				link(ns.Own:Link())
			end
			result:SetText(folder and L.OWN_PATH_OK or L.OWN_PATH_BAD)
			result:SetTextColor(unpack(folder and C.accent or C.danger))
			edit:ClearFocus()
		end
		edit:SetScript("OnEnterPressed", use)
		UI.Button(r, { text = L.USE, width = 200, click = use }):SetPoint("RIGHT")
		result = page:Note(" ")
	end
	page:Note(L.OWN_2)
	page:Note(L.OWN_3)
	page:Buttons({ { text = L.RELOAD, click = function() ReloadUI() end } })

	page:Header(L.OWN_PICK)
	local own = ns.Own.list
	if #own == 0 then page:Note(L.OWN_EMPTY) return end
	tabs(page, { "figL", "figR", "figRun", "fill" }, function(id) return L["SLOT_" .. id] end, function(id) return purpose == id end, function(id) purpose = id UI.Refresh() end)
	local filling = function() return purpose == "fill" and ns.Own.by[D.current.fill] ~= nil end
	local figure = function() return purpose ~= "fill" and ns.Own.by[D.current[purpose]] ~= nil end
	local function value(suffix) return function() return D.current[(purpose == "fill" and "figL" or purpose) .. suffix] end end
	local function change(suffix) return function(v) if purpose ~= "fill" then D:Set(purpose .. suffix, v) end end end
	page:Slider(L.FIG_SIZE, 16, 160, value("Size"), change("Size"), figure)
	page:Slider(L.FIG_X, -100, 100, value("X"), change("X"), figure)
	page:Slider(L.FIG_Y, -100, 100, value("Y"), change("Y"), figure)
	page:Toggle(L.FIG_FLIP, nil, value("Flip"), change("Flip"), figure)
	page:Dropdown(L.FIT, function()
		local t = {}
		for i, id in ipairs({ "tile", "cover", "stretch" }) do t[i] = { id, L["FIT_" .. id] } end
		return t
	end, get("fillFit"), set("fillFit"), filling)
	page:Option(L.FIT_POS, "fillPos", function() return filling() and D.current.fillFit == "cover" end)
	page:Option(L.FLOW, "flow", function() return filling() and D.current.fillFit == "tile" end)

	local items = { "none" }
	for _, gif in ipairs(own) do items[#items + 1] = gif.key end
	page:Tiles({
		items = items, columns = 6, height = 100,
		text = function(id) return id == "none" and L.NONE_OWN or ns.Own.by[id].name end,
		draw = function(tile, id)
			if id == "none" then UI.Icon(tile, "close", 18, C.muted):SetPoint("CENTER", 0, 8) return end
			tile.figure = ns.CreateFigure(tile)
			tile.figure:SetPoint("CENTER", 0, 9)
			tile.figure:SetFrameLevel(tile:GetFrameLevel() + 1)
		end,
		update = function(tile, id) if tile.figure and not tile.figure.on then tile.figure:Set(id, 66, false) end end,
		chosen = function(id) if id == "none" then return not ns.Own.by[D.current[purpose]] end return D.current[purpose] == id end,
		pick = function(id)
			if id ~= "none" then D:Set(purpose, id) elseif ns.Own.by[D.current[purpose]] then D:Set(purpose, purpose == "fill" and "smooth" or "none") end
		end,
	})
	page:Note(L.OWN_SHARE)
end

--------------------------------------------------------------------------------
-- Animations
--------------------------------------------------------------------------------

function builders.motion(page)
	page:Header(L.MOTION)
	page:Option(L.FLOW, "flow")
	page:Option(L.SHINE, "shine")
	page:Option(L.PULSE, "pulse", function() return D.current.glow > 0 end)
	page:Option(L.RAINBOW, "rainbow")
	page:Option(L.ORBIT, "orbit")
	page:Option(L.TRAIL, "trail")
	page:Option(L.FLICKER, "flicker", function() return D.current.glow > 0 end)
	page:Option(L.QUESTPULSE, "questPulse")
	page:Header(L.PARTICLES)
	page:Tiles({
		items = ns.PARTICLES, columns = 8, height = 68,
		text = function(id) return L["PARTICLE_" .. id] end,
		draw = function(tile, id)
			if id == "none" then UI.Icon(tile, "close", 16, C.muted):SetPoint("CENTER", 0, 8) return end
			local t = tile:CreateTexture(nil, "ARTWORK")
			t:SetTexture(ns.MEDIA .. "fx\\" .. id)
			t:SetSize(28, 28)
			t:SetPoint("CENTER", 0, 8)
			tile.picture = t
		end,
		update = function(tile) if tile.picture then local r, g, b = ns.RGBA(D.current.particleColor) tile.picture:SetVertexColor(r, g, b) end end,
		chosen = function(id) return D.current.particle == id end,
		pick = function(id) D:Set("particle", id) end,
	})
	local some = function() return D.current.particle ~= "none" end
	page:Option(L.AMOUNT, "particles", some)
	page:Option(L.SPEED, "particleSpeed", some)
	page:Color(L.COLOR, "particleColor", true, some)
	page:Header(L.EVENTS)
	page:Toggle(L.GAINTEXT, nil, get("gainText"), set("gainText"))
	page:Toggle(L.GAINFLASH, nil, get("gainFlash"), set("gainFlash"))
	page:Toggle(L.LEVELBURST, nil, get("levelBurst"), set("levelBurst"))
	page:Tiles({
		items = ns.BURSTS, columns = 8, height = 68,
		text = function(id) return L["PARTICLE_" .. id] end,
		draw = function(tile, id)
			local t = tile:CreateTexture(nil, "ARTWORK")
			t:SetTexture(ns.MEDIA .. "fx\\" .. id)
			t:SetSize(28, 28)
			t:SetPoint("CENTER", 0, 8)
		end,
		chosen = function(id) return D.current.burst == id end,
		pick = function(id) D:Set("burst", id) end,
	})
end

--------------------------------------------------------------------------------
-- Texts
--------------------------------------------------------------------------------

function builders.text(page)
	local function list(ids, prefix)
		return function()
			local t = {}
			for i, id in ipairs(ids) do t[i] = { id, L[prefix .. id] } end
			return t
		end
	end
	page:Header(L.WHAT)
	for i = 1, #ns.INFOS, 2 do
		local r = page:Row(32)
		for n = 0, 1 do
			local info = ns.INFOS[i + n]
			if info then
				local x = n * (INNER / 2 + 14)
				local t = UI.Text(r, 12)
				t:SetPoint("LEFT", x, 0)
				t:SetWidth(INNER / 2 - 70)
				t:SetWordWrap(false)
				t:SetText(L["INFO_" .. info[1]])
				page.Part(r, UI.Toggle(r, function() return D:Shows(info) end, function(on)
					if not D:Show(info, on) then ns.Say(L.NO_PLACE) end
				end), "LEFT", x + INNER / 2 - 14 - 38)
			end
		end
	end
	page:Header(L.WHERE)
	for _, id in ipairs(ns.SLOTS) do page:Dropdown(L["POS_" .. id], list(ns.TEXTS, "SHOW_"), get(id), function(v) D:Place(id, v) end) end
	page:Header(L.FONT)
	page:Dropdown(L.FONT, function()
		local t = list(ns.LATIN and ns.FONTS or { "default" }, "FONT_")()
		-- Fonts of other add-ons, if the shared library is there
		local media = LibStub and LibStub("LibSharedMedia-3.0", true)
		if media then for _, name in ipairs(media:List("font")) do t[#t + 1] = { "lsm:" .. name, name } end end
		return t
	end, get("font"), set("font"))
	page:Option(L.FONTSIZE, "fontSize")
	page:Dropdown(L.OUTLINE, list({ "none", "shadow", "thin", "thick" }, "OUTLINE_"), get("outline"), set("outline"))
	page:Color(L.COLOR, "textColor")
	page:Toggle(L.TEXTHOVER, nil, get("textHover"), set("textHover"))
end

--------------------------------------------------------------------------------
-- Save and share
--------------------------------------------------------------------------------

local MAX = 30
function builders.share(page)
	page:Header(L.MYDESIGNS)
	page:Note(L.MYDESIGNS_EMPTY, function() return #ns.db.saved == 0 end)
	for i = 1, MAX do
		local r = page:Row(54, function() return ns.db.saved[i] ~= nil end)
		local bar = ns.CreateBar(r, true)
		bar:SetPoint("LEFT", 14, 0)
		bar.wide, bar.tall, bar.data = 210, 20, ns.DEMO
		local name = UI.Text(r, 12)
		name:SetPoint("LEFT", 250, 0) name:SetPoint("RIGHT", -230, 0)
		name:SetWordWrap(false)
		local remove = UI.Button(r, { icon = "trash", tip = L.DELETE, width = 34, style = "danger", click = function() table.remove(ns.db.saved, i) UI.Refresh() end })
		remove:SetPoint("RIGHT")
		UI.Button(r, { text = L.LOAD, width = 110, click = function() D:Remember() D:Replace(ns.db.saved[i].design) end }):SetPoint("RIGHT", -42, 0)
		function r:Refresh()
			local s = ns.db.saved[i]
			name:SetText((s.name:gsub("|", "||")))
			drawMini(bar, s.design)
		end
	end
	local r = page:Row(44)
	local edit = UI.Edit(r, 316)
	edit:SetPoint("LEFT")
	edit:SetMaxLetters(40)
	UI.Button(r, { text = L.SAVE, style = "primary", click = function()
		local name = edit:GetText():match("^%s*(.-)%s*$")
		if name == "" then name = L.DESIGN_NAME .. " " .. #ns.db.saved + 1 end
		if #ns.db.saved >= MAX then ns.Say(L.TOO_MANY:format(MAX)) return end
		table.insert(ns.db.saved, { name = name, design = D:Clean(D.current) })
		edit:SetText("")
		UI.Refresh()
	end }):SetPoint("LEFT", 324, 0)

	page:Header(L.CODE)
	page:Note(L.CODE_DESC)
	local rc = page:Row(42)
	local code = UI.Edit(rc, INNER)
	code:SetPoint("LEFT")
	code:HookScript("OnEditFocusGained", function(self) self:HighlightText() end)
	code.commit = function() code:SetText(D:Export()) end
	function rc:Refresh() if not code:HasFocus() then code:SetText(D:Export()) code:SetCursorPosition(0) end end

	page:Header(L.IMPORT)
	page:Note(L.IMPORT_DESC)
	local ri = page:Row(42)
	local field = UI.Edit(ri, INNER - 140)
	field:SetPoint("LEFT")
	local result = page:Note(" ")
	UI.Button(ri, { text = L.USE, width = 132, click = function()
		local design = D:Import(field:GetText())
		if design then
			D:Remember()
			D:Replace(design)
			field:SetText("")
		end
		result:SetText(design and L.IMPORT_OK or L.IMPORT_BAD)
		result:SetTextColor(unpack(design and C.accent or C.danger))
	end }):SetPoint("RIGHT")
end

--------------------------------------------------------------------------------
-- Settings
--------------------------------------------------------------------------------

function builders.gear(page)
	local function toggle(text, desc, key, after)
		page:Toggle(text, desc, function() return ns.db[key] end, function(v) ns.db[key] = v ns.UpdateSettings() if after then after() end end)
	end
	page:Header(L.BAR)
	toggle(L.LOCK, L.LOCK_DESC, "locked")
	toggle(L.TOOLTIP, nil, "tooltip")
	toggle(L.HIDEGAME, L.HIDEGAME_DESC, "hideGameBar")
	toggle(L.ATMAX, nil, "atMax")
	page:Toggle(L.OWNCHAR, L.OWNCHAR_DESC, function() return ns.char.design ~= nil end, ns.OwnDesign)
	page:Header(L.POSITION)
	toggle(L.GUIDES, L.GUIDES_DESC, "guides")
	page:Slider(L.POS_X, -1000, 1000, function() return ns.db.pos.x end, function(v) ns.Place(v) end)
	page:Slider(L.POS_Y, -700, 700, function() return ns.db.pos.y end, function(v) ns.Place(nil, v) end)
	page:Buttons({
		{ text = L.CENTER, click = function() ns.Place(0) UI.Refresh() end },
		{ text = L.RESET_POS, click = function() ns.Home() UI.Refresh() end },
	})
	page:Header(L.TIMES)
	page:Dropdown(L.RATE, function()
		local t = {}
		for i, n in ipairs({ 0, 15, 30, 60 }) do t[i] = { n, L["RATE_" .. n] } end
		return t
	end, function() return ns.db.rateWindow end, function(v) ns.db.rateWindow = v end)
	toggle(L.RESET_RELOAD, nil, "resetReload")
	page:Buttons({ { text = L.RESET_SESSION, click = function() ns.NewSession() ns.Say(L.SESSION_RESET) end } })
	page:Header("XP Atelier " .. ns.VERSION)
	toggle(L.MINIMAP, nil, "minimap", function() ns.UpdateMinimap() end)
	page:Buttons({
		{ text = L.RESET_ALL, style = "danger", click = function() D:Remember() D:Replace({}) end },
	})
end

function builders.news(page)
	for _, entry in ipairs(ns.News) do
		page:Header("XP Atelier " .. entry.version)
		for _, line in ipairs(ns.NewsLines(entry)) do
			local r = page:Row(20)
			local t = UI.Text(r, 12)
			t:SetPoint("TOPLEFT", 14, -2)
			t:SetWidth(INNER - 14)
			t:SetText(line)
			local dot = UI.Text(r, 12, C.accent)
			dot:SetPoint("TOPLEFT", 0, -2)
			dot:SetText("•")
			r.h = math.ceil(t:GetStringHeight()) + 8
		end
	end
end

--------------------------------------------------------------------------------
-- The stage: the design at work, with example values
--------------------------------------------------------------------------------

local function buildStage()
	stage = CreateFrame("Frame", nil, window)
	stage:SetPoint("TOPRIGHT", 0, -TOP)
	stage:SetSize(PW, STAGE)
	stage:SetClipsChildren(true)
	local back = stage:CreateTexture(nil, "BACKGROUND")
	back:SetAllPoints()
	back:SetColorTexture(0.16, 0.17, 0.21)
	local bar = ns.CreateBar(stage)
	bar.demo = true
	bar:SetPoint("CENTER", 0, 14)
	local demo = {}
	for k, v in pairs(ns.DEMO) do demo[k] = v end
	stage.bar = bar

	-- After a test the example goes back to its first values.
	local token = 0
	local function test(gain)
		token = token + 1
		local mine, up = token, false
		demo.xp = demo.xp + gain
		if demo.xp >= demo.max then demo.xp, demo.level, up = math.floor(demo.max * 0.12), demo.level + 1, true end
		demo.left = demo.max - demo.xp
		bar:SetData(demo, false, up)
		bar:Gain(gain)
		if up then bar:Burst() end
		C_Timer.After(5, function()
			if mine ~= token then return end
			demo.xp, demo.level, demo.left = ns.DEMO.xp, ns.DEMO.level, ns.DEMO.left
			bar:SetData(demo)
		end)
	end
	local level = UI.Button(stage, { text = L.TEST_LEVEL, height = 26, click = function() test(demo.max - demo.xp + 900) end })
	level:SetPoint("BOTTOMRIGHT", -PAD, 10)
	local some = UI.Button(stage, { text = L.TEST_XP, height = 26, click = function() test(3400) end })
	some:SetPoint("RIGHT", level, "LEFT", -8, 0)
	local undo = UI.Button(stage, { text = L.UNDO, height = 26, click = function() D:Undo() end })
	undo:SetPoint("BOTTOMLEFT", PAD, 10)
	for _, b in ipairs({ level, some, undo }) do b:SetFrameLevel(stage:GetFrameLevel() + 40) end

	function stage:Update()
		bar:Apply(D.current, math.min(D.current.width, PW - 130))
		bar:SetData(demo, bar.data == nil)
		undo:SetAlpha(D:CanUndo() and 1 or 0.35)
	end
end

--------------------------------------------------------------------------------
-- Window
--------------------------------------------------------------------------------

local function build()
	L = ns.L
	window = CreateFrame("Frame", "XPAtelierWindow", UIParent)
	UI.window = window
	window:Hide()
	window:SetSize(W, H)
	window:SetPoint("CENTER", 0, 30)
	window:SetFrameStrata("HIGH")
	window:SetToplevel(true)
	window:EnableMouse(true)
	window:SetMovable(true)
	window:SetClampedToScreen(true)
	window:RegisterForDrag("LeftButton")
	window:SetScript("OnDragStart", window.StartMoving)
	window:SetScript("OnDragStop", window.StopMovingOrSizing)
	UISpecialFrames[#UISpecialFrames + 1] = "XPAtelierWindow" -- closes with Escape
	-- Fits on small screens too.
	window:SetScale(math.min(1, UIParent:GetHeight() * 0.95 / H, UIParent:GetWidth() * 0.95 / W))
	UI.Fill(window, C.bg, 0.98)
	UI.Border(window, C.line)

	local logo = window:CreateTexture(nil, "ARTWORK")
	logo:SetTexture(ns.LOGO)
	logo:SetSize(30, 30)
	logo:SetPoint("TOPLEFT", 14, -10)
	local title = UI.Text(window, 16)
	title:SetPoint("TOPLEFT", 52, -16)
	title:SetText("XP |cffb07dffAtelier|r")
	local close = CreateFrame("Button", nil, window)
	close:SetSize(30, 30)
	close:SetPoint("TOPRIGHT", -10, -10)
	local x = UI.Icon(close, "close", 14, C.muted)
	x:SetPoint("CENTER")
	close:SetScript("OnEnter", function() x:SetVertexColor(unpack(C.text)) end)
	close:SetScript("OnLeave", function() x:SetVertexColor(unpack(C.muted)) end)
	close:SetScript("OnClick", function() UI.Click() window:Hide() end)
	window.page = UI.Text(window, 13, C.muted)
	window.page:SetPoint("TOPLEFT", NAV + PAD, -18)

	local nav = {}
	for i, id in ipairs(PAGES) do
		local b = CreateFrame("Button", nil, window)
		b:SetSize(NAV - 20, 36)
		b:SetPoint("TOPLEFT", 10, -TOP - 8 - (i - 1) * 40)
		b.bg = UI.Fill(b, C.card)
		b.icon = UI.Icon(b, id, 16, C.muted)
		b.icon:SetPoint("LEFT", 12, 0)
		b.label = UI.Text(b, 12)
		b.label:SetPoint("LEFT", 38, 0) b.label:SetPoint("RIGHT", -6, 0)
		b.label:SetWordWrap(false)
		b.label:SetText(L["PAGE_" .. id])
		UI.Fit(b.label, NAV - 66)
		b:SetScript("OnEnter", function() b.bg:Show() end)
		b:SetScript("OnLeave", function() b.bg:SetShown(UI.page == id) end)
		b:SetScript("OnClick", function() UI.Click() UI.Open(id) end)
		nav[id] = b
	end
	function window:Update()
		self.page:SetText(L["PAGE_" .. UI.page])
		for id, b in pairs(nav) do
			local on = id == UI.page
			b.bg:SetShown(on)
			b.icon:SetVertexColor(unpack(on and C.accent or C.muted))
			b.label:SetTextColor(unpack(on and C.text or C.muted))
		end
	end
	window:SetScript("OnShow", ns.UpdateSettings)
	window:SetScript("OnHide", function()
		UI.CloseMenu()
		if UI.focus then UI.focus:ClearFocus() end
		ns.UpdateSettings()
	end)
	buildStage()
end

function UI.Open(id)
	if not window then build() end
	UI.CloseMenu()
	if not pages[id] then
		pages[id] = newPage()
		builders[id](pages[id])
	end
	for k, p in pairs(pages) do p:SetShown(k == id) end
	UI.page = id
	window:Show()
	UI.Refresh()
end

function UI.ToggleWindow()
	if UI.IsOpen() then window:Hide() else UI.Open(UI.page or "themes") end
end
