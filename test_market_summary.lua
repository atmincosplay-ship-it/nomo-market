-- texlua test_market_summary.lua
local file=assert(io.open("nomo_obsidian.lua"))
local src=file:read("*a")
file:close()
local function section(first,last)
    local i=assert(src:find(first,1,true))
    return src:sub(i,assert(src:find(last,i,true))-1)
end
local now,posts=0,0
local s={}
local cfg={Seller={Enabled=true,AutoList=true,BoothCap=2},Fruit={},Webhook={}}
local env=setmetatable({State=s,CFG=cfg,LocalPlayer={UserId=5,Name="seller"},
    os={clock=function() return now end,time=function() return 1700000000 end},
    getOwnFruitsFromInventoryData=function() return {{Name="apple"}} end,
    getFruitFilters=function() return {{FruitNorm="pear",Price=5},{FruitNorm="apple",Price=5}} end,
    fruitMatchesFilter=function(f,r) return f.Name==r.FruitNorm end,
    countMyGoodFruitListingsByFilter=function() return {} end,
    getMyListings=function() return {} end, log=function() end
}, {__index=_G})
local parse,scan=assert(load(table.concat({
    section("local function listingFromBoothHistory","local function historyMatchesListing"),
    section("State.Sales = {seen=", "State.ConnectBoothHistory ="),
    section("local function buildFruitCandidates()", "local function verifyFruitListingAfterList"),
    "return listingFromBoothHistory,buildFruitCandidates"
},"\n"),"summary","t",env))()
assert(#scan().Candidates==1)
local h={id="1",seller={userId=5},price=100,netPrice=90,status={result="Success"}}
assert(s.RecordSale(parse(h)) and not s.RecordSale(parse(h)))
h.seller.userId=6
assert(not parse(h))
h.seller.userId=5
h.id="2"
h.finishTime=1699999999000
assert(not s.RecordSale(parse(h)))
h.finishTime=nil
h.status.result="Pending"
assert(not s.RecordSale(parse(h)))
h.status.result="Completed"
h.netPrice=nil
assert(s.RecordSale(parse(h)) and s.Sales.net==90 and s.Sales.unknown==1 and s.Sales.sold==2)
local empty={Listed=0,Filters={{}},Candidates={},Skipped={}}
local function check(warn)
    s.CheckStock("pet",empty)
    assert(select(2,s.StockLine("pet"))==warn)
end
check(false)
empty.Unavailable=true
check(false)
empty.Unavailable=false
check(false)
check(true)
empty.Listed=2
check(false)
empty.Listed=0
empty.Skipped={{Reason="filter cap reached"}}
check(false)
check(false)
s.WebhookPost=function(payload,route)
    assert(route=="sold" and payload.embeds[1].description:find("90 net tokens"))
    posts=posts+1
    return true
end
cfg.Webhook.Enabled=true
s.SummaryTick()
assert(not s.Sales.due)
cfg.Webhook.HourlySummary=true
s.SummaryTick()
now=3599
s.SummaryTick()
assert(posts==0)
now=3600
s.SummaryTick()
s.SummaryTick()
assert(posts==1 and s.StockLine("pet")=="Stale")
cfg.Webhook.Enabled=false
now=7200
s.SummaryTick()
assert(posts==1)
print("Market summary checks passed")
