-- The player's own pictures and GIFs. The converter page writes them into the folder XPAtelier_Library.
-- GIFs that were already converted for the add-on GifStrike can be used as well.
local _, ns = ...

local Own = { list = {}, by = {} }
ns.Own = Own

local function whole(v, low, high) return type(v) == "number" and v >= low and v <= high and v == math.floor(v) end

-- The list can be edited by hand, so every field is checked.
local function add(prefix, folder, g)
	if type(g) ~= "table" or type(g.id) ~= "string" or #g.id > 40 or not g.id:match("^[a-z0-9_]+$") then return end
	if type(g.file) ~= "string" or not g.file:match("^[a-z0-9_]+%.%a%a%a$") then return end
	if not (whole(g.w, 1, 4096) and whole(g.h, 1, 4096) and whole(g.sw, 1, 8192) and whole(g.sh, 1, 8192) and whole(g.cols, 1, 4096) and whole(g.n, 1, 4096)) then return end
	if g.cols * g.w > g.sw or math.ceil(g.n / g.cols) * g.h > g.sh then return end
	local ends, total = {}, 0
	for i = 1, g.n do
		local d = type(g.d) == "table" and g.d[i] or g.d
		if type(d) ~= "number" or d < 1 or d > 1000000 then return end
		total = total + d / 1000
		ends[i] = total
	end
	local key = prefix .. g.id
	if Own.by[key] then return end
	local gif = {
		key = key, path = folder .. g.file, name = type(g.name) == "string" and (g.name:gsub("|", "")) or g.id,
		w = g.w, h = g.h, sw = g.sw, sh = g.sh, cols = g.cols, n = g.n, ends = ends, length = total,
	}
	Own.by[key] = gif
	Own.list[#Own.list + 1] = gif
end

-- Add-ons cannot find out where they are on the disk. The converter page writes its own address into the list.
local function address(lib, name)
	local s = type(lib) == "table" and lib.converter
	if type(s) == "string" and #s < 1000 then return s:match("^(file:///[%w%%%-%._~!$&'%(%)%*%+,;=:@/]+/)" .. name .. "/Converter/" .. name .. "%-Converter%.html$") end
end

function Own:Load()
	local sources = { { "g:", "XPAtelier_Library", XPAtelierLibrary }, { "gs:", "GifStrike_Library", GifStrikeLibrary } }
	for _, s in ipairs(sources) do
		local gifs = type(s[3]) == "table" and s[3].gifs
		for _, g in ipairs(type(gifs) == "table" and gifs or {}) do add(s[1], "Interface\\AddOns\\" .. s[2] .. "\\", g) end
	end
	local folder = address(XPAtelierLibrary, "XPAtelier") or address(GifStrikeLibrary, "GifStrike")
	self.converter = folder and folder .. "XPAtelier/Converter/XPAtelier-Converter.html"
end

-- The picture of a GIF that is due now
function Own:Frame(gif)
	if gif.n == 1 then return 1 end
	local t, low, high = GetTime() % gif.length, 1, gif.n
	while low < high do
		local middle = math.floor((low + high) / 2)
		if t < gif.ends[middle] then high = middle else low = middle + 1 end
	end
	return low
end

-- Texture coordinates of a picture; x1 to y2: the part of it, from 0 to 1
function Own:Cell(gif, frame, x1, x2, y1, y2)
	local left, top = (frame - 1) % gif.cols * gif.w, math.floor((frame - 1) / gif.cols) * gif.h
	local w, h = gif.w - 1, gif.h - 1 -- half a pixel stays free, so that the neighbours do not shine through
	return (left + 0.5 + (x1 or 0) * w) / gif.sw, (left + 0.5 + (x2 or 1) * w) / gif.sw, (top + 0.5 + (y1 or 0) * h) / gif.sh, (top + 0.5 + (y2 or 1) * h) / gif.sh
end
