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

local history, demo = {}, {}
local window, title, empty
local rows = {}
local preview = false

local function label(parent, font, x, y, width)
    local text = parent:CreateFontString(nil, "OVERLAY", font)
    text:SetPoint("TOPLEFT", x, y)
    text:SetWidth(width)
    text:SetJustifyH("LEFT")
    text:SetWordWrap(false)
    return text
end

local function render()
    local entries = preview and demo or history
    title:SetText(preview and "PotPls  ·  Test preview" or "PotPls  ·  Recent drops")
    empty:SetShown(#entries == 0)
    for i, row in ipairs(rows) do
        local entry = entries[i]
        row:SetShown(entry ~= nil)
        row.link = entry and entry.link
        if entry then
            row.player:SetText(entry.name)
            row.item:SetText(entry.link)
            row.time:SetText(entry.time)
        end
    end
end

local function toggleHistory()
    if preview then
        preview = false
        window:Hide()
        render()
        return
    end
    PotPlsDB.showHistory = not window:IsShown()
    render()
    window:SetShown(PotPlsDB.showHistory)
end

local function stylePanel(box)
    box:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", edgeSize = 12,
        insets = { left = 3, right = 3, top = 3, bottom = 3 },
    })
    box:SetBackdropColor(0.03, 0.02, 0.01, 0.84)
    box:SetBackdropBorderColor(0.95, 0.73, 0.32)
    box:SetClampedToScreen(true)
end

local function createHistory()
    window = CreateFrame("Frame", "PotPlsHistory", UIParent, "BackdropTemplate")
    window:SetSize(324, 98)
    stylePanel(window)
    window:SetPoint("CENTER", UIParent, "CENTER", PotPlsDB.x or 0, PotPlsDB.y or 140)
    window:SetMovable(true)
    window:EnableMouse(true)
    window:RegisterForDrag("LeftButton")
    window:SetScript("OnDragStart", function(self) self:StartMoving() end)
    window:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        local x, y = self:GetCenter()
        local cx, cy = UIParent:GetCenter()
        PotPlsDB.x, PotPlsDB.y = x - cx, y - cy
    end)
    title = label(window, "GameFontNormal", 10, -8, 270)
    empty = label(window, "GameFontDisableSmall", 10, -44, 290)
    empty:SetText("No potion drops yet.")
    local close = CreateFrame("Button", nil, window, "UIPanelCloseButton")
    close:SetPoint("TOPRIGHT", 0, 0)
    close:SetScript("OnClick", toggleHistory)

    for i = 1, 3 do
        local row = CreateFrame("Button", nil, window)
        rows[i] = row
        row:SetPoint("TOPLEFT", 10, -28 - (i - 1) * 21)
        row:SetSize(304, 20)
        row.player = label(row, "GameFontHighlightSmall", 0, -4, 91)
        row.item = label(row, "GameFontHighlightSmall", 94, -4, 170)
        row.time = label(row, "GameFontDisableSmall", 268, -4, 36)
        row:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetHyperlink(self.link)
        end)
        row:SetScript("OnLeave", function() GameTooltip:Hide() end)
        row:SetScript("OnClick", function(self, mouse)
            SetItemRef(self.link:match("|H([^|]+)|h"), self.link, mouse)
        end)
    end
    render()
    window:SetShown(PotPlsDB.showHistory == true)
end

local function record(name, link, test)
    local entries = test and demo or history
    table.insert(entries, 1, { name = name, link = link, time = date("%H:%M") })
    entries[4] = nil
    preview = test
    render()
    window:SetShown(test or PotPlsDB.showHistory ~= false)
end

local defaultMessage = "{name} picked up {item}, pls trade"

local function formatRequest(template, name, link)
    local values = { name = name, item = link }
    -- Replace in one pass so percent signs and inserted links stay literal.
    local text = template:gsub("{(%a+)}", values)
    if #text <= 255 then return text end
end

local function previewMessage(text)
    if text == "" then return nil, "Enter a message." end
    if text:find("[|%c]") or text:find("^/") or
       text:gsub("{name}", ""):gsub("{item}", ""):find("[{}]") then
        return nil, "Use plain text with optional {name} and {item}. Leave out /s."
    end
    local sample = formatRequest(text, "Tester", "|cffffffff|Hitem:13444|h[Major Mana Potion]|h|r")
    if not sample then return nil, "Message too long. Shorten it before saving." end
    return sample
