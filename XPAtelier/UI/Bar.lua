-- Draws a bar from a design. Used for the real bar, the preview and the small pictures in the window.
local _, ns = ...

local M = ns.MEDIA
local WHITE = M .. "white"
local STEPS, PADDING = 10, 1 / 14 -- as in dev/art.js
local RADII = { 0.1, 0.35, 0.55, 0.75, 0.88 } -- corner radius of the glow pictures, as in dev/art.js
local floor, max, min, sin, cos, sqrt, abs, random, pi = math.floor, math.max, math.min, math.sin, math.cos, math.sqrt, math.abs, math.random, math.pi

local function step(ratio) return max(1, min(STEPS, floor(ratio * STEPS + 0.5))) end

-- Width of the shaped end, plus everything the border around it needs
local function ends(design, h, border)
	local shape, k = design.shape, floor(design.rounding / 100 * STEPS + 0.5)
	if shape == "square" or k == 0 then return { cap = 0, ext = border, ocap = border } end
	local cap = k / STEPS * h / 2
	local e = { shape = shape, k = k, cap = cap, ext = border, ocap = cap }
	if shape == "round" then
		e.ocap = cap + border
	elseif shape == "cut" then
		e.ocap = cap + border * 0.586
	elseif shape == "point" then
		local s = k / STEPS
		e.ext, e.ocap = border * sqrt(1 + s * s), cap + s * border
	end
	e.ok = step(e.ocap / (h / 2 + border))
	return e
end

local function setMask(mask, file) mask:SetTexture(file, "CLAMP", "CLAMP") end

local function hsv(h)
	h = h % 1 * 6
	local x = 1 - abs(h % 2 - 1)
	local r, g, b
	if h < 1 then r, g, b = 1, x, 0 elseif h < 2 then r, g, b = x, 1, 0 elseif h < 3 then r, g, b = 0, 1, x
	elseif h < 4 then r, g, b = 0, x, 1 elseif h < 5 then r, g, b = x, 0, 1 else r, g, b = 1, 0, x end
	return 0.25 + r * 0.75, 0.25 + g * 0.75, 0.25 + b * 0.75
end

local FONT_FILES = { friz = "Fonts\\FRIZQT__.TTF", arial = "Fonts\\ARIALN.TTF", morpheus = "Fonts\\MORPHEUS.TTF", skurri = "Fonts\\SKURRI.TTF" }
-- These files have no letters for Russian, Korean and Chinese. The game's standard font does.
ns.LATIN = not ({ ruRU = true, koKR = true, zhCN = true, zhTW = true })[GetLocale()]
local OUTLINES = { shadow = "", none = "", thin = "OUTLINE", thick = "THICKOUTLINE" }
function ns.SetFont(fs, design, size)
	local file, flags = ns.LATIN and FONT_FILES[design.font], OUTLINES[design.outline] or ""
	local name = design.font:match("^lsm:(.+)$")
	local media = name and LibStub and LibStub("LibSharedMedia-3.0", true)
	if media then file = media:Fetch("font", name, true) end
	if not (file and fs:SetFont(file, size, flags)) then fs:SetFont(STANDARD_TEXT_FONT, size, flags) end
	local a = design.outline == "shadow" and 1 or 0
	fs:SetShadowColor(0, 0, 0, a)
	fs:SetShadowOffset(a, -a)
end

--------------------------------------------------------------------------------
-- Glow and shadow: nine pieces of a soft square
--------------------------------------------------------------------------------

local function newRim(parent, file, sub)
	local rim = { t = {} }
	for i = 1, 9 do
		local t = parent:CreateTexture(nil, "BACKGROUND", nil, sub)
		rim.t[i] = t
	end
	function rim:Set(size, inner, h, radius, y, r, g, b, a)
		local on = size > 0 and a > 0
		local best = 1
		if on then
			local want = radius / (radius + size)
			for i, q in ipairs(RADII) do if abs(q - want) < abs(RADII[best] - want) then best = i end end
		end
		for i, t in ipairs(self.t) do
			t:SetShown(on)
			if on then
				t:SetTexture(file .. best)
				local col, row = (i - 1) % 3, floor((i - 1) / 3)
				local corner = min(h / 2 + inner + size, size / (1 - RADII[best]))
				local l, rr = -size - inner, size + inner
				t:ClearAllPoints()
				if col == 0 then t:SetPoint("LEFT", parent, "LEFT", l, 0) t:SetWidth(corner)
				elseif col == 2 then t:SetPoint("RIGHT", parent, "RIGHT", rr, 0) t:SetWidth(corner)
				else t:SetPoint("LEFT", parent, "LEFT", l + corner, 0) t:SetPoint("RIGHT", parent, "RIGHT", rr - corner, 0) end
				local top, bottom = h / 2 + size + inner, -h / 2 - size - inner
				if row == 0 then bottom = top - corner elseif row == 2 then top = bottom + corner else top, bottom = top - corner, bottom + corner end
				local p, rel, rp, x = t:GetPoint(1)
				t:SetPoint(p, rel, rp, x, (top + bottom) / 2 + y)
				if col == 1 then t:SetPoint("RIGHT", parent, "RIGHT", rr - corner, (top + bottom) / 2 + y) end
				t:SetHeight(max(0.01, top - bottom))
				t:SetTexCoord(col == 0 and 0 or 0.5, col == 2 and 1 or 0.5, row == 0 and 0 or 0.5, row == 2 and 1 or 0.5)
				t:SetVertexColor(r, g, b, a)
			end
		end
	end
	function rim:Alpha(a) for _, t in ipairs(self.t) do t:SetAlpha(a) end end
	return rim
