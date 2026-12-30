-- Experience, time and speed. Reads values the game shows anyway; nothing is sent anywhere.
local _, ns = ...

local S = { data = {} }
ns.Stats = S
local data = S.data

local floor, max = math.floor, math.max

-- Newer clients can hide values from add-ons. Hidden values are treated as unknown.
local function known(v)
	if issecretvalue and issecretvalue(v) then return end
	return v
end

local function maxLevel()
	local n = GetMaxLevelForPlayerExpansion and known(GetMaxLevelForPlayerExpansion()) or GetMaxPlayerLevel and known(GetMaxPlayerLevel())
	return n and n > 0 and n or 60
end

--------------------------------------------------------------------------------
-- Quests: experience of everything that is in the log
--------------------------------------------------------------------------------

local asked = {}
function S:ScanQuests()
	local done, all, ready = 0, 0, 0
	if C_QuestLog and C_QuestLog.GetNumQuestLogEntries and C_QuestLog.GetInfo and GetQuestLogRewardXP then
		for i = 1, known(C_QuestLog.GetNumQuestLogEntries()) or 0 do
			local info = C_QuestLog.GetInfo(i)
			local id = info and not info.isHeader and known(info.questID)
			if id and id > 0 then
				if not asked[id] and C_QuestLog.RequestLoadQuestByID then
					asked[id] = true
					C_QuestLog.RequestLoadQuestByID(id)
				end
				local xp = known(GetQuestLogRewardXP(id)) or 0
				all = all + xp
				if known(C_QuestLog.IsComplete and C_QuestLog.IsComplete(id)) or known(C_QuestLog.ReadyForTurnIn and C_QuestLog.ReadyForTurnIn(id)) then
					done, ready = done + xp, ready + 1
				end
			end
		end
	end
	data.quest, data.questAll, data.questReady = done, all, ready
end

--------------------------------------------------------------------------------
-- Experience
--------------------------------------------------------------------------------