end

local function configureMessage(text)
    if text == "" then
        print("PotPls: " .. (PotPlsDB.message or defaultMessage))
        print("/potpls msg Hey {name}, could I get {item}?")
        print("/potpls reset to restore the default.")
        return
    end
    local sample, err = previewMessage(text)
    if not sample then
        print("PotPls: " .. err)
        return
    end
    PotPlsDB.message = text
    print("[PotPls saved] " .. sample)
    return true
end

local function panel(name, caption, width, height)
    local box = CreateFrame("Frame", name, UIParent, "BackdropTemplate")
    box:Hide()
    box:SetSize(width, height)
    box:SetFrameStrata("DIALOG")
    stylePanel(box)
    box:EnableMouse(true)
    label(box, "GameFontNormal", 14, -12, width - 46):SetText(caption)
    local close = CreateFrame("Button", nil, box, "UIPanelCloseButton")
    close:SetPoint("TOPRIGHT")
    close:SetScript("OnClick", function() box:Hide() end)
    table.insert(UISpecialFrames, name)
    return box
end

local function action(parent, caption, x, y, width, handler)
    local b = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
    b:SetSize(width, 24)
    b:SetPoint("TOPLEFT", x, y)
    b:SetText(caption)
    b:SetScript("OnClick", handler)
    return b
end

local editor, input
local function openEditor()
    if not editor then
        editor = panel("PotPlsEditor", "PotPls  ·  Edit Message", 420, 218)
        editor:SetPoint("CENTER")
        label(editor, "GameFontHighlightSmall", 16, -37, 388):SetText(
            "Use {name} for the player and {item} for the potion. Leave out /s.")
        input = CreateFrame("EditBox", nil, editor, "InputBoxTemplate")
        input:SetSize(380, 28)
        input:SetPoint("TOPLEFT", 22, -54)
        input:SetAutoFocus(false)
        label(editor, "GameFontNormalSmall", 16, -92, 388):SetText("Preview (only you can see this)")
        local example = label(editor, "GameFontHighlightSmall", 16, -110, 388)
        example:SetWordWrap(true)
        example:SetHeight(62)
        example:SetJustifyV("TOP")
        local function draft() return input:GetText():match("^%s*(.-)%s*$") end
        local function save()
            if previewMessage(draft()) and configureMessage(draft()) then editor:Hide() end
        end
        local function cancel() editor:Hide() end
        action(editor, "Restore Default", 14, -180, 130, function()
            input:SetText(defaultMessage)
            input:SetFocus()
        end)
        action(editor, "Cancel", 228, -180, 84, cancel)
        local saveButton = action(editor, "Save", 322, -180, 84, save)
        input:SetScript("OnTextChanged", function()
            local sample, err = previewMessage(draft())
            example:SetText(sample or ("|cffff7777" .. err .. "|r"))
            saveButton:SetEnabled(sample ~= nil)
        end)
        input:SetScript("OnEscapePressed", cancel)
        input:SetScript("OnEnterPressed", save)
        editor:SetScript("OnHide", function() input:ClearFocus() end)
    end
    editor:Show()
    input:SetText(PotPlsDB.message or defaultMessage)
    input:SetFocus()
    input:HighlightText()
end

local menu, historyButton
local function toggleMenu(anchor)
    GameTooltip:Hide()
    if menu and menu:IsShown() then menu:Hide() return end
    if not menu then
        menu = panel("PotPlsMenu", "PotPls", 172, 100)
        action(menu, "Edit Message", 12, -32, 148, function()
            menu:Hide()
            openEditor()
        end)
        historyButton = action(menu, "Show History", 12, -62, 148, function()
            menu:Hide()
            toggleHistory()
        end)
    end
    historyButton:SetText(window:IsShown() and "Hide History" or "Show History")
    -- Keep the menu visible even if a minimap button manager collapses.
    local x, y = anchor:GetCenter()
    local scale = anchor:GetEffectiveScale() / UIParent:GetEffectiveScale()
    menu:ClearAllPoints()
    menu:SetPoint("TOPRIGHT", UIParent, "BOTTOMLEFT", x * scale - 14, y * scale - 10)
    menu:Show()
