-------------------------------------------------------------------------------
-- TidyMap - Minimap icon (optional), LibFlatyUI's minimap button on
-- LibDBIcon, like any other addon's: click opens the options, drag moves it
-- around the map. Flat look, clean mode, lock and the addon menu come from
-- Buttons.lua, as for the rest.
-------------------------------------------------------------------------------

local ADDON, ns = ...
local L = ns.L

local function Start()
    ns.minimapButton = ns.UI.MinimapButton({
        name = ADDON, version = ns.version, color = ns.ACCENT,
        icon = "Interface\\AddOns\\TidyMap\\Media\\IconRound",
        db = ns.db.icon,
        onClick = ns.ToggleOptions,
        -- shown or hidden: Buttons.lua may move it into the addon menu
        onToggle = function() ns.ApplyAll() end,
        info = function() return { { L["Profile"], ns.profileName } } end,
    })
end

-- Shown unless hidden in the options (also with TidyMap off: the way back
-- to its options). Before Buttons.lua, which may then move it into the
-- addon menu.
local function Apply()
    if ns.minimapButton then ns.minimapButton:Refresh() end
end

ns.Module(Start, Apply)
