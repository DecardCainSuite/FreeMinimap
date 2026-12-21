local addonName, addonTab = ...
--[[ Free Minimap: compass band and edge markers (off by default, Options > Compass).
	Band: a thin strip across the top of the rectangle with N, E, S, W turning with the player's heading,
	ticks every 30 degrees, a fixed pointer in the middle and the heading in degrees.
	Markers: icons of the region map (quests, other addons' pins) that lie beyond the rectangle get an
	arrow on its edge pointing to them. Their screen offsets come from the region map itself (the same
	projection that places them), so the arrows agree with the map. The game's own compass stays hidden
	(FreeMinimap.lua). ]]

local TAU = 2 * math.pi
local BAND_H = 16        --{ band height in pixels }--
local EDGE_MARGIN = 12   --{ how far inside the rectangle an edge arrow sits }--
local MAX_MARKS = 40     --{ most edge arrows drawn at once }--
local ACCENT = { 1, 0.54, 0.24 }      --{ charte: orange braise }--
local TEXT = { 0.93, 0.937, 0.955 }
local TICK = { 0.70, 0.712, 0.75 }
local FONT = "Fonts\\ARIALN.TTF"

local function IsNum(v) return type(v) == "number" and v == v and not (issecretvalue and issecretvalue(v)) end
local function Atan2(y, x)
	if math.atan2 then return math.atan2(y, x) end
	return math.atan(y, x)   --{ Lua 5.4 (test client) }--
end
local function Wrap(a)   --{ to (-pi, pi] }--
	a = a % TAU
	if a > math.pi then a = a - TAU end
	return a
end

--{ bearings in the game's facing convention: 0 = north, turning counter-clockwise (pi/2 = west) }--
local BEARINGS = { N = 0, W = math.pi / 2, S = math.pi, E = -math.pi / 2 }

--{ horizontal offset (px from the centre, + = right) of a bearing seen from heading }--
function addonTab.CompassX(bearing, heading, halfW)
	return -Wrap(bearing - heading) / math.pi * halfW
end

--{ compass degrees (0 = north, 90 = east, clockwise) for a facing }--
function addonTab.CompassCap(heading)
	return math.floor(math.deg(-heading) % 360 + 0.5) % 360
end

--[[ where an offset beyond the rectangle is drawn: on its edge, inside the margin.
	Returns x, y (px from the centre) and the arrow's rotation (counter-clockwise from up). ]]
function addonTab.CompassEdge(sx, sy, halfW, halfH, margin)
	local limX, limY = halfW - margin, halfH - margin
	if limX <= 0 or limY <= 0 then return nil end
	local f = math.min(limX / math.max(math.abs(sx), 1e-6), limY / math.max(math.abs(sy), 1e-6))
	return sx * f, sy * f, Atan2(-sx, sy)
end

local function BandOn() local pc = addonTab.pc; return pc and pc.compass == true end
local function MarksOn() local pc = addonTab.pc; return pc and pc.compassMarks == true end

local function Heading()
	local h = GetPlayerFacing and GetPlayerFacing()
	if IsNum(h) then return h end
	return nil
end

-- ------------------------------------------------------------ band
local band, letters, ticks, capText
local TICK_COUNT = 12
local lastHeading, lastWidth
local acc = 0

local function BuildBand()
	if band or not addonTab.clip then return end
	band = CreateFrame("Frame", "FreeMinimapCompass", addonTab.clip)
	band:SetFrameLevel(addonTab.clip:GetFrameLevel() + 20)
	band:EnableMouse(false)
	band:SetHeight(BAND_H)
	band:SetPoint("TOPLEFT", addonTab.clip, "TOPLEFT", 0, 0)
	band:SetPoint("TOPRIGHT", addonTab.clip, "TOPRIGHT", 0, 0)

	local bg = band:CreateTexture(nil, "BACKGROUND")
	bg:SetAllPoints(band)
	bg:SetColorTexture(0, 0, 0, 0.55)

	ticks = {}
	for i = 1, TICK_COUNT do
		local t = band:CreateTexture(nil, "ARTWORK")
		t:SetColorTexture(TICK[1], TICK[2], TICK[3], 1)
		t:SetSize(1, 4)
		t:SetPoint("BOTTOM", band, "BOTTOM", 0, 0)
		ticks[i] = t
	end

	letters = {}
	for _, k in ipairs({ "N", "E", "S", "W" }) do
		local fs = band:CreateFontString(nil, "OVERLAY")
		fs:SetFont(FONT, 11, "OUTLINE")
		fs:SetText(k)
		if k == "N" then fs:SetTextColor(ACCENT[1], ACCENT[2], ACCENT[3]) else fs:SetTextColor(TEXT[1], TEXT[2], TEXT[3]) end
		letters[k] = fs
	end

	local pointer = band:CreateTexture(nil, "OVERLAY")
	pointer:SetColorTexture(ACCENT[1], ACCENT[2], ACCENT[3], 1)
	pointer:SetSize(2, BAND_H)
	pointer:SetPoint("CENTER", band, "CENTER", 0, 0)

	capText = band:CreateFontString(nil, "OVERLAY")
	capText:SetFont(FONT, 11, "OUTLINE")
	capText:SetTextColor(TEXT[1], TEXT[2], TEXT[3])
	capText:SetPoint("TOP", band, "BOTTOM", 0, -2)

	band:SetScript("OnUpdate", function(_, elapsed)
		acc = (acc or 0) + (elapsed or 0)
		if acc < 0.05 then return end   --{ 20 looks a second is plenty }--
		acc = 0
		addonTab.CompassRefresh()
	end)
end

local function PlaceAt(fs, x, halfW)
	fs:ClearAllPoints()
	fs:SetPoint("CENTER", band, "CENTER", x, 0)
	local shown = math.abs(x) <= halfW - 6   --{ no half-cut glyph at the edges }--
	fs:SetShown(shown)
end

function addonTab.CompassRefresh()
	if not band then BuildBand(); if not band then return end end
	local on = BandOn()
	if band:IsShown() ~= on then band:SetShown(on) end   --{ hides the strip, the frame keeps its update }--
	if not on then return end
	local w = addonTab.clip:GetWidth() or 0
	local h = Heading()
	if not h or w <= 0 then return end
	if h == lastHeading and w == lastWidth then return end
	lastHeading, lastWidth = h, w
	local halfW = w / 2

	for i = 1, TICK_COUNT do
		local t = ticks[i]
		local x = addonTab.CompassX((i - 1) * math.pi / 6, h, halfW)
		t:ClearAllPoints()
		t:SetPoint("BOTTOM", band, "BOTTOM", x, 0)
		t:SetShown(math.abs(x) <= halfW - 2)
	end
	for k, b in pairs(BEARINGS) do PlaceAt(letters[k], addonTab.CompassX(b, h, halfW), halfW) end
	capText:SetText(string.format("%03d°", addonTab.CompassCap(h)))
end

-- ------------------------------------------------------------ edge markers (drawn on the region map)
local edge
local pool = {}
local marks = {}
local nMarks = 0

local function EdgeFrame()
	if edge then return edge end
	local R = _G.FreeMinimapRegion
	if not R then return nil end
	edge = CreateFrame("Frame", nil, R)
	edge:SetAllPoints(R)
	edge:SetFrameLevel(R:GetFrameLevel() + 4)
	edge:EnableMouse(false)
	return edge
end

local function Arrow(i)
	local m = pool[i]
	if not m then
		m = edge:CreateTexture(nil, "OVERLAY")
		m:SetTexture("Interface\\Minimap\\ROTATING-MINIMAPARROW")
		m:SetSize(14, 14)
		m:SetVertexColor(ACCENT[1], ACCENT[2], ACCENT[3], 1)
		pool[i] = m
	end
	return m
end

local function HideArrows(from)
	for i = from, #pool do pool[i]:Hide() end
end

--{ called by the region map before it places its icons for this pass }--
function addonTab.CompassBegin()
	nMarks = 0
end

--{ called by the region map for an icon beyond the rectangle: sx, sy = screen offset in px (+ = right / up) }--
function addonTab.CompassMark(sx, sy, halfW, halfH)
	if not MarksOn() or nMarks >= MAX_MARKS then return end
	if not (IsNum(sx) and IsNum(sy) and IsNum(halfW) and IsNum(halfH)) then return end
	nMarks = nMarks + 1
	local m = marks[nMarks] or {}
	m.sx, m.sy, m.halfW, m.halfH = sx, sy, halfW, halfH
	marks[nMarks] = m
end

--{ called by the region map once every icon of the pass is placed: draws the arrows, hides the rest }--
function addonTab.CompassEnd()
	local e = EdgeFrame()
	if not e or not MarksOn() then
		HideArrows(1)
		return
	end
	local used = 0
	for i = 1, nMarks do
		local mk = marks[i]
		local x, y, rot = addonTab.CompassEdge(mk.sx, mk.sy, mk.halfW, mk.halfH, EDGE_MARGIN)
		if x then
			used = used + 1
			local a = Arrow(used)
			a:ClearAllPoints()
			a:SetPoint("CENTER", e, "CENTER", x, y)
			a:SetRotation(rot)
			a:Show()
		end
	end
	HideArrows(used + 1)
end

--{ the band is built when this file loads (the clip exists by then) }--
BuildBand()
