-------------------------------------------------------------------------------
-- TidyMap - Frame rate and latency text ("119 FPS | 20 MS")
--
-- TidyMap's own text, placed and styled like Blizzard's clock and
-- coordinates (Elements.lua: anchor, offset, drag, shown / on hover /
-- hidden, font, plate). The same calls as Blizzard's own frame rate counter
-- and performance tooltip: GetFramerate() and GetNetStats().
-------------------------------------------------------------------------------

local _, ns = ...

-- in Blizzard's minimap group, like the clock: it fades with the map
local f = CreateFrame("Frame", "TidyMapPerformance", MinimapCluster)
f:SetSize(1, 1)
f:Hide()
f.Text = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
f.Text:SetPoint("CENTER")
ns.perfFrame = f

local function Hex(c) return ("|cff%02x%02x%02x"):format(c.r * 255, c.g * 255, c.b * 255) end

-- good / fair / poor
local GOOD, FAIR, POOR = "|cff4cd964", "|cffffcc33", "|cffff5959"
local function FpsColor(v) return v >= 60 and GOOD or v >= 30 and FAIR or POOR end
local function MsColor(v) return v <= 100 and GOOD or v <= 250 and FAIR or POOR end

local function Part(value, label, quality, t)
    local v = tostring(value)
    if t.quality then v = quality .. v .. "|r" end
    if not t.labels then return v end
    return v .. " " .. Hex(t.labelColor) .. label .. "|r"
end

local function Update()
    local t = ns.P and ns.P.texts.perf
    if not t then return end
    local parts = {}
    if t.fps then
        local v = math.floor(GetFramerate() + 0.5)
        parts[#parts + 1] = Part(v, "FPS", FpsColor(v), t)
    end
    if t.ms then
        local _, _, home, world = GetNetStats()
        local v = t.latency == "home" and home or world
        parts[#parts + 1] = Part(v, "MS", MsColor(v), t)
    end
    f.Text:SetText(table.concat(parts, Hex(t.sepColor) .. t.separator .. "|r"))
    -- the frame is the size of the text (its plate, its outline to drag)
    f:SetSize(math.max(1, f.Text:GetStringWidth()), math.max(1, f.Text:GetStringHeight()))
end
ns.UpdatePerformance = Update

local wait = 0
f:SetScript("OnUpdate", function(_, elapsed)
    wait = wait + elapsed
    local t = ns.P and ns.P.texts.perf
    if not t or wait < t.interval then return end
    wait = 0
    Update()
end)