end

--------------------------------------------------------------------------------
-- Figures: drawings, 3D models of the game, or pictures of the player
--------------------------------------------------------------------------------

function ns.CreateFigure(parent)
	local f = CreateFrame("Frame", nil, parent)
	f:SetSize(1, 1)
	local art = f:CreateTexture(nil, "ARTWORK")
	art:SetPoint("CENTER")
	local model, id, gif, frame, mirrored, drawing, turned
	local function show()
		if not model or not id then return end
		local kind, what = id:sub(1, 1), id:sub(3)
		if kind == "u" then model:SetUnit(what) elseif kind == "c" then model:SetCreature(tonumber(what)) else model:SetDisplayInfo(tonumber(what)) end
		model:SetFacing(f.flip and 0.5 or -0.5)
	end
	local function drawGif()
		local now = ns.Own:Frame(gif)
		if now == frame then return end
		frame = now
		local l, r, t, b = ns.Own:Cell(gif, now)
		if mirrored then l, r = r, l end
		art:SetTexCoord(l, r, t, b)
	end
	function f:Set(newId, size, flip)
		gif = ns.Own.by[newId]
		self.on = newId ~= "none" and (gif ~= nil or not newId:match("^gs?:"))
		self:SetScript("OnUpdate", nil)
		self.size, self.flip = size, flip
		self:SetShown(self.on)
		if not self.on then id = nil return end
		self:SetSize(size, size)
		local file = newId:match("^a:(%w+)$")
		art:SetShown(file ~= nil or gif ~= nil)
		if model then model:SetShown(file == nil and gif == nil) end
		art:SetRotation(0)
		art:SetTexCoord(0, 1, 0, 1)
		if gif then
			id, frame, mirrored = nil, nil, flip
			art:SetTexture(gif.path)
			local k = size / max(gif.w, gif.h)
			self.gw, self.gh = gif.w * k, gif.h * k
			drawGif()
			if gif.n > 1 then self:SetScript("OnUpdate", drawGif) end
			self:Move("none", 0)
			return
		end
		if file then
			id, drawing, mirrored = nil, file, flip or false
			art:SetTexture(M .. "fig\\" .. file .. (flip and "-r" or ""))
			art:SetSize(size, size)
			self:Move("none", 0)
			return
		end
		if not model then
			model = CreateFrame("PlayerModel", nil, self)
			model:SetPoint("CENTER")
			model:EnableMouse(false)
			model:SetScript("OnShow", show) -- the game forgets the model while it is hidden
		end
		model:SetSize(size * 1.3, size * 1.3)
		if id ~= newId or self.lastFlip ~= flip then
			id, self.lastFlip = newId, flip
			show()
		end
		self:Move("none", 0)
	end
	function f:Reload() if id and id:sub(1, 2) == "u:" then show() end end
	function f:Move(kind, t)
		if not self.on then return end
		local s, x, y, turn, k = self.size, 0, 0, 0, 1
		if kind == "bob" then y = sin(t * 2.2) * s * 0.07
		elseif kind == "breathe" then k = 1 + sin(t * 2) * 0.045
		elseif kind == "wiggle" then turn = sin(t * 3) * 0.16
		elseif kind == "spin" then turn = t * 1.5
		elseif kind == "jump" then
			local p = t * 1.1 % 1
			if p < 0.5 then y = sin(p * 2 * pi) * s * 0.28 end
		elseif kind == "swing" then -- hangs from above like a bell
			turn = sin(t * 2.4) * 0.34
			x, y = sin(turn) * s * 0.4, (1 - cos(turn)) * s * 0.4
		elseif kind == "flip" then turn = t * 2.4
		elseif kind == "dance" then
			turn, x, y = sin(t * 5) * 0.2, sin(t * 5) * s * 0.07, abs(cos(t * 5)) * s * 0.12
		elseif kind == "circle" then x, y = cos(t * 2) * s * 0.12, sin(t * 2) * s * 0.12
		elseif kind == "heartbeat" then -- two beats and a rest
			local p = t * 0.9 % 1
			k = 1 + (p < 0.16 and sin(p / 0.16 * pi) * 0.16 or p > 0.22 and p < 0.4 and sin((p - 0.22) / 0.18 * pi) * 0.1 or 0)
		elseif kind == "shake" then -- a short shiver now and then
			local p = t * 0.6 % 1
			if p < 0.35 then local a = sin(p / 0.35 * pi) x, turn = sin(t * 38) * s * 0.035 * a, sin(t * 31) * 0.09 * a end
		end
		local tall = kind == "heartbeat" and k or 2 - k -- the beating heart grows, a breath only moves
		if model and id then
			model:SetPoint("CENTER", x, y)
			if turn ~= 0 or turned then model:SetFacing((self.flip and 0.5 or -0.5) + turn * ((kind == "spin" or kind == "flip") and 1 or 2)) end
			turned = turn ~= 0
		elseif gif then
			-- Pictures of a sheet cannot be rotated: they sway sideways and turn like a coin.
			local c = (kind == "spin" or kind == "flip") and cos(turn) or 1
			local mirror = (c < 0) ~= (self.flip or false)
			if mirror ~= mirrored then mirrored, frame = mirror, nil drawGif() end
			art:SetPoint("CENTER", kind == "wiggle" and turn * s * 0.6 or x, y)
			art:SetSize(max(1, self.gw * k * abs(c)), self.gh * tall)
		else
			local c = 1
			if kind == "flip" then
				c, turn = cos(turn), 0
				local mirror = (c < 0) ~= (self.flip or false)
				if mirror ~= mirrored then mirrored = mirror art:SetTexture(M .. "fig\\" .. drawing .. (mirror and "-r" or "")) end
			end
			art:SetPoint("CENTER", x, y)
			art:SetSize(max(1, s * k * abs(c)), s * tall)
			art:SetRotation(turn)
		end
	end
	f:Hide()
	return f
