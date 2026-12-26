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
function CreateFrame() return {RegisterEvent=function(_,e) assert(e=="CHAT_MSG_LOOT") end,SetScript=function(_,_,cb) event=cb end} end
local sent
function SendChatMessage(m,c) assert(not sent) sent=c..m end
dofile("PotPls/PotPls.lua")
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
print("10 passed")
