-- Run with texlua test_shop_picker.lua from this folder.
local f=assert(io.open("nomo_obsidian.lua"))
local source=f:read("*a")
f:close()
local State,T={},{}
assert(load(source:match("(function State.ShopSnapshot.-)function State.BuildShopPreview"),"status","t",setmetatable({State=State},{__index=_G})))()
local prefs={Eggs={enabled=true,selected={Rare=true}},Seeds={enabled=true,selected={Apple=true}}}
local sample=State.ShopSnapshot({PetEggStock={Stocks={Rare={Stock=0}}},SeedStock={Stocks={Apple={Stock=5}}}})
local rows=State.ShopLines({"Eggs","Seeds"},prefs,sample)
assert(#rows==2 and rows[1]=="Eggs · Waiting for restock" and rows[2]=="Seeds · In stock · Apple ×5")
assert(State.ShopStatus(prefs.Eggs,nil)=="Stock unavailable")
prefs.Eggs.selected.Other=true
assert(State.ShopStatus(prefs.Eggs,sample.Eggs)=="Partial stock data")
sample.Eggs.Rare=2
assert(State.ShopStatus(prefs.Eggs,sample.Eggs)=="In stock · Rare ×2")
prefs.Eggs.enabled=false
assert(State.ShopStatus(prefs.Eggs,sample.Eggs)=="Off")
State.BuildAscension=function() end
local body=assert(source:match("function State.BuildShopPreview%(%)%s*(.-)\nend\n\nState.BuildShopPreview"))
local sec,actions,fields={}, {}, {}
local multi
local saved={rules={old={category="Event",event="Legacy",item="Pack",enabled=true}}}
local writes=0
local env=setmetatable({
    State=State,T=T,DataService={GetData=function() return {CosmeticStock={Items={{Name="Chair",Stock=0}}},EventShopStock={Winter={Stocks={Tree=2}}}} end},
    LocalPlayer={UserId=12},getConfigFolder=function() return "." end,
    joinConfigPath=function(_,p) return p end,
    readJson=function(path) assert(path=="shops_12.json") return saved end,
    saveJson=function(_,d) saved=d writes=writes+1 return true end,
    win={CreatePage=function() return {AddSection=function() return sec end} end}
},{__index=_G})
function sec:AddLabel() return {Set=function() end} end
function sec:AddNote() end
function sec:AddDropdown(k,opts,v,cb) actions[k]=cb end
function sec:AddSearchDropdown(_,opts,_,_,m)
    multi=m
    return {SetOptions=function() end}
end
function sec:AddButton(k,cb) actions[k]=cb end
function sec:AddToggle(k,_,cb) actions[k]=cb return {Set=function(_,v) cb(v) end} end
function sec:AddInput(k,v,cb)
    fields[k]=v
    actions[k]=cb
    return {Set=function(_,x) fields[k]=x end, Get=function() return fields[k] end,SetVisible=function() end}
end
local run=assert(load(body,"picker","t",env))
run()
assert(multi.summary()=="0 / 7 selected")
multi.toggle("Bug Egg")
multi.toggle("Common Egg")
assert(multi.summary()=="2 / 7 selected")
multi.save()
actions.Shop("Seeds")
assert(writes==1)
actions.Shop("Cosmetics")
assert(multi.summary()=="0 / 1 selected")
actions.Shop("Winter")
actions["Select all"]()
assert(multi.has("Tree"))
actions.Shop("Ghostly Gadgets")
assert(multi.summary()=="No catalog")
actions.Shop("Seeds")
actions["Select all"]()
assert(multi.summary()=="47 / 47 selected")
actions.Clear()
assert(multi.summary()=="0 / 47 selected")
actions.Shop("Legacy")
assert(multi.has("Pack"))
actions.Shop("Christmas Shop")
fields.Names="Star, Gift, Star"
actions["Add to this shop"]()
actions["Select all"]()
assert(multi.summary()=="2 / 2 selected")
actions["Balance guard"](true)
actions["Minimum balance"]("500")
actions["Minimum balance"]("-2")
run()
assert(multi.has("Bug Egg") and multi.has("Common Egg"))
actions.Shop("Christmas Shop")
assert(multi.has("Gift") and fields["Minimum balance"]=="500")
assert(saved.rules.old.item=="Pack")
print("Shop picker checks passed")
local main, other=State.CurrencyRows({TradeData={Tokens=42},Sheckles=347500000000000,
    Currencies={GardenCoins={Amount=0},Honey=2000},EventCurrencies={SnowCoins=12}})
assert(main=="Garden Coins 0   ·   Sheckles 347.5T   ·   Tokens 42",main)
assert(other[1]=="Honey 2K" and other[2]=="Snow Coins 12")
assert(State.CurrencyRows({}):find("Garden Coins —"))
assert(State.CurrencyRows({RebirthData={GardenCoins=75}}):find("Garden Coins 75"))
assert(State.CurrencyRows({GardenCoinData={Balance=500}}):find("Garden Coins 500"))
print("Currency checks passed")

local ui={Enabled=false}
local raw={GardenCoins=0,Sheckles=207000000000000}
local minimized,opens=false,0
local modules={FindFirstChild=function() return {} end}
local envAsc=setmetatable({
    State=State,LocalPlayer={FindFirstChildOfClass=function() return {FindFirstChild=function() return ui end} end},
    ReplicatedStorage={FindFirstChild=function() return modules end},
    DataService={GetData=function() return raw end},
    win={SetMinimized=function(v) minimized=v end},
    task={spawn=function(fn) fn() end},
    require=function() return {Open=function(_,target) opens=opens+1 target.Enabled=true end} end
},{__index=_G})
State.Running=true
assert(load(source:match("(function State.BuildAscension.-)function State.BuildShopPreview"),"asc","t",envAsc))()
State.BuildAscension({AddSection=function() return sec end})
assert(opens==0)
actions["Open Garden Ascension"]()
assert(ui.Enabled and minimized and opens==1 and raw.GardenCoins==0)
local _,_,prior=State.CurrencyRows(raw)
raw.GardenCoins=10
raw.Sheckles=1000000000000
local _,_,after=State.CurrencyRows(raw)
assert(State.AscensionDelta(prior,after):find("+10",1,true))
assert(State.AscensionDelta(prior,prior):find("No balance change"))
assert(State.AscensionDelta({},after):find("incomplete"))
ui=nil
actions["Open Garden Ascension"]()
assert(opens==1)
print("Ascension window checks passed")