-- Returns what was gained since the last call and whether a level was reached.
function S:ReadXP()
	local xp, top, level = known(UnitXP("player")), known(UnitXPMax("player")), known(UnitLevel("player"))
	if not xp or not top then return 0, false end
	local gain, up = 0, false
	if data.xp and xp ~= data.xp then
		up = xp < data.xp or (top ~= data.max and data.max > 0)
		gain = up and data.max - data.xp + xp or xp - data.xp
	end
	data.xp, data.max = xp, top
	data.level = max(level or 1, data.level or 1) -- the client may still report the old level right after a level-up
	data.rested = known(GetXPExhaustion()) or 0
	data.atMax = data.level >= maxLevel() or (IsXPUserDisabled and known(IsXPUserDisabled())) or false
	if gain > 0 then
		local s = ns.char.session
		s.gained = s.gained + gain
		data.lastGain = gain
		s.log[#s.log + 1] = { GetServerTime(), gain }
		while #s.log > 400 do table.remove(s.log, 1) end
	end
	return gain, up
end

function S:NewSession()
	ns.char.session = { start = GetServerTime(), gained = 0, log = {} }
	data.lastGain = nil
end

-- Called once per second and after every change
function S:Tick()
	local now, s = GetServerTime(), ns.char.session
	data.session = max(0, now - s.start)
	data.gained = s.gained
	if self.playedAt then
		local since = GetTime() - self.playedAt
		data.total = self.total + since
		data.levelTime = self.levelTime + since
	end
	-- Speed of the whole session or of the last minutes
	local window, sum, span = ns.db.rateWindow * 60, s.gained, data.session
	if window > 0 and span > window then
		sum, span = 0, window
		for i = #s.log, 1, -1 do
			if now - s.log[i][1] > window then break end
			sum = sum + s.log[i][2]
		end
	end
	data.rate = sum > 0 and floor(sum / max(span, 60) * 3600 + 0.5) or 0
	data.left = max(0, (data.max or 0) - (data.xp or 0))
	data.eta = data.rate > 0 and data.left / data.rate * 3600 or nil
	return data
end

--------------------------------------------------------------------------------
-- Played time. The game writes the answer into the chat, so the chat windows look away for a moment.
--------------------------------------------------------------------------------

local quiet
local function restore()
	if not quiet then return end
	for _, f in ipairs(quiet) do f:RegisterEvent("TIME_PLAYED_MSG") end
	quiet = nil
end

function S:AskPlayed()
	if quiet or not RequestTimePlayed then return end
	quiet = {}
	for i = 1, NUM_CHAT_WINDOWS or 10 do
		local f = _G["ChatFrame" .. i]
		if f and f.IsEventRegistered and f:IsEventRegistered("TIME_PLAYED_MSG") then
			f:UnregisterEvent("TIME_PLAYED_MSG")
			quiet[#quiet + 1] = f
		end
	end
	RequestTimePlayed()
	C_Timer.After(10, restore) -- in case no answer comes
end

function S:Played(total, level)
	C_Timer.After(0, restore)
	total, level = known(total), known(level)
	if total and level then self.total, self.levelTime, self.playedAt = total, level, GetTime() end
end

function S:LevelUp(level)
	if self.playedAt then
		self.total, self.levelTime, self.playedAt = self.total + GetTime() - self.playedAt, 0, GetTime()
	end
	data.level = known(level) or data.level
end

--------------------------------------------------------------------------------
-- Texts
--------------------------------------------------------------------------------

local function group(n)
	n = floor((n or 0) + 0.5)
	if BreakUpLargeNumbers then return BreakUpLargeNumbers(n) end
	local s, k = tostring(n), nil
	repeat s, k = s:gsub("^(%d+)(%d%d%d)", "%1" .. (LARGE_NUMBER_SEPERATOR or ",") .. "%2") until k == 0
	return s
end
ns.Group = group

local function short(n)
	n = n or 0
	if n >= 1000000 then return ("%.1fM"):format(n / 1000000) end
	if n >= 10000 then return ("%.1fK"):format(n / 1000) end
	return group(n)
end

local function clock(s)
	if not s then return "–" end
	local d, h, m = floor(s / 86400), floor(s % 86400 / 3600), floor(s % 3600 / 60)
	local L = ns.L
	if d > 0 then return L.TIME_DHM:format(d, h, m) end
	if h > 0 then return L.TIME_HM:format(h, m) end
	if m > 0 then return L.TIME_M:format(m) end
	return L.TIME_LESS
end
ns.Clock = clock

local function percent(part, whole)
	if not whole or whole <= 0 then return "0%" end
	local v = floor((part or 0) / whole * 1000 + 0.5) / 10
	return (v == floor(v) and "%d%%" or "%.1f%%"):format(v)
end

-- Dark colours are brightened, so the text stays readable.
local function tint(hex, text)
	local r, g, b = ns.RGBA(hex)
	local light = 0.3 * r + 0.59 * g + 0.11 * b
	if light < 0.6 then
		local k = (0.6 - light) / (1 - light)
		r, g, b = r + (1 - r) * k, g + (1 - g) * k, b + (1 - b) * k
	end
	return "|cff" .. ns.Hex(r, g, b):sub(1, 6) .. text .. "|r"
end

local T = {
	level = function(d) return ns.L.TXT_LEVEL:format(d.level) end,
	xp = function(d) return ("%s / %s (%s)"):format(group(d.xp), group(d.max), group(d.left)) end,
	xpShort = function(d) return ("%s / %s"):format(short(d.xp), short(d.max)) end,
	percent = function(d) return percent(d.xp, d.max) end,
	percentQuest = function(d) return ("%s (%s)"):format(percent(d.xp, d.max), percent(d.xp + d.quest, d.max)) end,
	left = function(d) return ns.L.TXT_LEFT:format(group(d.left)) end,
	session = function(d) return ns.L.TXT_SESSION:format(clock(d.session)) end,
	levelTime = function(d) return ns.L.TXT_LEVELTIME:format(clock(d.levelTime)) end,
	total = function(d) return ns.L.TXT_TOTAL:format(clock(d.total)) end,
	eta = function(d) return ns.L.TXT_ETA:format(clock(d.eta)) end,
	rate = function(d) return ns.L.TXT_RATE:format(short(d.rate)) end,
	etaRate = function(d) return ns.L.TXT_ETARATE:format(clock(d.eta), short(d.rate)) end,
	quest = function(d, c) return ns.L.TXT_QUEST:format(tint(c.quest, percent(d.quest, d.max))) end,
	rested = function(d, c) return ns.L.TXT_RESTED:format(tint(c.rested, percent(d.rested, d.max))) end,
	gains = function(d) return ns.L.TXT_GAINS:format(d.lastGain and d.lastGain > 0 and group(math.ceil(d.left / d.lastGain)) or "–") end,
	gained = function(d) return ns.L.TXT_GAINED:format(group(d.gained)) end,
}
T.questRested = function(d, c) return T.quest(d, c) .. " - " .. T.rested(d, c) end

-- Texts that tell two things: what is left when one of them is switched off
local PAIRS = { questRested = { "quest", "rested" }, etaRate = { "eta", "rate" } }
local SWITCH = { xpShort = "xp", percentQuest = "percent" }

function ns.Text(id, d, design)
	local pair = PAIRS[id]
	if pair then
		local a, b = design["show" .. pair[1]], design["show" .. pair[2]]
		if not (a and b) then id = b and pair[2] or pair[1] end
	end
	if not T[id] or not d.xp or design["show" .. (SWITCH[id] or id)] == false then return "" end
	if d.atMax and id ~= "level" and id ~= "session" and id ~= "levelTime" and id ~= "total" then return "" end
	return T[id](d, design)
end

-- Example values for the previews
ns.DEMO = { level = 40, xp = 52000, max = 90700, left = 38700, quest = 14500, questAll = 21000, questReady = 3, rested = 16000, session = 20520, levelTime = 26040, total = 812000, rate = 14600, eta = 9540, gained = 83220, lastGain = 420, atMax = false }
