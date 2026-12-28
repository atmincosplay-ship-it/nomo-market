-- texlua test_seller_health.lua
local f=assert(io.open("nomo_obsidian.lua"))
local code=f:read("*a")
f:close()
local now=0
local state={}
local cfg={Seller={Enabled=true,AutoList=true,BoothCap=1},Fruit={Enabled=true,AutoList=true}}
local env=setmetatable({State=state,CFG=cfg,os={clock=function() return now end},log=function() end},{__index=_G})
assert(load(code:match("(State.SellerHealth = .-)local function autoList%("),"health","t",env))()
local function check(kind,expected,warn)
    local text,warning=state.SellerReport(kind)
    assert(text:find(expected,1,true) and warning==warn,text)
end
state.SellerStep("pet","Listing Dog")
now=119
check("pet","Listing Dog",false)
now=120
check("pet","Stalled",true)
check("fruit","Waiting",false)
state.SellerStep("pet","Server wait",300)
now=430
check("pet","Server wait",false)
for _,reason in ipairs({"server wait","pending","already listed","booth full"}) do
    state.SellerResult("fruit","Apple",false,reason)
    check("fruit",reason,false)
end
for i=1,3 do state.SellerResult("fruit","Apple",false,"unconfirmed") end
state.SellerStep("fruit","cooldown")
check("fruit","3 failures • unconfirmed • Apple",true)
state.SellerResult("fruit","Apple",true,"verified")
check("fruit","verified",false)
local scan={Candidates={},Filters={{}},Pets={}}
state.SellerScan("pet",scan)
check("pet","No inventory",false)
scan.Pets={{}}
state.LastMyListings={{}}
state.SellerScan("pet",scan)
check("pet","Booth full",false)
state.SellerHealth.active=nil
state.SellerHealth.tick=now
now=now+136
check("pet","Scan overdue",true)
cfg.Seller.PreviewOnly=true
check("pet","Preview",false)
cfg.Fruit.Enabled=false
cfg.Seller.PreviewOnly=false
check("fruit","Off",false)
print("Seller health checks passed")
