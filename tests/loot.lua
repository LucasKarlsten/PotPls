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
local frame
function CreateFrame(kind, name, parent)
    local f = widget()
    function f:SetScript(key, fn) self[key] = fn end
    if kind == "Button" then
        assert(name == "PotPlsMinimapButton" and parent == Minimap)
        button = f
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
 event(nil,nil,msg)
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
print("Loot, minimap toggle and reload tests passed")