end

--------------------------------------------------------------------------------
-- Particles
--------------------------------------------------------------------------------

-- Direction x and y per second in bar heights; big: times the size; sway: swings sideways or up and down
local KINDS = {
	bubble = { 0.05, 0.7 }, dot = { 0.25, 0.8, add = true }, spark4 = { 0, 0, twinkle = true, add = true }, star = { 0.3, 0.1, twinkle = true },
	heart = { 0.05, 0.6 }, snow = { 0.15, -0.6 }, leaf = { 0.35, -0.45, turn = true },
	petal = { 0.45, -0.4, turn = true }, flame = { 0.12, 0.8, add = true }, rain = { 0.12, -1.5 }, note = { 0.3, 0.45, sway = "x", big = 1.4 }, confetti = { 0.15, -0.6, turn = true, colors = true },
	bat = { 0.8, 0.06, sway = "y", big = 2.2 }, rune = { 0, 0, twinkle = true, add = true, big = 1.6 }, smoke = { 0.2, 0.3, big = 2.4 },
}

local function spawn(p, w, h, kind, anywhere)
	p.size = h * (0.22 + random() * 0.26) * (kind.big or 1)
	p.x = random() * w
	p.life, p.age = 1.4 + random() * 2.2, 0
	p.vx, p.vy = kind[1] * (0.5 + random()) * h, kind[2] * (0.6 + random() * 0.8) * h
	p.y = kind[2] > 0 and -p.size or kind[2] < 0 and h + p.size or random() * h
	p.spin = random() * 6
	if kind.colors then p.t:SetVertexColor(hsv(random())) end
	if anywhere then p.y, p.age = random() * h, random() * p.life end
end

--------------------------------------------------------------------------------
-- The bar
--------------------------------------------------------------------------------

local SLOT = { -- point, relative point, justify, row
	tl = { "BOTTOMLEFT", "TOPLEFT", "LEFT", 1 }, tc = { "BOTTOM", "TOP", "CENTER", 1 }, tr = { "BOTTOMRIGHT", "TOPRIGHT", "RIGHT", 1 },
	il = { "LEFT", "LEFT", "LEFT", 0 }, ic = { "CENTER", "CENTER", "CENTER", 0 }, ir = { "RIGHT", "RIGHT", "RIGHT", 0 },
	bl = { "TOPLEFT", "BOTTOMLEFT", "LEFT", -1 }, bc = { "TOP", "BOTTOM", "CENTER", -1 }, br = { "TOPRIGHT", "BOTTOMRIGHT", "RIGHT", -1 },
}

