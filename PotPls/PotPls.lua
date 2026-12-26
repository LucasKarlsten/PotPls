local potions = { [13444] = true, [13446] = true }

-- Match only other players' loot, including stacks. Use the client's locale.
local function lootPattern(template)
    if not template then return end
    template = template:gsub("%%(%d)%$", "@%1"):gsub("@3d", "%%d")
    local pattern = template:gsub("([%^%$%(%)%.%[%]%*%+%-%?])", "%%%1")
    pattern = pattern:gsub("@1s", "(.-)"):gsub("@2s", ".+")
    pattern = pattern:gsub("%%s", "(.-)", 1):gsub("%%s", ".+"):gsub("%%d", "%%d+")
    return "^" .. pattern .. "$"
end

local single = lootPattern(LOOT_ITEM)
local multiple = lootPattern(LOOT_ITEM_MULTIPLE)
local function groupmate(name)
    local raid = IsInRaid()
    local prefix = raid and "raid" or "party"
    for i = 1, GetNumGroupMembers() - (raid and 0 or 1) do
        local unit = prefix .. i
        local short = UnitName(unit)
        if short and not UnitIsUnit(unit, "player") then
            local full = GetUnitName(unit, true)
            if name == full or (name == short and short ~= UnitName("player")) then
                return name
            end
        end
    end
end

local function createButton()
    local button = CreateFrame("Button", "PotPlsMinimapButton", Minimap)
    button:SetSize(31, 31)
    button:SetFrameStrata("MEDIUM")
    button:SetFrameLevel(Minimap:GetFrameLevel() + 8)
    button:SetPoint("CENTER", Minimap, "CENTER", -56, -56)
    button:RegisterForClicks("LeftButtonUp")
    button:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")

    local icon = button:CreateTexture(nil, "ARTWORK")
    icon:SetSize(21, 21)
    icon:SetPoint("CENTER")
    icon:SetTexture("Interface\\Icons\\INV_Potion_76")
    local border = button:CreateTexture(nil, "OVERLAY")
    border:SetSize(53, 53)
    border:SetPoint("TOPLEFT")
    border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")

    local function refresh()
        icon:SetDesaturated(not PotPlsDB.enabled)
        icon:SetAlpha(PotPlsDB.enabled and 1 or 0.55)
    end
    local function tooltip()
        GameTooltip:SetOwner(button, "ANCHOR_LEFT")
        GameTooltip:SetText("PotPls")
        GameTooltip:AddLine(PotPlsDB.enabled and "|cff66ff66ON|r" or "|cffff6666OFF|r")
        GameTooltip:AddLine("Left-click to toggle trade requests.", 1, 1, 1)
        GameTooltip:Show()
    end
    button:SetScript("OnEnter", tooltip)
    button:SetScript("OnLeave", function() GameTooltip:Hide() end)
    button:SetScript("OnClick", function()
        PotPlsDB.enabled = not PotPlsDB.enabled
        refresh()
        if GameTooltip:IsOwned(button) then tooltip() end
    end)
    refresh()
end

local frame = CreateFrame("Frame")
frame:RegisterEvent("ADDON_LOADED")
frame:SetScript("OnEvent", function(self, event, message)
    if event == "ADDON_LOADED" then
        if message ~= "PotPls" then return end
        self:UnregisterEvent("ADDON_LOADED")
        PotPlsDB = PotPlsDB or {}
        if PotPlsDB.enabled == nil then PotPlsDB.enabled = true end
        self:RegisterEvent("CHAT_MSG_LOOT")
        createButton()
        return
    end
    if not PotPlsDB.enabled then return end
    if not IsInGroup() or (issecretvalue and issecretvalue(message)) then return end
    local link, id = message:match("(|c[^|]*|Hitem:(%d+)[^|]*|h.-|h|r)")
    if not potions[tonumber(id)] then return end
    local name = (single and message:match(single)) or (multiple and message:match(multiple))
    if not name then return end
    name = name:match("|Hplayer:([^:|]+)") or name
    if not groupmate(name) then return end

    local channel = "SAY"
    if not IsInInstance() then
        channel = IsInRaid() and "RAID" or "PARTY"
    end
    local send = C_ChatInfo and C_ChatInfo.SendChatMessage or SendChatMessage
    send(name .. " picked up " .. link .. ", pls trade", channel)
end)
