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

local frame = CreateFrame("Frame")
frame:RegisterEvent("CHAT_MSG_LOOT")
frame:SetScript("OnEvent", function(_, _, message)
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
