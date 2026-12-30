-- Moving the bar with the mouse: guide lines, and it snaps to them.
local _, ns = ...

local G = {}
ns.Guides = G

local SNAP = 8 -- distance at which the bar jumps to a line
local C = ns.UI.Colors
local abs, floor, max, min = math.abs, math.floor, math.max, math.min

-- Parts of the game's interface to line up with, if they are there and visible
local FRAMES = { "PlayerFrame", "TargetFrame", "PlayerCastingBarFrame", "MainActionBar", "MainMenuBar", "MultiBarBottomLeft", "MultiBarBottomRight", "MultiBarLeft", "MultiBarRight", "StanceBar", "PetActionBar", "MicroMenuContainer", "BagsBar", "Minimap", "ChatFrame1" }

local layer, faintX, faintY, lineX, lineY, label
local function build()
	layer = CreateFrame("Frame", nil, UIParent)
	layer:SetAllPoints(UIParent)
	layer:SetFrameStrata("FULLSCREEN")
	layer:EnableMouse(false)
	local function line(sub, alpha)
		local t = layer:CreateTexture(nil, "ARTWORK", nil, sub)
		t:SetColorTexture(C.accent[1], C.accent[2], C.accent[3], alpha)
		return t
	end
	-- The middle of the screen is always shown while moving.
	faintX, faintY = line(0, 0.35), line(0, 0.35)
	faintX:SetWidth(1) faintX:SetPoint("TOP") faintX:SetPoint("BOTTOM")
	faintY:SetHeight(1) faintY:SetPoint("LEFT") faintY:SetPoint("RIGHT")
	lineX, lineY = line(1, 1), line(1, 1)
	lineX:SetWidth(2)
	lineY:SetHeight(2)
	label = ns.UI.Text(layer, 13, C.text, "CENTER")
	label:SetFont(STANDARD_TEXT_FONT, 13, "OUTLINE")
	layer:Hide()
end

-- Position of a frame in units of the screen: left, right, bottom, top
local function box(f)
	if not f or not f.GetLeft or (f.IsForbidden and f:IsForbidden()) then return end
	local shown = f:IsVisible()
	if issecretvalue and issecretvalue(shown) or not shown then return end
	local s = f:GetEffectiveScale()
	local l, r, b, t = f:GetLeft(), f:GetRight(), f:GetBottom(), f:GetTop()
	if issecretvalue and (issecretvalue(s) or issecretvalue(l) or issecretvalue(r) or issecretvalue(b) or issecretvalue(t)) then return end
	if not (s and l and r and b and t) or r - l < 4 or t - b < 4 then return end
	s = s / UIParent:GetEffectiveScale()
	return { l * s, r * s, b * s, t * s }
end

-- Lines for one direction: { position, part of the bar (-1, 0, 1), screen middle?, from, to }
local function collect(size, low, high)
	local t = { { size / 2, 0, true }, { 0, -1 }, { size, 1 } }
	for _, b in ipairs(G.boxes) do
		local a, z = b[low], b[high]
		local from, to = b[low == 1 and 3 or 1], b[high == 2 and 4 or 2]
		t[#t + 1] = { (a + z) / 2, 0, false, from, to }
		for _, part in ipairs({ -1, 1 }) do
			t[#t + 1] = { a, part, false, from, to }
			t[#t + 1] = { z, part, false, from, to }
		end
	end
	return t
end

-- The middle of the bar after snapping, and the line it snapped to
local function snap(middle, half, lines)
	local best, distance = nil, SNAP + 0.01
	for _, line in ipairs(lines) do
		local d = abs(middle + line[2] * half - line[1])
		if d < distance - 0.01 then best, distance = line, d end
	end
	if best then return best[1] - best[2] * half, best end
	return middle
end

function G:Start(bar)
	if not layer then build() end
	local W, H = UIParent:GetWidth(), UIParent:GetHeight()
	local w, h = bar:GetWidth(), bar:GetHeight()
	self.boxes = {}
	for _, name in ipairs(FRAMES) do self.boxes[#self.boxes + 1] = box(_G[name]) end
	local linesX, linesY = collect(W, 1, 2), collect(H, 3, 4)

	local scale = UIParent:GetEffectiveScale()
	local cx, cy = GetCursorPosition()
	local grabX, grabY = cx / scale - W / 2 - ns.db.pos.x, cy / scale - H / 2 - ns.db.pos.y
	self.bar = bar
	bar:SetFrameStrata("DIALOG") -- above the studio, which steps back
	if ns.UI.window then ns.UI.window:SetAlpha(0.2) end
	GameTooltip:Hide()

	local function draw(t, on, vertical, y1, y2)
		t:SetShown(on ~= nil)
		if not on then return end
		t:ClearAllPoints()
		local from, to = 0, vertical and H or W
		if on[4] then from, to = max(0, min(on[4], y1) - 12), min(to, max(on[5], y2) + 12) end
		if vertical then
			t:SetHeight(to - from)
			t:SetPoint("BOTTOM", UIParent, "BOTTOMLEFT", on[1], from)
		else
			t:SetWidth(to - from)
			t:SetPoint("LEFT", UIParent, "BOTTOMLEFT", from, on[1])
		end
	end

	local function move()
		local mx, my = GetCursorPosition()
		local x = max(w / 2, min(W - w / 2, mx / scale - grabX))
		local y = max(h / 2, min(H - h / 2, my / scale - grabY))
		local onX, onY
		if ns.db.guides and not IsShiftKeyDown() then
			x, onX = snap(x, w / 2, linesX)
			y, onY = snap(y, h / 2, linesY)
		end
		local px, py = x - W / 2, y - H / 2
		if not onX then px = floor(px + 0.5) end
		if not onY then py = floor(py + 0.5) end
		ns.Place(px, py)
		draw(lineX, onX, true, y - h / 2, y + h / 2)
		draw(lineY, onY, false, x - w / 2, x + w / 2)
		local function text(v, on) return on and on[3] and ns.L.MIDDLE or ("%d"):format(floor(v + 0.5)) end
		label:SetText(("X: %s   Y: %s\n|cffb7addb%s|r"):format(text(px, onX), text(py, onY), ns.db.guides and ns.L.GUIDES_HINT or ""))
		label:ClearAllPoints()
		-- Next to the bar, where there is room
		if y > H / 2 then label:SetPoint("TOP", bar, "BOTTOM", 0, -48) else label:SetPoint("BOTTOM", bar, "TOP", 0, 48) end
	end
	faintX:SetShown(ns.db.guides) faintY:SetShown(ns.db.guides)
	layer:SetScript("OnUpdate", move)
	layer:Show()
	move()
end

function G:Stop()
	if not self.bar then return end
	layer:SetScript("OnUpdate", nil)
	layer:Hide()
	self.bar:SetFrameStrata("LOW")
	self.bar = nil
	if ns.UI.window then ns.UI.window:SetAlpha(1) end
	ns.UI.Refresh()
end
