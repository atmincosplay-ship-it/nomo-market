-- Run with texlua test_market_reliability.lua. All server calls are simulated.
local file = assert(io.open("nomo_obsidian.lua"))
local source = file:read("*a")
file:close()
local function section(first, last)
    local start = assert(source:find(first, 1, true))
    return source:sub(start, assert(source:find(last, start, true)) - 1)
end
local function yes() return true end
local function noop() end
local clock, calls, removed, bought, alerts = 100, 0, 0, 0, 0
local state = {PendingListUUIDs={}, ListTimes={}, BuyTimes={}, IsCurrent=yes,
    InvalidateListingCache=noop, SendSnipeWebhook=function() alerts=alerts+1 end}
local players = {}
local fruit = {Name="Apple", NameNorm="apple", UUID="fruit"}
local filter = {FruitNorm="apple", Price=10}
local pet = {Name="Dog", UUID="pet"}
local env = setmetatable({
    State=state, Players=players, LocalPlayer={Parent=players}, game={IsLoaded=yes},
    CFG={Seller={VerifyAfterList=true, VerifyAfterListAttempts=2}, Sniper={DryRun=false}, Fruit={}},
    os={clock=function() return clock end}, task={wait=noop}, log=noop,
    CreateListing={}, BuyListing={}, clampPrice=tonumber, toInt=tonumber,
    registerCreateSuccess=noop, canListSession=yes, validateListCandidate=yes,
    findFilterForListing=yes, findMyListingByItem=noop, fruitMatchesFilter=yes,
    removeListingUUID=function() removed=removed+1 end,
    getOwnFruitsFromInventoryData=function() return {fruit} end,
    validateSniperMatch=yes, canBuyNow=yes
}, {__index=_G})
local listPet,listFruit,buy=assert(load(table.concat({
    section("local function expireMap", "State.InvalidateListingCache ="),
    section("local function markPendingList", "local function clearPendingList"),
    section("local function clearPendingList", "\nend").."\nend",
    section("function State.MarketSessionReady", "local function autoList("),
    section("local function verifyFruitListingAfterList", "local function autoListFruits("),
    section("local function buyFirstMatch", "-- NOMO-style Hub UI"),
    "return listPet,listFruit,buyFirstMatch"
}, "\n"), "market", "t", env))()
env.CreateListing.InvokeServer=function() calls=calls+1 error("disconnect") end
for _, key in ipairs({"Locked","Favorited","AlreadyListed"}) do
    fruit[key]=true
    assert(not listFruit(fruit,10,true,filter))
    fruit[key]=nil
end
env.findMyListingByItem=function() return {Price=20} end
assert(not listPet(pet,10,true,filter) and calls==0)
env.findMyListingByItem=noop
assert(not listPet(pet,10,true,filter) and calls==1)
assert(not listPet(pet,10,true,filter) and calls==1)
clock=clock+61
local reads=0
env.findMyListingByItem=function()
    reads=reads+1
    if reads==3 then return {Price=10} end
end
assert(listPet(pet,10,true,filter))
assert(calls==2 and removed==0 and state.ListedThisSession==1)
env.findMyListingByItem=noop
env.CreateListing.InvokeServer=function()
    clock=clock+120
    assert(not listFruit(fruit,10,true,filter))
    return false
end
assert(not listFruit(fruit,10,true,filter) and not state.PendingListUUIDs.fruit)
local busyCalls=0
env.CreateListing.InvokeServer=function()
    busyCalls=busyCalls+1
    assert(busyCalls==1)
    clock=clock+120
    assert(not listFruit(fruit,10,true,filter))
    return true
end
env.listingToPseudoFruit=function() return fruit end
env.task.wait=function()
    env.findMyListingByItem=function() return {Price=10,ItemType="Holdable"} end
end
assert(listFruit(fruit,10,true,filter) and busyCalls==1)
assert(state.ListedThisSession==2 and removed==0)
env.findMyListingByItem=noop
env.task.wait=function()
    env.LocalPlayer.Parent=nil
    env.findMyListingByItem=function() return {Price=999} end
end
env.CreateListing.InvokeServer=yes
assert(not listPet(pet,10,true,filter) and removed==0 and state.ListedThisSession==2)
env.LocalPlayer.Parent=env.Players
local function match(id) return {Listing={ListingUUID=id, OwnerPlayer={}, Price=10}} end
env.BuyListing.InvokeServer=function(_,owner,id)
    bought=bought+1
    if id=="ok" then return true end
    if id=="reject" then return false end
end
state.LastSniperMatches={match("lost")}
assert(not buy() and alerts==0 and bought==1)
state.LastSniperMatches={match("lost"),match("ok")}
assert(buy() and alerts==1 and bought==2)
state.LastSniperMatches={match("ok")}
assert(not buy() and bought==2)
state.LastSniperMatches={match("reject")}
assert(not buy() and bought==3 and alerts==1 and not state.BuyOutcomes.reject)
env.LocalPlayer.Parent=nil
state.LastSniperMatches={match("new")}
assert(not buy() and bought==3)
assert(not listPet(pet,10,true,filter))
print("Market reliability checks passed")
