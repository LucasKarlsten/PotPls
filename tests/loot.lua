LOOT_ITEM="%s receives loot: %s."
LOOT_ITEM_MULTIPLE="%s receives loot: %sx%d."
local raid,inside,count=false,true,2
function IsInRaid() return raid end
function IsInInstance() return inside end
function GetNumGroupMembers() return count end
function IsInGroup() return count>0 end
function UnitName(u) return (u=="player" or u=="raid2") and "Lucas" or "Bob" end
GetUnitName=UnitName
function UnitIsUnit(a,b) return UnitName(a)==UnitName(b) end
local button, icon, status, owner
local function noop() end
local function widget()
    return setmetatable({}, {__index = function() return noop end})
end
Minimap = {GetFrameLevel = function() return 1 end}
GameTooltip = widget()
function GameTooltip:SetOwner(b) owner = b end
function GameTooltip:IsOwned(b) return owner == b end
function GameTooltip:AddLine(line)
    if line:find("ON") or line:find("OFF") then status = line end
end
local frame, window, rows, clicked
SlashCmdList = {}
UISpecialFrames = {}
local menu, editor, input, controls = nil, nil, nil, {}
local function scale() return 1 end
UIParent = { GetEffectiveScale = scale, GetCenter = function() return 500, 300 end }
date = function() return "12:30" end
function SetItemRef(item) clicked = item end
C_AddOns = { GetAddOnMetadata = function() return "1.3.1" end }
function CreateFrame(kind, name, parent, template)
    local f = widget()
    function f:SetScript(key, fn) self[key] = fn end
    function f:SetShown(value) self.visible = value end
    function f:IsShown() return self.visible end
    function f:Hide() self.visible = false end
    function f:CreateFontString()
        local label = widget()
        function label:SetText(value) self.value = value end
        return label
    end
    function f:Show() self.visible = true end
    function f:SetEnabled(v) self.enabled = v end
    function f:SetText(v)
        self.value = v
        if kind == "EditBox" then self:OnTextChanged() end
        if kind == "Button" then controls[v] = self end
    end
    function f:GetText() return self.value end
    if name == "PotPlsMenu" then
        menu = f
    elseif name == "PotPlsEditor" then
        editor = f
    elseif kind == "EditBox" then
        input = f
    elseif parent and (parent == menu or parent == editor) then
        assert(kind == "Button")
    elseif name == "PotPlsHistory" then
        window, rows = f, {}
        function f:GetCenter() return 520, 270 end
        function f:SetPoint(_, _, _, x, y) self.x, self.y = x, y end
    elseif kind == "Button" and parent == window then
        if not template then table.insert(rows, f) end
    elseif kind == "Button" then
        assert(name == "PotPlsMinimapButton" and parent == Minimap)
        button = f
        f.GetEffectiveScale = scale
        function f:GetCenter() return 700, 500 end
        function f:CreateTexture(_, layer)
            local texture = widget()
            if layer == "ARTWORK" then
                icon = texture
                function icon:SetDesaturated(value) self.gray = value end
            end
            return texture
        end
    else
        frame = f
    end
    return f
end
local function event(_, key, arg) frame:OnEvent(key, arg) end
local function loadAddon()
    dofile("PotPls/PotPls.lua")
    event(nil, "ADDON_LOADED", "PotPls")
end
local sent
function SendChatMessage(m,c) assert(not sent) sent=c..m end
loadAddon()
local mana="|cffffffff|Hitem:13444:0:0|h[Major Mana Potion]|h|r"
local heal="|cnIQ1:|Hitem:13446::::::::|h[Major Healing Potion]|h|r"
function check(msg,c,item)
 sent=nil
 event(nil,"CHAT_MSG_LOOT",msg)
 assert(sent==(c and c.."Bob picked up "..item..", pls trade"),tostring(sent))
