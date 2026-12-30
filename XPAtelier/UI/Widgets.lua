-- A small flat widget kit: no templates, no libraries.
local _, ns = ...

local UI = {}
ns.UI = UI

local C = {
	bg = { 0.055, 0.051, 0.082 },
	panel = { 0.082, 0.075, 0.118 },
	card = { 0.122, 0.112, 0.173 },
	hover = { 0.176, 0.160, 0.247 },
	line = { 0.231, 0.212, 0.325 },
	text = { 0.937, 0.949, 0.973 },
	muted = { 0.580, 0.620, 0.710 },
	accent = { 0.690, 0.490, 1.000 },
	ink = { 0.075, 0.082, 0.110 },
	danger = { 0.945, 0.310, 0.365 },
}
UI.Colors = C

function UI.Text(parent, size, color, justify)
	local fs = parent:CreateFontString(nil, "OVERLAY")
	fs:SetFontObject(GameFontNormal)
	-- The client's own font, so every language has its letters.
	fs:SetFont(fs:GetFont() or STANDARD_TEXT_FONT, size, "")
	fs:SetShadowOffset(0, 0)
	fs:SetTextColor(unpack(color or C.text))
	fs:SetJustifyH(justify or "LEFT")
	return fs
end

-- Fonts differ between languages and players: a text that is too wide gets smaller.
function UI.Fit(fs, width, size)
	local font, now = fs:GetFont()
	if size then fs:SetFont(font, size, "") else size = now end
	while size > 8 and fs:GetUnboundedStringWidth() > width do
		size = size - 1
		fs:SetFont(font, size, "")
	end
end

local function sliced(frame, file, color, layer, level, alpha)
	local t = frame:CreateTexture(nil, layer, nil, level)
	t:SetTexture(ns.TEX .. file)
	t:SetTextureSliceMargins(10, 10, 10, 10)
	t:SetVertexColor(color[1], color[2], color[3], alpha or 1)
	t:SetAllPoints()
	return t
end

function UI.Fill(frame, color, alpha) return sliced(frame, "round", color, "BACKGROUND", 0, alpha) end
function UI.Border(frame, color, alpha) return sliced(frame, "border", color, "BORDER", 0, alpha) end

function UI.Icon(parent, name, size, color)
	local t = parent:CreateTexture(nil, "ARTWORK")
	t:SetTexture(ns.TEX .. "icon-" .. name)
	t:SetSize(size, size)
	t:SetVertexColor(unpack(color or C.text))
	return t
end

-- Every click goes through here: a text field that is being edited is saved first.
function UI.Click()
	if UI.focus then UI.focus:ClearFocus() end
	PlaySound(SOUNDKIT and SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON or 856)
end

function UI.Tip(frame, text)
	frame:HookScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_TOP")
		GameTooltip:SetText(type(text) == "function" and text() or text, 1, 1, 1, 1, true)
		GameTooltip:Show()
	end)
	frame:HookScript("OnLeave", function() GameTooltip:Hide() end)
end

-- o: text, icon, width, height, style ("primary", "danger" or plain), click
function UI.Button(parent, o)
	local b = CreateFrame("Button", nil, parent)
	local h = o.height or 30
	local base = o.style == "primary" and C.accent or C.card
	local ink = o.style == "primary" and C.ink or o.style == "danger" and C.danger or C.text
	local fill = UI.Fill(b, base)
	if o.style ~= "primary" then UI.Border(b, C.line) end
	local x = 0
	if o.icon then
		b.icon = UI.Icon(b, o.icon, 14, ink)
		if o.text then b.icon:SetPoint("LEFT", 12, 0) x = 32 else b.icon:SetPoint("CENTER") end
	end
	if o.text then
		b.label = UI.Text(b, 12, ink, o.icon and "LEFT" or "CENTER")
		b.label:SetWordWrap(false)
		b.label:SetPoint("LEFT", x > 0 and x or 10, 0)
		b.label:SetPoint("RIGHT", -10, 0)
		b.label:SetText(o.text)
	end
	local width = o.width
	if not width then
		width = o.text and math.ceil(b.label:GetStringWidth()) + (x > 0 and x + 14 or 28) or h
		if o.max then width = math.min(width, o.max) end
	end
	if o.text then UI.Fit(b.label, width - (x > 0 and x or 10) - 10) end
	b:SetSize(width, h)
	b:SetScript("OnEnter", function()
		if o.style == "primary" then fill:SetVertexColor(0.80, 0.65, 1) else fill:SetVertexColor(unpack(C.hover)) end
	end)
	b:SetScript("OnLeave", function() fill:SetVertexColor(unpack(base)) end)
	b:SetScript("OnClick", function(...) UI.Click() o.click(...) end)
	if o.tip then UI.Tip(b, o.tip) end
	return b