end

local function createButton()
    local button = CreateFrame("Button", "PotPlsMinimapButton", Minimap)
    button:SetSize(31, 31)
    button:SetFrameStrata("MEDIUM")
    button:SetFrameLevel(Minimap:GetFrameLevel() + 8)
    button:SetPoint("CENTER", Minimap, "CENTER", -56, -56)
    button:RegisterForClicks("LeftButtonUp", "RightButtonUp")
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
        GameTooltip:AddLine("Right-click for Edit Message and History.", 1, 1, 1)
        GameTooltip:Show()
    end
    button:SetScript("OnEnter", tooltip)
    button:SetScript("OnLeave", function() GameTooltip:Hide() end)
    button:SetScript("OnClick", function(_, mouse)
        if mouse == "RightButton" then
            toggleMenu(button)
            return
        end
        if menu then menu:Hide() end
        PotPlsDB.enabled = not PotPlsDB.enabled
        refresh()
        if GameTooltip:IsOwned(button) then tooltip() end
    end)
    refresh()
end

local function handleLoot(message, test)
    if not PotPlsDB.enabled then return end
    if (not test and not IsInGroup()) or (issecretvalue and issecretvalue(message)) then return end
    local link, id = message:match("(|c[^|]*|Hitem:(%d+)[^|]*|h.-|h|r)")
    if not potions[tonumber(id)] then return end
    local name = (single and message:match(single)) or (multiple and message:match(multiple))
    if not name then return end
    name = name:match("|Hplayer:([^:|]+)") or name
    if not test and not groupmate(name) then return end

    record(name, link, test)
    local request = formatRequest(PotPlsDB.message or defaultMessage, name, link)
    if not request then
        -- A real loot link can be much longer than the preview link.
        local item = link:match("|h(.-)|h") or "potion"
        request = formatRequest(PotPlsDB.message or defaultMessage, name, item)
        if not request then
            print("PotPls: Request too long. Shorten it with /potpls msg.")
            return
        end
    end
    if test then
        print("[PotPls test] " .. request)
        return
    end

    local channel = "SAY"
    if not IsInInstance() then
        channel = IsInRaid() and "RAID" or "PARTY"
    end
    local send = C_ChatInfo and C_ChatInfo.SendChatMessage or SendChatMessage
    send(request, channel)
end

local samples = {
    ["test mana"] = "|cffffffff|Hitem:13444|h[Major Mana Potion]|h|r",
    ["test healing"] = "|cffffffff|Hitem:13446|h[Major Healing Potion]|h|r",
}

SLASH_POTPLS1 = "/potpls"
SlashCmdList.POTPLS = function(input)
    local raw = input:match("^%s*(.-)%s*$")
    local cmd = raw:lower()
    if cmd == "msg" or cmd:match("^msg%s") then
        configureMessage(raw:sub(4):match("^%s*(.*)$"))
        return
    elseif cmd == "reset" then
        PotPlsDB.message = nil
        print("PotPls restored: " .. defaultMessage)
        return
    end
    if cmd == "history" then
        toggleHistory()
    elseif cmd == "status" then
        local version = C_AddOns.GetAddOnMetadata("PotPls", "Version")
        print("PotPls v" .. version .. (PotPlsDB.enabled and " ON" or " OFF"))
    elseif samples[cmd] then
        if not PotPlsDB.enabled then
            print("PotPls is OFF. Left-click the minimap button to enable it.")
            return
        end
        handleLoot(string.format(LOOT_ITEM, "Tester", samples[cmd]), true)
    else
        print("/potpls msg | reset | status | history | test mana | test healing")
    end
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
        self:RegisterEvent("GROUP_ROSTER_UPDATE")
        createHistory()
        createButton()
        return
    end
    if event == "GROUP_ROSTER_UPDATE" then
        if not IsInGroup() and #history > 0 then
            history = {}
            if not preview then
                render()
                window:Hide()
            end
        end
        return
    end
    handleLoot(message, false)
end)