-- lite: a still picture without texts and effects
function ns.CreateBar(parent, lite)
	local bar = CreateFrame("Frame", nil, parent)
	bar.p, bar.time = 0, random() * 10

	local shadow = newRim(bar, M .. "fx\\shadow", -8)
	local glow = newRim(bar, M .. "fx\\glow", -7)
	local maskL, maskR = bar:CreateMaskTexture(), bar:CreateMaskTexture()
	local function shaped(t) t:AddMaskTexture(maskL) t:AddMaskTexture(maskR) return t end
	local function part(frame, layer, sub, file, add)
		local t = frame:CreateTexture(nil, layer, nil, sub)
		if file then t:SetTexture(file) end
		if add then t:SetBlendMode("ADD") end
		return shaped(t)
	end

	local bg = part(bar, "BACKGROUND", 0, WHITE)
	bg:SetAllPoints()
	local rested, quest, fill = part(bar, "ARTWORK", 0), part(bar, "ARTWORK", 1), part(bar, "ARTWORK", 2)

	-- Everything in here is cut off where the experience ends.
	local clip = CreateFrame("Frame", nil, bar)
	clip:SetClipsChildren(true)
	clip:SetPoint("TOPLEFT") clip:SetPoint("BOTTOMLEFT")
	local inner = CreateFrame("Frame", nil, clip)
	inner:SetAllPoints(bar)
	local pictures, own = {}, nil -- the fill made of an own picture
	local shine = part(inner, "ARTWORK", 0, M .. "fx\\shine", true)
	local flash = part(inner, "OVERLAY", 1, WHITE, true)
	flash:SetAllPoints(bar)
	flash:SetAlpha(0)

	local top = CreateFrame("Frame", nil, bar) -- above the fill
	top:SetAllPoints()
	top:SetFrameLevel(bar:GetFrameLevel() + 4)
	local sheen = part(top, "ARTWORK", 0, M .. "fx\\sheen", true)
	sheen:SetAllPoints(bar)
	local spark = part(top, "ARTWORK", 1, M .. "fx\\spark", true)
	local ticks = {}

	-- The border: a shaped piece at each end and two lines
	local function edge(point)
		local t = top:CreateTexture(nil, "OVERLAY", nil, 1)
		t:SetTexture(WHITE)
		local outer, hole = top:CreateMaskTexture(), top:CreateMaskTexture()
		t:AddMaskTexture(outer) t:AddMaskTexture(hole)
		return { t = t, outer = outer, hole = hole, point = point, sign = point == "LEFT" and 1 or -1, suffix = point == "LEFT" and "l" or "r" }
	end
	local edges = { edge("LEFT"), edge("RIGHT") }
	local lineT, lineB = top:CreateTexture(nil, "OVERLAY", nil, 1), top:CreateTexture(nil, "OVERLAY", nil, 1)
	lineT:SetTexture(WHITE) lineB:SetTexture(WHITE)

	local figures, texts = {}, {}
	local front = CreateFrame("Frame", nil, bar)
	front:SetAllPoints()
	front:SetFrameLevel(bar:GetFrameLevel() + 14)
	bar.front = front
	if not lite then
		for id, s in pairs(SLOT) do
			local fs = front:CreateFontString(nil, "OVERLAY")
			fs:SetFont(STANDARD_TEXT_FONT, 12, "")
			fs:SetJustifyH(s[3])
			fs:SetWordWrap(false)
			texts[id] = fs
		end
	end
	bar.texts = texts

	local particles, bursts, gains = {}, {}, {}
	local d, w, h, z, e = nil, 1, 1, 1, nil

	-- Light running around the edge: the way as a list of points, each with its distance from the start
	local LIGHTS, TAIL = 2, 8
	local lights, way = {}, {}
	local function layWay(border)
		for i = #way, 1, -1 do way[i] = nil end
		local out = border / 2
		local x2, y2, cx = w + out, h / 2 + out, e.cap
		local cy = e.shape == "point" and h / 2 or cx
		local function add(x, y)
			local last = way[#way]
			local gone = last and last[3] + sqrt((x - last[1]) ^ 2 + (y - last[2]) ^ 2) or 0
			if not last or gone > last[3] then way[#way + 1] = { x, y, gone } end
		end
		-- One corner; sx, sy: which one. Runs from the long side to the short one, or back.
		local function corner(sx, sy, back)
			local n = cx > 0 and 5 or 0
			for i = 0, n do
				local a = (back and n - i or i) / max(1, n)
				local dx, dy = a, 1 - a -- straight
				if e.shape == "round" then dx, dy = sin(a * pi / 2), cos(a * pi / 2) elseif e.shape == "scoop" then dx, dy = 1 - cos(a * pi / 2), 1 - sin(a * pi / 2) end
				local x, y = x2 - cx * (1 - dx), y2 - cy * (1 - dy)
				add(sx > 0 and x or w - x, y * sy)
			end
		end
		corner(1, 1) corner(1, -1, true) corner(-1, -1) corner(-1, 1, true)
		add(way[1][1], way[1][2])
	end
	local function paintLights(t)
		local length = way[#way][3]
		local head = t * (40 + d.orbit * 4) * z
		for n = 0, LIGHTS - 1 do
			for i = 1, TAIL do
				local at, k = (head + length * n / LIGHTS - (i - 1) * h * 0.13) % length, 2
				while k < #way and way[k][3] < at do k = k + 1 end
				local a, b = way[k - 1], way[k]
				local part = (at - a[3]) / max(0.001, b[3] - a[3])
				lights[n * TAIL + i]:SetPoint("CENTER", bar, "LEFT", a[1] + (b[1] - a[1]) * part, a[2] + (b[2] - a[2]) * part)
			end
		end
	end

	-- Sparks flying off the end of the experience
	local trail, nextSpark = {}, 0
	local function moveTrail(dt)
		nextSpark = nextSpark - dt
		local p = min(1, bar.p)
		for _, s in ipairs(trail) do
			if not s.age and nextSpark <= 0 and d.trail > 0 and p > 0.004 and not (bar.data and bar.data.atMax) then
				nextSpark = 0.3 - d.trail / 400
				s.age, s.life, s.size = 0, 0.5 + random() * 0.6, h * (0.35 + random() * 0.4)
				s.x, s.y, s.vx, s.vy = p * w, (random() - 0.5) * h * 0.7, (random() - 0.65) * h * 2.4, (0.3 + random()) * h * 1.5
			end
			if s.age then
				s.age = s.age + dt
				local k = s.age / s.life
				if k >= 1 then s.age = nil s.t:Hide() else
					s.vy = s.vy - h * 3 * dt
					s.x, s.y = s.x + s.vx * dt, s.y + s.vy * dt
					s.t:SetPoint("CENTER", bar, "LEFT", s.x, s.y)
					s.t:SetSize(s.size * (1 - k * 0.5), s.size * (1 - k * 0.5))
					s.t:SetAlpha(1 - k)
					s.t:Show()
				end
			end
		end
	end

	-- Colours of the fill; rainbow moves them
	local function paintFill()
		local r, g, b, a = ns.RGBA(d.fill1)
		local r2, g2, b2, a2 = ns.RGBA(d.fill2)
		if d.classColor then
			local _, class = UnitClass("player")
			local c = RAID_CLASS_COLORS and RAID_CLASS_COLORS[class]
			if c then r, g, b, r2, g2, b2 = c.r * 0.6, c.g * 0.6, c.b * 0.6, c.r, c.g, c.b end
		end
		if d.rainbow > 0 then
			local t = bar.time * d.rainbow / 400
			r, g, b = hsv(t)
			r2, g2, b2 = hsv(t + 0.3)
		end
		fill:SetGradient("HORIZONTAL", CreateColor(r, g, b, a), CreateColor(r2, g2, b2, a2))
	end

	local function texture(t, from, to, offset)
		local x, wide = from * w, (to - from) * w
		t:SetShown(wide > 0.3)
		if wide <= 0.3 then return end
		t:ClearAllPoints()
		t:SetPoint("TOPLEFT", x, 0)
		t:SetSize(wide, h)
		if d.fill ~= "flat" then
			local u = x / (h * 4) + offset
			t:SetTexCoord(u, u + wide / (h * 4), 0, 1)
		else
			t:SetTexCoord(0, 1, 0, 1)
		end
	end

	-- An own picture as fill: side by side, cut to the bar, or stretched
	local function paintOwn()
		local count = 0
		if own then
			local frame, wide = lite and 1 or ns.Own:Frame(own), h * own.w / own.h
			local x1, x2, y1, y2, x = 0, 1, 0, 1, 0
			if d.fillFit == "tile" then
				wide = max(wide, w / 50)
				local moved = bar.time * d.flow / 250 * h * 4 % wide
				x = d.flow > 0 and moved - wide or 0
				count = math.ceil((w - x) / wide)
			else
				if d.fillFit == "cover" then
					local part = wide / w -- how much of the picture's height fits, or of its width
					if part <= 1 then y1 = (1 - part) * d.fillPos / 100 y2 = y1 + part else x1 = (1 - 1 / part) * d.fillPos / 100 x2 = x1 + 1 / part end
				end
				count, wide = 1, w
			end
			local l, r, t, b = ns.Own:Cell(own, frame, x1, x2, y1, y2)
			for i = 1, count do
				local p = pictures[i]
				if not p then
					p = part(inner, "ARTWORK", -1)
					pictures[i] = p
				end
				if p.file ~= own.path then p.file = own.path p:SetTexture(own.path) end
				p:SetTexCoord(l, r, t, b)
				p:SetSize(wide, h)
				p:SetPoint("LEFT", bar, "LEFT", x + (i - 1) * wide, 0)
				p:Show()
			end
		end
		for i = count + 1, #pictures do pictures[i]:Hide() end
	end

	-- Places everything that depends on the shown experience
	local function place() -- the running figure stands on the bar
		local data = bar.data
		if not d or not data then return end
		local p, whole = min(1, bar.p), max(1, data.max or 1)
		local q = min(1, p + (data.quest or 0) / whole)
		local r = min(1, q + (data.rested or 0) / whole)
		if data.atMax then p, q, r = 1, 1, 1 end
		local offset = -(bar.time * d.flow / 250) % 1
		if own then fill:Hide() else texture(fill, 0, p, offset) end
		texture(quest, p, q, offset)
		texture(rested, q, r, offset)
		clip:SetWidth(max(0.01, p * w))
		clip:SetShown(p * w > 0.3)
		spark:SetShown(d.spark > 0 and p > 0.004 and p < 0.996)
		spark:SetPoint("CENTER", bar, "LEFT", p * w, 0)
		if figures.figRun then figures.figRun:SetPoint("CENTER", bar, "LEFT", p * w + d.figRunX * z, h / 2 + (d.figRunSize * 0.43 + d.figRunY) * z) end
	end

	-- width, height: other size than in the design, everything else shrinks with it
	function bar:Apply(design, width, height, withFigures)
		d = design
		w, h = width or d.width, height or d.height
		z = h / d.height
		if not height then z = 1 end
		self:SetSize(w, h)
		self.design = d
		local border = d.border > 0 and (z < 1 and max(1, d.border * z) or d.border) or 0
		border = min(border, h / 2)
		e = ends(d, h, border)

		-- Shape
		local base = e.shape and M .. "shape\\" .. e.shape .. e.k
		for i, mask in ipairs({ maskL, maskR }) do
			setMask(mask, base and base .. (i == 1 and "-l" or "-r") or WHITE)
			mask:ClearAllPoints()
			mask:SetPoint(i == 1 and "TOPLEFT" or "TOPRIGHT", bar)
			mask:SetSize(max(1, e.cap), h)
		end

		-- Border
		local r, g, b, a = ns.RGBA(d.borderColor)
		for _, s in ipairs(edges) do
			s.t:SetShown(border > 0)
			s.t:SetVertexColor(r, g, b, a)
			s.t:ClearAllPoints()
			s.t:SetPoint(s.point, bar, s.point, -s.sign * e.ext, 0)
			s.t:SetSize(max(0.01, e.ext + e.cap), h + border * 2)
			setMask(s.outer, base and M .. "shape\\" .. e.shape .. e.ok .. "-" .. s.suffix or WHITE)
			s.outer:ClearAllPoints()
			s.outer:SetPoint(s.point, bar, s.point, -s.sign * e.ext, 0)
			s.outer:SetSize(max(1, e.ocap), h + border * 2)
			setMask(s.hole, base and base .. "-o" .. s.suffix or WHITE)
			s.hole:ClearAllPoints()
			s.hole:SetPoint(s.point, bar, s.point, -s.sign * PADDING * h, 0)
			s.hole:SetSize(e.cap + PADDING * h, h * (1 + 2 * PADDING))
		end
		for i, t in ipairs({ lineT, lineB }) do
			t:SetShown(border > 0)
			t:SetVertexColor(r, g, b, a)
			t:ClearAllPoints()
			local mine, bars = i == 1 and "BOTTOM" or "TOP", i == 1 and "TOP" or "BOTTOM"
			t:SetPoint(mine .. "LEFT", bar, bars .. "LEFT", e.cap, 0)
			t:SetPoint(mine .. "RIGHT", bar, bars .. "RIGHT", -e.cap, 0)
			t:SetHeight(max(0.01, border))
		end

		-- Surface
		bg:SetVertexColor(ns.RGBA(d.bg))
		own = ns.Own.by[d.fill]
		-- A picture that is not there, for example in a design of a friend, is replaced.
		local file = d.fill == "flat" and WHITE or M .. "fill\\" .. (d.fill:find(":", 1, true) and "smooth" or d.fill)
		for _, t in ipairs({ fill, quest, rested }) do t:SetTexture(file, "REPEAT", "CLAMP") end
		quest:SetVertexColor(ns.RGBA(d.quest))
		rested:SetVertexColor(ns.RGBA(d.rested))
		paintFill()
		paintOwn()
		sheen:SetShown(d.sheen > 0)
		sheen:SetAlpha(d.sheen / 100 * 0.6)
		spark:SetSize(h * 0.75, h * 1.1)
		spark:SetAlpha(d.spark / 100)
		shine:SetSize(h * 2.6, h)
		shine:Hide()
		for i = 1, max(#ticks, d.ticks > 1 and d.ticks - 1 or 0) do
			if not ticks[i] then ticks[i] = part(top, "ARTWORK", 2, WHITE) end
			local t = ticks[i]
			t:SetShown(i < d.ticks)
			t:SetVertexColor(0, 0, 0, 0.4)
			t:SetSize(max(1, 1.5 * z), h)
			t:SetPoint("CENTER", bar, "LEFT", w * i / max(1, d.ticks), 0)
		end

		-- Light around the edge and sparks at the end
		if d.orbit > 0 and not lite then layWay(border) end
		for i = 1, d.orbit > 0 and not lite and LIGHTS * TAIL or #lights do
			local t = lights[i]
			if not t then
				t = top:CreateTexture(nil, "OVERLAY", nil, 2)
				t:SetTexture(M .. "fx\\dot")
				t:SetBlendMode("ADD")
				lights[i] = t
			end
			t:SetShown(d.orbit > 0)
			local k = 1 - ((i - 1) % TAIL) / TAIL
			local lr, lg, lb = ns.RGBA(d.glowColor)
			t:SetVertexColor(lr + (1 - lr) * k * 0.6, lg + (1 - lg) * k * 0.6, lb + (1 - lb) * k * 0.6, k)
			t:SetSize(h * (0.2 + 0.4 * k), h * (0.2 + 0.4 * k))
		end
		for i = 1, d.trail > 0 and not lite and 14 or #trail do
			local s = trail[i]
			if not s then
				s = { t = top:CreateTexture(nil, "OVERLAY", nil, 3) }
				s.t:SetTexture(M .. "fx\\spark4")
				s.t:SetBlendMode("ADD")
				s.t:Hide()
				trail[i] = s
			end
			s.t:SetVertexColor(ns.RGBA(d.fill2))
		end

		-- Shadow and glow
		shadow:Set(d.shadow * z, border, h, e.cap + border, d.shadowY * z, 0, 0, 0, d.shadowAlpha / 100)
		local gr, gg, gb, ga = ns.RGBA(d.glowColor)
		glow:Set(d.glow * z, border, h, e.cap + border, 0, gr, gg, gb, ga)
		glow:Alpha(1)

		-- Figures
		for _, key in ipairs({ "figL", "figR", "figRun" }) do
			local id = (lite and not withFigures) and "none" or d[key]
			if id ~= "none" and not figures[key] then
				figures[key] = ns.CreateFigure(bar)
				figures[key]:SetFrameLevel(bar:GetFrameLevel() + (key == "figRun" and 11 or 8))
			end
			local f = figures[key]
			if f then
				f:Set(id, d[key .. "Size"] * z, d[key .. "Flip"])
				if key == "figL" then f:SetPoint("CENTER", bar, "LEFT", d.figLX * z, d.figLY * z)
				elseif key == "figR" then f:SetPoint("CENTER", bar, "RIGHT", d.figRX * z, d.figRY * z) end
			end
		end

		-- Texts
		local pad = max(8, e.cap * 0.75)
		-- Texts keep clear of the figures at the sides.
		local padL, padR = pad, pad
		if d.figL ~= "none" then padL = min(w / 3, max(pad, d.figLSize / 2 + d.figLX + 4)) end
		if d.figR ~= "none" then padR = min(w / 3, max(pad, d.figRSize / 2 - d.figRX + 4)) end
		for id, fs in pairs(texts) do
			local s = SLOT[id]
			ns.SetFont(fs, d, d.fontSize)
			fs:SetTextColor(ns.RGBA(d.textColor))
			fs:ClearAllPoints()
			local x = s[3] == "LEFT" and padL or s[3] == "RIGHT" and -padR or 0
			fs:SetPoint(s[1], bar, s[2], x, s[4] * (border + 5))
		end

		-- Particles
		local kind = not lite and KINDS[d.particle]
		for i = 1, max(#particles, kind and d.particles or 0) do
			local p = particles[i]
			if not p then
				p = { t = part(inner, "ARTWORK", 2) }
				particles[i] = p
			end
			p.on = kind and i <= d.particles
			p.t:SetShown(p.on or false)
			if p.on then
				p.t:SetAlpha(1)
				p.t:SetTexture(M .. "fx\\" .. d.particle)
				p.t:SetBlendMode(kind.add and "ADD" or "BLEND")
				p.t:SetVertexColor(ns.RGBA(d.particleColor))
				p.t:SetRotation(0)
				spawn(p, w, h, kind, true)
			end
		end

		place()
		self:RefreshTexts()
		self:Wake()
	end

	function bar:RefreshTexts()
		if lite or not d or not self.data then return end
		for id, fs in pairs(texts) do fs:SetText(ns.Text(d[id], self.data, d)) end
		self:HoverTexts()
	end
	function bar:HoverTexts()
		local show = not (d and d.textHover) or self.hover or self.demo
		for _, fs in pairs(texts) do fs:SetShown(show and true or false) end
	end

	-- instant: no smooth movement
	function bar:SetData(data, instant, up)
		self.data = data
		self.target = min(1, (data.xp or 0) / max(1, data.max or 1))
		if up and not instant then self.wrap = true end -- fill up first, then start again
		if instant or lite then self.p, self.wrap = self.target, nil end
		place()
		self:RefreshTexts()
		self:Wake()
	end

	function bar:Gain(amount)
		if lite or not d or amount <= 0 then return end
		if d.gainFlash then self.flash = 1 end
		if d.gainText then
			local g
			for _, x in ipairs(gains) do if not x.age then g = x break end end
			if not g then
				if #gains >= 5 then return end
				g = { fs = front:CreateFontString(nil, "OVERLAY") }
				gains[#gains + 1] = g
			end
			ns.SetFont(g.fs, d, d.fontSize + 2)
			g.fs:SetText(ns.L.GAIN:format(ns.Group(amount)))
			g.fs:SetTextColor(ns.RGBA(d.quest))
			g.fs:Show()
			g.age, g.x = 0, min(w - 30, max(30, self.p * w))
		end
		self:Wake()
	end

	function bar:Burst()
		if lite or not d or not d.levelBurst then return end
		for i = 1, 26 do
			local b = bursts[i]
			if not b then
				b = { t = front:CreateTexture(nil, "OVERLAY", nil, 2) }
				b.t:SetBlendMode("ADD")
				bursts[i] = b
			end
			b.age, b.life = 0, 0.9 + random() * 0.8
			b.ring = i <= 2
			local add = b.ring or d.burst == "spark4" or d.burst == "flame" or d.burst == "snow"
			b.t:SetTexture(M .. "fx\\" .. (b.ring and "ring" or d.burst))
			b.t:SetBlendMode(add and "ADD" or "BLEND")
			b.fall = d.burst == "confetti" or d.burst == "petal" or d.burst == "snow"
			b.t:SetRotation(0)
			local r, g, bb = ns.RGBA(i % 2 == 0 and d.fill2 or d.quest)
			if d.burst == "confetti" and not b.ring then r, g, bb = hsv(random()) end
			b.t:SetVertexColor(r, g, bb, 1)
			b.x, b.angle, b.speed, b.size = random() * w, random() * 2 * pi, 40 + random() * 90, 12 + random() * 20
			b.t:Show()
		end
		self.flash = 1
		self:Wake()
	end

	function bar:Reload() for _, f in pairs(figures) do f:Reload() end end

	-- Runs only while something moves.
	local function busy()
		if d.flow > 0 and d.fill ~= "flat" or d.shine > 0 or d.rainbow > 0 or (d.pulse > 0 or d.flicker > 0) and d.glow > 0 then return true end
		if d.orbit > 0 or d.trail > 0 or d.questPulse > 0 and quest:IsShown() then return true end
		for _, s in ipairs(trail) do if s.age then return true end end
		if own and own.n > 1 then return true end
		if KINDS[d.particle] or bar.flash or bar.wrap or abs(bar.p - (bar.target or 0)) > 0.0002 then return true end
		for key, f in pairs(figures) do if f.on and d[key .. "Move"] ~= "none" then return true end end
		for _, g in ipairs(gains) do if g.age then return true end end
		for _, b in ipairs(bursts) do if b.age then return true end end
		return false
	end

	local wait = 0
	local function update(_, elapsed)
		wait = wait + elapsed
		if wait < 0.015 then return end
		local dt = min(wait, 0.1)
		wait = 0
		bar.time = bar.time + dt
		local t = bar.time

		local target = bar.wrap and 1 or bar.target or 0
		local gap = target - bar.p
		bar.p = abs(gap) < 0.0005 and target or bar.p + gap * min(1, dt * 5)
		if bar.wrap and bar.p > 0.995 then bar.p, bar.wrap = 0, nil end
		place()

		if d.rainbow > 0 then paintFill() end
		if own then paintOwn() end
		if (d.pulse > 0 or d.flicker > 0) and d.glow > 0 then
			local a = d.pulse > 0 and 1 - (0.5 - 0.5 * sin(t * (1 + d.pulse / 25))) * 0.75 or 1
			-- Waves of different length together look as restless as a fire.
			if d.flicker > 0 then a = a * (1 - d.flicker / 100 * 0.75 * (0.5 + 0.25 * sin(t * 11) + 0.15 * sin(t * 17.3 + 1) + 0.1 * sin(t * 29.7))) end
			glow:Alpha(a)
		end
		if d.questPulse > 0 then
			local r, g, b, a = ns.RGBA(d.quest)
			quest:SetVertexColor(r, g, b, a * (0.78 + 0.22 * sin(t * (1.5 + d.questPulse / 20))))
		end
		if d.orbit > 0 then paintLights(t) end
		if #trail > 0 then moveTrail(dt) end
		if d.shine > 0 then
			local round = 1.2 + (100 - d.shine) / 12
			local x = t % round / 1.1
			shine:SetShown(x < 1)
			if x < 1 then shine:SetPoint("CENTER", bar, "LEFT", x * (w + h * 3) - h * 1.5, 0) shine:SetAlpha(0.7) end
		end
		if bar.flash then
			bar.flash = bar.flash - dt * 1.6
			if bar.flash <= 0 then bar.flash = nil end
			flash:SetAlpha(max(0, bar.flash or 0) * 0.55)
		end

		local kind = KINDS[d.particle]
		if kind then
			local speed = d.particleSpeed / 40
			for _, p in ipairs(particles) do
				if p.on then
					p.age = p.age + dt * (0.5 + speed / 2)
					p.x, p.y = p.x + p.vx * dt * speed, p.y + p.vy * dt * speed
					if p.age > p.life or p.x > w + p.size or p.y > h + p.size * 1.1 or p.y < -p.size * 1.1 then spawn(p, w, h, kind) end
					local fade = min(1, p.age * 3, (p.life - p.age) * 3)
					if kind.twinkle then fade = fade * (0.55 + 0.45 * sin(t * 5 + p.spin * 7)) end
					p.t:SetAlpha(max(0, min(1, fade)))
					p.t:SetSize(p.size, p.size)
					if kind.turn then p.t:SetRotation(p.spin + t * 1.5) end
					local sway = kind.sway and sin(t * 3 + p.spin) * h * 0.15 or 0
					p.t:SetPoint("CENTER", bar, "BOTTOMLEFT", p.x + (kind.sway == "x" and sway or 0), p.y + (kind.sway == "y" and sway or 0))
				end
			end
		end

		for key, f in pairs(figures) do if f.on then f:Move(d[key .. "Move"], t) end end

		for _, g in ipairs(gains) do
			if g.age then
				g.age = g.age + dt
				if g.age > 1.6 then g.age = nil g.fs:Hide() else
					g.fs:SetPoint("BOTTOM", bar, "TOPLEFT", g.x, (d.figRun ~= "none" and d.figRunSize * 0.9 or 4) + g.age * 26)
					g.fs:SetAlpha(min(1, (1.6 - g.age) * 2))
				end
			end
		end
		for _, b in ipairs(bursts) do
			if b.age then
				b.age = b.age + dt
				local k = b.age / b.life
				if k >= 1 then b.age = nil b.t:Hide() else
					b.t:SetAlpha(1 - k)
					if b.ring then
						b.t:SetSize(h * (1 + k * 7), h * (1 + k * 7))
						b.t:SetPoint("CENTER", bar, "CENTER")
					else
						b.t:SetSize(b.size, b.size)
						b.t:SetPoint("CENTER", bar, "LEFT", b.x + cos(b.angle) * b.speed * k, b.fall and b.speed * (1.6 * k - 2.6 * k * k) or sin(b.angle) * b.speed * k)
						if b.fall then b.t:SetRotation(b.angle + k * 5) end
					end
				end
			end
		end

		if not busy() then bar:SetScript("OnUpdate", nil) end
	end
	function bar:Wake()
		if not lite and d and self.data then self:SetScript("OnUpdate", busy() and update or nil) end
	end
	return bar
end
