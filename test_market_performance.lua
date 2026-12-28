-- texlua test_market_performance.lua
local file = assert(io.open("nomo_obsidian.lua"))
local source = file:read("*a")
file:close()
local function section(first, last)
    local start = assert(source:find(first, 1, true))
    return source:sub(start, assert(source:find(last, start, true)) - 1)
end

local pets, fruits, state = {}, {}, {}
local data = {
    PetsData={PetInventory={Data=pets}}, InventoryData=fruits,
    TradeData={TradeLocks={Pet={p2=true}, Holdable={[2]=true}}, Listings={{ItemId="p3"}}}
}
for i=1,1000 do
    pets["p"..i]={PetType="Dog"}
    fruits[i]={ItemType="Holdable",ItemData={Name="Apple"}}
end
local petWork,fruitWork,reads=0,0,0
local env=setmetatable({
    State=state, CFG={Performance={InventoryCacheSeconds=2},Fruit={}},
    DataService={GetData=function() reads=reads+1 return data end},
    norm=string.lower, getFilterWeight=tonumber,
    calculatePetWeights=function() petWork=petWork+1 return 1 end,
    calculateFruitWeight=function() fruitWork=fruitWork+1 return 1 end,
    getPetTraitInfo=function() return {} end,
    getFruitMutationText=function() return "Normal" end,
    isPetFavorite=function(p) return p.favorite end,
    log=function() end
},{__index=_G})
local scan,fruit=assert(load(table.concat({
    section("State.InvalidateListingCache = function()", "local function markPendingList"),
    section("function State.InventorySlice", "State.DiagnoseFruits ="),
    section("local function getOwnFruitsFromInventoryData", "local function fruitMatchesFilter"),
    "return getOwnPetsFromData,getOwnFruitsFromInventoryData"
},"\n"),"inventory","t",env))()
assert(state.PetCount()==1000 and petWork==0)
local full=scan()
assert(#full==1000 and petWork==1000)
assert(#fruit()==1000 and fruitWork==1000)
assert(scan(true,"p2")[1].Locked and fruit("2")[1].Locked)
assert(petWork==1001 and fruitWork==1001)
assert(scan(true,"p3")[1].AlreadyListed)
pets.p2.favorite=true
assert(scan(true,"p2")[1].Favorited)
assert(#fruit("002")==0)
fruits[2]=nil
assert(#fruit("2")==0)
local before=reads
assert(scan()==full and reads==before)
state.RefreshCloneStatus=function() error("unexpected immediate refresh") end
state.LastMyListings={{}}
for i=1,100 do state.InvalidateListingCache() end
assert(state.CloneInventoryDirty and state.ClonePanelDirty and not state.LastMyListings)
assert(not state.InventoryCache and #scan()==1000)
data=nil
assert(state.PetCount()==nil and #scan(true,"p2")==0 and #fruit("1")==0)
print("Market performance checks passed")