end

function UI.Toggle(parent, get, set)
	local b = CreateFrame("Button", nil, parent)
	b:SetSize(38, 20)
	local fill = UI.Fill(b, C.line)
	local knob = b:CreateTexture(nil, "ARTWORK")
	knob:SetTexture(ns.TEX .. "circle")
	knob:SetSize(14, 14)
	function b:Refresh()
		local on = get()
		fill:SetVertexColor(unpack(on and C.accent or C.line))
		knob:SetVertexColor(unpack(on and C.ink or C.muted))
		knob:ClearAllPoints()
		knob:SetPoint(on and "RIGHT" or "LEFT", on and -3 or 3, 0)
	end
	b:SetScript("OnClick", function(self) UI.Click() set(not get()) self:Refresh() end)
	b:Refresh()
	return b
end

function UI.Edit(parent, width, height)
	local e = CreateFrame("EditBox", nil, parent)
	e:SetSize(width, height or 30)
	e:SetAutoFocus(false)
	e:SetFontObject(GameFontNormal)
	e:SetFont(e:GetFont() or STANDARD_TEXT_FONT, 12, "")
	e:SetTextColor(unpack(C.text))
	e:SetTextInsets(10, 10, 0, 0)
	UI.Fill(e, C.bg)
	local border = UI.Border(e, C.line)
	e:SetScript("OnEditFocusGained", function(self) UI.focus = self border:SetVertexColor(unpack(C.accent)) end)
	e:SetScript("OnEditFocusLost", function(self)
		if UI.focus == self then UI.focus = nil end
		border:SetVertexColor(unpack(C.line))
		self:HighlightText(0, 0)
		if self.commit then self.commit(self:GetText()) end
	end)
	e:SetScript("OnEnterPressed", e.ClearFocus)
	e:SetScript("OnEscapePressed", e.ClearFocus)
	return e
end

-- A scroll area with a slim bar. area.child is where content goes; call area:SetContentHeight().
function UI.Scroll(parent, width, height)
	local area = CreateFrame("ScrollFrame", nil, parent)
	area:SetSize(width, height)
	area.child = CreateFrame("Frame", nil, area)
	area.child:SetSize(width - 10, 10)
	area:SetScrollChild(area.child)
	local bar = CreateFrame("Slider", nil, area)
	bar:SetOrientation("VERTICAL")
	bar:SetPoint("TOPRIGHT", 0, 0) bar:SetPoint("BOTTOMRIGHT", 0, 0)
	bar:SetWidth(6)
	bar:SetMinMaxValues(0, 0)
	bar:SetValue(0)
	local thumb = bar:CreateTexture(nil, "OVERLAY")
	thumb:SetColorTexture(C.line[1], C.line[2], C.line[3])
	thumb:SetSize(4, 40)
	bar:SetThumbTexture(thumb)
	bar:SetScript("OnValueChanged", function(_, v) area:SetVerticalScroll(v) end)
	area:EnableMouseWheel(true)
	area:SetScript("OnMouseWheel", function(_, delta) bar:SetValue(bar:GetValue() - delta * 48) end)
	function area:SetContentHeight(h)
		self.child:SetHeight(math.max(h, 1))
		local range = math.max(0, h - height)
		bar:SetMinMaxValues(0, range)
		if bar:GetValue() > range then bar:SetValue(range) end
		thumb:SetHeight(math.max(24, height * height / math.max(h, height)))
		bar:SetShown(range > 0)
	end
	function area:ScrollToTop() bar:SetValue(0) end
	return area