end
local msg="Bob receives loot: "..mana.."."
check(msg,"SAY",mana)
check("Bob receives loot: "..heal.."x3.","SAY",heal)
check("You receive loot: "..mana..".")
check((msg:gsub("Bob","Alan")))
check((msg:gsub("13444","123")))
check("Bob won: "..mana)
inside=false
check(msg,"PARTY",mana)
raid=true
check(msg,"RAID",mana)
check((msg:gsub("Bob","Lucas")))
count=0
check(msg)
count = 2
button:OnEnter()
assert(status:find("ON") and icon.gray == false)
button:OnClick()
assert(status:find("OFF") and icon.gray)
check(msg)
loadAddon()
assert(icon.gray)
check(msg)
button:OnClick()
assert(not icon.gray)
check(msg, "RAID", mana)
assert(window.visible and rows[1].link == mana)
assert(rows[1].time.value == "12:30" and rows[1].player.value == "Bob")
rows[1]:OnClick("LeftButton")
assert(clicked == "item:13444:0:0")
local healing = "Bob receives loot: "..heal.."."
check(healing, "RAID", heal)
check(healing, "RAID", heal)
check(msg, "RAID", mana)
assert(#rows == 3 and rows[1].link == mana and rows[2].link == heal and rows[3].link == heal)
button:OnClick("RightButton")
assert(menu.visible and window.visible and PotPlsDB.enabled)
controls["Hide History"]:OnClick()
assert(not menu.visible)
assert(not window.visible and PotPlsDB.enabled)
check(healing, "RAID", heal)
assert(not window.visible and rows[1].link == heal)
local cmd = SlashCmdList.POTPLS
sent = nil
cmd("test mana")
assert(window.visible and rows[1].player.value == "Tester" and not rows[2].visible)
cmd("history")
cmd("history")
assert(rows[1].link == heal and rows[2].link == mana and not sent)
count = 0
event(nil, "GROUP_ROSTER_UPDATE")
assert(not window.visible)
cmd("history")
assert(not rows[1].visible)
cmd("test mana")
cmd("test healing")
assert(rows[1].link:find("13446") and rows[2].link:find("13444") and not sent)
button:OnClick("LeftButton")
cmd("test mana")
assert(not sent and rows[1].link:find("13446"))
cmd("status")
window:OnDragStop()
loadAddon()
assert(window.x == 20 and window.y == -30 and not PotPlsDB.enabled)
print("Loot, minimap, history, demo and reload tests passed")

local oldPrint, output = print
print = function(line) output = line end
local function command(input) SlashCmdList.POTPLS(input) end
command("MSG Hey {name}, could I get {item}? 100%")
local template = "Hey {name}, could I get {item}? 100%"
assert(PotPlsDB.message == template and output:find("Hey Tester", 1, true) and not sent)
loadAddon()
assert(PotPlsDB.message == template and not PotPlsDB.enabled)
button:OnClick("LeftButton")
command("test healing")
assert(output:find("Major Healing Potion", 1, true) and not sent)
count = 2
local function expect(message, channel, expected)
    sent = nil
    event(nil, "CHAT_MSG_LOOT", message)
    assert(sent == channel .. expected, tostring(sent))
end
inside = true
expect(msg, "SAY", "Hey Bob, could I get "..mana.."? 100%")
inside, raid = false, false
expect(healing, "PARTY", "Hey Bob, could I get "..heal.."? 100%")
raid = true
expect(msg, "RAID", "Hey Bob, could I get "..mana.."? 100%")
for _, invalid in ipairs({"msg /s hi","msg {nme}", "msg |Hitem:1", "msg "..string.rep("x",256)}) do
    command(invalid)
    assert(PotPlsDB.message == template)
end
command("msg Could I have {item}?")
expect(msg:gsub("13444:0", "13444:"..string.rep("0",220)), "RAID", "Could I have [Major Mana Potion]?")
command("msg Pots please!")
expect(msg, "RAID", "Pots please!")
command("reset")
assert(not PotPlsDB.message and PotPlsDB.enabled and PotPlsDB.x == 20)
check(msg, "RAID", mana)
print = oldPrint
print("Custom message tests passed")

local function edit()
    button:OnClick("RightButton")
    controls["Edit Message"]:OnClick()
    assert(editor.visible and not menu.visible)
end
sent = nil
edit()
local default = "{name} picked up {item}, pls trade"
assert(input.value == default)
input:SetText("{typo}")
assert(not controls.Save.enabled)
input:OnEnterPressed()
assert(editor.visible and not PotPlsDB.message)
input:SetText("Thanks {name}! May I have {item}?")
assert(controls.Save.enabled)
controls.Save:OnClick()
assert(not editor.visible and not sent)
local saved = PotPlsDB.message
assert(saved == "Thanks {name}! May I have {item}?")
edit()
assert(input.value == saved)
controls["Restore Default"]:OnClick()
assert(input.value == default and PotPlsDB.message == saved)
controls.Cancel:OnClick()
assert(not editor.visible and PotPlsDB.message == saved)
edit()
input:SetText("discard me")
input:OnEscapePressed()
assert(not editor.visible and PotPlsDB.message == saved and not sent)
expect(msg, "RAID", "Thanks Bob! May I have "..mana.."?")
loadAddon()
edit()
assert(input.value == saved)
controls["Restore Default"]:OnClick()
input:OnEnterPressed()
assert(not editor.visible)
check(msg, "RAID", mana)
print("Minimap menu, edit, save, cancel, validation and restore tests passed")
