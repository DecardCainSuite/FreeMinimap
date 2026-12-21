local addonName, addonTab = ... --[[ Free Minimap: button bag for other addons' icons (LibDBIcon) ]]
if addonTab.conflict then return end

--[[
Option "Button bag" (Icons page): instead of going round the rectangle, the addon icons (LibDBIcon) are gathered
in a panel that a single bag button, in a corner of the rectangle, opens and closes (Thibault, 04/12).
The icons are re-parented to the panel (addon frames, not protected: fine in combat) and placed on a grid sorted by
name; LibDBIcon still owns them (clicks, tooltips, drag saving its angle). Switching the option off gives them back
to the Minimap and to FreeMinimap_Icons.lua. Hidden icons (LibDBIcon's "hide") stay out of the grid.
]]

local SIZE, GAP, PAD = 32, 4, 8
local ACCENT = { 1, 0.54, 0.24 }
local home = setmetatable({}, { __mode = "k" })   -- button -> its parent before the bag took it
local bag, panel, count
local laying = false

local function PC() return addonTab.pc or {} end
local function On() return PC().buttonBag ~= false end   -- 1.8.0: on unless switched off

local function NameOf(button)
	local n = button.name or (button.GetName and button:GetName()) or ""
	return (tostring(n):gsub("^LibDBIcon10_", ""))
end

local function IsFree(button)
	return NameOf(button):match("^Free") ~= nil
end

local function Hidden(button)
	-- return (button.db and button.db.hide) and true or false
	--{ also an icon its addon hid (LibDBIcon's Hide, or a plain Hide). Free Hub hides the Free addons' icons when it groups
	--  them under its own (its "hide child buttons" option): the bag then holds Free Hub's icon only; option off, each one. }--
	if button.db and button.db.hide then return true end
	return not (button.IsShown and button:IsShown())
end

--{ does the bag hold this icon? (FreeMinimap_Icons.lua skips it then) }--
function addonTab.BagTakes(button)
	if not On() then return false end
	-- if PC().bagKeepFree == true and IsFree(button) then return false end   -- Free Hub goes in the bag too
	--{ Thibault, 06/12: every icon goes in the bag, the Free suite's too (grouped or not by Free Hub's option). }--
	return true
end

--{ ------------------------------------------------------------ other minimap buttons (not LibDBIcon) }--
--{ Some addons make their own minimap button by hand. Found among the children of Minimap, MinimapBackdrop and
--  MinimapCluster: a named, clickable, icon-sized frame that is not the game's (secure name), not protected, not a
--  numbered map pin and not a known pin family. Their anchors, strata and level are kept to give them back. }--
local extra = setmetatable({}, { __mode = "k" })   -- frame -> true: a hand-made addon button the bag holds
local saved = setmetatable({}, { __mode = "k" })   -- frame -> { points, strata, level } before the bag took it
local SKIP = { "^FreeMinimap", "^LibDBIcon10_", "^MinimapButtonButton", "^HandyNotes", "^TomTom", "^HereBeDragons",
	"^Questie", "^GatherMate", "^Routes", "^[Pp]in" }

local function LooksLikeButton(f)
	if type(f) ~= "table" or not f.IsObjectType or not f:IsObjectType("Frame") then return false end
	local name = f.GetName and f:GetName()
	if type(name) ~= "string" or name == "" then return false end
	if issecurevariable and issecurevariable(_G, name) then return false end   --{ the game's own frames }--
	if f.IsProtected and f:IsProtected() then return false end
	if name:match("%d$") then return false end                                --{ map pins are numbered }--
	for _, p in ipairs(SKIP) do if name:match(p) then return false end end
	local clickable = f:IsObjectType("Button")
	if not clickable and f.GetScript then
		clickable = (f:GetScript("OnClick") or f:GetScript("OnMouseUp") or f:GetScript("OnMouseDown")) and true or false
	end
	if not clickable then return false end
	local w, h = f:GetSize()
	return (w or 0) >= 16 and (h or 0) >= 16 and w <= 48 and h <= 48
end

local function ScanOthers()
	local new = {}
	for _, parent in ipairs({ Minimap, MinimapBackdrop, MinimapCluster }) do
		if type(parent) == "table" and parent.GetChildren then
			for _, f in ipairs({ parent:GetChildren() }) do
				if not extra[f] and LooksLikeButton(f) then extra[f] = true; new[#new + 1] = f end
			end
		end
	end
	return new
end
addonTab.BagExtra = extra

--{ 1.8.1: LibDBIcon locks its icons at MEDIUM / level 8 (SetFixedFrameStrata / SetFixedFrameLevel): our SetFrameStrata
--  and SetFrameLevel were ignored, the icons stayed under the panel's opaque background (empty panel). Unlock, set, lock. }--
local function SetLayer(b, strata, level)
	local fixed = not extra[b]   --{ LibDBIcon's icons are locked; hand-made buttons: leave their lock as it is }--
	if fixed and b.SetFixedFrameStrata then pcall(b.SetFixedFrameStrata, b, false) end
	if fixed and b.SetFixedFrameLevel then pcall(b.SetFixedFrameLevel, b, false) end
	if strata and b.SetFrameStrata then pcall(b.SetFrameStrata, b, strata) end
	if level and b.SetFrameLevel then pcall(b.SetFrameLevel, b, level) end
	if fixed and b.SetFixedFrameStrata then pcall(b.SetFixedFrameStrata, b, true) end
	if fixed and b.SetFixedFrameLevel then pcall(b.SetFixedFrameLevel, b, true) end
end

local function Release(button)
	local parent = home[button]
	home[button] = nil
	if parent and button.SetParent then pcall(button.SetParent, button, parent) end
	-- if button.SetFrameStrata then pcall(button.SetFrameStrata, button, "MEDIUM") end
	local s = saved[button]
	if s then   --{ hand-made button: its own anchors and layer back }--
		saved[button] = nil
		SetLayer(button, s.strata, s.level)
		pcall(function()
			button:ClearAllPoints()
			for _, p in ipairs(s.points) do button:SetPoint(unpack(p)) end
		end)
		return
	end
	SetLayer(button, "MEDIUM", 8)   --{ LibDBIcon's own layer }--
	if addonTab.PlaceAddonIcon then addonTab.PlaceAddonIcon(button) end
	--{ back on the Minimap: its own "show on mouseover" fade again }--
	if button.showOnMouseover and button.fadeOut then button.fadeOut:Play() end
end

local CORNERS = {
	TOPLEFT     = { x =  1, y = -1, open = "TOPLEFT",     at = "BOTTOMLEFT"  },
	TOPRIGHT    = { x = -1, y = -1, open = "TOPRIGHT",    at = "BOTTOMRIGHT" },
	BOTTOMLEFT  = { x =  1, y =  1, open = "BOTTOMLEFT",  at = "TOPLEFT"     },
	BOTTOMRIGHT = { x = -1, y =  1, open = "BOTTOMRIGHT", at = "TOPRIGHT"    },
}
addonTab.BAG_CORNERS = CORNERS

local function Build()
	if bag or not addonTab.clip then return end
	bag = CreateFrame("Button", "FreeMinimapButtonBag", addonTab.clip)
	bag:SetSize(24, 24)
	-- bag:SetFrameStrata("HIGH")
	--{ 1.8.1: at HIGH it sat under the real minimap (10), the pins (12) and the region overlay (20): it looked transparent.
	--  Same layer as the buttons around the map (FreeMinimap_Buttons.lua: DIALOG 30), just above them. }--
	bag:SetFrameStrata("DIALOG")
	bag:SetFrameLevel(40)
	bag:RegisterForClicks("LeftButtonUp", "RightButtonUp")
	local bg = bag:CreateTexture(nil, "BACKGROUND")
	bg:SetAllPoints(); bg:SetColorTexture(0.07, 0.074, 0.085, 0.85)
	local edge = bag:CreateTexture(nil, "BORDER")
	edge:SetPoint("TOPLEFT", -1, 1); edge:SetPoint("BOTTOMRIGHT", 1, -1); edge:SetColorTexture(0, 0, 0, 1)
	bg:SetDrawLayer("ARTWORK")
	local icon = bag:CreateTexture(nil, "OVERLAY")
	icon:SetPoint("TOPLEFT", 3, -3); icon:SetPoint("BOTTOMRIGHT", -3, 3)
	icon:SetTexture("Interface\\Icons\\INV_Misc_Bag_08")
	icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
	local hl = bag:CreateTexture(nil, "HIGHLIGHT")
	hl:SetAllPoints(); hl:SetColorTexture(1, 1, 1, 0.15)
	count = bag:CreateFontString(nil, "OVERLAY")
	count:SetFont("Fonts\\ARIALN.TTF", 10, "OUTLINE")
	count:SetPoint("BOTTOMRIGHT", 2, -2)
	count:SetTextColor(ACCENT[1], ACCENT[2], ACCENT[3])

	panel = CreateFrame("Frame", "FreeMinimapButtonBagPanel", bag)
	-- panel:SetFrameStrata("HIGH")
	panel:SetFrameStrata("DIALOG")
	panel:SetFrameLevel(bag:GetFrameLevel() + 5)
	panel:Hide()
	local pbg = panel:CreateTexture(nil, "BACKGROUND")
	pbg:SetAllPoints(); pbg:SetColorTexture(0.07, 0.074, 0.085, 0.95)
	local top = panel:CreateTexture(nil, "BORDER")
	top:SetPoint("TOPLEFT"); top:SetPoint("TOPRIGHT"); top:SetHeight(2)
	top:SetColorTexture(ACCENT[1], ACCENT[2], ACCENT[3], 1)
	panel.empty = panel:CreateFontString(nil, "OVERLAY")
	panel.empty:SetFont("Fonts\\ARIALN.TTF", 12, "")
	panel.empty:SetPoint("CENTER")
	panel.empty:SetTextColor(0.5, 0.515, 0.56)
	panel.empty:SetText("No addon icon")

	bag:SetScript("OnClick", function(_, mouse)
		if mouse == "RightButton" then
			if addonTab.ToggleOptions then addonTab.ToggleOptions() end
			return
		end
		panel:SetShown(not panel:IsShown())
		addonTab.LayoutBag()
	end)
	bag:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_LEFT")
		GameTooltip:AddLine("Addon icons", 1, 1, 1)
		GameTooltip:AddLine("Left click: open / close", 0.7, 0.712, 0.75)
		GameTooltip:AddLine("Right click: options", 0.7, 0.712, 0.75)
		GameTooltip:Show()
	end)
	bag:SetScript("OnLeave", function() GameTooltip:Hide() end)
end

--{ sorted list of the icons the bag holds }--
function addonTab.BagContents()
	local list = {}
	local Icon = LibStub and LibStub("LibDBIcon-1.0", true)
	if not Icon then return list end
	for _, b in pairs(Icon.objects or {}) do
		if type(b) == "table" and addonTab.BagTakes(b) and not Hidden(b) then list[#list + 1] = b end
	end
	for b in pairs(extra) do
		if not Hidden(b) then list[#list + 1] = b end
	end
	table.sort(list, function(a, b) return NameOf(a):lower() < NameOf(b):lower() end)
	return list
end

--{ grid size for n icons in c columns }--
function addonTab.BagGrid(n, c)
	c = math.max(1, math.floor(tonumber(c) or 6))
	local cols = math.max(1, math.min(n, c))
	local rows = math.max(1, math.ceil(n / c))
	return cols, rows, PAD * 2 + cols * SIZE + (cols - 1) * GAP, PAD * 2 + rows * SIZE + (rows - 1) * GAP
end

function addonTab.LayoutBag()
	if laying then return end
	laying = true
	pcall(function()
		local Icon = LibStub and LibStub("LibDBIcon-1.0", true)
		if not On() then
			if bag then bag:Hide() end
			for b in pairs(home) do Release(b) end
			return
		end
		Build()
		if not bag then return end
		local pc = PC()
		local corner = CORNERS[pc.bagCorner] or CORNERS.BOTTOMLEFT
		local key = CORNERS[pc.bagCorner] and pc.bagCorner or "BOTTOMLEFT"
		bag:ClearAllPoints()
		bag:SetPoint(key, addonTab.clip, key, corner.x * 6, corner.y * 6)
		bag:Show()
		-- icons that left the bag (option "keep Free icons", hidden...) go home
		if Icon then
			for _, b in pairs(Icon.objects or {}) do
				if home[b] and not addonTab.BagTakes(b) then Release(b) end
			end
		end
		local list = addonTab.BagContents()
		count:SetText(#list > 0 and tostring(#list) or "")
		local cols, _, w, h = addonTab.BagGrid(#list, pc.bagColumns)
		panel:SetSize(#list > 0 and w or 120, #list > 0 and h or 40)
		panel:ClearAllPoints()
		panel:SetPoint(corner.open, bag, corner.at, 0, corner.y * 4)
		panel.empty:SetShown(#list == 0)
		for i, b in ipairs(list) do
			if not home[b] then
				home[b] = b:GetParent() or Minimap
				if extra[b] then
					local pts = {}
					for k = 1, (b:GetNumPoints() or 0) do pts[k] = { b:GetPoint(k) } end
					saved[b] = { points = pts, strata = b:GetFrameStrata(), level = b:GetFrameLevel() }
				end
			end
			if b:GetParent() ~= panel then b:SetParent(panel) end
			-- b:SetFrameStrata("HIGH")
			-- b:SetFrameLevel(panel:GetFrameLevel() + 2)
			SetLayer(b, "DIALOG", panel:GetFrameLevel() + 2)   --{ above the panel's background (1.8.1) }--
			local r, c = math.floor((i - 1) / cols), (i - 1) % cols
			b:ClearAllPoints()
			b:SetPoint("TOPLEFT", panel, "TOPLEFT", PAD + c * (SIZE + GAP), -PAD - r * (SIZE + GAP))
			--{ 06/12: LibDBIcon fades "show on mouseover" icons to alpha 0 when the mouse leaves the Minimap (an
			--  animation that ends at 0): in the bag the mouse is never on the Minimap, so those icons stayed
			--  invisible. While the bag holds an icon its fade is stopped; Release gives it back }--
			if b.fadeOut then
				b.fadeOut:Stop()
				if not b.__fmmNoFade then
					b.__fmmNoFade = true
					hooksecurefunc(b.fadeOut, "Play", function(ag)
						if home[b] then ag:Stop(); b:SetAlpha(1) end
					end)
				end
			end
			if b.SetAlpha then b:SetAlpha(1) end
			-- if b.Show then b:Show() end   --{ no: it showed again the icons Free Hub had hidden (grouped under its own) }--
		end
	end)
	laying = false
end

--{ several moves in one frame lay the bag out once, after the last one (pending flag, as in FreeMinimap_Position) }--
local layoutQueued = false
local function LayoutLater()
	if layoutQueued then return end
	layoutQueued = true
	C_Timer.After(0, function() layoutQueued = false; addonTab.LayoutBag() end)
end

--{ LibDBIcon moves an icon (drag, show/hide): put it back in the grid }--
local function Hook(button)
	if type(button) ~= "table" or button.__fmmBag then return end
	button.__fmmBag = true
	if button.SetPoint then
		hooksecurefunc(button, "SetPoint", function(self)
			if not laying and home[self] then LayoutLater() end
		end)
	end
	--{ an addon shows / hides its icon (Free Hub grouping on / off, an addon's own "minimap button" option) }--
	if button.HookScript then
		local function again() if not laying then LayoutLater() end end
		pcall(button.HookScript, button, "OnShow", again)
		pcall(button.HookScript, button, "OnHide", again)
	end
end

--{ hand-made buttons appear when their addon loads, sometimes later: look again now and then }--
local function Rescan()
	if not On() then return end
	local new = ScanOthers()
	for _, b in ipairs(new) do Hook(b) end
	if #new > 0 then addonTab.LayoutBag() end
end

local f = CreateFrame("Frame")
f:RegisterEvent("PLAYER_LOGIN")
f:SetScript("OnEvent", function()
	local Icon = LibStub and LibStub("LibDBIcon-1.0", true)
	if Icon then
		for _, b in pairs(Icon.objects or {}) do Hook(b) end
		if Icon.RegisterCallback then
			Icon.RegisterCallback(f, "LibDBIcon_IconCreated", function(_, button)
				Hook(button)
				C_Timer.After(0, addonTab.LayoutBag)
			end)
		end
	end
	C_Timer.After(1.2, function() Rescan(); addonTab.LayoutBag() end)
	C_Timer.After(5.2, function() Rescan(); addonTab.LayoutBag() end)
	C_Timer.NewTicker(10, Rescan)
end)
