-- Free Minimap - options window (/fmm)
-- 1.8: built with LibFreeUI 6 like the rest of the suite: status cards on top, then a side list (Minimap: size,
-- position; Buttons; Region map: map, real minimap on top, icons and quests; General; Profiles).
-- Was its own copy of the widgets, two columns and tabs (the old file is in the repository history, 1.7.1).

local ADDON, ns = ...
local UI = LibStub("LibFreeUI-1.0")
local C = UI.C
local MEDIA  = "Interface\\AddOns\\" .. ADDON .. "\\Media\\"
local fmtNum = UI.fmtNum

local frame          -- kit.frame once built
local kit

local function Cfg() return ns.pc end
local function Val(field)
    local pc = ns.pc
    if field == "zoom" then
        local z = pc.zoom
        if not z or z < 0 then z = Minimap:GetZoom() end
        return z
    end
    return pc[field]
end
local function Set(field, value)
    ns.pc[field] = value
    if ns.ApplyLayout then ns.ApplyLayout() end
    if kit then kit:Refresh() end
end

-- ------------------------------------------------------------ defaults (reset)
local RESET_KEYS = { "posMode", "width", "height", "scale", "buttonScale", "zoom", "regionEnabled", "regionZoom", "regionOverlay",
                     "overlayRound", "overlayCal", "regionSource", "tileScale", "axisOverride", "regionPins", "regionQuests",
                     "buttonBag", "bagKeepFree", "bagCorner", "bagColumns", "compass", "compassMarks" }
function ns.ResetDefaults()
    local d, pc = ns.character, ns.pc
    if not (d and pc) then return end
    for _, k in ipairs(RESET_KEYS) do pc[k] = d[k] end
    if ns.ResetButtons then ns.ResetButtons() end
    if ns.ApplyLayout then ns.ApplyLayout() end
    if ns.RefreshOptions then ns.RefreshOptions() end
end

-- ------------------------------------------------------------ window
local CARDS = {
    { title = "Minimap", state = function() local w, h = ns.GetDims(); return string.format("%d x %d  ·  scale %s", w, h, fmtNum(math.floor((ns.pc.scale or 1) * 100 + 0.5) / 100)) end,
      on = function() return true end },
    { title = "Region map", state = function()
          if not ns.pc.regionEnabled then return "Off" end
          return (ns.pc.regionSource == "art" and "Map art" or "Terrain tiles") .. (ns.pc.regionOverlay and "  ·  real minimap on top" or "")
      end, on = function() return ns.pc.regionEnabled end },
    { title = "Native zoom", state = function() return "Level " .. tostring(Val("zoom")) .. " of 5" end, on = function() return true end },
}
kit = UI:New({ name = "FreeMinimapOptions", title = "Free Minimap", sub = "Minimap", addon = ADDON,
               icon = MEDIA .. "icon", circle = MEDIA .. "circle", shadow = MEDIA .. "shadow", w = 780, h = 640,
               cards = CARDS,
               nav = {
                   { "Minimap", { { "size", "Size and display" }, { "position", "Position" } } },
                   { "Buttons", { { "buttons", "Buttons around the map" } } },
                   { "Region map", { { "region", "Region map" }, { "overlay", "Real minimap on top" }, { "extras", "Icons and quests" } } },
                   { "General", { { "general", "General" }, { "profiles", "Profiles" } } },
               } })

