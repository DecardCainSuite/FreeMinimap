local addonName, addonTab = ... --[[ Free Minimap: addon icons (LibDBIcon) around the drawn rectangle ]]
if addonTab.conflict then return end

--[[
LibDBIcon puts each addon's icon on a circle (or square) around the game's Minimap frame, from the angle it saves
(db.minimapPos). Here the rectangle the player sees is FreeMinimapClip (the region map fills it), much larger than
the round minimap in its middle: the icons now go round the inside of that rectangle, at the same angle
(Thibault, 03/12). LibDBIcon still saves the angle (dragging works as before); its SetPoint on the Minimap is
followed by ours on the rectangle (post-hook on each icon's SetPoint, nothing of the library replaced).
]]

local INSET = 18          -- from the rectangle's edge to the icon's centre (icons are about 31 px)
local hooked = setmetatable({}, { __mode = "k" })
local busy = false

local function Angle(button)
	local a = (button.db and button.db.minimapPos) or button.minimapPos or 225
	return math.rad(tonumber(a) or 225)
end

--{ where a ray from the centre at that angle meets the rectangle (half sizes hw, hh) }--
function addonTab.IconSpot(angle, hw, hh)
	local c, s = math.cos(angle), math.sin(angle)
	local tx = math.abs(c) > 1e-6 and hw / math.abs(c) or math.huge
	local ty = math.abs(s) > 1e-6 and hh / math.abs(s) or math.huge
	local t = math.min(tx, ty)
	return c * t, s * t
end

local function Place(button)
	local clip = addonTab.clip
	if busy or not clip or not button.SetPoint then return end
	if addonTab.BagTakes and addonTab.BagTakes(button) then return end   --{ in the button bag (FreeMinimap_Bag.lua) }--
	local w, h = clip:GetWidth(), clip:GetHeight()
	if not w or w < 2 * INSET or h < 2 * INSET then return end
	local x, y = addonTab.IconSpot(Angle(button), w / 2 - INSET, h / 2 - INSET)
	busy = true
	pcall(function()
		button:ClearAllPoints()
		button:SetPoint("CENTER", clip, "CENTER", x, y)
	end)
	busy = false
end

local function Hook(button)
	if type(button) ~= "table" or hooked[button] or not button.SetPoint then return end
	hooked[button] = true
	hooksecurefunc(button, "SetPoint", function(self) if not busy then Place(self) end end)
	Place(button)
end

function addonTab.PlaceAddonIcons()
	local Icon = LibStub and LibStub("LibDBIcon-1.0", true)
	if not Icon then return end
	for _, b in pairs(Icon.objects or {}) do
		if hooked[b] then Place(b) else Hook(b) end
	end
	if addonTab.LayoutBag then addonTab.LayoutBag() end
end
addonTab.PlaceAddonIcon = Place

local f = CreateFrame("Frame")
f:RegisterEvent("PLAYER_LOGIN")
f:SetScript("OnEvent", function()
	local Icon = LibStub and LibStub("LibDBIcon-1.0", true)
	if Icon and Icon.RegisterCallback then
		Icon.RegisterCallback(addonTab, "LibDBIcon_IconCreated", function(_, button) Hook(button) end)
	end
	C_Timer.After(1, addonTab.PlaceAddonIcons)
	C_Timer.After(5, addonTab.PlaceAddonIcons)
	if addonTab.clip and addonTab.clip.HookScript then
		addonTab.clip:HookScript("OnSizeChanged", function() addonTab.PlaceAddonIcons() end)
	end
end)