end

--------------------------------------------------------------------------------
-- Dropdown (one shared menu)
--------------------------------------------------------------------------------

local menu
local function buildMenu()
	local blocker = CreateFrame("Button", nil, UI.window)
	blocker:SetAllPoints(UIParent)
	blocker:SetFrameStrata("FULLSCREEN_DIALOG")
	blocker:RegisterForClicks("AnyUp")
	menu = CreateFrame("Frame", nil, blocker)
	menu:EnableMouse(true)
	menu:SetClampedToScreen(true)
	menu:SetFrameLevel(blocker:GetFrameLevel() + 5)
	UI.Fill(menu, C.card)
	UI.Border(menu, C.line)
	menu.blocker, menu.rows = blocker, {}
	blocker:SetScript("OnClick", function() blocker:Hide() end)
	blocker:Hide()
end

local ROW, MAX_ROWS = 26, 11
local function drawMenu(m)
	for i = 1, MAX_ROWS do
		local row, item = m.rows[i], m.items[i + m.offset]
		if not row and item then
			row = CreateFrame("Button", nil, m)
			row:SetHeight(ROW)
			row:SetPoint("TOPLEFT", 5, -5 - (i - 1) * ROW)
			row:SetPoint("TOPRIGHT", -5, -5 - (i - 1) * ROW)
			row.bg = UI.Fill(row, C.hover)
			row.bg:Hide()
			row.check = UI.Icon(row, "check", 12, C.accent)
			row.check:SetPoint("LEFT", 7, 0)
			row.label = UI.Text(row, 12)
			row.label:SetWordWrap(false)
			row.label:SetPoint("LEFT", 26, 0) row.label:SetPoint("RIGHT", -8, 0)
			row:SetScript("OnEnter", function() row.bg:Show() end)
			row:SetScript("OnLeave", function() row.bg:Hide() end)
			row:SetScript("OnClick", function() UI.Click() m.blocker:Hide() m.pick(row.value) end)
			m.rows[i] = row
		end
		if row then
			row:SetShown(item ~= nil)
			if item then
				row.value = item[1]
				row.label:SetText(item[2])
				row.check:SetShown(item[1] == m.current)
			end
		end
	end
end