local function Build()
    local pages, footer = kit:Build()
    frame = kit.frame
    local PAD = kit.PAD
    local function bool(field) return function() return Cfg()[field] and true or false end, function(v) Set(field, v) end end
    -- typed values have no upper limit; the minimum keeps the minimap usable
    local function atLeast(field, min) return function(v) if v >= min then Set(field, v) end end end
    local function G(field) return function() return Val(field) end end

    -- ------------------------------------------------ Minimap
    local c = kit:Column(pages.size)
    c:Section("Size")
    c:Slider("Width", G("width"), atLeast("width", 20), { lo = 50, hi = 2000, step = 1, min = 20 })
    c:Slider("Height", G("height"), atLeast("height", 20), { lo = 50, hi = 1500, step = 1, min = 20 })
    c:Slider("Scale", G("scale"), atLeast("scale", 0.05), { lo = 0.2, hi = 5, step = 0.05, min = 0.05 })
    c:Hint("Sliders cover the usual range: type any value in the box and press Enter, there is no upper limit. Mouse wheel steps, Shift x10.")
    c:Section("Display")
    c:Slider("Buttons and text", G("buttonScale"), atLeast("buttonScale", 0.05), { lo = 0.2, hi = 4, step = 0.05, min = 0.05 })
    c:Choice("Native zoom", { { 0, "0" }, { 1, "1" }, { 2, "2" }, { 3, "3" }, { 4, "4" }, { 5, "5" } }, G("zoom"), function(v) Set("zoom", v) end)

    c = kit:Column(pages.position)
    c:Section("Position")
    c:Choice("Placed by", { { "free", "Free Minimap" }, { "editmode", "Edit Mode" } },
        function() return Cfg().posMode == "free" and "free" or "editmode" end,
        function(v) if ns.SetPositionMode then ns.SetPositionMode(v) end; kit:Refresh() end)
    local function posSet(field) return function(v)
        local pc = Cfg()
        if pc.posMode ~= "free" and ns.SetPositionMode then ns.SetPositionMode("free") end
        pc[field] = v
        if ns.ApplyPosition then ns.ApplyPosition() end
        kit:Refresh()
    end end
    c:Slider("X", function() return tonumber(Cfg().posX) or 0 end, posSet("posX"), { lo = -2000, hi = 2000, step = 1 })
    c:Slider("Y", function() return tonumber(Cfg().posY) or 0 end, posSet("posY"), { lo = -1200, hi = 1200, step = 1 })
    local unlock = c:ButtonRow("Move", {
        { "Unlock", function() if ns.SetUnlocked then ns.SetUnlocked(not ns.IsUnlocked()) end; kit:Refresh() end, true, 110 },
        { "Edit Mode", function()
            -- 06/12 (ElvUI / EllesmereUI): opening Edit Mode from addon code runs its code tainted; tell the
            -- player where to open it instead
            -- if EditModeManagerFrame then
            --     if ShowUIPanel then ShowUIPanel(EditModeManagerFrame) else EditModeManagerFrame:Show() end
            -- end
            print("|cffff8a3dFree Minimap|r: open Edit Mode from the game menu (Escape > Edit Mode).")
        end, false, 110 } })
    local posHint = c:Hint(" ")
    kit:OnRefresh(function()
        local free = Cfg().posMode == "free"
        unlock.label:SetText(ns.IsUnlocked and ns.IsUnlocked() and "Lock" or "Unlock")
        local pt = Cfg().posPoint
        posHint:SetText(free and ("Drag the orange frame, or type X / Y (pixels from the screen's " .. (pt and pt:lower() or "nearest corner") .. "). Not during a fight.")
            or "Edit Mode places the minimap. \"Unlock\" switches to Free Minimap's own position.")
    end)

    -- ------------------------------------------------ Buttons: the elements (list), then the one picked
    local selKey = "zone"
    local function sel() return ns.ButtonCfg(selKey) end
    local function setSel(k, v)
        local bc = sel(); if not bc then return end
        bc[k] = v
        if ns.PlaceButtons then ns.PlaceButtons() end
        kit:Refresh()
    end
    local SHOW = { always = "Always", hover = "Mouseover", hide = "Hidden" }
    local POINTS = {
        { key = "TOPLEFT", label = "Top left" }, { key = "TOP", label = "Top" }, { key = "TOPRIGHT", label = "Top right" },
        { key = "LEFT", label = "Left" }, { key = "CENTER", label = "Centre" }, { key = "RIGHT", label = "Right" },
        { key = "BOTTOMLEFT", label = "Bottom left" }, { key = "BOTTOM", label = "Bottom" }, { key = "BOTTOMRIGHT", label = "Bottom right" },
    }
    local pointLabel = {}
    for _, it in ipairs(POINTS) do pointLabel[it.key] = it.label end
    c = kit:Column(pages.buttons)
    c:Section("Elements")
    local RH = 24
    for _, el in ipairs(ns.BUTTON_ELEMENTS or {}) do
        local r = c:Custom(RH, function(par, x, y)
            local b = CreateFrame("Button", nil, par)
            b:SetPoint("TOPLEFT", par, "TOPLEFT", x, y); b:SetPoint("RIGHT", par, "RIGHT", -c.R, 0); b:SetHeight(RH - 2)
            return b
        end, true)
        r.bg = kit:Fill(r, C.panel); r.bg:SetAllPoints()
        r.sel = kit:Fill(r, C.accent, "ARTWORK"); r.sel:SetWidth(3); r.sel:SetPoint("TOPLEFT"); r.sel:SetPoint("BOTTOMLEFT")
        r.name = kit:Text(r, 13, C.text); r.name:SetPoint("LEFT", 10, 0); r.name:SetText(el.label)
        r.state = kit:Text(r, 11, C.muted); r.state:SetPoint("RIGHT", -8, 0); r.state:SetJustifyH("RIGHT"); r.state:SetWordWrap(false)
        r:SetScript("OnEnter", function(self) self.bg:SetVertexColor(unpack(C.hover)) end)
        r:SetScript("OnLeave", function(self) self.bg:SetVertexColor(unpack(selKey == el.key and C.control or C.panel)) end)
        r:SetScript("OnClick", function() selKey = el.key; if UI.openList then UI.openList:Hide(); UI.openList = nil end; kit:Refresh() end)
        kit:OnRefresh(function()
            local on = (selKey == el.key)
            r.sel:SetShown(on)
            r.bg:SetVertexColor(unpack(on and C.control or C.panel))
            local present = ns.ButtonFrame(el) ~= nil
            local bc = ns.ButtonCfg(el.key)
            r.name:SetTextColor(unpack(present and C.text or C.muted))
            if not present then
                r.state:SetText("not in this game")
            elseif bc then
                r.state:SetText(SHOW[bc.show] .. (bc.show ~= "hide" and ("  ·  " .. (pointLabel[bc.point] or bc.point)) or ""))
            end
        end)
    end
    local selTitle = c:Section("")
    kit:OnRefresh(function()
        for _, el in ipairs(ns.BUTTON_ELEMENTS or {}) do if el.key == selKey then selTitle:SetText(el.label:upper()) end end
    end)
    c:Choice("Show", { { "always", "Always" }, { "hover", "Mouseover" }, { "hide", "Hidden" } },
        function() return sel() and sel().show end, function(v) setSel("show", v) end)
    c:Dropdown("Position", function() return POINTS end, function() return sel() and sel().point end, function(v) setSel("point", v) end)
    c:Slider("X offset", function() return sel() and sel().x or 0 end, function(v) setSel("x", v) end, { lo = -200, hi = 200, step = 1 })
    c:Slider("Y offset", function() return sel() and sel().y or 0 end, function(v) setSel("y", v) end, { lo = -200, hi = 200, step = 1 })
    c:Slider("Size", function() return sel() and sel().scale or 1 end, function(v) if v >= 0.05 then setSel("scale", v) end end, { lo = 0.3, hi = 3, step = 0.05, min = 0.05 })
    c:Hint("Offsets in pixels from the chosen point of the minimap window (Y up = positive). Mouseover: shown while the mouse is on the minimap. \"Buttons and text\" (Minimap > Size and display) multiplies every size.")
    c:ButtonRow("Reset", {
        { "Reset this one", function() if ns.ResetButtons then ns.ResetButtons(selKey) end; kit:Refresh() end, false, 130 },
        { "Reset all", function() if ns.ResetButtons then ns.ResetButtons() end; kit:Refresh() end, false, 100 } })

    -- ------------------------------------------------ Region map
    c = kit:Column(pages.region)
    c:Section("Region map")
    c:Switch("Show the region map", function() return Cfg().regionEnabled and true or false end,
        function(v) if ns.SetRegion then ns.SetRegion(v) end; kit:Refresh() end)
    c:Choice("Background", { { "tiles", "Terrain tiles" }, { "art", "Map art" } },
        function() return Cfg().regionSource == "art" and "art" or "tiles" end, function(v) Set("regionSource", v) end)
    c:Slider("Tile scale", G("tileScale"), atLeast("tileScale", 0.02), { lo = 0.1, hi = 4, step = 0.05, min = 0.02 })
    c:Slider("Map art zoom", G("regionZoom"), atLeast("regionZoom", 0.02), { lo = 0.1, hi = 6, step = 0.05, min = 0.02 })
    c:Hint("Draws the terrain around you in the whole rectangle, centred on you and north-up (minimap rotation is switched off while it is on). Terrain tiles are the game's own minimap pictures; map art is the world-map illustration, used where no tile exists. Tile scale = screen pixels per yard. Mouse wheel on the map zooms it.")

    c = kit:Column(pages.overlay)
    c:Section("Real minimap on top")
    c:Switch("Overlay the real minimap", bool("regionOverlay"))
    c:Switch("Round (disc)", bool("overlayRound"))
    c:Slider("Calibration", G("overlayCal"), atLeast("overlayCal", 0.05), { lo = 0.3, hi = 3, step = 0.01, min = 0.05 })
    local AXES = { { key = 0, label = "Automatic" } }
    for i = 1, 8 do AXES[#AXES + 1] = { key = i, label = "Convention " .. i } end
    c:Dropdown("Tile axes", function() return AXES end, function() return tonumber(Cfg().axisOverride) or 0 end, function(v) Set("axisOverride", v) end)
    c:Hint("With the overlay, the real minimap (icons, arrow, pings) sits on the region map at the same scale. Calibration 1 = exact; tweak it if the two do not line up. Change the tile axes only if the terrain looks misplaced.")

    c = kit:Column(pages.extras)
    c:Section("Icons of other addons")
    c:Switch("Icons of other addons", function() return Cfg().regionPins ~= false end, function(v) Set("regionPins", v and true or false) end)
    c:Hint("Questie, RestedXP, TomTom, gatherers… also show their icons on the region map, beyond the real minimap, with their tooltips (RestedXP: the next steps too). Icons that point the way float on the edge of the region map.")
    c:Section("Button bag")
    local function bagSet(field) return function(v) Set(field, v); if ns.PlaceAddonIcons then ns.PlaceAddonIcons() end end end
    c:Switch("Gather addon icons in a bag", function() return Cfg().buttonBag ~= false end, bagSet("buttonBag"))
    c:Hint("Every addon icon (LibDBIcon and hand-made minimap buttons) leaves the edge of the minimap and goes into a panel opened by one bag button in a corner. The Free suite's icons too: one Free Hub icon when Free Hub groups them, each one otherwise. Left click on the bag: open / close; right click: these options.")
    -- c:Switch("Keep the Free suite's icons outside", function() return Cfg().bagKeepFree == true end, bagSet("bagKeepFree"))   --{ dropped 06/12: all icons go in the bag }--
    c:Choice("Bag corner", { { "TOPLEFT", "Top left" }, { "TOPRIGHT", "Top right" }, { "BOTTOMLEFT", "Bottom left" }, { "BOTTOMRIGHT", "Bottom right" } },
        function() return Cfg().bagCorner or "BOTTOMLEFT" end, bagSet("bagCorner"))
    c:Slider("Icons per row", function() return Cfg().bagColumns or 6 end, bagSet("bagColumns"), { lo = 1, hi = 12, step = 1 })
    c:Section("Quests")
    c:Switch("Quests of the log", function() return Cfg().regionQuests ~= false end, function(v) Set("regionQuests", v and true or false) end)
    c:Hint("Your quests and their areas on the whole region map, as on the world map (the real minimap shows only those within its own radius). Click a quest to track it.")
    c:Section("Compass")
    c:Switch("Compass band", function() return Cfg().compass == true end, function(v) Set("compass", v and true or false) end)
    c:Switch("Arrows to icons beyond the edge", function() return Cfg().compassMarks == true end, function(v) Set("compassMarks", v and true or false) end)
    c:Hint("A band across the top of the minimap shows N, E, S, W turning with your heading, and your heading in degrees. With the region map on, icons beyond the rectangle (quests, other addons' icons) get an arrow on its edge pointing to them. Both off by default.")

    -- ------------------------------------------------ General
    c = kit:Column(pages.general)
    c:Section("General")
    c:Switch("Minimap button", function() return ns.IsMinimapShown == nil or ns.IsMinimapShown() end,
        function(v) if ns.SetMinimapShown then ns.SetMinimapShown(v) end; kit:Refresh() end)
    c:Hint("With Free Hub installed, one button opens all the Free addons and this one stays hidden.")
    local reset
    reset = c:ButtonRow("Defaults", { { "Reset to defaults", function()
        -- a second click within 4 seconds confirms
        local now = GetTime and GetTime() or 0
        if reset.armed and now - reset.armed < 4 then
            reset.armed = nil; reset.label:SetText("Reset to defaults")
            ns.ResetDefaults()
        else
            reset.armed = now; reset.label:SetText("Click again")
        end
    end, false, 150 } })
    kit:OnRefresh(function() reset.armed = nil; reset.label:SetText("Reset to defaults") end)
    c:Section("Commands")
    c:Hint("/fmm  options\n/fmm region  region map on / off\n/fmm axes 0-8  tile axes (0 = automatic)\n/fmm reset  back to defaults", true)
    c:Section("Credits")
    c:Hint("Based on DejaMinimap, with permission.", true)

    local PM = function() return ns.profiles end
    c = kit:ProfilesPage(pages.profiles, { mgr = PM, title = "Free Minimap" })
    c:Section("New profile")
    local newBox = c:Input("Name", function() return "" end, function() end)
    local function newName() local t = (newBox:GetText() or ""):gsub("^%s+", ""):gsub("%s+$", ""); return t ~= "" and t or nil end
    c:ButtonRow("Create", {
        { "Empty", function() local n = newName(); if n and PM() then newBox:SetText(""); newBox:ClearFocus(); PM():Set(n); kit:Refresh() end end, false, 90 },
        { "Copy of this one", function() local n = newName(); if n and PM() then newBox:SetText(""); newBox:ClearFocus(); PM():Set(n, PM():Current()); kit:Refresh() end end, true, 150 } })
    c:Hint("Each character remembers its profile (at first, one named after the character). \"Copy of this one\" starts the new profile from the current one.")

    -- footer
    local region = kit:Button(footer, "Region map", 140, true, function() if ns.SetRegion then ns.SetRegion(not Cfg().regionEnabled) end; kit:Refresh() end)
    region:SetPoint("RIGHT", -PAD, 0)
    kit:OnRefresh(function() region.label:SetText(Cfg().regionEnabled and "Region map: on" or "Region map: off") end)

    frame:HookScript("OnHide", function()
        ns.lastOptionsHide = GetTime and GetTime() or 0
        if C_Timer then C_Timer.After(0, ns.ReopenForEditMode) end
    end)
end

local function DoBuild() if not kit.frame and ns.pc then Build() end end
-- Free Hub: the options open inside its window (sidebar on the left)
if not ns.conflict then
    kit:RegisterHub("FreeMinimap", DoBuild, function(show) if ns.ApplyMinimapVisibility then ns.ApplyMinimapVisibility(show) end end)
end

-- Edit Mode closes the windows Escape closes (ours and Free Hub) as it opens: when it does, open them again,
-- so the size, buttons and position can be set while placing the minimap.
local editShownAt = -10
function ns.ReopenForEditMode()
    if not (kit.frame and EditModeManagerFrame and EditModeManagerFrame:IsShown()) then return end
    if kit.frame:IsShown() or not ns.lastOptionsHide then return end
    if math.abs(ns.lastOptionsHide - editShownAt) > 0.5 then return end
    ns.lastOptionsHide = nil
    if FreeHub and FreeHub.Open and FreeHub:IsRegistered("FreeMinimap") then FreeHub:Open("FreeMinimap") else kit.frame:Show() end
end
if EditModeManagerFrame and EditModeManagerFrame.HookScript then
    EditModeManagerFrame:HookScript("OnShow", function()
        editShownAt = GetTime and GetTime() or 0
        if C_Timer then C_Timer.After(0, ns.ReopenForEditMode) end
    end)
end

function ns.ToggleOptions()
    if ns.conflict then
        print("|cffff8a3dFree Minimap|r is paused: disable the old DejaMinimap in the AddOns list, then reload.")
        return
    end
    if not ns.pc then return end
    kit:Toggle("FreeMinimap", DoBuild)
    kit:Refresh()
end
ns.ToggleConfig = ns.ToggleOptions

function ns.RefreshOptions()
    if kit.frame and kit.frame:IsShown() then kit:Refresh() end
end
ns.OnChanged = ns.RefreshOptions

-- ------------------------------------------------------------ slash commands
SLASH_FREEMINIMAP1 = "/fmm"
SLASH_FREEMINIMAP2 = "/freeminimap"
SlashCmdList["FREEMINIMAP"] = function(msg)
    msg = strlower(strtrim(msg or ""))
    if ns.conflict then ns.ToggleOptions(); return end
    local pc = ns.pc
    if not pc then return end
    if msg == "hdiag" then
        if ns.HoverDiag then ns.HoverDiag() end
        return
    end
    if msg == "pins" then
        if ns.PinsDebug then ns.PinsDebug() end
        return
    end
    if msg == "mouse" then
        -- what takes the mouse under the cursor, 3 s from now (time to put the cursor on a button)
        print("|cffff8a3dFree Minimap|r: put the cursor on the button, the answer comes in 3 seconds.")
        C_Timer.After(3, function()
            local list = (GetMouseFoci and GetMouseFoci()) or { GetMouseFocus and GetMouseFocus() }
            if #list == 0 then print("|cffff8a3dFree Minimap|r: nothing takes the mouse there.") end
            for _, f in ipairs(list) do
                local chain, x = {}, f
                for _ = 1, 4 do
                    if not x then break end
                    chain[#chain + 1] = string.format("%s [%s %s]", tostring(x.GetName and x:GetName() or x.GetDebugName and x:GetDebugName() or "?"),
                        tostring(x.GetFrameStrata and x:GetFrameStrata()), tostring(x.GetFrameLevel and x:GetFrameLevel()))
                    x = x.GetParent and x:GetParent()
                end
                print("|cffff8a3dFree Minimap|r: " .. table.concat(chain, " < "))
            end
        end)
        return
    end
    if msg == "region" or msg == "r" then
        ns.SetRegion(not pc.regionEnabled)
    elseif msg:sub(1, 4) == "axes" then
        -- force one of the 8 world-axis conventions if the tiles look misplaced (0 = auto)
        local n = tonumber(msg:match("%d+")) or (((tonumber(pc.axisOverride) or 0) + 1) % 9)
        pc.axisOverride = n
        print("|cffff8a3dFree Minimap|r tile axes: " .. (n == 0 and "automatic" or n))
        ns.RefreshOptions()
    elseif msg == "reset" then
        ns.ResetDefaults()
    elseif msg == "help" or msg == "?" then
        print("|cffff8a3dFree Minimap|r: /fmm = options, /fmm region = region map on/off, /fmm axes [0-8] = tile axes, /fmm reset = defaults")
    else
        ns.ToggleOptions()
    end
end