function UI.OpenMenu(anchor, items, current, pick)
	if not menu then buildMenu() end
	menu.items, menu.current, menu.pick, menu.offset = items, current, pick, 0
	for i, item in ipairs(items) do
		if item[1] == current then menu.offset = math.max(0, math.min(#items - MAX_ROWS, i - 6)) end
	end
	menu:SetSize(anchor:GetWidth(), math.min(#items, MAX_ROWS) * ROW + 10)
	menu:ClearAllPoints()
	menu:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, -4)
	menu:EnableMouseWheel(#items > MAX_ROWS)
	menu:SetScript("OnMouseWheel", function(self, delta)
		self.offset = math.max(0, math.min(#self.items - MAX_ROWS, self.offset - delta * 2))
		drawMenu(self)
	end)
	drawMenu(menu)
	menu.blocker:Show()
end

function UI.CloseMenu()
	if menu then menu.blocker:Hide() end
end

-- items: function returning { { value, text }, ... }
function UI.Dropdown(parent, width, items, get, set)
	local b = CreateFrame("Button", nil, parent)
	b:SetSize(width, 28)
	local fill = UI.Fill(b, C.bg)
	UI.Border(b, C.line)
	local label = UI.Text(b, 12)
	label:SetWordWrap(false)
	label:SetPoint("LEFT", 10, 0) label:SetPoint("RIGHT", -26, 0)
	UI.Icon(b, "chevron", 12, C.muted):SetPoint("RIGHT", -9, 0)
	function b:Refresh()
		local v = get()
		label:SetText("")
		for _, item in ipairs(items()) do
			if item[1] == v then label:SetText(item[2]) break end
		end
	end
	b:SetScript("OnEnter", function() fill:SetVertexColor(unpack(C.hover)) end)
	b:SetScript("OnLeave", function() fill:SetVertexColor(unpack(C.bg)) end)
	b:SetScript("OnClick", function(self)
		UI.Click()
		UI.OpenMenu(self, items(), get(), function(v) set(v) self:Refresh() end)
	end)
	return b
end

--------------------------------------------------------------------------------
-- Slider and colour field
--------------------------------------------------------------------------------

function UI.Slider(parent, width, low, high, get, set)
	local s = CreateFrame("Slider", nil, parent)
	s:SetOrientation("HORIZONTAL")
	s:SetSize(width, 18)
	s:EnableMouse(true)
	s:SetMinMaxValues(low, high)
	s:SetValueStep(1)
	s:SetObeyStepOnDrag(true)
	local function line(color)
		local t = s:CreateTexture(nil, "ARTWORK")
		t:SetColorTexture(unpack(color))
		t:SetHeight(4)
		t:SetPoint("LEFT", 2, 0)
		return t
	end
	local rail, done = line(C.line), line(C.accent)
	rail:SetPoint("RIGHT", -2, 0)
	local thumb = s:CreateTexture(nil, "OVERLAY")
	thumb:SetTexture(ns.TEX .. "circle")
	thumb:SetSize(14, 14)
	thumb:SetVertexColor(unpack(C.text))
	s:SetThumbTexture(thumb)
	s.value = UI.Text(parent, 12, C.muted, "RIGHT")
	s.value:SetPoint("LEFT", s, "RIGHT", 6, 0)
	s.value:SetWidth(38)
	s:SetScript("OnValueChanged", function(_, v, user)
		v = math.floor(v + 0.5)
		s.value:SetText(tostring(v))
		done:SetWidth(math.max(0.01, (v - low) / (high - low) * (width - 4)))
		if user then set(v) end
	end)
	-- The wheel would change values by accident while scrolling, so it is not used here.
	function s:Refresh()
		local v = get()
		self:SetValue(v)
		self.value:SetText(tostring(v))
		done:SetWidth(math.max(0.01, (v - low) / (high - low) * (width - 4)))
	end
	return s
end

-- Opens the colour window of the game.
function UI.PickColor(hex, set)
	local r, g, b, a = ns.RGBA(hex)
	local function take()
		local nr, ng, nb = ColorPickerFrame:GetColorRGB()
		set(ns.Hex(nr, ng, nb, ColorPickerFrame:GetColorAlpha()))
	end
	ColorPickerFrame:SetupColorPickerAndShow({
		r = r, g = g, b = b, opacity = a, hasOpacity = true,
		swatchFunc = take, opacityFunc = take, cancelFunc = function() set(hex) end,
	})
	ColorPickerFrame:SetFrameStrata("FULLSCREEN_DIALOG") -- above our window
end

function UI.Swatch(parent, get, set)
	local b = CreateFrame("Button", nil, parent)
	b:SetSize(46, 24)
	local t = UI.Fill(b, C.text)
	local border = UI.Border(b, C.line)
	function b:Refresh() local r, g, bb = ns.RGBA(get()) t:SetVertexColor(r, g, bb) end
	b:SetScript("OnEnter", function() border:SetVertexColor(unpack(C.accent)) end)
	b:SetScript("OnLeave", function() border:SetVertexColor(unpack(C.line)) end)
	b:SetScript("OnClick", function() UI.Click() UI.PickColor(get(), set) end)
	return b
end
