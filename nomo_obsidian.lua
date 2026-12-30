--//====================================================--
--// NOMO MARKET SELLER LITE V3.0
--// Blue Rose Full UI + Exact Booth/Listings Data Core
--// Seller focused. Live market automation by default.
--//====================================================--

local VERSION = "V17.25 PERFORMANCE"
print("[NOMO] Booting " .. VERSION)

--//====================================================--
--// Config
--//====================================================--

getgenv().NOMO_MARKET = getgenv().NOMO_MARKET or {}

local CFG = getgenv().NOMO_MARKET

CFG.Booth = CFG.Booth or {
    AutoClaim = true,
    SmartReclaim = true,
    MaxMiddleDistance = 75,
    SmartReclaimMinImprovement = 2,
    BoothSkin = "Auto",
    ClaimInterval = 10,
}

CFG.Seller = CFG.Seller or {
    Enabled = true,
    PreviewOnly = false,
    AutoList = true,
    ScanInterval = 1,
    ListCooldown = 0,
    MaxListPerMinute = 999,
    MinPetCountKeep = 0,
    SkipFavorited = true,
    SkipLocked = true,
    ListingFilterPath = "Nomo",
}

CFG.Listings = CFG.Listings or {
    RemoveCooldown = 1.2,
}

CFG.Fruit = CFG.Fruit or {
    Enabled = true,
    AutoList = true,
    RequireExactName = true,
    ItemType = "Holdable",
    MaxListed = 0,
}

CFG.Sniper = CFG.Sniper or {
    Enabled = true,
    DryRun = false,
    ScanInterval = 0.75,
    BuyCooldown = 0,
    MaxBuyPerMinute = 999,

    -- V3.1 display/safety limits
    MaxMatchesShown = 20,      -- UI display cap
    MaxMatchesPerPet = 0,      -- unlimited; price/KG safety does the real filtering
    MaxMatchesPerOwner = 0,    -- disabled; price/KG/watchlist safety only

    Watchlist = {},
}

local DEFAULT_SNIPE_WEBHOOK_URL = "https://discord.com/api/webhooks/1513789233452683274/F5BMQCirB8XynzuYi5HkecUOeSiY4a9U2Ujjvjn60CFHFpHehtbgBnSUaoMkzoMCAQVc"
local DEFAULT_SOLD_WEBHOOK_URL = "https://discord.com/api/webhooks/1513789342492131449/Eucoqq2nxHD_7-lrM_l8LXDKRXEJiQcsZZySuqOf6z0Mf5hakp8B5tTB_EoW62lX_rZL"

CFG.Webhook = CFG.Webhook or {
    Enabled = true,
    Url = "",
    SnipeUrl = tostring(getgenv().nomo_sniper_webhook or getgenv().NOMO_SNIPER_WEBHOOK or DEFAULT_SNIPE_WEBHOOK_URL),
    SoldUrl = tostring(getgenv().nomo_market_webhook or getgenv().NOMO_MARKET_WEBHOOK or DEFAULT_SOLD_WEBHOOK_URL),
    IconUrl = "",
    DeviceName = tostring(getgenv().nomo_device_name or getgenv().NOMO_DEVICE_NAME or ""),
    PetSold = true,
    SuccessfulSnipe = true,
}

CFG.Server = CFG.Server or {
    LowPlayerHop = true,
    MinPlayers = 10,
    GraceSeconds = 180,
    CooldownSeconds = 600,
    CheckInterval = 10,
}

CFG.Debug = CFG.Debug or false
if CFG.Booth.MaxMiddleDistance == nil or tonumber(CFG.Booth.MaxMiddleDistance) == 200 or tonumber(CFG.Booth.MaxMiddleDistance) == 85 or tonumber(CFG.Booth.MaxMiddleDistance) == 65 then
    CFG.Booth.MaxMiddleDistance = 75
end
CFG.Booth.SmartReclaimMinImprovement = tonumber(CFG.Booth.SmartReclaimMinImprovement) or 2
CFG.Booth.ClaimInterval = CFG.Booth.ClaimInterval or 10
CFG.Booth.DataCacheSeconds = tonumber(CFG.Booth.DataCacheSeconds) or 1
if CFG.Booth.DataCacheSeconds < 1 then CFG.Booth.DataCacheSeconds = 1 end
CFG.Booth.ClaimVerifyAttempts = CFG.Booth.ClaimVerifyAttempts or 6
CFG.Booth.ClaimVerifyDelay = CFG.Booth.ClaimVerifyDelay or 0.35
CFG.Seller.BoothCap = 50
CFG.Seller.WeightMode = CFG.Seller.WeightMode or "Base"
CFG.Seller.ShowSkipReasons = CFG.Seller.ShowSkipReasons ~= false
CFG.Seller.RequireBoothBeforeList = CFG.Seller.RequireBoothBeforeList ~= false
CFG.Seller.ScanInterval = tonumber(CFG.Seller.ScanInterval) or 1
if CFG.Seller.ScanInterval < 0.75 then CFG.Seller.ScanInterval = 0.75 end
CFG.Seller.ListCooldown = 0
CFG.Seller.ListOnceMax = 50
CFG.Seller.AutoSmartRebuildOnStart = CFG.Seller.AutoSmartRebuildOnStart ~= false
CFG.Seller.StartupSmartRebuildDelay = CFG.Seller.StartupSmartRebuildDelay or 8
CFG.Seller.StartupSmartRebuildRetries = CFG.Seller.StartupSmartRebuildRetries or 5
CFG.Seller.StartupSmartRebuildRetryDelay = CFG.Seller.StartupSmartRebuildRetryDelay or 4
CFG.Seller.RemoteConfigEnabled = CFG.Seller.RemoteConfigEnabled ~= false
CFG.Seller.RemoteConfigSaveLocal = CFG.Seller.RemoteConfigSaveLocal ~= false
CFG.Seller.RemoteConfigURL = CFG.Seller.RemoteConfigURL or tostring((getgenv().NOMO_MARKET_CONFIG_URL or getgenv().NOMO_MARKET_FILTER_URL or "https://nomo-market-config.atmincosplay.workers.dev/market-config"))
-- Remote config is intentionally very low-frequency. Normal seller/sniper scans use memory cache only.
CFG.Seller.RemoteConfigRefreshSeconds = 21600 -- locked local policy: 6 hours
CFG.Seller.RemoteConfigRetrySeconds = math.max(1800, tonumber(CFG.Seller.RemoteConfigRetrySeconds) or 1800) -- generic fetch failure: 30m
CFG.Seller.RemoteConfigRateLimitBackoffSeconds = math.max(21600, tonumber(CFG.Seller.RemoteConfigRateLimitBackoffSeconds) or 21600) -- 429/1027: 6h
CFG.Seller.AutoRebuildAfterConfigRefresh = CFG.Seller.AutoRebuildAfterConfigRefresh ~= false
CFG.Seller.AutoRebuildEverySeconds = tonumber(CFG.Seller.AutoRebuildEverySeconds) or 3600
if CFG.Seller.AutoRebuildEverySeconds < 600 then CFG.Seller.AutoRebuildEverySeconds = 600 end
CFG.SharedConfig = CFG.SharedConfig or getgenv().NOMO_MARKET_SHARED_CONFIG or getgenv().NOMO_MARKET_FILTERS
CFG.Seller.HighPriceWarnTokens = CFG.Seller.HighPriceWarnTokens or 1000000
CFG.Seller.VerifyAfterList = CFG.Seller.VerifyAfterList ~= false
CFG.Seller.VerifyAfterListDelay = CFG.Seller.VerifyAfterListDelay or 0.2
CFG.Seller.VerifyAfterListAttempts = CFG.Seller.VerifyAfterListAttempts or 8
CFG.Seller.PendingListCooldown = CFG.Seller.PendingListCooldown or 6
CFG.Seller.RequireExactPetName = CFG.Seller.RequireExactPetName ~= false
CFG.Seller.StrictListGuard = CFG.Seller.StrictListGuard ~= false
CFG.Seller.AdaptiveCreateWait = CFG.Seller.AdaptiveCreateWait ~= false
CFG.Seller.CreateWaitMin = math.max(5, tonumber(CFG.Seller.CreateWaitMin) or 5)
CFG.Seller.CreateWaitMax = math.max(CFG.Seller.CreateWaitMin, tonumber(CFG.Seller.CreateWaitMax) or 10)
CFG.Seller.CreateWaitBackoff = math.clamp(tonumber(CFG.Seller.CreateWaitBackoff) or 5, CFG.Seller.CreateWaitMin, CFG.Seller.CreateWaitMax)
CFG.Seller.MinPetCountKeep = 0
CFG.Seller.MaxListPerMinute = 999
CFG.Seller.MaxAutoListSession = 50
CFG.Fruit = CFG.Fruit or {}
CFG.Fruit.Enabled = CFG.Fruit.Enabled == true
CFG.Fruit.AutoList = CFG.Fruit.AutoList == true
CFG.Fruit.RequireExactName = CFG.Fruit.RequireExactName ~= false
CFG.Fruit.ItemType = tostring(CFG.Fruit.ItemType or "Holdable")
CFG.Fruit.MaxListed = 0
CFG.Listings.RemoveCooldown = CFG.Listings.RemoveCooldown or 1.2
CFG.Listings.RemoveAllMax = CFG.Listings.RemoveAllMax or 50
CFG.Listings.VerifyRemoveDelay = CFG.Listings.VerifyRemoveDelay or 0.45
CFG.Listings.VerifyRemoveAttempts = CFG.Listings.VerifyRemoveAttempts or 4
CFG.Sniper.RescanBeforeBuy = CFG.Sniper.RescanBeforeBuy ~= false
CFG.Sniper.SkipOwnListings = CFG.Sniper.SkipOwnListings ~= false
CFG.Sniper.RequireExactPetName = CFG.Sniper.RequireExactPetName ~= false
CFG.Sniper.AllowNoMaxPrice = CFG.Sniper.AllowNoMaxPrice == true
CFG.Sniper.MinTokensAfterBuy = CFG.Sniper.MinTokensAfterBuy or 0
CFG.Sniper.ScanInterval = tonumber(CFG.Sniper.ScanInterval) or 0.75
if CFG.Sniper.ScanInterval < 0.5 then CFG.Sniper.ScanInterval = 0.5 end
CFG.Performance = CFG.Performance or {}
CFG.Performance.ListingCacheSeconds = tonumber(CFG.Performance.ListingCacheSeconds) or 0.75
if CFG.Performance.ListingCacheSeconds < 0.25 then CFG.Performance.ListingCacheSeconds = 0.25 end
CFG.Performance.InventoryCacheSeconds = tonumber(CFG.Performance.InventoryCacheSeconds) or 2
-- V17.5: seller inventory does not need sub-second rebuilding. Sniper uses market listing data, not this cache.
if CFG.Performance.InventoryCacheSeconds < 2 then CFG.Performance.InventoryCacheSeconds = 2 end
CFG.Performance.BoothChoiceCacheSeconds = tonumber(CFG.Performance.BoothChoiceCacheSeconds) or 1
if CFG.Performance.BoothChoiceCacheSeconds < 0.25 then CFG.Performance.BoothChoiceCacheSeconds = 0.25 end
-- ===== PERFORMANCE PROFILES (V17.25) =====
-- Keep the supported full/compact UI path: the old NoUI stub is incomplete.
CFG.Performance.NoUI = false
CFG.Performance.Profile = tostring(getgenv().nomo_market_performance or CFG.Performance.Profile or "Balanced")
if CFG.Performance.Profile ~= "Normal" and CFG.Performance.Profile ~= "Ultra" then
    CFG.Performance.Profile = "Balanced"
end
-- ===== END V17.25 =====
CFG.Performance.FpsLimit = tonumber(getgenv().fps_limit) or tonumber(CFG.Performance.FpsLimit) or 0
CFG.Performance.FpsLimitSet = getgenv().fps_limit ~= nil or CFG.Performance.FpsLimitSet == true
CFG.Performance.RemovePlants = CFG.Performance.RemovePlants == true or getgenv().remove_plants == true
CFG.Performance.RemoveWeatherVisuals = CFG.Performance.RemoveWeatherVisuals == true or getgenv().remove_weather_visuals == true
CFG.Performance.FullPerformanceMode = CFG.Performance.FullPerformanceMode == true or getgenv().full_performance_mode == true
if CFG.Performance.FullPerformanceMode then
    CFG.Performance.RemovePlants = true
    CFG.Performance.RemoveWeatherVisuals = true
end
CFG.Performance.AntiAfk = CFG.Performance.AntiAfk ~= false
CFG.Performance.ClearLoadingScreens = CFG.Performance.ClearLoadingScreens ~= false
CFG.Performance.ConsoleLogs = CFG.Performance.ConsoleLogs == true
if CFG.Server.LowPlayerHop == nil then CFG.Server.LowPlayerHop = true end
CFG.Server.MinPlayers = tonumber(CFG.Server.MinPlayers) or 10
CFG.Server.GraceSeconds = tonumber(CFG.Server.GraceSeconds) or 180
CFG.Server.CooldownSeconds = tonumber(CFG.Server.CooldownSeconds) or 600
CFG.Server.CheckInterval = tonumber(CFG.Server.CheckInterval) or 10
if CFG.Server.MinPlayers < 2 then CFG.Server.MinPlayers = 2 end
if CFG.Server.GraceSeconds < 30 then CFG.Server.GraceSeconds = 30 end
if CFG.Server.CooldownSeconds < 180 then CFG.Server.CooldownSeconds = 180 end
if CFG.Server.CheckInterval < 5 then CFG.Server.CheckInterval = 5 end
CFG.Sniper.BuyCooldown = 0
CFG.Sniper.WeightMode = CFG.Sniper.WeightMode or "Base"
CFG.Sniper.MaxMatchesPerPet = 0
CFG.Sniper.MaxMatchesPerOwner = 0
CFG.UI = CFG.UI or {
    CompactBoothData = true,
    FilterGameSpam = true,
}
CFG.UI.MaxDropdownRows = CFG.UI.MaxDropdownRows or 80
CFG.UI.FilterGameSpam = true
if CFG.UI.AutoMinimized == nil then
    CFG.UI.AutoMinimized = (getgenv().nomo_auto_minimized ~= false and getgenv().NOMO_AUTO_MINIMIZED ~= false)
end
if tostring(CFG.Webhook.SnipeUrl or "") == "" then
    CFG.Webhook.SnipeUrl = tostring(getgenv().nomo_sniper_webhook or getgenv().NOMO_SNIPER_WEBHOOK or DEFAULT_SNIPE_WEBHOOK_URL)
end
if tostring(CFG.Webhook.SoldUrl or "") == "" then
    CFG.Webhook.SoldUrl = tostring(getgenv().nomo_market_webhook or getgenv().NOMO_MARKET_WEBHOOK or DEFAULT_SOLD_WEBHOOK_URL)
end

--//====================================================--
--// Stop old UI/loop
--//====================================================--

local STATE_KEY = "__NOMO_MARKET_V30_STATE"

local old = getgenv()[STATE_KEY]
if old and old.Stop then
    old.Stop("Reloaded")
    task.wait(0.2)
end

local CoreGui = game:GetService("CoreGui")
for _, n in ipairs({
    "NOMO_MARKET_CUSTOM_UI",
    "NOMO_MARKET_SELLER_UI",
    "NOMO_LISTING_FILTER_UI",
}) do
    local g = CoreGui:FindFirstChild(n)
    if g then g:Destroy() end
end

local State = {
    Running = true,
    StartedAt = os.clock(),
    CurrentTab = "Booth",
    Logs = {},
    LastSellerScanAt = 0,
    LastSniperScanAt = 0,
    LastSoldCheckAt = 0,
    LastAutoClaimAt = 0,
    LastLowPlayerCheckAt = 0,
    LastLowPlayerHopAt = 0,
    LastLowPlayerLogAt = 0,
    LowPlayerSince = nil,
    LastListAt = 0,
    LastAutoListNoCandidateSig = "",
    LastAutoListNoCandidateAt = 0,
    LastAutoListWaitLogAt = 0,
    ListTimes = {},
    ListedThisSession = 0,
    SnipedThisSession = 0,
    LastBuyAt = 0,
    BuyTimes = {},
    PetList = {},
    FilterData = {Filters = {}},
    LastScan = nil,
    LastListings = {},
    LastMyListings = {},
    LastSniperMatches = {},
    LastSniperSkipReasons = {},
    LastSniperSkipTotal = 0,
    ListingsCache = nil,
    LastListingsCacheAt = 0,
    MyListingsCache = nil,
    LastMyListingsCacheAt = 0,
    InventoryCache = nil,
    LastInventoryCacheAt = 0,
    TokenBalanceCache = nil,
    LastTokenBalanceAt = 0,
    BestBoothCache = nil,
    LastBestBoothCacheAt = 0,
    BoothDataCache = nil,
    LastBoothDataAt = 0,
    LastClonePanelAt = 0,
    LastCloneInventoryAt = 0,
    LastDashboardRefreshAt = 0,
    LastPillRefreshAt = 0,
    UiMinimized = false,
    UiRefreshDirty = true,
    CloneInventoryCount = 0,
    ClonePanelDirty = true,
    CloneInventoryDirty = true,
    PendingListUUIDs = {},
    PendingRemoveUUIDs = {},
    ManualRemoveUUIDs = {},
    KnownMyListings = {},
    KnownMyListingsReady = false,
    MissingMyListings = {},
    BoothHistoryCache = {},
    LastBoothHistoryFetchAt = 0,
    SentSoldWebhooks = {},
    SentSnipeWebhooks = {},
    PendingSoldConfirmations = {},
    WebhookQueue = {},
    WebhookBusy = false,
    AutoSellerWorkerRunning = false,
    AutoClaimWorkerRunning = false,
    SniperBuyBusy = false,
    RemoteConfigRefreshRunning = false,
    BoothMutationOwner = "",
    BoothMutationStartedAt = 0,
    LastBoothMutationBusyLogAt = 0,
    LastCreateWaitSignal = 0,
    CreateBlockedUntil = 0,
    NextCreateAllowedAt = 0,
    AdaptiveCreateWait = tonumber(CFG.Seller.CreateWaitBackoff) or 5,
    CreateSuccessStreak = 0,
    SelectedPetFromDropdown = false,
    Connections = {},
}

State.Connect = function(signal, callback)
    if signal == nil or type(callback) ~= "function" then return nil end
    local ok, conn = pcall(function() return signal:Connect(callback) end)
    if not ok or not conn then return nil end
    table.insert(State.Connections, conn)
    return conn
end

function State.Stop(reason)
    State.Running = false
    print("[NOMO V3] Stop:", reason or "manual")
    for _, conn in ipairs(State.Connections or {}) do
        pcall(function() conn:Disconnect() end)
    end
    State.Connections = {}
    State.WebhookQueue = {}
    State.WebhookBusy = false
    State.PendingSoldConfirmations = {}
    State.AutoSellerWorkerRunning = false
    State.AutoClaimWorkerRunning = false
    State.SniperBuyBusy = false
    State.RemoteConfigRefreshRunning = false
    State.BoothMutationOwner = ""
    State.BoothMutationStartedAt = 0
    if State.Gui then
        pcall(function() State.Gui:Destroy() end)
        State.Gui = nil
    end
end

getgenv()[STATE_KEY] = State

State.IsCurrent = function()
    return State.Running == true and getgenv()[STATE_KEY] == State
end

-- V17.9: serialize booth-mutating background work. AutoSeller and Smart Rebuild
-- must never list/remove at the same time on the same client.
State.BeginBoothMutation = function(owner)
    if State.IsCurrent and not State.IsCurrent() then return false, "stale execution" end
    owner = tostring(owner or "booth")
    local current = tostring(State.BoothMutationOwner or "")
    if current ~= "" then return false, current end
    State.BoothMutationOwner = owner
    State.BoothMutationStartedAt = os.clock()
    return true, owner
end

State.EndBoothMutation = function(owner)
    if tostring(State.BoothMutationOwner or "") == tostring(owner or "") then
        State.BoothMutationOwner = ""
        State.BoothMutationStartedAt = 0
        return true
    end
    return false
end

State.BoothMutationBusy = function()
    return tostring(State.BoothMutationOwner or "") ~= ""
end


--//====================================================--
--// Services/modules/remotes
--//====================================================--

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")
local UserInputService = game:GetService("UserInputService")
State.TeleportService = game:GetService("TeleportService")

local LocalPlayer = Players.LocalPlayer

State.InstallAntiAfk = function()
    if not CFG.Performance.AntiAfk or State.AntiAfkInstalled then return end
    State.AntiAfkInstalled = true

    local ok, virtualUser = pcall(function()
        return game:GetService("VirtualUser")
    end)
    if not ok or not virtualUser then
        print("[NOMO V3] AntiAFK unavailable")
        return
    end

    State.Connect(LocalPlayer.Idled, function()
        pcall(function()
            virtualUser:CaptureController()
            virtualUser:ClickButton2(Vector2.new())
        end)
        print("[NOMO V3] AntiAFK pulse")
    end)
end

State.ClearLoadingScreens = function()
    if not CFG.Performance.ClearLoadingScreens then return end

    pcall(function()
        game:GetService("ReplicatedFirst"):RemoveDefaultLoadingScreen()
    end)

    task.spawn(function()
        local pg = LocalPlayer:WaitForChild("PlayerGui", 15)
        if not pg then return end

        local loadingWords = {
            "loading",
            "preload",
            "intro",
            "memuat",
            "mohon tunggu",
            "please wait",
            "pleasewait",
        }

        local function looksLikeLoadingGui(gui)
            local n = tostring(gui.Name or ""):lower()
            for _, word in ipairs(loadingWords) do
                if n:find(word, 1, true) then
                    return true
                end
            end
            for _, inst in ipairs(gui:GetDescendants()) do
                if inst:IsA("TextLabel") or inst:IsA("TextButton") or inst:IsA("TextBox") then
                    local text = tostring(inst.Text or ""):lower()
                    for _, word in ipairs(loadingWords) do
                        if text:find(word, 1, true) then
                            return true
                        end
                    end
                end
            end
            return false
        end

        for _ = 1, 20 do
            for _, child in ipairs(pg:GetChildren()) do
                if child.Name ~= "NomoHub" and child.Name ~= "NomoHeadless" and child:IsA("ScreenGui") and looksLikeLoadingGui(child) then
                    pcall(function()
                        child.Enabled = false
                        child:Destroy()
                    end)
                end
            end
            task.wait(0.5)
        end
    end)
end

State.InstallAntiAfk()
State.ClearLoadingScreens()

local GameEvents = ReplicatedStorage:WaitForChild("GameEvents")
local BoothRemotes = GameEvents:WaitForChild("TradeEvents"):WaitForChild("Booths")

local ClaimBooth = BoothRemotes:WaitForChild("ClaimBooth")
local RemoveBooth = BoothRemotes:FindFirstChild("RemoveBooth")
local CreateListing = BoothRemotes:WaitForChild("CreateListing")
local RemoveListing = BoothRemotes:WaitForChild("RemoveListing")
local BuyListing = BoothRemotes:WaitForChild("BuyListing")
local SkinEquip = GameEvents:WaitForChild("TradeBoothSkinService"):WaitForChild("Equip")
local NotificationRemote = GameEvents:FindFirstChild("Notification")

local TradeBoothsData = require(ReplicatedStorage:WaitForChild("Data"):WaitForChild("TradeBoothsData"))
local ReplicationReceiver = require(ReplicatedStorage:WaitForChild("Modules"):WaitForChild("ReplicationReciever"))
local BoothReceiver = ReplicationReceiver.new("Booths")

local DataService = require(ReplicatedStorage:WaitForChild("Modules"):WaitForChild("DataService"))

local PetUtilities
pcall(function()
    local modules = ReplicatedStorage:WaitForChild("Modules", 20)
    local petServices = modules and modules:WaitForChild("PetServices", 10)
    local petUtilities = petServices and petServices:WaitForChild("PetUtilities", 10)
    if petUtilities then
        PetUtilities = require(petUtilities)
    end
end)
pcall(function()
    State.FruitWeightCalculator = require(ReplicatedStorage:WaitForChild("Calculate_Weight", 20))
end)

pcall(function()
    local dataFolder = ReplicatedStorage:WaitForChild("Data", 20)
    local seedDataModule = dataFolder and dataFolder:WaitForChild("SeedData", 10)
    if seedDataModule then
        State.FruitSeedData = require(seedDataModule)
    end
end)

--//====================================================--
--// Utils
--//====================================================--

local function stamp()
    local t = os.date("*t")
    return string.format("%02d:%02d:%02d", t.hour, t.min, t.sec)
end

local function log(...)
    local parts = {}
    for i = 1, select("#", ...) do
        table.insert(parts, tostring(select(i, ...)))
    end
    local text = stamp() .. " | " .. table.concat(parts, " ")
    if CFG.Performance.ConsoleLogs then
        print("[NOMO V3]", table.concat(parts, " "))
    end
    table.insert(State.Logs, 1, text)
    State.PerfLogRevision = (State.PerfLogRevision or 0) + 1 -- V17.25
    while #State.Logs > 50 do table.remove(State.Logs) end
    State.ActivityLogDirty = true
    if State.RefreshActivityLog and not State.ActivityLogRefreshQueued then
        State.ActivityLogRefreshQueued = true
        task.delay(1, function()
            State.ActivityLogRefreshQueued = false
            if State.RefreshActivityLog and State.IsCurrent() then
                State.RefreshActivityLog()
            end
        end)
    end
end

State.Rejoin = function(reason)
    if State.RejoinRequested then return false end
    State.RejoinRequested = true
    State.RejoinRequestedAt = os.clock()
    State.RejoinRequestJobId = tostring(game.JobId or "")
    log("Rejoin requested", tostring(reason or "manual"), tostring(game.PlaceId) .. ":" .. tostring(game.JobId))
    task.spawn(function()
        task.wait(1)
        if State.IsCurrent and not State.IsCurrent() then
            State.RejoinRequested = false
            return
        end

        local requestAt = tonumber(State.RejoinRequestedAt) or os.clock()
        local requestJob = tostring(State.RejoinRequestJobId or game.JobId or "")
        local okSame, errSame = pcall(function()
            State.TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
        end)
        if not okSame then
            log("Same-server rejoin failed", tostring(errSame), "trying place")
            local okPlace, errPlace = pcall(function()
                State.TeleportService:Teleport(game.PlaceId, LocalPlayer)
            end)
            if not okPlace then
                State.RejoinRequested = false
                log("Rejoin failed; Market remains running", tostring(errPlace))
                return
            end
        end

        -- V17.12: pcall success only means Roblox accepted the request. If no
        -- teleport starts and this exact execution/job is still alive later,
        -- release the button instead of leaving RejoinRequested stuck forever.
        task.delay(20, function()
            if not State.IsCurrent or not State.IsCurrent() then return end
            if not State.RejoinRequested then return end
            if (tonumber(State.LastTeleportStartedAt) or 0) >= requestAt then return end
            if tostring(game.JobId or "") ~= requestJob then return end
            State.RejoinRequested = false
            log("Rejoin request timed out; Market remains running")
        end)
    end)
    return true
end

local function dlog(...)
    if CFG.Debug then log("[DEBUG]", ...) end
end

-- V17.13: every UI/manual booth mutation goes through the same owner lock as
-- AutoSeller/Smart Rebuild. Defined after log() so diagnostics stay in the UI log.
State.RunBoothMutation = function(owner, callback)
    if type(callback) ~= "function" then return false, "missing callback" end
    owner = tostring(owner or ("manual:" .. tostring(os.clock())))
    local locked, heldBy = State.BeginBoothMutation(owner)
    if not locked then
        log("Booth mutation deferred", tostring(owner), "busy", tostring(heldBy or "unknown"))
        return false, "booth mutation busy"
    end
    local results = table.pack(pcall(callback))
    State.EndBoothMutation(owner)
    local ok = table.remove(results, 1)
    if not ok then
        local err = results[1]
        log("Booth mutation error", tostring(owner), tostring(err))
        return false, err
    end
    return true, table.unpack(results, 1, results.n - 1)
end

local function trim(s)
    return tostring(s or ""):gsub("^%s+", ""):gsub("%s+$", "")
end

local function norm(s)
    s = tostring(s or ""):lower()
    s = s:gsub("%b[]", "")
    s = s:gsub("%b()", "")
    s = s:gsub("_", " ")
    s = s:gsub("%s+", " ")
    return trim(s)
end

local function toNumber(v)
    if type(v) == "number" then return v end
    if v == nil then return nil end
    local s = tostring(v):gsub(",", "."):gsub("[^%d%.%-]", "")
    return tonumber(s)
end

local function toInt(v)
    if type(v) == "number" then return math.floor(v) end
    if v == nil then return nil end
    local s = tostring(v):gsub("[^%d%-]", "")
    local n = tonumber(s)
    return n and math.floor(n) or nil
end

local function clampPrice(v)
    local n = toInt(v)
    if not n then return nil end
    if n < 1 then n = 1 end
    if n > 100000000 then n = 100000000 end
    return n
end

local function count(t)
    local n = 0
    if type(t) == "table" then for _ in pairs(t) do n += 1 end end
    return n
end

local function commaNumber(n)
    n = tonumber(n) or 0
    local s = tostring(math.floor(n))
    local left, num, right = string.match(s, "^([^%d]*%d)(%d*)(.-)$")
    if not left then return s end
    return left .. (num:reverse():gsub("(%d%d%d)", "%1,"):reverse()) .. right
end

local function fmtKg(n)
    n = tonumber(n)
    if not n then return "?" end
    return string.format("%.2f", n)
end

local function compactNumber(n)
    n = tonumber(n) or 0
    local abs = math.abs(n)
    if abs >= 1e12 then return string.format("%.2fT", n / 1e12):gsub("%.00", "") end
    if abs >= 1e9 then return string.format("%.2fB", n / 1e9):gsub("%.00", "") end
    if abs >= 1e6 then return string.format("%.2fM", n / 1e6):gsub("%.00", "") end
    if abs >= 1e3 then return string.format("%.1fK", n / 1e3):gsub("%.0", "") end
    return commaNumber(n)
end

local function getTokenBalance(force)
    local now = os.clock()
    if not force and State.TokenBalanceCache ~= nil and (now - (State.LastTokenBalanceAt or 0)) <= 1 then
        return State.TokenBalanceCache
    end

    local ok, data = pcall(function()
        return DataService:GetData()
    end)
    if ok and type(data) == "table" and data.TradeData and data.TradeData.Tokens ~= nil then
        State.TokenBalanceCache = tonumber(data.TradeData.Tokens) or 0
        State.LastTokenBalanceAt = now
        return State.TokenBalanceCache
    end
    return State.TokenBalanceCache or 0
end

local function registerCreateWait(reason)
    if not CFG.Seller.AdaptiveCreateWait then return end

    local now = os.clock()
    local minWait = tonumber(CFG.Seller.CreateWaitMin) or 5
    local maxWait = tonumber(CFG.Seller.CreateWaitMax) or 10
    local current = tonumber(State.AdaptiveCreateWait) or tonumber(CFG.Seller.CreateWaitBackoff) or 5

    current = math.clamp(current + 1, minWait, maxWait)
    State.AdaptiveCreateWait = current
    State.CreateBlockedUntil = math.max(State.CreateBlockedUntil or 0, now + current)
    State.NextCreateAllowedAt = math.max(State.NextCreateAllowedAt or 0, now + current)
    State.LastCreateWaitSignal = now
    State.CreateSuccessStreak = 0

    log("Listing server wait", tostring(reason or "signal"), "pause", string.format("%.2fs", current))
end

local function registerCreateSuccess()
    if not CFG.Seller.AdaptiveCreateWait then return end

    local now = os.clock()
    local current = math.clamp(
        tonumber(State.AdaptiveCreateWait) or tonumber(CFG.Seller.CreateWaitBackoff) or 5,
        tonumber(CFG.Seller.CreateWaitMin) or 5,
        tonumber(CFG.Seller.CreateWaitMax) or 10
    )

    State.NextCreateAllowedAt = math.max(State.NextCreateAllowedAt or 0, now + current)
    State.CreateSuccessStreak = (State.CreateSuccessStreak or 0) + 1
    if State.CreateSuccessStreak >= 3 then
        local minWait = tonumber(CFG.Seller.CreateWaitMin) or 5
        State.AdaptiveCreateWait = math.max(minWait, current - 0.25)
        State.CreateSuccessStreak = 0
    end
end

local function createWaitRemaining()
    local target = math.max(tonumber(State.CreateBlockedUntil) or 0, tonumber(State.NextCreateAllowedAt) or 0)
    local left = target - os.clock()
    if left > 0 then return left end
    return 0
end

if NotificationRemote and NotificationRemote.OnClientEvent then
    pcall(function()
        local createWaitNeedles = {
            "please wait before trying to create another listing",
            "wait before trying to create another listing",
            "create another listing",
            "membuat listing",
            "membuat daftar",
            "buat listing",
            "buat daftar",
            "tunggu sebelum",
            "harap tunggu",
            "coba lagi",
            "listing lain",
            "daftar lain",
        }
        State.Connect(NotificationRemote.OnClientEvent, function(message)
            if type(message) ~= "string" then return end
            local text = string.lower(message)
            for _, needle in ipairs(createWaitNeedles) do
                if text:find(needle, 1, true) then
                    registerCreateWait("game notification")
                    return
                end
            end
        end)
    end)
end


local function installWarnFilter()
    if not CFG.UI or not CFG.UI.FilterGameSpam then return false end
    if getgenv().__NOMO_MARKET_WARN_FILTER then return true end
    if type(hookfunction) ~= "function" then return false end

    local ok, oldWarn = pcall(function()
        local original
        original = hookfunction(warn, function(...)
            local msg = ""
            for i = 1, select("#", ...) do
                msg = msg .. tostring(select(i, ...)) .. " "
            end

            if msg:find("Missing quest container id", 1, true)
                or msg:find("BeeEvent", 1, true)
                or msg:find("Eligible for Water Can Ad Services", 1, true)
                or msg:find("Eligible for Daily Deals Ad Services", 1, true)
            then
                return
            end

            return original(...)
        end)
        return original
    end)

    getgenv().__NOMO_MARKET_WARN_FILTER = ok
    return ok
end


local function ensureFolder()
    if type(makefolder) == "function" and type(isfolder) == "function" then
        if not isfolder("Nomo") then makefolder("Nomo") end
    end
end

local function decodeJsonFile(path)
    if type(isfile) ~= "function" or type(readfile) ~= "function" or not isfile(path) then
        return nil, "missing"
    end
    local ok, raw = pcall(readfile, path)
    if not ok or type(raw) ~= "string" or raw == "" then
        return nil, "read_failed"
    end
    local ok2, data = pcall(function() return HttpService:JSONDecode(raw) end)
    if not ok2 or type(data) ~= "table" then
        return nil, "corrupt"
    end
    return data, "ok"
end

local function readJson(path, allowBackup)
    local data, status = decodeJsonFile(path)
    if data then
        return data, "primary"
    end

    if allowBackup ~= false then
        local backupPath = tostring(path) .. ".last_good"
        local backup = decodeJsonFile(backupPath)
        if backup then
            log("JSON recovered from last-good", tostring(path), "primary=" .. tostring(status))
            return backup, "last_good"
        end
    end

    if status == "missing" then
        return {Filters = {}}, "missing"
    end
    return {Filters = {}}, "corrupt"
end

local function saveJson(path, data, saveBackup)
    data = type(data) == "table" and data or {}
    if type(writefile) ~= "function" then
        log("writefile unsupported")
        return false
    end
    ensureFolder()
    local ok, encoded = pcall(function() return HttpService:JSONEncode(data) end)
    if not ok then
        log("JSON encode failed", tostring(encoded))
        return false
    end

    local writeOk, writeErr = pcall(writefile, path, encoded)
    if not writeOk then
        log("JSON write failed", tostring(path), tostring(writeErr))
        return false
    end

    -- Verify the exact bytes we wrote before promoting to last-good. On the
    -- global Arceus Workspace another clone can legitimately write the same
    -- shared file between our write and verification. Merely seeing valid JSON
    -- is not enough: that could be another clone's newer content. In that race
    -- we leave the winner in place and do NOT replace last-good with our bytes.
    local verifyOk, verifiedRaw = pcall(readfile, path)
    if not verifyOk or type(verifiedRaw) ~= "string" or verifiedRaw ~= encoded then
        log("JSON concurrent write detected; last-good not promoted", tostring(path))
        return false
    end
    local decodeOk, verified = pcall(function() return HttpService:JSONDecode(verifiedRaw) end)
    if not decodeOk or type(verified) ~= "table" then
        log("JSON write verify failed", tostring(path))
        return false
    end

    if saveBackup ~= false then
        local backupPath = tostring(path) .. ".last_good"
        local backupOk, backupErr = pcall(writefile, backupPath, encoded)
        if not backupOk then
            log("JSON last-good write failed", tostring(backupPath), tostring(backupErr))
        end
    end
    return true
end

local function cleanConfigPath(path)
    path = tostring(path or ""):gsub("\\", "/"):gsub("^%s+", ""):gsub("%s+$", "")
    path = path:gsub("/+$", "")
    if path == "" then path = "Nomo" end
    return path
end

local function joinConfigPath(folder, fileName)
    folder = cleanConfigPath(folder)
    return folder .. "/" .. tostring(fileName or "")
end

local function getConfigFolder()
    local path = cleanConfigPath(CFG.Seller.ListingFilterPath or "Nomo")
    local folder = path:match("^(.*)/[^/]+%.json$")
    if folder and folder ~= "" then
        return cleanConfigPath(folder)
    end
    if path:match("%.json$") then
        return "Nomo"
    end
    return path
end

local function getFilterPath()
    local path = cleanConfigPath(CFG.Seller.ListingFilterPath or "Nomo")
    if path:match("%.json$") then
        return path
    end
    return joinConfigPath(path, "listing_filters.json")
end

State.GetFruitFilterPath = function()
    return joinConfigPath(getConfigFolder(), "fruit_listing_filters.json")
end

State.GetSettingsPath = function()
    return joinConfigPath(getConfigFolder(), "settings.json")
end

State.GetRemoteConfigCachePath = function()
    return joinConfigPath(getConfigFolder(), "remote_config_cache.json")
end

State.GetRemoteConfigFetchLeasePath = function()
    return joinConfigPath(getConfigFolder(), "remote_config_fetch_lease.json")
end

State.GetFindSellerLandingPath = function()
    local uid = tostring((Players.LocalPlayer and Players.LocalPlayer.UserId) or "unknown")
    return joinConfigPath(getConfigFolder(), "find_seller_landing_" .. uid .. ".json")
end

State.MarkFindSellerLanding = function(itemType, itemName)
    pcall(function()
        saveJson(State.GetFindSellerLandingPath(), {
            At = os.time(),
            ItemType = tostring(itemType or ""),
            ItemName = tostring(itemName or ""),
            JobId = tostring(game.JobId or ""),
            Version = VERSION,
        }, false)
    end)
end

State.ClearFindSellerLanding = function()
    local path = State.GetFindSellerLandingPath()
    if type(delfile) == "function" then pcall(delfile, path) end
end

State.ConsumeFindSellerLanding = function()
    local path = State.GetFindSellerLandingPath()
    local data = readJson(path, false)
    if type(data) ~= "table" or type(data.At) ~= "number" then
        return nil
    end
    if os.time() - data.At > 180 then
        if type(delfile) == "function" then pcall(delfile, path) end
        return nil
    end
    if type(delfile) == "function" then pcall(delfile, path) end
    return data
end

-- ===== PERFORMANCE SCHEDULER (V17.25) =====
State.PerformanceProfiles = {
    Normal = {pill=1, clone=2, mini=10, dashboard=10, booth=1, count=10, shopIdle=5, sellerIdle=1, monitor=5},
    Balanced = {pill=3, clone=5, mini=10, dashboard=15, booth=10, count=30, shopIdle=30, sellerIdle=5, monitor=10},
    Ultra = {pill=5, clone=10, mini=15, dashboard=30, booth=15, count=45, shopIdle=45, sellerIdle=10, monitor=15},
}
State.PerfPolicy = function()
    return State.PerformanceProfiles[CFG.Performance.Profile] or State.PerformanceProfiles.Balanced
end
State.PerfSamples = {}
State.PerfRecord = function(name, started)
    local ms = math.max(0, (os.clock() - started) * 1000)
    local row = State.PerfSamples[name]
    if not row then row = {avg=ms, last=ms, peak=ms, calls=0}; State.PerfSamples[name] = row end
    row.avg = row.avg * 0.8 + ms * 0.2
    row.last = ms
    row.peak = math.max(row.peak, ms)
    row.calls = row.calls + 1
end
State.PerfSellerInterval = function()
    local base = tonumber(CFG.Seller.ScanInterval) or 1
    if State.PerfSellerIdle and CFG.Performance.Profile ~= "Normal" then
        return math.max(base, State.PerfPolicy().sellerIdle)
    end
    return base
end
State.PerfSetProfile = function(profile)
    if not State.PerformanceProfiles[profile] then return false end
    CFG.Performance.Profile = profile
    State.UiRefreshDirty = true
    State.ClonePanelDirty = true
    State.PerfSellerIdle = false
    State.PerfBoothAt = nil
    return true
end
-- ===== END V17.25 =====

State.LoadRuntimeSettings = function()
    local data, settingsReadSource = readJson(State.GetSettingsPath())
    local defaultsVersion = "v17_1_webhook_default_on"
    local settingsCorrupt = settingsReadSource == "corrupt"
    local applyLiveAutomationDefaults = (not settingsCorrupt) and (type(data.Meta) ~= "table" or data.Meta.DefaultsVersion ~= defaultsVersion)
    if settingsCorrupt then
        State.RuntimeSettingsCorrupt = true
        log("settings.json corrupt and no last-good available; keeping in-memory defaults without overwriting disk")
    else
        State.RuntimeSettingsCorrupt = false
    end
    if type(data.Booth) == "table" then
        if data.Booth.AutoClaim ~= nil then CFG.Booth.AutoClaim = data.Booth.AutoClaim == true end
        if data.Booth.SmartReclaim ~= nil then CFG.Booth.SmartReclaim = data.Booth.SmartReclaim == true end
        if data.Booth.SmartReclaimMinImprovement ~= nil then CFG.Booth.SmartReclaimMinImprovement = tonumber(data.Booth.SmartReclaimMinImprovement) or CFG.Booth.SmartReclaimMinImprovement end
    end
    if type(data.Seller) == "table" then
        if data.Seller.AutoList ~= nil then CFG.Seller.AutoList = data.Seller.AutoList == true end
        if data.Seller.PreviewOnly ~= nil then CFG.Seller.PreviewOnly = data.Seller.PreviewOnly == true end
        if type(data.Seller.ListingFilterPath) == "string" and data.Seller.ListingFilterPath ~= "" then
            CFG.Seller.ListingFilterPath = data.Seller.ListingFilterPath
        end
        if data.Seller.RemoteConfigEnabled ~= nil then CFG.Seller.RemoteConfigEnabled = data.Seller.RemoteConfigEnabled == true end
        -- Remote refresh cadence is intentionally locked locally at 6h.
        -- Do not let an old settings file or remote Seller config lower it.
        CFG.Seller.RemoteConfigRefreshSeconds = 21600
    end
    if type(data.Sniper) == "table" then
        if data.Sniper.Enabled ~= nil then CFG.Sniper.Enabled = data.Sniper.Enabled == true end
        if data.Sniper.DryRun ~= nil then CFG.Sniper.DryRun = data.Sniper.DryRun == true end
        if data.Sniper.RescanBeforeBuy ~= nil then CFG.Sniper.RescanBeforeBuy = data.Sniper.RescanBeforeBuy == true end
    end
    if type(data.Fruit) == "table" then
        if data.Fruit.Enabled ~= nil then CFG.Fruit.Enabled = data.Fruit.Enabled == true end
        if data.Fruit.AutoList ~= nil then CFG.Fruit.AutoList = data.Fruit.AutoList == true end
        CFG.Fruit.MaxListed = 0
    end
    if type(data.Webhook) == "table" then
        if data.Webhook.Enabled ~= nil then CFG.Webhook.Enabled = data.Webhook.Enabled == true end
        if type(data.Webhook.Url) == "string" then CFG.Webhook.Url = data.Webhook.Url end
        if type(data.Webhook.SnipeUrl) == "string" then CFG.Webhook.SnipeUrl = data.Webhook.SnipeUrl end
        if type(data.Webhook.SoldUrl) == "string" then CFG.Webhook.SoldUrl = data.Webhook.SoldUrl end
        if type(data.Webhook.IconUrl) == "string" then CFG.Webhook.IconUrl = data.Webhook.IconUrl end
        if type(data.Webhook.DeviceName) == "string" then CFG.Webhook.DeviceName = data.Webhook.DeviceName end
        CFG.Webhook.HourlySummary = data.Webhook.HourlySummary == true
        if data.Webhook.PetSold ~= nil then CFG.Webhook.PetSold = data.Webhook.PetSold == true end
        if data.Webhook.SuccessfulSnipe ~= nil then CFG.Webhook.SuccessfulSnipe = data.Webhook.SuccessfulSnipe == true end
    end
    if type(data.Performance) == "table" and getgenv().nomo_market_performance == nil then
        State.PerfSetProfile(data.Performance.Profile)
    end
    if type(data.UI) == "table" then
        if data.UI.AutoMinimized ~= nil then CFG.UI.AutoMinimized = data.UI.AutoMinimized == true end
        if data.UI.CompactBoothData ~= nil then CFG.UI.CompactBoothData = data.UI.CompactBoothData == true end
    end
    if tostring(CFG.Webhook.DeviceName or "") == "" then CFG.Webhook.DeviceName = tostring(getgenv().nomo_device_name or getgenv().NOMO_DEVICE_NAME or "") end
    if type(data.Server) == "table" then
        if data.Server.LowPlayerHop ~= nil then CFG.Server.LowPlayerHop = data.Server.LowPlayerHop == true end
        if data.Server.MinPlayers ~= nil then CFG.Server.MinPlayers = tonumber(data.Server.MinPlayers) or CFG.Server.MinPlayers end
        if data.Server.GraceSeconds ~= nil then CFG.Server.GraceSeconds = tonumber(data.Server.GraceSeconds) or CFG.Server.GraceSeconds end
        if data.Server.CooldownSeconds ~= nil then CFG.Server.CooldownSeconds = tonumber(data.Server.CooldownSeconds) or CFG.Server.CooldownSeconds end
    end
    if tostring(CFG.Webhook.SnipeUrl or "") == "" then CFG.Webhook.SnipeUrl = tostring(CFG.Webhook.Url or DEFAULT_SNIPE_WEBHOOK_URL) end
    if tostring(CFG.Webhook.SoldUrl or "") == "" then CFG.Webhook.SoldUrl = tostring(CFG.Webhook.Url or DEFAULT_SOLD_WEBHOOK_URL) end
    if tostring(CFG.Webhook.SnipeUrl or "") == "" then CFG.Webhook.SnipeUrl = DEFAULT_SNIPE_WEBHOOK_URL end
    if tostring(CFG.Webhook.SoldUrl or "") == "" then CFG.Webhook.SoldUrl = DEFAULT_SOLD_WEBHOOK_URL end
    if CFG.Seller.AutoList then
        CFG.Seller.PreviewOnly = false
    end
    if applyLiveAutomationDefaults then
        CFG.Booth.AutoClaim = true
        CFG.Booth.SmartReclaim = true
        CFG.Seller.AutoList = true
        CFG.Seller.PreviewOnly = false
        CFG.Sniper.Enabled = true
        CFG.Sniper.DryRun = false
        CFG.UI.AutoMinimized = true
        CFG.Fruit.Enabled = false
        CFG.Fruit.AutoList = false
        CFG.Webhook.Enabled = true
        CFG.Webhook.PetSold = true
        CFG.Webhook.SuccessfulSnipe = true
        State.PendingRuntimeDefaultsSave = true
    end
    return data
end

State.SaveRuntimeSettings = function()
    local data = {
        Meta = {
            DefaultsVersion = "v17_1_webhook_default_on",
        },
        Booth = {
            AutoClaim = CFG.Booth.AutoClaim == true,
            SmartReclaim = CFG.Booth.SmartReclaim == true,
            SmartReclaimMinImprovement = tonumber(CFG.Booth.SmartReclaimMinImprovement) or 2,
        },
        Seller = {
            AutoList = CFG.Seller.AutoList == true,
            PreviewOnly = CFG.Seller.PreviewOnly == true,
            ListingFilterPath = CFG.Seller.ListingFilterPath or "Nomo",
            RemoteConfigEnabled = CFG.Seller.RemoteConfigEnabled == true,
            RemoteConfigRefreshSeconds = 21600,
        },
        Sniper = {
            Enabled = CFG.Sniper.Enabled == true,
            DryRun = CFG.Sniper.DryRun == true,
            RescanBeforeBuy = CFG.Sniper.RescanBeforeBuy == true,
        },
        Fruit = {
            Enabled = CFG.Fruit.Enabled == true,
            AutoList = CFG.Fruit.AutoList == true,
        },
        Webhook = {
            Enabled = CFG.Webhook.Enabled == true,
            Url = tostring(CFG.Webhook.Url or ""),
            SnipeUrl = tostring(CFG.Webhook.SnipeUrl or ""),
            SoldUrl = tostring(CFG.Webhook.SoldUrl or ""),
            IconUrl = tostring(CFG.Webhook.IconUrl or ""),
            DeviceName = tostring(CFG.Webhook.DeviceName or ""),
            HourlySummary = CFG.Webhook.HourlySummary == true,
            PetSold = CFG.Webhook.PetSold == true,
            SuccessfulSnipe = CFG.Webhook.SuccessfulSnipe == true,
        },
        Performance = {Profile = CFG.Performance.Profile}, -- V17.25
        UI = {
            AutoMinimized = CFG.UI.AutoMinimized == true,
            CompactBoothData = CFG.UI.CompactBoothData ~= false,
        },
        Server = {
            LowPlayerHop = CFG.Server.LowPlayerHop == true,
            MinPlayers = tonumber(CFG.Server.MinPlayers) or 10,
            GraceSeconds = tonumber(CFG.Server.GraceSeconds) or 180,
            CooldownSeconds = tonumber(CFG.Server.CooldownSeconds) or 600,
        },
    }
    return saveJson(State.GetSettingsPath(), data)
end

State.LoadRuntimeSettings()
if State.PendingRuntimeDefaultsSave then
    State.PendingRuntimeDefaultsSave = false
    State.SaveRuntimeSettings()
end

--//====================================================--
--// Pet database
--//====================================================--

local function loadGamePetList()
    local names, seen = {}, {}
    local ok, petList = pcall(function()
        local data = ReplicatedStorage:WaitForChild("Data", 20)
        local registry = data and data:WaitForChild("PetRegistry", 10)
        local petListModule = registry and registry:WaitForChild("PetList", 10)
        if not petListModule then return nil end
        return require(petListModule)
    end)

    if ok and type(petList) == "table" then
        for name in pairs(petList) do
            if type(name) == "string" and name ~= "" and not seen[name] then
                seen[name] = true
                table.insert(names, name)
            end
        end
    end

    table.sort(names, function(a,b) return a:lower() < b:lower() end)
    State.PetList = names
    return names
end

local function getPetList()
    if #State.PetList == 0 and not State.PetListLoading then
        State.PetListLoading = true
        task.spawn(function()
            local ok, result = pcall(loadGamePetList)
            if not ok then
                log("PetList background load failed", tostring(result))
            end
            State.PetListLoading = false
            if State.PetNameInput and State.PetNameInput.SetOptions and type(State.PetList) == "table" then
                pcall(function() State.PetNameInput:SetOptions(State.PetList) end)
            end
            if State.SniperPetInput and State.SniperPetInput.SetOptions and type(State.PetList) == "table" then
                pcall(function() State.SniperPetInput:SetOptions(State.PetList) end)
            end
        end)
    end
    return State.PetList
end

local function resolveExactPetName(name)
    local target = norm(name)
    if target == "" then return nil end

    local pets = getPetList()
    if type(pets) ~= "table" or #pets == 0 then
        return tostring(name or "")
    end

    for _, petName in ipairs(pets) do
        if norm(petName) == target then
            return tostring(petName)
        end
    end

    return nil
end

local function isExactPetName(name)
    return resolveExactPetName(name) ~= nil
end

local function loadGameMutationList()
    local names, seen = {}, {}

    local function add(name)
        name = tostring(name or ""):gsub("^%s+", ""):gsub("%s+$", "")
        if name == "" or name == "nil" or name == "Unknown" then return end
        if not seen[name] then
            seen[name] = true
            table.insert(names, name)
        end
    end

    -- Fixed control modes first.
    add("Any")
    add("Normal")
    add("Mutated Only")

    local ok, registry = pcall(function()
        local data = ReplicatedStorage:WaitForChild("Data", 20)
        local petRegistry = data and data:WaitForChild("PetRegistry", 10)
        local mutationRegistry = petRegistry and petRegistry:WaitForChild("PetMutationRegistry", 10)
        if not mutationRegistry then return nil end
        return require(mutationRegistry)
    end)

    if ok and type(registry) == "table" then
        local mutationTable = registry.PetMutationRegistry or registry.MutationRegistry or registry
        if type(mutationTable) == "table" then
            for mutName, mutData in pairs(mutationTable) do
                if type(mutName) == "string" and type(mutData) == "table" then
                    add(mutName)
                end
            end
        end
    else
        log("PetMutationRegistry load failed", tostring(registry))
        -- fallback only if API path fails
        for _, n in ipairs({"Rainbow", "Golden", "Gold", "Shiny"}) do add(n) end
    end

    table.sort(names, function(a, b)
        local rank = {
            Any = 1,
            Normal = 2,
            ["Mutated Only"] = 3,
        }
        local ra, rb = rank[a] or 99, rank[b] or 99
        if ra ~= rb then return ra < rb end
        return a:lower() < b:lower()
    end)

    State.MutationList = names
    log("PetMutationRegistry loaded", tostring(#names) .. " mutations")
    return names
end

local function getMutationList()
    if type(State.MutationList) ~= "table" or #State.MutationList == 0 then
        if not State.MutationListLoading then
            State.MutationListLoading = true
            task.spawn(function()
                local ok, result = pcall(loadGameMutationList)
                if not ok then
                    log("MutationList background load failed", tostring(result))
                    State.MutationList = {"Any", "Normal", "Mutated Only"}
                end
                State.MutationListLoading = false
                if State.MutationInput and State.MutationInput.SetOptions and type(State.MutationList) == "table" then
                    pcall(function() State.MutationInput:SetOptions(State.MutationList) end)
                end
            end)
        end
        return {"Any", "Normal", "Mutated Only"}
    end
    return State.MutationList
end

--//====================================================--
--// Booth exact data core
--//====================================================--

local function fetchBoothData(force)
    local now = os.clock()
    local cacheSeconds = tonumber(CFG.Booth.DataCacheSeconds) or 0
    if not force and State.BoothDataCache and (now - (State.LastBoothDataAt or 0)) <= cacheSeconds then
        return State.BoothDataCache
    end

    local perfStarted = os.clock()
    local ok, data = pcall(function()
        return BoothReceiver:GetDataAsync()
    end)
    State.PerfRecord("Booth fetch", perfStarted)

    if not ok or type(data) ~= "table" then
        log("Booth GetDataAsync failed", tostring(data))
        return State.BoothDataCache
    end

    if type(data.Booths) ~= "table" or type(data.Players) ~= "table" then
        log("Bad booth data shape", type(data.Booths), type(data.Players))
        return State.BoothDataCache
    end

    State.BoothDataCache = data
    State.LastBoothDataAt = now
    getgenv().NOMO_BOOTH_DATA = data
    return data
end

local function expireMap(map)
    local now = os.clock()
    for key, untilTime in pairs(map or {}) do
        if tonumber(untilTime) and now >= untilTime then
            map[key] = nil
        end
    end
end

State.InvalidateListingCache = function()
    State.PerfSellerIdle = false -- V17.25: resume normal scan timing after listing changes.
    State.PerfBoothAt = nil
    State.ListingsCache = nil
    State.LastListingsCacheAt = 0
    State.MyListingsCache = nil
    State.LastMyListings = nil
    State.LastMyListingsCacheAt = 0
    State.InventoryCache = nil
    State.LastInventoryCacheAt = 0
    State.ClonePanelDirty = true
    State.CloneInventoryDirty = true
    State.LastClonePanelAt = 0
    -- refreshPills consumes both dirty flags once per tick, even during bursts.
end

local function markPendingList(uuid)
    uuid = tostring(uuid or "")
    if uuid == "" then return end
    State.PendingListUUIDs[uuid] = os.clock() + (tonumber(CFG.Seller.PendingListCooldown) or 12)
end

local function clearPendingList(uuid)
    State.PendingListUUIDs[tostring(uuid or "")] = nil
end

local function markPendingRemove(listingUUID)
    listingUUID = tostring(listingUUID or "")
    if listingUUID == "" then return end
    State.PendingRemoveUUIDs[listingUUID] = os.clock() + math.max(3, (tonumber(CFG.Listings.VerifyRemoveDelay) or 0.45) * (tonumber(CFG.Listings.VerifyRemoveAttempts) or 4) + 2)
    State.InvalidateListingCache()
end

local function getPlayerId()
    local ok, id = pcall(function()
        return TradeBoothsData.getPlayerId(LocalPlayer)
    end)
    if ok and id ~= nil then return id end
    return LocalPlayer.UserId
end

local function getPlayerById(id)
    local ok, p = pcall(function()
        return TradeBoothsData.getPlayerById(id)
    end)
    if ok then return p end
    return nil
end

local function boothOwnerStatus(owner)
    if owner == nil or owner == false then
        return "FREE"
    end

    local ownerText = trim(tostring(owner))
    local ownerNorm = ownerText:lower()
    if ownerText == "" or ownerNorm == "nil" or ownerNorm == "none" or ownerNorm == "false" or ownerNorm == "0"
        or ownerNorm == "free" or ownerNorm == "empty" or ownerNorm == "kosong" or ownerNorm == "tidak ada"
    then
        return "FREE"
    end

    local myId = tostring(getPlayerId())
    if ownerText == myId or ownerText == tostring(LocalPlayer.UserId) or ownerText == tostring(LocalPlayer.Name) then
        return "MINE"
    end

    return "TAKEN"
end

local function getBoothsFolder()
    local tw = workspace:FindFirstChild("TradeWorld")
    return tw and tw:FindFirstChild("Booths") or nil
end

local function getModelPos(model)
    if not model then return nil end

    local descendants = model:GetDescendants()

    for _, d in ipairs(descendants) do
        if d:IsA("ProximityPrompt") and d.Parent and d.Parent:IsA("BasePart") then
            return d.Parent.Position
        end
    end

    local priority = {
        "claim", "prompt", "interact", "stand", "base", "platform", "counter", "table", "booth"
    }
    for _, key in ipairs(priority) do
        for _, d in ipairs(descendants) do
            if d:IsA("BasePart") and tostring(d.Name):lower():find(key, 1, true) then
                return d.Position
            end
        end
    end

    local okPrimary, primary = pcall(function() return model.PrimaryPart end)
    if okPrimary and primary and primary:IsA("BasePart") then
        return primary.Position
    end

    local minPos, maxPos
    local partCount = 0
    for _, d in ipairs(descendants) do
        if d:IsA("BasePart") then
            partCount += 1
            if partCount > 80 then
                break
            end
            local p = d.Position
            if not minPos then
                minPos = p
                maxPos = p
            else
                minPos = Vector3.new(math.min(minPos.X, p.X), math.min(minPos.Y, p.Y), math.min(minPos.Z, p.Z))
                maxPos = Vector3.new(math.max(maxPos.X, p.X), math.max(maxPos.Y, p.Y), math.max(maxPos.Z, p.Z))
            end
        end
    end
    if minPos and maxPos then
        return (minPos + maxPos) / 2
    end
    return nil
end

local function getPos(inst)
    if not inst then return nil end
    if inst:IsA("Model") then
        local modelPos = getModelPos(inst)
        if modelPos then return modelPos end
        local ok, cf = pcall(function() return inst:GetPivot() end)
        if ok and cf then return cf.Position end
    elseif inst:IsA("BasePart") then
        return inst.Position
    end
    return nil
end

local function center(items)
    if #items == 0 then return nil end
    local s = Vector3.new()
    for _, item in ipairs(items) do s += item.Pos end
    return s / #items
end

local function getBoothSnapshot(force)
    local data = fetchBoothData(force)
    if not data then return {} end

    local folder = getBoothsFolder()
    if not folder then return {} end

    local items = {}

    for boothId, bd in pairs(data.Booths) do
        local id = tostring(boothId)
        local inst = folder:FindFirstChild(id)
        State.BoothPosCache = State.BoothPosCache or {}
        local pos = State.BoothPosCache[id]
        if not pos and inst then
            pos = getPos(inst)
            if pos then
                State.BoothPosCache[id] = pos
            end
        end
        if pos then
            local owner = bd.Owner
            local status = boothOwnerStatus(owner)
            if State.AssumedBoothId == id and os.clock() < (tonumber(State.AssumedBoothUntil) or 0) then
                status = "MINE"
                owner = getPlayerId()
            end
            table.insert(items, {
                Id = id,
                Instance = inst,
                Pos = pos,
                Data = bd,
                Owner = owner,
                OwnerText = owner == nil and "-" or tostring(owner),
                Status = status,
                Skin = bd.Skin or "-",
            })
        end
    end

    local c = center(items)
    for _, item in ipairs(items) do
        item.MiddleDistance = c and (Vector3.new(item.Pos.X,0,item.Pos.Z) - Vector3.new(c.X,0,c.Z)).Magnitude or 999999
    end

    table.sort(items, function(a,b)
        return (a.MiddleDistance or 999999) < (b.MiddleDistance or 999999)
    end)

    local innerCount = math.max(1, math.ceil(#items * 0.55))
    for index, item in ipairs(items) do
        item.BoothRank = index
        item.BoothRing = index <= innerCount and 1 or 2
    end

    return items
end

local function findBestBooth(force, maxDistOverride)
    local now = os.clock()
    if not force and type(State.BestBoothCache) == "table" and (now - (State.LastBestBoothCacheAt or 0)) <= (tonumber(CFG.Performance.BoothChoiceCacheSeconds) or 1) then
        return State.BestBoothCache.Target, State.BestBoothCache.Status
    end

    local maxDist = tonumber(maxDistOverride) or tonumber(CFG.Booth.MaxMiddleDistance) or 200
    local mine, free

    for _, item in ipairs(getBoothSnapshot(force)) do
        if item.Status == "MINE" then
            mine = item
            break
        elseif item.Status == "FREE" and not free and (item.MiddleDistance or 999999) <= maxDist then
            free = item
        end
    end

    local target = mine or free
    local status = mine and "MINE" or (free and "FREE" or "NONE")
    if not force then
        State.BestBoothCache = {Target = target, Status = status}
        State.LastBestBoothCacheAt = now
    end
    return target, status
end

State.MarkOwnBooth = function(target, assumeSeconds)
    if target then
        State.LastBooth = target
        State.LastBooth.Status = "MINE"
        getgenv().NOMO_BOOTH_LAST_CLAIMED = target
        if target.Id then State.AssumedBoothId = tostring(target.Id) end
    end
    local now = os.clock()
    State.AssumedBoothUntil = now + (tonumber(assumeSeconds) or 60)
    State.AutoClaimOwnedSleepUntil = now + 300
    State.BestBoothCache = {Target = target, Status = "MINE"}
    State.LastBestBoothCacheAt = now
end

local function getOwnedBoothSkins()
    local out = {}
    local seen = {}

    local ok, folder = pcall(function()
        return LocalPlayer
            :WaitForChild("PlayerGui", 5)
            :WaitForChild("ReplicatedAssets", 5)
            :WaitForChild("TradeBoothSkins", 5)
    end)

    if ok and folder then
        for _, child in ipairs(folder:GetChildren()) do
            if child and child.Name and child.Name ~= "" and not seen[child.Name] then
                seen[child.Name] = true
                table.insert(out, child.Name)
            end
        end
    end

    table.sort(out)
    return out
end

local function resolveBoothSkin()
    local wanted = tostring(CFG.Booth.BoothSkin or "Auto")
    local skins = getOwnedBoothSkins()

    if #skins > 0 then
        -- If user explicitly set a real owned skin, use it.
        if wanted ~= "" and wanted ~= "Auto" and wanted ~= "Default" then
            for _, name in ipairs(skins) do
                if name == wanted then
                    return name
                end
            end
        end

        -- Prefer Fairy when available, matching user's observed owned skin path.
        for _, name in ipairs(skins) do
            if name == "Fairy" then
                return "Fairy"
            end
        end

        -- Otherwise use first owned skin instead of Default.
        return skins[1]
    end

    return wanted ~= "" and wanted or "Default"
end

local function equipSkin()
    local skin = resolveBoothSkin()
    local ok, err = pcall(function()
        SkinEquip:FireServer(skin)
    end)
    if ok then log("Equipped skin", skin) else log("Equip skin failed", tostring(err)) end
    return ok
end

local function clearOwnBoothCache()
    State.LastBooth = nil
    State.AssumedBoothId = nil
    State.AssumedBoothUntil = 0
    State.BestBoothCache = nil
    State.LastBestBoothCacheAt = 0
    State.AutoClaimOwnedSleepUntil = 0
end

local function listBoothRemoteNames()
    local names = {}
    pcall(function()
        for _, child in ipairs(BoothRemotes:GetChildren()) do
            if child:IsA("RemoteEvent") or child:IsA("RemoteFunction") then
                table.insert(names, child.Name)
            end
        end
    end)
    table.sort(names)
    return table.concat(names, ",")
end

local function resolveRemoveBoothRemote()
    if RemoveBooth then
        return RemoveBooth
    end

    for _, name in ipairs({"RemoveBooth", "UnclaimBooth", "LeaveBooth", "ClearBooth", "ResetBooth"}) do
        local remote = nil
        pcall(function()
            remote = BoothRemotes:FindFirstChild(name)
        end)
        if remote and (remote:IsA("RemoteEvent") or remote:IsA("RemoteFunction")) then
            RemoveBooth = remote
            log("Remove booth remote", name)
            return remote
        end
    end

    if os.clock() - (tonumber(State.LastRemoveRemoteLogAt) or 0) > 30 then
        State.LastRemoveRemoteLogAt = os.clock()
        log("RemoveBooth remote missing", listBoothRemoteNames())
    end
    return nil
end

local function removeOwnedBooth(reason)
    local remote = resolveRemoveBoothRemote()
    if not remote then
        return false
    end

    local ok, err = pcall(function()
        if remote:IsA("RemoteFunction") then
            remote:InvokeServer()
        else
            remote:FireServer()
        end
    end)

    if not ok then
        log("RemoveBooth failed", tostring(err))
        return false
    end

    clearOwnBoothCache()
    log("Removed current booth", tostring(reason or ""))
    task.wait(0.65)
    return true
end

local function describeBoothForLog(item)
    if not item then
        return "none"
    end
    local id = tostring(item.Id or "?")
    if #id > 8 then
        id = id:sub(1, 8)
    end
    return id .. " " .. tostring(item.Status or "?") .. " r" .. tostring(item.BoothRing or "?") .. " #" .. tostring(item.BoothRank or "?") .. " d" .. tostring(math.floor(tonumber(item.MiddleDistance) or 0))
end

local function claimBestFreeBooth()
    local maxDist = tonumber(CFG.Booth.MaxMiddleDistance) or 75
    local candidates = {}
    local seen = {}
    State.FailedClaimBooths = State.FailedClaimBooths or {}
    local now = os.clock()
    local failCooldown = 180
    local snapshot = getBoothSnapshot(true)

    local function addCandidates(limit, label)
        for _, item in ipairs(snapshot) do
            if (item.Status == "MINE" or item.Status == "FREE") and not seen[item.Id] then
                local failedUntil = tonumber(State.FailedClaimBooths[item.Id]) or 0
                if failedUntil <= now and (item.MiddleDistance or 999999) <= limit then
                    seen[item.Id] = true
                    item.ClaimRangeLabel = label
                    table.insert(candidates, item)
                end
            end
        end
    end

    addCandidates(maxDist, "normal")
    if #candidates == 0 then
        addCandidates(999999, "fallback")
    end

    if #candidates == 0 then
        log("No FREE/MINE booth in distance", tostring(CFG.Booth.MaxMiddleDistance))
        return false
    end

    local ownedCandidate
    local bestFree
    for _, target in ipairs(candidates) do
        if target.Status == "MINE" then
            ownedCandidate = ownedCandidate or target
        elseif target.Status == "FREE" then
            if not bestFree or (target.MiddleDistance or 999999) < (bestFree.MiddleDistance or 999999) then
                bestFree = target
            end
        end
    end
    if bestFree and not ownedCandidate then
        for _, target in ipairs(snapshot) do
            if target.Status == "MINE" then
                ownedCandidate = target
                break
            end
        end
    end

    if os.clock() - (tonumber(State.LastReclaimTraceAt) or 0) > 30 then
        State.LastReclaimTraceAt = os.clock()
        log(
            "Reclaim trace",
            "owned", describeBoothForLog(ownedCandidate),
            "free", describeBoothForLog(bestFree),
            "max", tostring(maxDist)
        )
    end

    if ownedCandidate and bestFree then
        local ownedDist = tonumber(ownedCandidate.MiddleDistance) or 999999
        local freeDist = tonumber(bestFree.MiddleDistance) or 999999
        local ownedRank = tonumber(ownedCandidate.BoothRank) or 999999
        local freeRank = tonumber(bestFree.BoothRank) or 999999
        local ownedTooFar = ownedDist > maxDist
        local minImprove = math.max(tonumber(CFG.Booth.SmartReclaimMinImprovement) or 2, 1)
        local clearDistanceUpgrade = freeDist + minImprove < ownedDist
        local clearRankUpgrade = freeRank < ownedRank and freeDist < ownedDist
        local shouldReclaim = CFG.Booth.SmartReclaim == true and ownedTooFar and (clearDistanceUpgrade or clearRankUpgrade)
        local reclaimCooldownUntil = tonumber(State.NextSmartReclaimAt) or 0
        local reclaimCoolingDown = shouldReclaim and os.clock() < reclaimCooldownUntil
        if shouldReclaim and not reclaimCoolingDown then
            log("Better booth", tostring(bestFree.Id), "free", "#" .. tostring(freeRank), "d" .. tostring(math.floor(freeDist)), "owned", "#" .. tostring(ownedRank), "d" .. tostring(math.floor(ownedDist)), "max", tostring(maxDist), tostring(bestFree.ClaimRangeLabel or ""))
        elseif reclaimCoolingDown then
            if os.clock() - (tonumber(State.LastReclaimSkipLogAt) or 0) > 45 then
                State.LastReclaimSkipLogAt = os.clock()
                log("Reclaim cooldown", tostring(math.ceil(reclaimCooldownUntil - os.clock())) .. "s", "owned d" .. tostring(math.floor(ownedDist)), "free d" .. tostring(math.floor(freeDist)))
            end
        elseif os.clock() - (tonumber(State.LastReclaimSkipLogAt) or 0) > 45 then
            State.LastReclaimSkipLogAt = os.clock()
            log("Keep booth", tostring(ownedCandidate.Id), "owned", "#" .. tostring(ownedRank), "d" .. tostring(math.floor(ownedDist)), "best free", "#" .. tostring(freeRank), "d" .. tostring(math.floor(freeDist)), "max", tostring(maxDist))
        end
        if shouldReclaim and reclaimCoolingDown then
            State.MarkOwnBooth(ownedCandidate, 60)
            return true
        end
        if shouldReclaim and removeOwnedBooth("better middle booth available") then
            State.NextSmartReclaimAt = os.clock() + 60
            candidates = {}
            seen = {}
            now = os.clock()
            snapshot = getBoothSnapshot(true)
            addCandidates(maxDist, "normal")
            if #candidates == 0 then
                addCandidates(999999, "fallback")
            end
        elseif shouldReclaim then
            State.NextSmartReclaimAt = os.clock() + 60
            State.MarkOwnBooth(ownedCandidate, 60)
            State.AutoClaimOwnedSleepUntil = os.clock() + failCooldown
            return true
        end
    end

    for _, target in ipairs(candidates) do
        if target.Status == "MINE" then
            if os.clock() - (tonumber(State.LastOwnBoothLogAt) or 0) > 45 then
                State.LastOwnBoothLogAt = os.clock()
                log("Already own booth", target.Id, "dist", math.floor(target.MiddleDistance or 0))
            end
            State.MarkOwnBooth(target, 60)
            return true
        end
    end

    local delay = math.max(tonumber(CFG.Booth.ClaimVerifyDelay) or 0.35, 0.55)

    local function verifyTarget(target, label)
        task.wait(delay)
        for _, item in ipairs(getBoothSnapshot(true)) do
            if item.Id == target.Id then
                if item.Status == "MINE" then
                    State.MarkOwnBooth(item, 60)
                    return true
                end
                if os.clock() - (tonumber(State.LastPostClaimFailLogAt) or 0) > 20 then
                    State.LastPostClaimFailLogAt = os.clock()
                    log("Post claim not mine", item.Id, item.Status, "owner", item.OwnerText, tostring(label))
                end
                return false
            end
        end
        return false
    end

    local function sendClaim(target, arg, label)
        log("Claiming FREE booth", target.Id, "dist", math.floor(target.MiddleDistance or 0), tostring(target.ClaimRangeLabel or ""), tostring(label))
        local ok, err = pcall(function()
            ClaimBooth:FireServer(arg)
        end)
        if not ok then
            log("ClaimBooth failed", tostring(label), tostring(err))
            return false
        end
        if verifyTarget(target, label) then
            return true
        end
        if State.AssumedBoothId == tostring(target.Id) then
            State.AssumedBoothId = nil
            State.AssumedBoothUntil = 0
        end
        State.BestBoothCache = nil
        State.LastBestBoothCacheAt = 0
        return false
    end

    local limit = math.min(#candidates, 8)
    for i = 1, limit do
        local target = candidates[i]
        if target.Status == "FREE" then
            local claimed = false
            if sendClaim(target, target.Instance, "instance") then
                claimed = true
            elseif sendClaim(target, target.Id, "id") then
                claimed = true
            end
            if claimed then
                State.FailedClaimBooths[target.Id] = nil
                equipSkin()
                return true
            end
            State.FailedClaimBooths[target.Id] = os.clock() + failCooldown
            State.AutoClaimOwnedSleepUntil = os.clock() + failCooldown
            log("Claim candidate failed", target.Id, "skip " .. tostring(failCooldown) .. "s")
            task.wait(0.25)
        end
    end

    log("Claim not verified", tostring(limit) .. "/" .. tostring(#candidates), "candidate(s)")
    State.AutoClaimOwnedSleepUntil = os.clock() + failCooldown
    return false
end
local function hasOwnBooth(force)
    local target, status = findBestBooth(force)
    if status == "MINE" and target then
        State.MarkOwnBooth(target, 60)
        return true, target
    end
    return false, target
end

local function ensureBoothForListing()
    if not CFG.Seller.RequireBoothBeforeList then
        return true
    end

    -- V17.5: do not force a full booth snapshot every seller tick.
    -- A recently verified MINE booth is already guarded by AssumedBoothUntil.
    local now = os.clock()
    if State.LastBooth and State.LastBooth.Status == "MINE"
        and now < (tonumber(State.AssumedBoothUntil) or 0)
    then
        return true
    end

    local owned = hasOwnBooth(false)
    if owned then
        return true
    end

    -- Only the recovery/claim path needs a forced fresh booth snapshot.
    return claimBestFreeBooth()
end

--//====================================================--
--// Listings data core
--//====================================================--

local function getAllListings(force, includePendingRemoves)
    expireMap(State.PendingRemoveUUIDs)
    expireMap(State.PendingListUUIDs)

    local now = os.clock()
    local cached = State.ListingsCache
    if not force and type(cached) == "table" and (now - (State.LastListingsCacheAt or 0)) <= (tonumber(CFG.Performance.ListingCacheSeconds) or 0.75) then
        if includePendingRemoves then
            State.LastListings = cached
            return cached
        end

        local filtered = {}
        for _, l in ipairs(cached) do
            if not State.PendingRemoveUUIDs[tostring(l.ListingUUID or "")] then
                table.insert(filtered, l)
            end
        end
        State.LastListings = filtered
        return filtered
    end

    local data = fetchBoothData(force)
    local out = {}
    if not data then return out end

    for boothId, boothData in pairs(data.Booths) do
        local ownerId = boothData.Owner
        local pd = ownerId and data.Players[ownerId]
        if type(pd) == "table" and type(pd.Listings) == "table" and type(pd.Items) == "table" then
            -- V17.5: resolve the owner once per booth/player, not once per listing.
            local ownerPlayer = getPlayerById(ownerId)
            for listingUUID, listing in pairs(pd.Listings) do
                listingUUID = tostring(listingUUID)

                local item = pd.Items[listing.ItemId]
                if item then
                    table.insert(out, {
                        BoothId = tostring(boothId),
                        OwnerId = ownerId,
                        OwnerPlayer = ownerPlayer,
                        OwnerName = ownerPlayer and ownerPlayer.Name or tostring(ownerId),
                        ListingUUID = listingUUID,
                        ItemId = listing.ItemId,
                        ItemType = listing.ItemType,
                        Price = listing.Price,
                        Item = item,
                        PetType = item.PetType or item.Name or item.ItemName or item.SkinID or "Unknown",
                    })
                end
            end
        end
    end

    table.sort(out, function(a,b)
        return (tonumber(a.Price) or 999999999) < (tonumber(b.Price) or 999999999)
    end)

    State.ListingsCache = out
    State.LastListingsCacheAt = now

    if not includePendingRemoves then
        local filtered = {}
        for _, l in ipairs(out) do
            if not State.PendingRemoveUUIDs[tostring(l.ListingUUID or "")] then
                table.insert(filtered, l)
            end
        end
        State.LastListings = filtered
        return filtered
    end

    State.LastListings = out
    return out
end

local function getMyListings(force, includePendingRemoves)
    local now = os.clock()
    if not force and not includePendingRemoves and type(State.MyListingsCache) == "table" and (now - (State.LastMyListingsCacheAt or 0)) <= (tonumber(CFG.Performance.ListingCacheSeconds) or 0.75) then
        State.LastMyListings = State.MyListingsCache
        return State.MyListingsCache
    end

    local myId = tostring(getPlayerId())
    local out = {}
    for _, l in ipairs(getAllListings(force, includePendingRemoves)) do
        if tostring(l.OwnerId) == myId then
            table.insert(out, l)
        end
    end
    if not force and not includePendingRemoves then
        State.MyListingsCache = out
        State.LastMyListingsCacheAt = now
    end
    State.LastMyListings = out
    return out
end

local function findMyListingByItem(itemId, force, includePendingRemoves)
    local targetId = tostring(itemId or "")
    if targetId == "" then return nil end

    for _, l in ipairs(getMyListings(force, includePendingRemoves)) do
        local listedItemId = tostring(l.ItemId or l.ItemID or l.itemId or "")
        if listedItemId == targetId then
            return l
        end
    end

    return nil
end

local function listingStillExists(listingUUID)
    listingUUID = tostring(listingUUID or "")
    if listingUUID == "" then return false end
    for _, l in ipairs(getMyListings(true, true)) do
        if tostring(l.ListingUUID) == listingUUID then
            return true
        end
    end
    return false
end

local function countMyListingsByPet()
    local counts = {}
    for _, l in ipairs(getMyListings()) do
        local key = norm(l.PetType)
        counts[key] = (counts[key] or 0) + 1
    end
    return counts
end

local function canListSession()
    local boothCap = tonumber(CFG.Seller.BoothCap) or 50
    local current = #getMyListings()
    if boothCap > 0 and current >= boothCap then
        return false, "booth full"
    end
    return true
end

local function removeListingUUID(id)
    id = trim(id)
    if id == "" then log("Remove skipped: empty id") return false end

    markPendingRemove(id)
    State.ManualRemoveUUIDs[id] = os.clock() + 45
    local ok, result = pcall(function()
        return RemoveListing:InvokeServer(id)
    end)
    if ok and result ~= false then
        State.InvalidateListingCache()
        local attempts = math.max(1, toInt(CFG.Listings.VerifyRemoveAttempts) or 4)
        local delay = tonumber(CFG.Listings.VerifyRemoveDelay) or 0.45

        for attempt = 1, attempts do
            task.wait(delay)
            if not listingStillExists(id) then
                State.PendingRemoveUUIDs[id] = nil
                State.InvalidateListingCache()
                log("RemoveListing verified", id, "try", tostring(attempt))
                return true
            end
        end

        log("RemoveListing sent, still waiting in data", id, "result", tostring(result))
        return true
    else
        State.PendingRemoveUUIDs[id] = nil
        log("RemoveListing failed", id, tostring(result))
        return false
    end
end

local function removeMyListingIndex(index)
    index = toInt(index)
    local list = getMyListings()
    local l = index and list[index]
    if not l then
        log("No my listing at index", tostring(index))
        return false
    end
    return removeListingUUID(l.ListingUUID)
end

local function removeAllMyListings(maxCount)
    maxCount = toInt(maxCount) or CFG.Listings.RemoveAllMax or 50
    local list = getMyListings()
    local done = 0

    if #list == 0 then
        log("Remove all skipped: no listings")
        return 0
    end

    log("Remove all my listings started", "count=" .. tostring(#list), "max=" .. tostring(maxCount))

    for i, l in ipairs(list) do
        if done >= maxCount then
            break
        end

        local ok = removeListingUUID(l.ListingUUID)
        if ok then
            done += 1
        end

        task.wait(tonumber(CFG.Listings.RemoveCooldown) or 1.2)
    end

    log("Remove all my listings done", done)
    return done
end

--//====================================================--
--// Seller inventory and filters
--//====================================================--

local saveFilters
local parseRemoteConfig
local fetchRemoteConfig

local function shallowMerge(dst, srcTable)
    if type(dst) ~= "table" or type(srcTable) ~= "table" then return dst end
    for k, v in pairs(srcTable) do
        dst[k] = v
    end
    return dst
end

local function normalizeRemoteConfig(data)
    if type(data) ~= "table" then
        return nil, "not table"
    end

    local out = {}

    if type(data.Filters) == "table" then
        out.Filters = data.Filters
    elseif type(data.filters) == "table" then
        out.Filters = data.filters
    elseif type(data.ListingFilters) == "table" then
        out.Filters = data.ListingFilters
    elseif type(data.listing) == "table" then
        out.Filters = data.listing
    elseif type(data.Listing) == "table" then
        out.Filters = data.Listing
    elseif type(data.listings) == "table" then
        out.Filters = data.listings
    elseif type(data[1]) == "table" then
        out.Filters = data
    else
        out.Filters = {}
    end

    if type(data.sniper) == "table" then
        out.sniper = data.sniper
    elseif type(data.SniperFilters) == "table" then
        out.sniper = data.SniperFilters
    elseif type(data.sniperFilters) == "table" then
        out.sniper = data.sniperFilters
    elseif type(data.Sniper) == "table" then
        out.Sniper = data.Sniper
    elseif type(data.Watchlist) == "table" then
        out.Watchlist = data.Watchlist
    elseif type(data.watchlist) == "table" then
        out.watchlist = data.watchlist
    end

    if type(data.Seller) == "table" then
        out.Seller = data.Seller
    elseif type(data.seller) == "table" then
        out.Seller = data.seller
    end

    if type(data.Config) == "table" then
        out.Config = data.Config
    elseif type(data.config) == "table" then
        out.Config = data.config
    end

    -- Optional Worker revision marker. If present, it is preferred for change detection.
    local updatedAt = data.updatedAt or data.UpdatedAt or data.updated_at or data.updated_at_ms
    if updatedAt ~= nil then
        out.__RemoteUpdatedAt = tostring(updatedAt)
    end

    return out
end

-- Deterministic signature for parsed config. This avoids rebuilds when the Worker
-- returns the same JSON with harmless whitespace/key-order differences.
local function stableConfigSerialize(v, depth)
    depth = depth or 0
    if depth > 20 then return '"<depth>"' end

    local tv = type(v)
    if tv == "nil" then return "null" end
    if tv == "boolean" then return v and "true" or "false" end
    if tv == "number" then return tostring(v) end
    if tv == "string" then
        local ok, encoded = pcall(function() return HttpService:JSONEncode(v) end)
        return ok and encoded or string.format('%q', v)
    end
    if tv ~= "table" then return tostring(v) end

    local maxIndex, numericCount, total = 0, 0, 0
    local array = true
    for k in pairs(v) do
        total += 1
        if type(k) == "number" and k >= 1 and k % 1 == 0 then
            numericCount += 1
            if k > maxIndex then maxIndex = k end
        else
            array = false
        end
    end
    if array and numericCount == total and maxIndex == total then
        local parts = {}
        for i = 1, maxIndex do
            parts[i] = stableConfigSerialize(v[i], depth + 1)
        end
        return "[" .. table.concat(parts, ",") .. "]"
    end

    local keys = {}
    for k in pairs(v) do table.insert(keys, tostring(k)) end
    table.sort(keys)
    local parts = {}
    for _, key in ipairs(keys) do
        local value = v[key]
        if value == nil then
            local numericKey = tonumber(key)
            if numericKey ~= nil then value = v[numericKey] end
        end
        table.insert(parts, stableConfigSerialize(key, depth + 1) .. ":" .. stableConfigSerialize(value, depth + 1))
    end
    return "{" .. table.concat(parts, ",") .. "}"
end

local function configSignature(data)
    local serialized = stableConfigSerialize(data)
    local hash = 5381
    for i = 1, #serialized do
        hash = (hash * 33 + string.byte(serialized, i)) % 4294967296
    end
    return tostring(#serialized) .. ":" .. tostring(math.floor(hash))
end

local function configChanged(previousSig, previousUpdatedAt, newSig, newUpdatedAt)
    previousSig = tostring(previousSig or "")
    newSig = tostring(newSig or "")
    previousUpdatedAt = tostring(previousUpdatedAt or "")
    newUpdatedAt = tostring(newUpdatedAt or "")

    if previousSig == "" then return true end
    if previousSig ~= newSig then return true end
    if previousUpdatedAt ~= "" and newUpdatedAt ~= "" and previousUpdatedAt ~= newUpdatedAt then return true end
    return false
end

local function getInlineSharedConfig()
    local inline = CFG.SharedConfig
    if type(inline) == "nil" then
        inline = getgenv().NOMO_MARKET_SHARED_CONFIG or getgenv().NOMO_MARKET_FILTERS
    end

    local base = nil
    if type(inline) == "string" then
        base = parseRemoteConfig(inline)
    elseif type(inline) == "table" then
        base = normalizeRemoteConfig(inline)
    end

    local hasDirect = false
    local direct = type(base) == "table" and base or {}
    if type(CFG.ListingFilters) == "table" then
        direct.Filters = CFG.ListingFilters
        hasDirect = true
    end
    if type(CFG.SniperFilters) == "table" then
        direct.sniper = CFG.SniperFilters
        hasDirect = true
    end

    if type(base) == "table" or hasDirect then
        return direct
    end
    return nil
end

-- V17.13: best-effort cross-clone fetch lease for the shared Workspace.
-- saveJson verifies exact bytes after writing, so simultaneous claim attempts
-- naturally leave one verified owner. The lease expires by itself; peers first
-- re-read the fresh shared cache, so no explicit release race is needed.
local function remoteFetchLeaseOwner()
    return tostring((LocalPlayer and LocalPlayer.UserId) or "0") .. ":" .. tostring(game.JobId or "")
end

local function readRemoteFetchLease()
    if not State.GetRemoteConfigFetchLeasePath then return nil end
    local data = decodeJsonFile(State.GetRemoteConfigFetchLeasePath())
    return type(data) == "table" and data or nil
end

local function tryAcquireRemoteFetchLease(url)
    if type(writefile) ~= "function" or type(readfile) ~= "function" or not State.GetRemoteConfigFetchLeasePath then
        return true, "no-file-lock", 0
    end

    local path = State.GetRemoteConfigFetchLeasePath()
    local owner = remoteFetchLeaseOwner()
    local nowUnix = os.time()
    local current = readRemoteFetchLease()
    local currentOwner = tostring(current and current.Owner or "")
    local expiresAt = tonumber(current and current.ExpiresAt) or 0
    if currentOwner ~= "" and currentOwner ~= owner and expiresAt > nowUnix then
        return false, currentOwner, math.max(1, expiresAt - nowUnix)
    end

    local leaseSeconds = 20
    local claimed = saveJson(path, {
        Owner = owner,
        URL = tostring(url or ""),
        ClaimedAt = nowUnix,
        ExpiresAt = nowUnix + leaseSeconds,
        JobId = tostring(game.JobId or ""),
        UserId = tonumber(LocalPlayer and LocalPlayer.UserId) or 0,
    }, false)
    if not claimed then
        return false, "claim-race", 2
    end

    task.wait(0.15 + ((tonumber(LocalPlayer and LocalPlayer.UserId) or 0) % 4) * 0.03)
    local verify = readRemoteFetchLease()
    if type(verify) == "table"
        and tostring(verify.Owner or "") == owner
        and tonumber(verify.ExpiresAt or 0) > os.time()
    then
        return true, owner, leaseSeconds
    end
    return false, tostring(verify and verify.Owner or "claim-lost"), 2
end

local function adoptFreshRemoteDiskCache(url, refreshSeconds)
    if not State.GetRemoteConfigCachePath then return nil end
    local disk = readJson(State.GetRemoteConfigCachePath())
    local fetchedAt = tonumber(disk and disk.FetchedAt)
    local cacheData = disk and disk.Data
    local cacheURL = tostring(disk and disk.URL or "")
    if fetchedAt and type(cacheData) == "table" and cacheURL == tostring(url or "")
        and (os.time() - fetchedAt) < (tonumber(refreshSeconds) or 21600)
    then
        State.RemoteConfigCache = cacheData
        State.RemoteConfigCacheURL = cacheURL
        State.RemoteConfigCacheAt = os.clock()
        State.RemoteConfigCacheUnix = fetchedAt
        State.LastRemoteConfigUnix = fetchedAt
        State.RemoteConfigSignature = tostring(disk.Signature or State.RemoteConfigSignature or "")
        State.RemoteConfigUpdatedAt = tostring(disk.UpdatedAt or State.RemoteConfigUpdatedAt or "")
        State.RemoteConfigBackoffUntil = math.max(tonumber(State.RemoteConfigBackoffUntil) or 0, tonumber(disk.BackoffUntil) or 0)
        return cacheData
    end
    return nil
end

local function waitForPeerRemoteRefresh(url, refreshSeconds, maxWait)
    local deadline = os.clock() + math.max(1, tonumber(maxWait) or 12)
    while State.Running and os.clock() < deadline do
        task.wait(0.5)
        local cached = adoptFreshRemoteDiskCache(url, refreshSeconds)
        if type(cached) == "table" then
            State.SharedConfigSource = "peer-disk-cache"
            State.RemoteConfigChanged = false
            return cached, "peer-disk-cache"
        end
        if State.GetRemoteConfigCachePath then
            local disk = readJson(State.GetRemoteConfigCachePath())
            local backoffUntil = tonumber(disk and disk.BackoffUntil) or 0
            if backoffUntil > os.time() then
                State.RemoteConfigBackoffUntil = math.max(tonumber(State.RemoteConfigBackoffUntil) or 0, backoffUntil)
                local stale = disk and disk.Data
                if type(stale) == "table" and tostring(disk.URL or "") == tostring(url or "") then
                    State.RemoteConfigCache = stale
                    State.RemoteConfigCacheURL = tostring(url or "")
                    State.SharedConfigSource = "peer-backoff-cache"
                    State.RemoteConfigChanged = false
                    return stale, "peer-backoff-cache"
                end
                return nil, "peer remote backoff"
            end
        end
    end
    return nil, "peer refresh timeout"
end

local function getSharedConfig(forceFresh, ignoreBackoff)
    local inline = getInlineSharedConfig()
    if type(inline) == "table" then
        State.SharedConfigSource = "getgenv"
        State.RemoteConfigChanged = true
        return inline, "getgenv", true
    end

    local url = tostring(CFG.Seller.RemoteConfigURL or "")
    local now = os.clock()
    local nowUnix = os.time()
    local refreshSeconds = 21600

    -- Normal seller/sniper/filter reads never hit Cloudflare while cache is valid.
    if forceFresh ~= true
        and type(State.RemoteConfigCache) == "table"
        and State.RemoteConfigCacheURL == url
        and (nowUnix - (tonumber(State.RemoteConfigCacheUnix) or nowUnix)) < refreshSeconds
    then
        State.SharedConfigSource = "remote-cache"
        State.RemoteConfigChanged = false
        return State.RemoteConfigCache, "remote-cache", false
    end

    -- Persistent cache survives rejoin/teleport/script restart.
    local diskCache
    if State.GetRemoteConfigCachePath then
        diskCache = readJson(State.GetRemoteConfigCachePath())
        local fetchedAt = tonumber(diskCache and diskCache.FetchedAt)
        local cacheData = diskCache and diskCache.Data
        local cacheURL = tostring(diskCache and diskCache.URL or "")
        local backoffUntil = tonumber(diskCache and diskCache.BackoffUntil) or 0

        State.RemoteConfigSignature = tostring(diskCache and diskCache.Signature or State.RemoteConfigSignature or "")
        State.RemoteConfigUpdatedAt = tostring(diskCache and diskCache.UpdatedAt or State.RemoteConfigUpdatedAt or "")
        State.RemoteConfigBackoffUntil = math.max(tonumber(State.RemoteConfigBackoffUntil) or 0, backoffUntil)

        if ignoreBackoff ~= true and nowUnix < State.RemoteConfigBackoffUntil then
            if type(cacheData) == "table" and cacheURL == url then
                State.RemoteConfigCache = cacheData
                State.RemoteConfigCacheURL = url
                State.RemoteConfigCacheUnix = fetchedAt or 0
                State.LastRemoteConfigUnix = fetchedAt or 0
                State.SharedConfigSource = "backoff-disk-cache"
                State.RemoteConfigChanged = false
                return cacheData, "backoff-disk-cache", false
            end
            return nil, "remote hard backoff", false
        end

        if forceFresh ~= true
            and fetchedAt
            and type(cacheData) == "table"
            and cacheURL == url
            and (nowUnix - fetchedAt) < refreshSeconds
        then
            State.RemoteConfigCache = cacheData
            State.RemoteConfigCacheURL = url
            State.RemoteConfigCacheAt = now
            State.RemoteConfigCacheUnix = fetchedAt
            State.LastRemoteConfigUnix = fetchedAt
            State.SharedConfigSource = "disk-cache"
            State.RemoteConfigChanged = false
            return cacheData, "disk-cache", false
        end
    end

    -- Generic failure cooldown. Manual reload can intentionally bypass this.
    if ignoreBackoff ~= true and (now - (tonumber(State.LastRemoteConfigAttemptAt) or -math.huge)) < (tonumber(CFG.Seller.RemoteConfigRetrySeconds) or 1800) then
        if type(State.RemoteConfigCache) == "table" then
            State.SharedConfigSource = "retry-cache"
            State.RemoteConfigChanged = false
            return State.RemoteConfigCache, "retry-cache", false
        end
        return nil, "remote retry cooldown", false
    end

    -- V17.13: scheduled/startup callers coordinate through a short shared lease.
    -- Manual reload (forceFresh + ignoreBackoff) intentionally bypasses the lease.
    if forceFresh ~= true and ignoreBackoff ~= true then
        local leaseOk, leaseOwner, leaseWait = tryAcquireRemoteFetchLease(url)
        if not leaseOk then
            local peerData, peerSource = waitForPeerRemoteRefresh(url, refreshSeconds, math.min(math.max(tonumber(leaseWait) or 2, 2), 20))
            if type(peerData) == "table" then
                return peerData, peerSource, false
            end
            -- One retry after the observed lease expires. If we still lose, fail
            -- closed to cached/local config instead of creating a fetch burst.
            leaseOk, leaseOwner, leaseWait = tryAcquireRemoteFetchLease(url)
            if not leaseOk then
                return nil, "remote fetch lease busy: " .. tostring(leaseOwner or "peer"), false
            end
        end
    end

    State.LastRemoteConfigAttemptAt = now
    local remoteData, remoteErr, fetchMeta = fetchRemoteConfig()
    if type(remoteData) == "table" then
        local fetchedAt = os.time()
        local newSig = tostring(fetchMeta and fetchMeta.Signature or configSignature(remoteData))
        local newUpdatedAt = tostring(fetchMeta and fetchMeta.UpdatedAt or remoteData.__RemoteUpdatedAt or "")
        local previousSig = tostring(State.RemoteConfigSignature or (diskCache and diskCache.Signature) or "")
        local previousUpdatedAt = tostring(State.RemoteConfigUpdatedAt or (diskCache and diskCache.UpdatedAt) or "")
        local changed = configChanged(previousSig, previousUpdatedAt, newSig, newUpdatedAt)

        State.RemoteConfigCache = remoteData
        State.RemoteConfigCacheURL = url
        State.RemoteConfigCacheAt = now
        State.RemoteConfigCacheUnix = fetchedAt
        State.LastRemoteConfigUnix = fetchedAt
        State.RemoteConfigSignature = newSig
        State.RemoteConfigUpdatedAt = newUpdatedAt
        State.RemoteConfigBackoffUntil = 0
        State.RemoteConfigChanged = changed
        State.SharedConfigSource = changed and "remote-changed" or "remote-unchanged"

        if State.GetRemoteConfigCachePath then
            pcall(function()
                saveJson(State.GetRemoteConfigCachePath(), {
                    FetchedAt = fetchedAt,
                    URL = url,
                    Signature = newSig,
                    UpdatedAt = newUpdatedAt,
                    BackoffUntil = 0,
                    Data = remoteData,
                })
            end)
        end
        return remoteData, State.SharedConfigSource, changed
    end

    local errText = tostring(remoteErr or "fetch failed"):lower()
    local rateLimited = errText:find("429", 1, true)
        or errText:find("1027", 1, true)
        or errText:find("rate limit", 1, true)
        or errText:find("too many requests", 1, true)
    local backoffSeconds = rateLimited
        and (tonumber(CFG.Seller.RemoteConfigRateLimitBackoffSeconds) or 21600)
        or (tonumber(CFG.Seller.RemoteConfigRetrySeconds) or 1800)
    local backoffUntil = os.time() + backoffSeconds
    State.RemoteConfigBackoffUntil = backoffUntil

    -- Persist failure backoff so rejoining cannot restart the rate-limit spiral.
    local staleData = type(State.RemoteConfigCache) == "table" and State.RemoteConfigCache or (diskCache and diskCache.Data)
    local staleURL = tostring(State.RemoteConfigCacheURL or (diskCache and diskCache.URL) or url)
    if State.GetRemoteConfigCachePath then
        pcall(function()
            saveJson(State.GetRemoteConfigCachePath(), {
                FetchedAt = tonumber(State.RemoteConfigCacheUnix) or tonumber(diskCache and diskCache.FetchedAt) or 0,
                URL = staleURL,
                Signature = tostring(State.RemoteConfigSignature or (diskCache and diskCache.Signature) or ""),
                UpdatedAt = tostring(State.RemoteConfigUpdatedAt or (diskCache and diskCache.UpdatedAt) or ""),
                BackoffUntil = backoffUntil,
                LastError = tostring(remoteErr or "fetch failed"),
                Data = staleData,
            })
        end)
    end

    if type(staleData) == "table" and staleURL == url then
        State.RemoteConfigCache = staleData
        State.RemoteConfigCacheURL = url
        State.SharedConfigSource = rateLimited and "rate-limit-cache" or "failure-cache"
        State.RemoteConfigChanged = false
        log("Remote config fetch failed", rateLimited and "RATE LIMITED" or "network", "backoff", tostring(backoffSeconds) .. "s", "using cached config")
        return staleData, State.SharedConfigSource, false
    end

    return nil, tostring(remoteErr or "fetch failed"), false
end

parseRemoteConfig = function(raw)
    raw = tostring(raw or "")
    raw = raw:gsub("^%s+", ""):gsub("%s+$", "")
    if raw == "" then return nil, "empty" end

    local okJson, jsonData = pcall(function()
        return HttpService:JSONDecode(raw)
    end)
    if okJson and type(jsonData) == "table" then
        return normalizeRemoteConfig(jsonData)
    end

    -- Optional Lua table support for your own Pastebin config:
    -- return { Filters = {...}, Seller = {...} }
    -- or just { Filters = {...} }
    if type(loadstring) == "function" then
        local code = raw
        if not code:match("^return%s+") then
            code = "return " .. code
        end

        local fn, err = loadstring(code)
        if type(fn) == "function" then
            local okLua, luaData = pcall(fn)
            if okLua and type(luaData) == "table" then
                return normalizeRemoteConfig(luaData)
            end
        end
    end

    return nil, "parse failed"
end

fetchRemoteConfig = function()
    local url = tostring(CFG.Seller.RemoteConfigURL or "")
    if url == "" then
        return nil, "no url"
    end
    if not CFG.Seller.RemoteConfigEnabled then
        return nil, "disabled"
    end

    local ok, raw = pcall(function()
        return game:HttpGet(url)
    end)
    if not ok then
        return nil, tostring(raw or "fetch failed")
    end
    if type(raw) ~= "string" or raw == "" then
        return nil, "empty response"
    end

    -- Some executors return Cloudflare error bodies instead of throwing HttpGet.
    local rawLower = raw:lower()
    if rawLower:find("error code: 1027", 1, true)
        or rawLower:find("too many requests", 1, true)
        or rawLower:find("rate limit", 1, true)
        or rawLower:find('"status":429', 1, true)
        or rawLower:find('"code":1027', 1, true)
    then
        return nil, "Cloudflare rate limit 429/1027"
    end

    local data, err = parseRemoteConfig(raw)
    if type(data) ~= "table" then
        return nil, tostring(err or "bad config")
    end

    State.LastRemoteConfigAt = os.clock()
    State.LastAutoRemoteRefreshAt = State.LastRemoteConfigAt
    State.LastRemoteConfigUnix = os.time()
    State.LastRemoteConfigURL = url
    return data, nil, {
        Signature = configSignature(data),
        UpdatedAt = tostring(data.__RemoteUpdatedAt or ""),
    }
end

local function applyRemoteConfig(data)
    if type(data) ~= "table" then return false end

    -- Network polling policy is LOCAL ONLY. Remote config cannot lower the 6h cadence
    -- or rewrite its own URL/retry/backoff behavior.
    local protectedRemote = {
        RemoteConfigEnabled = CFG.Seller.RemoteConfigEnabled,
        RemoteConfigURL = CFG.Seller.RemoteConfigURL,
        RemoteConfigSaveLocal = CFG.Seller.RemoteConfigSaveLocal,
        RemoteConfigRetrySeconds = CFG.Seller.RemoteConfigRetrySeconds,
        RemoteConfigRateLimitBackoffSeconds = CFG.Seller.RemoteConfigRateLimitBackoffSeconds,
    }
    -- V17.13: remote config may control filters/automation choices, but it cannot
    -- weaken local listing integrity, request pacing, or booth-cap safety.
    local protectedSellerSafety = {
        BoothCap = CFG.Seller.BoothCap,
        ScanInterval = CFG.Seller.ScanInterval,
        ListCooldown = CFG.Seller.ListCooldown,
        VerifyAfterList = CFG.Seller.VerifyAfterList,
        VerifyAfterListDelay = CFG.Seller.VerifyAfterListDelay,
        VerifyAfterListAttempts = CFG.Seller.VerifyAfterListAttempts,
        PendingListCooldown = CFG.Seller.PendingListCooldown,
        RequireExactPetName = CFG.Seller.RequireExactPetName,
        StrictListGuard = CFG.Seller.StrictListGuard,
        RequireBoothBeforeList = CFG.Seller.RequireBoothBeforeList,
        AdaptiveCreateWait = CFG.Seller.AdaptiveCreateWait,
        CreateWaitMin = CFG.Seller.CreateWaitMin,
        CreateWaitMax = CFG.Seller.CreateWaitMax,
        CreateWaitBackoff = CFG.Seller.CreateWaitBackoff,
    }
    local protectedListingSafety = {
        RemoveCooldown = CFG.Listings.RemoveCooldown,
        RemoveAllMax = CFG.Listings.RemoveAllMax,
        VerifyRemoveDelay = CFG.Listings.VerifyRemoveDelay,
        VerifyRemoveAttempts = CFG.Listings.VerifyRemoveAttempts,
    }

    if type(data.Seller) == "table" then
        shallowMerge(CFG.Seller, data.Seller)
        CFG.Seller.MinPetCountKeep = 0
        CFG.Seller.MaxListPerMinute = 999
        CFG.Seller.MaxAutoListSession = CFG.Seller.BoothCap or 50
    end

    if type(data.Config) == "table" then
        if type(data.Config.Seller) == "table" then
            shallowMerge(CFG.Seller, data.Config.Seller)
        end
        if type(data.Config.Listings) == "table" then
            shallowMerge(CFG.Listings, data.Config.Listings)
        end
        CFG.Seller.MinPetCountKeep = 0
        CFG.Seller.MaxListPerMinute = 999
        CFG.Seller.MaxAutoListSession = CFG.Seller.BoothCap or 50
    end

    CFG.Seller.RemoteConfigEnabled = protectedRemote.RemoteConfigEnabled
    CFG.Seller.RemoteConfigURL = protectedRemote.RemoteConfigURL
    CFG.Seller.RemoteConfigSaveLocal = protectedRemote.RemoteConfigSaveLocal
    CFG.Seller.RemoteConfigRetrySeconds = protectedRemote.RemoteConfigRetrySeconds
    CFG.Seller.RemoteConfigRateLimitBackoffSeconds = protectedRemote.RemoteConfigRateLimitBackoffSeconds
    CFG.Seller.RemoteConfigRefreshSeconds = 21600
    for key, value in pairs(protectedSellerSafety) do
        CFG.Seller[key] = value
    end
    for key, value in pairs(protectedListingSafety) do
        CFG.Listings[key] = value
    end
    CFG.Seller.BoothCap = tonumber(CFG.Seller.BoothCap) or 50
    CFG.Seller.MaxAutoListSession = CFG.Seller.BoothCap
    CFG.Seller.ScanInterval = math.max(0.75, tonumber(CFG.Seller.ScanInterval) or 1)
    CFG.Seller.CreateWaitMin = math.max(5, tonumber(CFG.Seller.CreateWaitMin) or 5)
    CFG.Seller.CreateWaitMax = math.max(CFG.Seller.CreateWaitMin, tonumber(CFG.Seller.CreateWaitMax) or 10)
    CFG.Seller.CreateWaitBackoff = math.clamp(tonumber(CFG.Seller.CreateWaitBackoff) or 5, CFG.Seller.CreateWaitMin, CFG.Seller.CreateWaitMax)

    local filters = data.Filters or data.listing or data.Listing or data.listings
    if type(filters) == "table" then
        State.FilterData = {Filters = filters}
        if CFG.Seller.RemoteConfigSaveLocal then
            saveFilters()
        end
        return true
    end

    return false
end

State.NormalizeListingConfigData = function(data)
    if type(data) ~= "table" then
        return {Filters = {}}
    end

    if type(data.Filters) == "table" and #data.Filters > 0 then
        return data
    end

    if type(data.listing) == "table" then
        data.Filters = data.listing
        return data
    end

    if type(data.Listing) == "table" then
        data.Filters = data.Listing
        return data
    end

    if type(data.listings) == "table" then
        data.Filters = data.listings
        return data
    end

    data.Filters = type(data.Filters) == "table" and data.Filters or {}
    return data
end

local function reloadFilters(force)
    local path = getFilterPath()
    local now = os.clock()
    if not force and State.FilterData and State.LastFilterPath == path then
        -- Remote config stays in memory until manual/scheduled refresh; do not re-apply/save it every scan.
        if State.RemoteConfigApplied == true then
            return State.FilterData
        end
        if now - (State.LastFilterLoadAt or 0) < 5 then
            return State.FilterData
        end
    end

    local hasInlineShared = type(getInlineSharedConfig()) == "table"
    local remoteURL = tostring(CFG.Seller.RemoteConfigURL or "")
    if hasInlineShared or (CFG.Seller.RemoteConfigEnabled and remoteURL ~= "") then
        local remoteData, remoteErr = getSharedConfig(force)
        if type(remoteData) == "table" and applyRemoteConfig(remoteData) then
            State.LastFilterPath = path
            State.LastFilterLoadAt = now
            State.RemoteConfigApplied = true
            if force or State.LastFilterLogCount ~= #(State.FilterData.Filters or {}) then
                State.LastFilterLogCount = #(State.FilterData.Filters or {})
                log("Shared config loaded", tostring(#(State.FilterData.Filters or {})) .. " listing filter(s)", tostring(State.SharedConfigSource or "shared"))
            end
            return State.FilterData
        else
            log("Shared config failed", tostring(remoteErr), "using local")
        end
    end

    State.RemoteConfigApplied = false
    State.FilterData = State.NormalizeListingConfigData(readJson(path))
    if type(State.FilterData.Filters) ~= "table" or #State.FilterData.Filters == 0 then
        local fallback = "Nomo/listing_filters.json"
        if path ~= fallback then
            local fallbackData = State.NormalizeListingConfigData(readJson(fallback))
            if type(fallbackData.Filters) == "table" and #fallbackData.Filters > 0 then
                State.FilterData = fallbackData
                CFG.Seller.ListingFilterPath = "Nomo"
                State.PendingRuntimeDefaultsSave = true
                log("Local filters fallback", fallback, tostring(#fallbackData.Filters) .. " filters")
                return State.FilterData
            end
        end
    end
    local countNow = #(State.FilterData.Filters or {})
    State.LastFilterPath = path
    State.LastFilterLoadAt = now
    if force or State.LastFilterLogPath ~= path or State.LastFilterLogCount ~= countNow then
        State.LastFilterLogPath = path
        State.LastFilterLogCount = countNow
        log("Local filters loaded", path, tostring(countNow) .. " filters")
    end
    return State.FilterData
end

State.LoadLocalFilters = function()
    State.FilterData = State.NormalizeListingConfigData(readJson(getFilterPath()))
    return State.FilterData
end

saveFilters = function()
    State.FilterData = State.NormalizeListingConfigData(State.FilterData)
    return saveJson(getFilterPath(), {
        version = 1,
        listing = State.FilterData.Filters or {},
    })
end

local function traitWantedAny(v)
    v = norm(v or "Any")
    return v == "" or v == "---" or v == "any" or v == "all" or v == "off" or v == "none" or v == "normal"
end

local function normalizeMutationConfig(v)
    if traitWantedAny(v) then
        return "Any"
    end
    return tostring(v or "Any")
end

local function addFilter(pet, price, minW, maxW, minAge, maxAge, mutation, maxListed, variant)
    local exactPet = resolveExactPetName(pet)
    if CFG.Seller.RequireExactPetName and not exactPet then
        log("Add filter blocked", "unknown pet name:", tostring(pet), "| select from dropdown to avoid typo listing")
        return false
    end

    reloadFilters()
    State.FilterData.Filters = State.FilterData.Filters or {}
    table.insert(State.FilterData.Filters, {
        Enabled = true,
        Pet = tostring(exactPet or pet or ""),
        Price = clampPrice(price) or 1,
        MinWeight = toNumber(minW) or 0,
        MaxWeight = toNumber(maxW) or 100,
        MinLevel = toInt(minAge) or 1,
        MaxLevel = toInt(maxAge) or 100,
        Mutation = tostring(mutation or "Any"),
        Variant = tostring(variant or "Any"),
        MaxListedPet = toInt(maxListed) or 0,
    })
    local ok = saveFilters()
    log("Added filter #" .. tostring(#State.FilterData.Filters), exactPet or pet, "@" .. tostring(price), "saved=" .. tostring(ok))
    local high = tonumber(price) or 0
    if high >= (tonumber(CFG.Seller.HighPriceWarnTokens) or 1000000) and traitWantedAny(mutation) then
        log("HIGH PRICE WARNING", "Mutation is Any. Use exact Pet name for hatch types like GIANT Barn Owl / RBH.")
    end
    return ok
end

local function deleteFilter(index)
    reloadFilters()
    index = toInt(index)
    if not index or not State.FilterData.Filters[index] then
        log("Bad filter index", tostring(index))
        return false
    end
    local old = State.FilterData.Filters[index]
    table.remove(State.FilterData.Filters, index)
    local ok = saveFilters()
    log("Deleted filter #" .. tostring(index), old.Pet or "?", "saved=" .. tostring(ok))
    return ok
end

local function clearFilters()
    State.FilterData = {Filters = {}}
    local ok = saveFilters()
    log("Cleared filters saved=" .. tostring(ok))
    return ok
end

local function splitList(v)
    local out = {}
    if type(v) == "table" then
        for _, item in pairs(v) do if tostring(item) ~= "" then table.insert(out, tostring(item)) end end
    elseif type(v) == "string" then
        for item in v:gmatch("[^,|]+") do
            item = trim(item)
            if item ~= "" then table.insert(out, item) end
        end
    end
    return out
end

local function getFilters()
    reloadFilters()
    local out = {}
    for i, row in ipairs(State.FilterData.Filters or {}) do
        if type(row) == "table" and row.Enabled ~= false then
            local pet = row.Pet or row.pet or row.PetType or row.Name
            if pet and tostring(pet) ~= "" then
                local exactPet = resolveExactPetName(pet)
                if CFG.Seller.RequireExactPetName and not exactPet then
                    log("Filter skipped", "unknown pet name:", tostring(pet), "row", tostring(i))
                    continue
                end
                table.insert(out, {
                    Row = i,
                    Pet = tostring(exactPet or pet),
                    PetNorm = norm(exactPet or pet),
                    Price = clampPrice(row.Price or row.price or row.Tokens or row.tokens),
                    MinWeight = toNumber(row.MinWeight or row.minWeight or row.MinKG or row.minKG or row.minKg or row.MinBaseWeight),
                    MaxWeight = toNumber(row.MaxWeight or row.maxWeight or row.MaxKG or row.maxKG or row.maxKg or row.MaxBaseWeight),
                    MinLevel = toInt(row.MinLevel or row.minLevel or row.MinAge or row.minAge),
                    MaxLevel = toInt(row.MaxLevel or row.maxLevel or row.MaxAge or row.maxAge),
                    Mutation = normalizeMutationConfig(row.Mutation or row.mutation or "Any"),
                    -- Hatch types like GIANT/Rainbow-hatched pets appear as different Pet names in the game API.
                    -- Keep Variant fields only for backward compatibility, but do not require them by default.
                    Variant = "Any",
                    ExcludeMutations = splitList(row.ExcludeMutations or row.ExcludedMutations or row.excludeMutations or row.excludedMutations),
                    ExcludeVariants = {},
                    MaxListedPet = toInt(row.MaxListedPet or row.maxListedPet or row.MaxListed or row.maxListed or row.MaxListing or row.maxListing) or 0,
                    Raw = row,
                })
            end
        end
    end
    return out
end

local function collectTextValues(v, out, depth)
    out = out or {}
    depth = depth or 0
    if depth > 2 then return out end

    if type(v) == "string" then
        v = trim(v)
        if v ~= "" and v ~= "Normal" and v ~= "None" and v ~= "Unknown" then
            out[v] = true
        end
    elseif type(v) == "table" then
        for k, val in pairs(v) do
            local key = tostring(k or "")
            if type(val) == "string" then
                collectTextValues(val, out, depth + 1)
            elseif val == true and key ~= "" then
                collectTextValues(key, out, depth + 1)
            elseif type(val) == "table" then
                collectTextValues(val, out, depth + 1)
            end
        end
    end

    return out
end

local function valuesToSortedList(map)
    local out = {}
    if type(map) == "table" then
        for v in pairs(map) do table.insert(out, tostring(v)) end
    end
    table.sort(out)
    return out
end

local function getPetTraitInfo(petData)
    local pd = petData and petData.PetData or {}

    local variant = petData and (petData.Variant or petData.HatchVariant or petData.Type or petData.PetVariant)
    variant = variant or pd.Variant or pd.HatchVariant or pd.Type or pd.PetVariant
    variant = tostring(variant or "Normal")
    if variant == "" or variant == "nil" then variant = "Normal" end

    local mutationMap = {}

    local mutationSources = {
        petData and petData.Mutation,
        petData and petData.Mutations,
        petData and petData.MutationData,
        petData and petData.AppliedMutations,
        petData and petData.ActiveMutations,
        pd.Mutation,
        pd.Mutations,
        pd.MutationData,
        pd.AppliedMutations,
        pd.ActiveMutations,
    }

    for _, src in ipairs(mutationSources) do
        collectTextValues(src, mutationMap, 0)
    end

    -- Some game data stores rainbow mutation as a boolean-like field.
    local possibleBoolKeys = {
        "Rainbow", "Gold", "Golden", "Shiny"
    }
    for _, k in ipairs(possibleBoolKeys) do
        if petData and petData[k] == true then mutationMap[k] = true end
        if pd and pd[k] == true then mutationMap[k] = true end
    end

    local mutationList = valuesToSortedList(mutationMap)
    local mutationText = (#mutationList > 0) and table.concat(mutationList, ", ") or "Normal"

    return {
        Variant = variant,
        VariantNorm = norm(variant),
        Mutations = mutationList,
        MutationText = mutationText,
    }
end

local function mutationMapFromText(mutationText, mutationList)
    local m = {}
    if type(mutationList) == "table" then
        for _, v in ipairs(mutationList) do m[norm(v)] = true end
    end
    local text = tostring(mutationText or "")
    text = text:gsub("[,/;|]+", " ")
    for word in text:gmatch("%S+") do
        local n = norm(word)
        if n ~= "" and n ~= "normal" and n ~= "none" and n ~= "unknown" then
            m[n] = true
        end
    end
    return m
end

local function filterRiskText(f)
    if type(f) ~= "table" then return "" end
    local price = tonumber(f.Price) or 0
    local highAt = tonumber(CFG.Seller.HighPriceWarnTokens) or 1000000
    if price < highAt then return "" end

    local petName = tostring(f.Pet or "")
    local mut = tostring(f.Mutation or "Any")

    if traitWantedAny(mut) then
        return "HIGH+ANY_MUT"
    end

    return "HIGH"
end

local function calculatePetWeights(petData)
    local pd = petData and petData.PetData
    if not pd then return nil, nil end

    local baseWeight = tonumber(pd.BaseWeight)
    local visualWeight = baseWeight

    if PetUtilities and type(PetUtilities.CalculateWeight) == "function" then
        local ok, w = pcall(function()
            return PetUtilities:CalculateWeight(baseWeight, pd.Level)
        end)
        if ok then visualWeight = tonumber(w) or visualWeight end
    end

    return baseWeight, visualWeight
end

local function getFilterWeight(baseWeight, visualWeight)
    if CFG.Seller.WeightMode == "Visual" then
        return visualWeight
    end
    return baseWeight
end

local function isPetFavorite(petData)
    local pd = petData and petData.PetData
    return pd and pd.IsFavorite == true
end

-- Single-item checks still read live data. Preserve the original key for trade locks.
function State.InventorySlice(inventory, wanted)
    if not wanted then return inventory end
    local key = tostring(wanted)
    if inventory[key] == nil then
        local numeric = tonumber(key)
        if not numeric or tostring(numeric) ~= key or inventory[numeric] == nil then return {} end
        key = numeric
    end
    return {[key] = inventory[key]}
end

function State.PetCount()
    local data = DataService:GetData()
    local pets = data and data.PetsData and data.PetsData.PetInventory
    if not pets or type(pets.Data) ~= "table" then return nil end
    local count = 0
    for _ in pairs(pets.Data) do count = count + 1 end
    return count
end

local function getOwnPetsFromData(force, wanted)
    local now = os.clock()
    if not wanted and not force and type(State.InventoryCache) == "table" and (now - (State.LastInventoryCacheAt or 0)) <= (tonumber(CFG.Performance.InventoryCacheSeconds) or 0.75) then
        return State.InventoryCache
    end

    local ok, data = pcall(function()
        return DataService:GetData()
    end)
    if not ok or type(data) ~= "table" then
        log("DataService:GetData failed", tostring(data))
        return {}, true
    end

    local listed = {}
    if data.TradeData and type(data.TradeData.Listings) == "table" then
        for _, l in pairs(data.TradeData.Listings) do
            if type(l) == "table" and l.ItemId then
                listed[tostring(l.ItemId)] = true
            end
        end
    end

    local out = {}
    local petInv = data.PetsData and data.PetsData.PetInventory and data.PetsData.PetInventory.Data
    if type(petInv) ~= "table" then return out, true end

    for uuid, petData in pairs(State.InventorySlice(petInv, wanted)) do
        local tradeLock = data.TradeData and data.TradeData.TradeLocks and data.TradeData.TradeLocks.Pet and data.TradeData.TradeLocks.Pet[uuid]
        local petType = petData.PetType or petData.Name or "Unknown"
        local pd = petData.PetData or {}
        local baseWeight, visualWeight = calculatePetWeights(petData)
        local traits = getPetTraitInfo(petData)
        table.insert(out, {
            UUID = tostring(uuid),
            Type = "Pet",
            Name = tostring(petType),
            NameNorm = norm(petType),
            Weight = getFilterWeight(baseWeight, visualWeight),
            BaseWeight = baseWeight,
            VisualWeight = visualWeight,
            Age = tonumber(pd.Level),
            Level = tonumber(pd.Level),
            Mutation = traits.MutationText,
            Mutations = traits.Mutations,
            Variant = traits.Variant,
            VariantNorm = traits.VariantNorm,
            Favorited = isPetFavorite(petData),
            Locked = (tradeLock == true or type(tradeLock) == "table" or type(tradeLock) == "string"),
            AlreadyListed = listed[tostring(uuid)] == true,
            Raw = petData,
        })
    end

    if wanted then return out end
    table.sort(out, function(a,b)
        if a.NameNorm ~= b.NameNorm then return a.NameNorm < b.NameNorm end
        return (a.Weight or 999999) < (b.Weight or 999999)
    end)

    State.InventoryCache = out
    State.LastInventoryCacheAt = now
    return out
end

State.DiagnoseFruits = function()
    local function cleanShort(v)
        local s = tostring(v or "")
        s = s:gsub("\\n", " "):gsub("\\r", " ")
        if #s > 80 then s = s:sub(1, 77) .. "..." end
        return s
    end

    local function logFruitTool(tool, label)
        if typeof(tool) ~= "Instance" or not tool:IsA("Tool") then return false end

        local harvested = tool:GetAttribute("HarvestedFruit")
        local itemType = tool:GetAttribute("ItemType")
        local fruitId = tool:GetAttribute("Id") or tool:GetAttribute("UUID") or tool:GetAttribute("ItemId")
        local fruitName = tool:GetAttribute("FruitName") or tool:GetAttribute("Fruit") or tool:GetAttribute("ItemName") or tool:GetAttribute("Name")
        local kg = tool:GetAttribute("Weight") or tool:GetAttribute("KG") or tool:GetAttribute("Kilo")
        local mutation = tool:GetAttribute("Mutation") or tool:GetAttribute("Variant")

        local looksFruit = harvested == true or tostring(itemType or ""):lower():find("fruit", 1, true) ~= nil or fruitName ~= nil
        if not looksFruit then return false end

        log("Fruit tool", label, cleanShort(tool.Name), "type=" .. cleanShort(itemType), "id=" .. cleanShort(fruitId), "fruit=" .. cleanShort(fruitName), "kg=" .. cleanShort(kg), "mut=" .. cleanShort(mutation))
        return true
    end

    log("Fruit diag started", "read-only")

    local foundTools = 0
    local backpack = LocalPlayer and LocalPlayer:FindFirstChildOfClass("Backpack")
    local character = LocalPlayer and LocalPlayer.Character
    local containers = {
        {Name = "Backpack", Obj = backpack},
        {Name = "Character", Obj = character},
    }

    for _, entry in ipairs(containers) do
        local obj = entry.Obj
        if typeof(obj) == "Instance" then
            for _, child in ipairs(obj:GetChildren()) do
                if logFruitTool(child, entry.Name) then
                    foundTools = foundTools + 1
                end
            end
        end
    end
    log("Fruit diag tools", tostring(foundTools), "candidate fruit tool(s)")

    local okData, data = pcall(function()
        return DataService:GetData()
    end)
    if okData and type(data) == "table" then
        local foundData = 0
        local function scanData(node, path, depth)
            if foundData >= 20 or depth > 5 or type(node) ~= "table" then return end

            local pathLower = tostring(path):lower()
            local itemType = node.ItemType or node.Type
            local fruitName = node.FruitName or node.Fruit or node.ItemName or node.Name
            local fruitId = node.Id or node.UUID or node.ItemId
            local kg = node.Weight or node.KG or node.Kilo
            local looksFruit = pathLower:find("fruit", 1, true) ~= nil or tostring(itemType or ""):lower():find("fruit", 1, true) ~= nil or node.HarvestedFruit == true

            if looksFruit and (fruitName ~= nil or fruitId ~= nil or itemType ~= nil) then
                foundData = foundData + 1
                log("Fruit data", tostring(path), "type=" .. cleanShort(itemType), "id=" .. cleanShort(fruitId), "name=" .. cleanShort(fruitName), "kg=" .. cleanShort(kg))
            end

            for k, v in pairs(node) do
                if type(v) == "table" then
                    local key = tostring(k)
                    local keyLower = key:lower()
                    if depth < 2 or keyLower:find("fruit", 1, true) or keyLower:find("inventory", 1, true) or keyLower:find("trade", 1, true) then
                        scanData(v, tostring(path) .. "." .. key, depth + 1)
                        if foundData >= 20 then return end
                    end
                end
            end
        end

        scanData(data, "Data", 0)
        log("Fruit diag data", tostring(foundData), "candidate data row(s)")
    else
        log("Fruit diag data failed", tostring(data))
    end

    local nonPet = 0
    for _, l in ipairs(getAllListings(true, true)) do
        if tostring(l.ItemType or "") ~= "Pet" then
            nonPet = nonPet + 1
            if nonPet <= 15 then
                local item = l.Item or {}
                log("Market non-pet", "type=" .. cleanShort(l.ItemType), "name=" .. cleanShort(item.FruitName or item.Fruit or item.ItemName or item.Name or l.PetType), "price=" .. cleanShort(l.Price), "id=" .. cleanShort(l.ItemId))
            end
        end
    end
    log("Fruit diag market", tostring(nonPet), "non-pet listing(s) visible")
end

_G.NOMO_DIAGNOSE_FRUITS = State.DiagnoseFruits
getgenv().NOMO_DIAGNOSE_FRUITS = State.DiagnoseFruits
local function findOwnPetByUUID(uuid, force)
    local target = tostring(uuid or "")
    if target == "" then return nil end

    for _, pet in ipairs(getOwnPetsFromData(force, target)) do
        if tostring(pet.UUID or "") == target then
            return pet
        end
    end

    return nil
end

local function inRange(v, minV, maxV)
    if minV ~= nil and (v == nil or v < minV) then return false end
    if maxV ~= nil and (v == nil or v > maxV) then return false end
    return true
end

local function mutationAllowed(pet, f)
    local mutationMap = mutationMapFromText(pet.Mutation, pet.Mutations)

    for _, ex in ipairs(f.ExcludeMutations or {}) do
        local n = norm(ex)
        if n ~= "" and mutationMap[n] then return false end
    end

    local w = norm(f.Mutation or "Any")
    if w == "" or w == "any" or w == "all" or w == "off" then
        return true
    end

    if w == "normal" or w == "none" or w == "no mutation" or w == "clean" then
        for _ in pairs(mutationMap) do return false end
        return true
    end

    if w == "mutated only" or w == "mutated" or w == "any mutation" then
        for _ in pairs(mutationMap) do return true end
        return false
    end

    return mutationMap[w] == true
end

local function variantAllowed(pet, f)
    -- V5.3: game API treats hatch variants as separate pet names.
    -- Example: "Barn Owl" and "GIANT Barn Owl" should be filtered by Pet name,
    -- not by a Variant field. This function stays for legacy configs only.
    local raw = f and f.Raw
    if not (type(raw) == "table" and raw.LegacyVariantMatch == true) then
        return true
    end

    local have = norm(pet.Variant or "Normal")

    for _, ex in ipairs(f.ExcludeVariants or {}) do
        if have ~= "" and have == norm(ex) then return false end
    end

    local w = norm(raw.Variant or raw.variant or raw.HatchVariant or raw.hatchVariant or "Any")
    if w == "" or w == "any" or w == "all" or w == "off" then
        return true
    end

    if w == "normal" or w == "none" or w == "clean" then
        return have == "" or have == "normal" or have == "none"
    end

    return have == w
end

local function findFilter(pet, filters)
    for _, f in ipairs(filters) do
        if pet.NameNorm == f.PetNorm
            and inRange(pet.Weight, f.MinWeight, f.MaxWeight)
            and inRange(pet.Level, f.MinLevel, f.MaxLevel)
            and mutationAllowed(pet, f)
            and variantAllowed(pet, f)
        then
            return f
        end
    end
    return nil
end

local function validateListCandidate(pet, f, price)
    if not CFG.Seller.StrictListGuard then
        return true, pet
    end

    if type(pet) ~= "table" or tostring(pet.UUID or "") == "" then
        return false, nil, "missing pet uuid"
    end

    local fresh = findOwnPetByUUID(pet.UUID, true)
    if not fresh then
        return false, nil, "pet missing from fresh inventory"
    end

    if CFG.Seller.SkipFavorited and fresh.Favorited then
        return false, fresh, "fresh pet is favorited"
    end

    if CFG.Seller.SkipLocked and fresh.Locked then
        return false, fresh, "fresh pet is trade locked"
    end

    if fresh.AlreadyListed then
        return false, fresh, "fresh pet already listed"
    end

    if CFG.Seller.RequireExactPetName and not resolveExactPetName(fresh.Name) then
        return false, fresh, "fresh pet name not exact"
    end

    if type(f) == "table" then
        local filterPrice = clampPrice(f.Price)
        local targetPrice = clampPrice(price)
        if not targetPrice or not filterPrice or targetPrice ~= filterPrice then
            return false, fresh, "price changed before list"
        end

        local matched = findFilter(fresh, {f})
        if not matched then
            return false, fresh, "fresh pet no longer matches filter"
        end
    end

    return true, fresh
end

local function filterKey(f)
    if type(f) ~= "table" then return "?" end
    return tostring(f.Row) .. ":" .. tostring(f.Pet)
end

local function getItemTableFromListing(l)
    if type(l) ~= "table" then return {} end
    return type(l.Item) == "table" and l.Item or {}
end

local function listingToPseudoPet(l)
    local item = getItemTableFromListing(l)
    local pd = type(item.PetData) == "table" and item.PetData or item

    local baseWeight = tonumber(item.BaseWeight or item.baseWeight or item.WeightBase or pd.BaseWeight or pd.baseWeight)
    local level = tonumber(item.Level or item.Age or item.age or pd.Level or pd.Age or pd.age)
    local visualWeight = tonumber(item.DisplayWeight or item.VisualWeight or item.Weight or item.weight or pd.DisplayWeight or pd.VisualWeight or pd.Weight)

    if not visualWeight and baseWeight and PetUtilities and type(PetUtilities.CalculateWeight) == "function" then
        local ok, w = pcall(function()
            return PetUtilities:CalculateWeight(baseWeight, level)
        end)
        if ok then visualWeight = tonumber(w) or visualWeight end
    end

    local name = tostring(l.PetType or item.PetType or item.Name or item.ItemName or "Unknown")
    local traits = getPetTraitInfo({PetData = pd, Mutation = item.Mutation or item.MutationText, Mutations = item.Mutations, Variant = item.Variant or item.HatchVariant})

    return {
        UUID = tostring(l.ItemId or ""),
        Name = name,
        NameNorm = norm(name),
        Weight = getFilterWeight(baseWeight, visualWeight),
        BaseWeight = baseWeight,
        VisualWeight = visualWeight,
        Age = level,
        Level = level,
        Mutation = traits.MutationText,
        Mutations = traits.Mutations,
        Variant = traits.Variant,
        VariantNorm = traits.VariantNorm,
        Listing = l,
    }
end

State.WebhookPost = function(payload, route)
    if not CFG.Webhook or CFG.Webhook.Enabled ~= true then return false end
    local url = tostring(CFG.Webhook.Url or "")
    if route == "snipe" then
        url = tostring(CFG.Webhook.SnipeUrl or CFG.Webhook.Url or "")
    elseif route == "sold" then
        url = tostring(CFG.Webhook.SoldUrl or CFG.Webhook.Url or "")
    end
    if url == "" then return false end

    table.insert(State.WebhookQueue, {Payload = payload, Url = url})
    if State.WebhookBusy then return true end
    State.WebhookBusy = true

    task.spawn(function()
        while #State.WebhookQueue > 0 and State.Running do
            local item = table.remove(State.WebhookQueue, 1)
            local payload = type(item) == "table" and item.Payload or item
            local sendUrl = type(item) == "table" and item.Url or url
            local ok, body = pcall(function()
                return HttpService:JSONEncode(payload)
            end)
            if ok then
                local req = (type(request) == "function" and request)
                    or (type(http_request) == "function" and http_request)
                    or (syn and type(syn.request) == "function" and syn.request)
                    or (http and type(http.request) == "function" and http.request)
                if req then
                    local sent, err = pcall(function()
                        return req({
                            Url = sendUrl,
                            Method = "POST",
                            Headers = {["Content-Type"] = "application/json"},
                            Body = body,
                        })
                    end)
                    if not sent then log("Webhook failed", tostring(err)) end
                else
                    local sent, err = pcall(function()
                        return HttpService:PostAsync(sendUrl, body, Enum.HttpContentType.ApplicationJson)
                    end)
                    if not sent then log("Webhook failed", tostring(err)) end
                end
            else
                log("Webhook JSON failed", tostring(body))
            end
            task.wait(0.4)
        end
        State.WebhookBusy = false
    end)

    return true
end

State.WebhookEmbedForListing = function(kind, l, extra)
    local pet = listingToPseudoPet(l or {})
    extra = type(extra) == "table" and extra or {}

    local titlePrefix = kind == "snipe" and "⚡ SNIPED" or "💰 BOOTH SALE"
    local color = kind == "snipe" and 0xEB44D5 or 0xFFB800
    local priceLabel = kind == "snipe" and "🪙 Bought For" or "🪙 Sold For"
    local userLabel = "👤 By User"
    local userValue = tostring(LocalPlayer.Name or "")
    local sellerValue = kind == "snipe" and tostring(extra.User or l.OwnerName or "") or ""
    local buyerValue = kind == "sold" and tostring(extra.User or l.BuyerName or "") or ""
    local deviceName = tostring(extra.DeviceName or CFG.Webhook.DeviceName or getgenv().nomo_device_name or getgenv().NOMO_DEVICE_NAME or "")
    local fromHistory = kind == "sold" and (type(l.History) == "table" or extra.Source == "history")
    local displayPrice = kind == "sold" and (tonumber(l.NetPrice) or tonumber(l.Price) or 0) or l.Price
    local description = kind == "snipe" and "Successful market snipe detected."
        or (fromHistory and "Booth sale confirmed from trade history." or "Booth sale inferred from booth listing data.")
    local displayKg = tonumber(pet.VisualWeight or pet.BaseWeight) or 0
    local fallbackIconUrl = "https://www.roblox.com/headshot-thumbnail/image?userId=" .. tostring(LocalPlayer.UserId) .. "&width=150&height=150&format=png"
    local iconUrl = tostring(CFG.Webhook.IconUrl or "")
    if iconUrl == "" then iconUrl = fallbackIconUrl end
    local fields = {}

    if userValue ~= "" and userValue ~= "Unknown" then
        table.insert(fields, {name = userLabel, value = userValue, inline = false})
    end
    if kind == "snipe" and sellerValue ~= "" and sellerValue ~= "Unknown" then
        table.insert(fields, {name = "👤 Seller", value = sellerValue, inline = true})
    end
    if kind == "sold" and buyerValue ~= "" and buyerValue ~= "Unknown" then
        table.insert(fields, {name = "👤 Buyer", value = buyerValue, inline = true})
    end
    if deviceName ~= "" and deviceName ~= "Unknown" then
        table.insert(fields, {name = "📱 Device", value = deviceName, inline = true})
    end
    table.insert(fields, {name = priceLabel, value = "**" .. commaNumber(displayPrice) .. " Tokens**", inline = true})
    table.insert(fields, {name = "🐾 Pet", value = tostring(pet.Name or "?"), inline = true})
    table.insert(fields, {name = "🧬 Mutation", value = tostring(pet.Mutation or "Normal"), inline = true})
    table.insert(fields, {name = "🎂 Age", value = tostring(pet.Age or "?"), inline = true})
    table.insert(fields, {name = "⚖️ BaseWeight", value = fmtKg(pet.BaseWeight), inline = true})
    table.insert(fields, {name = "📏 KG", value = fmtKg(displayKg), inline = true})
    table.insert(fields, {name = "🪙 Token Balance", value = commaNumber(getTokenBalance()) .. " Tokens", inline = true})
    table.insert(fields, {name = "🎒 Pet Inventory", value = tostring(#getOwnPetsFromData()) .. " pets", inline = true})
    table.insert(fields, {name = "🌐 Server", value = "```" .. tostring(game.PlaceId) .. ":" .. tostring(game.JobId) .. "```", inline = false})

    return {
        username = "NOMO Market",
        avatar_url = iconUrl,
        embeds = {{
            title = string.format("%s - %s [Age %s] [%.2f KG]", titlePrefix, tostring(pet.Name or "?"), tostring(pet.Age or "?"), displayKg),
            description = description,
            color = color,
            author = {name = "NOMO Market", icon_url = iconUrl},
            fields = fields,
            thumbnail = {url = iconUrl},
            footer = {text = "NOMO Market - " .. VERSION},
            timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ"),
        }},
    }
end

State.SendSoldWebhook = function(l, extra)
    if not CFG.Webhook or CFG.Webhook.Enabled ~= true or CFG.Webhook.PetSold ~= true then return false end
    l = type(l) == "table" and l or {}
    extra = type(extra) == "table" and extra or {}
    local now = os.clock()
    for id, expires in pairs(State.SentSoldWebhooks or {}) do
        if tonumber(expires) and expires < now then
            State.SentSoldWebhooks[id] = nil
        end
    end
    local id = tostring(l.ListingUUID or l.ItemId or "")
    local itemId = tostring(l.ItemId or "")
    if id ~= "" and State.SentSoldWebhooks[id] then return false end
    if itemId ~= "" and State.SentSoldWebhooks[itemId] then return false end
    local sent = State.WebhookPost(State.WebhookEmbedForListing("sold", l, extra), "sold")
    if sent and id ~= "" then
        State.SentSoldWebhooks[id] = now + 1800
    end
    if sent and itemId ~= "" then
        State.SentSoldWebhooks[itemId] = now + 1800
    end
    return sent
end

State.SendSnipeWebhook = function(match)
    if not CFG.Webhook or CFG.Webhook.Enabled ~= true or CFG.Webhook.SuccessfulSnipe ~= true then return false end
    if type(match) ~= "table" or type(match.Listing) ~= "table" then return false end
    local l = match.Listing
    local now = os.clock()
    for id, expires in pairs(State.SentSnipeWebhooks or {}) do
        if tonumber(expires) and expires < now then
            State.SentSnipeWebhooks[id] = nil
        end
    end
    local id = tostring(l.ListingUUID or l.ItemId or "")
    if id ~= "" and State.SentSnipeWebhooks[id] then return false end
    local sent = State.WebhookPost(State.WebhookEmbedForListing("snipe", l, {User = l.OwnerName}), "snipe")
    if sent and id ~= "" then
        State.SentSnipeWebhooks[id] = now + 1800
    end
    return sent
end

local function listingFromBoothHistory(history)
    if type(history) ~= "table" then return nil end
    if type(history.status) == "table" and tostring(history.status.result or "") == "Failed" then return nil end
    local seller = type(history.seller) == "table" and history.seller or {}
    local buyer = type(history.buyer) == "table" and history.buyer or {}
    if tostring(seller.userId or "") ~= tostring(LocalPlayer.UserId) then return nil end
    local item = type(history.item) == "table" and history.item or {}
    local data = type(item.data) == "table" and item.data or {}
    local itemData = type(data.ItemData) == "table" and data.ItemData or {}
    local petType = tostring(data.PetType or data.SkinID or itemData.ItemName or data.ItemName or "Unknown")
    local itemId = tostring(data.UUID or data.ItemId or data.ItemID or history.itemId or history.id or "")
    local historyId = tostring(history.id or history.listingId or history.listingUUID or itemId or "")
    if historyId == "" and itemId == "" then return nil end
    local grossPrice = tonumber(history.price) or tonumber(history.grossPrice) or 0
    local netPrice = tonumber(history.netPrice) or tonumber(history.NetPrice) or grossPrice
    return {
        ListingUUID = historyId ~= "" and historyId or itemId,
        ItemId = itemId ~= "" and itemId or historyId,
        PetType = petType,
        Price = netPrice,
        GrossPrice = grossPrice,
        NetPrice = netPrice,
        FinishTime = tonumber(history.finishTime),
        Status = type(history.status) == "table" and tostring(history.status.result or "") or "",
        OwnerName = tostring(seller.username or LocalPlayer.Name or ""),
        BuyerName = tostring(buyer.username or ""),
        Item = data,
        History = history,
    }
end

local function historyMatchesListing(historyListing, oldListing)
    if type(historyListing) ~= "table" or type(oldListing) ~= "table" then return false end
    local oldListingId = tostring(oldListing.ListingUUID or "")
    local oldItemId = tostring(oldListing.ItemId or "")
    local historyListingId = tostring(historyListing.ListingUUID or "")
    local historyItemId = tostring(historyListing.ItemId or "")
    if oldListingId ~= "" and (historyListingId == oldListingId or historyItemId == oldListingId) then return true end
    if oldItemId ~= "" and (historyItemId == oldItemId or historyListingId == oldItemId) then return true end
    if norm(historyListing.PetType) == norm(oldListing.PetType) and clampPrice(historyListing.Price) == clampPrice(oldListing.Price) then
        return true
    end
    return false
end

local function collectHistoryRows(root, out, depth)
    if type(root) ~= "table" or depth > 3 then return end
    local parsed = listingFromBoothHistory(root)
    if parsed then
        table.insert(out, parsed)
        return
    end
    for k, v in pairs(root) do
        if type(v) == "table" and (type(k) == "number" or k == "History" or k == "history" or k == "Data" or k == "data" or k == "Result" or k == "result" or k == "Entries" or k == "entries" or k == "Sales" or k == "sales") then
            collectHistoryRows(v, out, depth + 1)
        end
    end
end

State.FetchBoothHistorySales = function(force)
    local now = os.clock()
    if not force and type(State.BoothHistoryCache) == "table" and now - (State.LastBoothHistoryFetchAt or 0) < 8 then
        return State.BoothHistoryCache
    end
    State.LastBoothHistoryFetchAt = now
    local FetchHistory = BoothRemotes:FindFirstChild("FetchHistory")
    if not FetchHistory or type(FetchHistory.InvokeServer) ~= "function" then
        return State.BoothHistoryCache or {}
    end
    local ok, result = pcall(function()
        return FetchHistory:InvokeServer()
    end)
    if not ok then
        dlog("FetchHistory failed", tostring(result))
        return State.BoothHistoryCache or {}
    end
    local rows = {}
    collectHistoryRows(result, rows, 0)
    State.BoothHistoryCache = rows
    return rows
end

State.FindHistorySaleForListing = function(oldListing)
    for _, row in ipairs(State.FetchBoothHistorySales(true)) do
        if historyMatchesListing(row, oldListing) then
            return row
        end
    end
    return nil
end

State.Sales = {seen={}, sold=0, net=0, unknown=0, started=os.time(), stock={}}

function State.RecordSale(listing)
    local sales = State.Sales
    local id = tostring(listing.ListingUUID or "")
    local status = string.lower(tostring(listing.Status or ""))
    local history = listing.History or {}
    if type(history.status) == "string" then status = history.status:lower() end
    if status ~= "success" and status ~= "successful" and status ~= "completed" and status ~= "sold" then
        return false
    end
    local stamp = listing.FinishTime
    if stamp and stamp > 1e12 then stamp = stamp / 1000 end
    if id == "" or sales.seen[id] or (stamp and stamp > 1e9 and stamp < sales.started) then return false end
    sales.seen[id] = true
    sales.sold = sales.sold + 1
    local net = tonumber(history.netPrice or history.NetPrice)
    if net and net >= 0 and net < math.huge then
        sales.net = sales.net + net
    else
        sales.unknown = sales.unknown + 1
    end
    return true
end

function State.SalesLine()
    local s = State.Sales
    local suffix = s.unknown > 0 and (" • " .. s.unknown .. " payouts unknown") or ""
    return s.sold .. " sold • " .. s.net .. " net tokens" .. suffix
end

function State.CheckStock(kind, scan)
    local stock = State.Sales.stock
    local row = stock[kind] or {empty=0}
    stock[kind] = row
    row.at = os.clock()
    row.count = #scan.Candidates
    local cap = tonumber(CFG.Seller.BoothCap) or 50
    local blocked = scan.Unavailable or #scan.Filters == 0 or (cap > 0 and scan.Listed >= cap)
    for _, skipped in ipairs(scan.Skipped) do
        local why = skipped.Reason or ""
        if why:find("cap", 1, true) or why:find("price", 1, true) or why == "booth full" then
            blocked = true
            break
        end
    end
    row.empty = not blocked and row.count == 0 and row.empty + 1 or 0
    row.unavailable = scan.Unavailable
    if row.empty == 2 then log("Restock check", kind, "no eligible items in two scans") end
end

function State.StockLine(kind)
    if not CFG.Seller.Enabled or not CFG.Seller.AutoList or CFG.Seller.PreviewOnly
        or (kind == "fruit" and not (CFG.Fruit.Enabled and CFG.Fruit.AutoList)) then
        State.Sales.stock[kind] = nil
        return "Off", false
    end
    local row = State.Sales.stock[kind]
    if not row or row.unavailable then return "Unknown", false end
    if os.clock() - row.at > math.max(120, 3 * (tonumber(CFG.Seller.ScanInterval) or 15)) then
        row.empty = 0
        return "Stale", false
    end
    if row.empty >= 2 then return "Check restock", true end
    return row.count .. " eligible", false
end

function State.SummaryTick()
    local s = State.Sales
    local hook = CFG.Webhook
    if hook.Enabled ~= true or hook.HourlySummary ~= true then s.due = nil return end
    local now = os.clock()
    s.due = s.due or now + 3600
    if now < s.due then return end
    s.due = now + 3600
    local text = State.SalesLine() .. "\nLast scan • Pets " .. State.StockLine("pet")
        .. " • Fruit " .. State.StockLine("fruit")
    local sent = State.WebhookPost({embeds={{title="Market session • " .. LocalPlayer.Name,
        description=text}}}, "sold")
    if not sent then log("Hourly summary skipped", "Check the booth sale webhook URL") end
end

State.ConnectBoothHistory = function()
    if State.BoothHistoryConnected then return end
    local AddToHistory = BoothRemotes:FindFirstChild("AddToHistory")
    if not AddToHistory or not AddToHistory.OnClientEvent then return end
    State.BoothHistoryConnected = true
    State.Connect(AddToHistory.OnClientEvent, function(history)
        local listing = listingFromBoothHistory(history)
        if not listing then return end
        local buyer = type(history.buyer) == "table" and history.buyer or {}
        local buyerName = tostring(buyer.username or "")
        State.RecordSale(listing)
        local sent = State.SendSoldWebhook(listing, {User = buyerName, Source = "history"})
        local historyId = tostring(listing.ListingUUID or listing.ItemId or "")
        if historyId ~= "" then State.PendingSoldConfirmations[historyId] = nil end
        local historyItemId = tostring(listing.ItemId or "")
        if historyItemId ~= "" then State.PendingSoldConfirmations[historyItemId] = nil end
        table.insert(State.BoothHistoryCache, 1, listing)
        State.InvalidateListingCache()
        if sent then
            log("History sold webhook", tostring(listing.PetType), tostring(listing.Price), tostring(listing.ListingUUID))
        end
    end)
    log("Booth history sale listener connected")
end
State.ConnectBoothHistory()

-- V17.8: sale-history confirmation must never block the 1s automation loop.
-- FetchHistory is a RemoteFunction and can yield unpredictably. Confirm suspected
-- sales in a worker; a bounded delayed fallback infers the sale if history never
-- returns. SendSoldWebhook's existing ListingUUID/ItemId dedupe prevents doubles.
State.QueueSoldConfirmation = function(oldListing)
    if type(oldListing) ~= "table" then return false end
    local id = tostring(oldListing.ListingUUID or oldListing.ItemId or "")
    if id == "" then return false end
    if State.PendingSoldConfirmations[id] then return false end

    local token = tostring(os.clock()) .. ":" .. id
    State.PendingSoldConfirmations[id] = token

    task.spawn(function()
        local ok, historySale = pcall(State.FindHistorySaleForListing, oldListing)
        if not State.Running then return end
        if State.PendingSoldConfirmations[id] ~= token then return end
        if ok and type(historySale) == "table" then
            State.SendSoldWebhook(historySale, {User = historySale.BuyerName, Source = "history"})
            State.PendingSoldConfirmations[id] = nil
            log("Webhook sold confirmed by history", tostring(historySale.PetType), tostring(historySale.Price), id)
        end
    end)

    task.delay(5, function()
        if not State.Running then return end
        if State.PendingSoldConfirmations[id] ~= token then return end

        -- One fresh booth read happens only in this background fallback. If the
        -- listing reappeared, it was a transient cache miss rather than a sale.
        local stillMissing = true
        local okCurrent, currentListings = pcall(function()
            return getMyListings(true, true)
        end)
        if okCurrent and type(currentListings) == "table" then
            for _, currentListing in ipairs(currentListings) do
                local currentId = tostring(currentListing.ListingUUID or currentListing.ItemId or "")
                if currentId == id then
                    stillMissing = false
                    break
                end
            end
        end

        if stillMissing then
            local sent = State.SendSoldWebhook(oldListing, {Source = "inferred"})
            if sent then
                log("Webhook sold inferred", tostring(oldListing.PetType), tostring(oldListing.Price), id)
            end
        else
            log("Sold fallback cancelled", tostring(oldListing.PetType), id, "listing reappeared")
        end
        State.PendingSoldConfirmations[id] = nil
    end)
    return true
end

State.TrackSoldListings = function(myListings)
    local now = os.clock()
    local current = {}
    for _, l in ipairs(myListings or {}) do
        local id = tostring(l.ListingUUID or "")
        if id ~= "" then current[id] = l end
    end

    for id, expires in pairs(State.ManualRemoveUUIDs or {}) do
        if tonumber(expires) and expires < now then
            State.ManualRemoveUUIDs[id] = nil
        end
    end

    if State.KnownMyListingsReady then
        for id, oldListing in pairs(State.KnownMyListings or {}) do
            if not current[id] and not State.ManualRemoveUUIDs[id] then
                local missing = State.MissingMyListings[id]
                if missing and now - (tonumber(missing.At) or now) >= 8 then
                    local listing = missing.Listing or oldListing
                    State.QueueSoldConfirmation(listing)
                    State.MissingMyListings[id] = nil
                else
                    State.MissingMyListings[id] = {At = now, Listing = oldListing}
                end
            end
        end
    end

    for id in pairs(current) do
        State.MissingMyListings[id] = nil
    end

    for id, missing in pairs(State.MissingMyListings or {}) do
        if tonumber(missing.At) and now - missing.At > 45 then
            State.MissingMyListings[id] = nil
        elseif missing.Listing and not current[id] then
            current[id] = missing.Listing
        end
    end

    State.KnownMyListings = current
    State.KnownMyListingsReady = true
end

local function findFilterForListing(l, filters, requirePrice)
    local pseudo = listingToPseudoPet(l)
    local f = findFilter(pseudo, filters)
    if not f then return nil, pseudo, "no filter" end

    if requirePrice then
        local listingPrice = clampPrice(l.Price)
        local filterPrice = clampPrice(f.Price)
        if not listingPrice or not filterPrice or listingPrice ~= filterPrice then
            return nil, pseudo, "wrong price"
        end
    end

    return f, pseudo, nil
end

local function countMyGoodListingsByFilter(filters, myListings)
    filters = filters or getFilters()
    local counts = {}

    for _, l in ipairs(myListings or getMyListings()) do
        local f = findFilterForListing(l, filters, true)
        if f then
            local key = filterKey(f)
            counts[key] = (counts[key] or 0) + 1
        end
    end

    return counts
end

local function buildCandidates()
    local perfStarted = os.clock()
    local pets, unavailable = getOwnPetsFromData()
    local filters = getFilters()
    local counts, chosenName, chosenFilter = {}, {}, {}
    local myListings = getMyListings(false)
    local currentBoothListings = #myListings
    local alreadyListedByFilter = countMyGoodListingsByFilter(filters, myListings)
    for _, p in ipairs(pets) do counts[p.NameNorm] = (counts[p.NameNorm] or 0) + 1 end

    local candidates, skipped = {}, {}
    for _, pet in ipairs(pets) do
        local reason, f = nil, nil
        if CFG.Seller.SkipFavorited and pet.Favorited then
            reason = "favorited"
        elseif CFG.Seller.SkipLocked and pet.Locked then
            reason = "trade locked"
        elseif pet.AlreadyListed then
            reason = "already listed"
        end

        if not reason then
            f = findFilter(pet, filters)
            if not f then reason = "no filter"
            elseif not f.Price then reason = "filter no price" end
        end

        if not reason then
            local boothCap = tonumber(CFG.Seller.BoothCap) or 50
            local remainingBoothSlots = math.max(0, boothCap - currentBoothListings)

            local key = filterKey(f)
            local currentListed = alreadyListedByFilter[key] or 0
            local nameChosen = chosenName[pet.NameNorm] or 0
            local filterChosen = chosenFilter[key] or 0
            local maxListed = tonumber(f.MaxListedPet) or 0

            local allowed = remainingBoothSlots
            if maxListed > 0 then
                allowed = math.min(allowed, math.max(0, maxListed - currentListed))
            end

            if remainingBoothSlots <= 0 then
                reason = "booth full"
            elseif maxListed > 0 and currentListed >= maxListed then
                reason = "filter cap reached"
            elseif nameChosen >= allowed then
                reason = "filter / booth cap"
            elseif filterChosen >= allowed then
                reason = "filter / booth cap"
            else
                chosenName[pet.NameNorm] = nameChosen + 1
                chosenFilter[key] = filterChosen + 1
                table.insert(candidates, {Pet = pet, Filter = f, TotalOwned = counts[pet.NameNorm] or 0, Allowed = allowed})
            end
        end

        if reason then table.insert(skipped, {Pet = pet, Reason = reason}) end
    end

    local scan = {Pets = pets, Filters = filters, Candidates = candidates, Skipped = skipped, Listed = currentBoothListings, Unavailable = unavailable}
    State.LastScan = scan
    State.PerfRecord("Pet scan", perfStarted)
    return scan
end

local function summarizeCandidateSkips(scan)
    local counts = {}
    local order = {}
    for _, item in ipairs((scan and scan.Skipped) or {}) do
        local reason = tostring(item and item.Reason or "unknown")
        if counts[reason] == nil then
            table.insert(order, reason)
            counts[reason] = 0
        end
        counts[reason] += 1
    end

    table.sort(order, function(a, b)
        return (counts[a] or 0) > (counts[b] or 0)
    end)

    local parts = {}
    for i, reason in ipairs(order) do
        if i > 4 then break end
        table.insert(parts, reason .. "=" .. tostring(counts[reason] or 0))
    end

    local sample = "-"
    for _, item in ipairs((scan and scan.Skipped) or {}) do
        if item and item.Pet and item.Pet.Name then
            sample = tostring(item.Pet.Name) .. ":" .. tostring(item.Reason or "unknown")
            break
        end
    end

    return table.concat(parts, ", "), sample
end

local function reportNoListingCandidates(scan)
    if not scan or #scan.Candidates > 0 then return end
    local now = os.clock()
    local summary, sample = summarizeCandidateSkips(scan)
    local sig = table.concat({
        tostring(#(scan.Pets or {})),
        tostring(#(scan.Filters or {})),
        tostring(summary),
        tostring(sample),
    }, "|")
    if State.LastAutoListNoCandidateSig == sig and now - (State.LastAutoListNoCandidateAt or 0) < 20 then
        return
    end
    State.LastAutoListNoCandidateSig = sig
    State.LastAutoListNoCandidateAt = now
    log(
        "AutoList no candidates",
        "pets=" .. tostring(#(scan.Pets or {})),
        "filters=" .. tostring(#(scan.Filters or {})),
        summary ~= "" and summary or "no skip data",
        "sample=" .. tostring(sample)
    )
end

local function cleanupTimes(arr)
    local fresh = {}
    local now = os.clock()
    for _, t in ipairs(arr) do
        if now - t <= 60 then table.insert(fresh, t) end
    end
    return fresh
end

local function canListNow()
    State.ListTimes = cleanupTimes(State.ListTimes)
    if #State.ListTimes >= (tonumber(CFG.Seller.MaxListPerMinute) or 6) then return false, "max/min" end
    local serverWait = createWaitRemaining()
    if serverWait > 0 then
        return false, "server wait " .. string.format("%.2fs", serverWait)
    end
    if os.clock() - (State.LastListAt or 0) < (tonumber(CFG.Seller.ListCooldown) or 0) then return false, "cooldown" end
    return true
end

function State.MarketSessionReady()
    return State.IsCurrent() and game:IsLoaded() and LocalPlayer.Parent == Players
end

-- Reserve the UUID across yielding calls. A transport error may arrive after a
-- successful write, so reconcile against the booth before allowing another try.
function State.CreateChecked(kind, item, price, filter, verify)
    local id = tostring(item.UUID)
    local amount = clampPrice(price)
    if id == "" or not amount then return false, "invalid listing" end
    if State.PendingListUUIDs[id] then return false, "pending" end
    if not State.MarketSessionReady() then return false, "inactive session" end
    State.PendingListUUIDs[id] = math.huge
    State.LastListAt = os.clock()
    table.insert(State.ListTimes, State.LastListAt)
    local ok, result = pcall(function()
        return CreateListing:InvokeServer(kind, id, amount)
    end)
    State.InvalidateListingCache()
    if not State.MarketSessionReady() then
        markPendingList(id)
        return false, "inactive session"
    end
    if ok and result == false then
        clearPendingList(id)
        if (os.clock() - (tonumber(State.LastCreateWaitSignal) or 0)) < 1.5 then
            registerCreateWait("CreateListing returned false")
            return false, "server wait"
        end
        log("Listing rejected", item.Name, id)
        return false, "rejected"
    end
    local unknown = not ok or result ~= true
    local checked, verified, info = pcall(verify, item, price, filter, unknown)
    if not checked or not verified or not State.MarketSessionReady() then
        State.PendingListUUIDs[id] = os.clock() + math.max(60, tonumber(CFG.Seller.PendingListCooldown) or 0)
        log("Listing unconfirmed", item.Name, id, tostring(checked and info or verified))
        return false, "unconfirmed"
    end
    if info == "verify off" then markPendingList(id) end
    State.ListedThisSession = (State.ListedThisSession or 0) + 1
    registerCreateSuccess()
    log("Listing", item.Name, amount, info == "verify off" and "accepted" or "verified")
    return true, info == "verify off" and "accepted" or "verified"
end

local function verifyListingAfterList(pet, price, f, unknown)
    if not unknown and not CFG.Seller.VerifyAfterList then
        return true, "verify off"
    end

    local targetId = tostring(pet and pet.UUID or "")
    local targetPrice = clampPrice(price)
    local attempts = math.max(1, toInt(CFG.Seller.VerifyAfterListAttempts) or 4)
    local delay = tonumber(CFG.Seller.VerifyAfterListDelay) or 0.75

    for attempt = 1, attempts do
        task.wait(delay)
        if not State.MarketSessionReady() then return false, "inactive session" end
        local listing = findMyListingByItem(targetId, true, true)
        if not State.MarketSessionReady() then return false, "inactive session" end
        if listing and clampPrice(listing.Price) == targetPrice then
            if type(f) == "table" then
                local matched = findFilterForListing(listing, {f}, true)
                if not matched then
                    log("UNSAFE listing verified mismatch, removing", tostring(listing.PetType), "price", tostring(listing.Price), "uuid", tostring(listing.ListingUUID))
                    removeListingUUID(listing.ListingUUID)
                    clearPendingList(targetId)
                    return false, "verified listing failed exact filter check"
                end
            end
            clearPendingList(targetId)
            return true, listing
        end

        local wrongPrice = listing
        if wrongPrice and clampPrice(wrongPrice.Price) then
            log("UNSAFE listing wrong price, removing", tostring(wrongPrice.PetType), "expected", tostring(targetPrice), "got", tostring(wrongPrice.Price), "uuid", tostring(wrongPrice.ListingUUID))
            removeListingUUID(wrongPrice.ListingUUID)
            clearPendingList(targetId)
            return false, "listed at wrong price"
        end
    end

    return false, "not found in booth data"
end

local function listPet(pet, price, boothReady, f)
    if not pet or not pet.UUID then
        return false, "missing pet uuid"
    end

    local petUUID = tostring(pet.UUID)
    expireMap(State.PendingListUUIDs)
    if State.PendingListUUIDs[petUUID] then
        log("Listing blocked", tostring(pet.Name or petUUID), "already pending")
        return false, "pending"
    end

    local sessionOk, sessionWhy = canListSession()
    if not sessionOk then
        log("Listing blocked", sessionWhy)
        return false, sessionWhy
    end

    if CFG.Seller.RequireBoothBeforeList and not boothReady and not ensureBoothForListing() then
        return false, "no booth"
    end

    local guardOk, freshPet, guardWhy = validateListCandidate(pet, f, price)
    if not guardOk then
        log("Listing blocked by safety", tostring(pet.Name or petUUID), tostring(guardWhy))
        return false, guardWhy
    end
    pet = freshPet or pet

    if findMyListingByItem(petUUID, true, true) then return false, "already listed" end
    return State.CreateChecked("Pet", pet, price, f, verifyListingAfterList)
end

-- Passive monitoring only. Never release a booth lock or replay a request.
State.SellerHealth = {pet={}, fruit={}}

function State.SellerStep(kind, message, grace)
    local row = State.SellerHealth[kind]
    row.message = message
    row.deadline = os.clock() + 120 + (tonumber(grace) or 0)
    State.SellerHealth.active = kind
end

function State.SellerScan(kind, scan)
    local row = State.SellerHealth[kind]
    if #scan.Candidates > 0 then
        State.SellerStep(kind, "Checking booth")
        return
    end
    row.failures = 0
    local idle = "No eligible items"
    if #scan.Filters == 0 then idle = "No filters"
    elseif #(scan.Pets or scan.Fruits or {}) == 0 then idle = "No inventory data or items"
    elseif #(State.LastMyListings or {}) >= (tonumber(CFG.Seller.BoothCap) or 50)
        and (tonumber(CFG.Seller.BoothCap) or 50) > 0 then idle = "Booth full" end
    State.SellerStep(kind, idle)
end

function State.SellerResult(kind, name, ok, reason)
    local row = State.SellerHealth[kind]
    local waiting = reason == "pending" or reason == "server wait" or reason == "booth full"
        or reason == "already listed"
    if ok then
        row.failures = 0
    elseif not waiting then
        row.failures = (row.failures or 0) + 1
        row.lastFailure = tostring(reason) .. " • " .. tostring(name)
        log("Seller", kind, tostring(name), tostring(reason), "failures", row.failures)
    end
    State.SellerStep(kind, tostring(reason or "unknown result") .. " • " .. tostring(name), CFG.Seller.ListCooldown)
end

function State.SellerReport(kind)
    local health = State.SellerHealth
    local row = health[kind]
    if not CFG.Seller.Enabled or not CFG.Seller.AutoList then return "Off", false end
    if CFG.Seller.PreviewOnly then return "Preview", false end
    if kind == "fruit" and not (CFG.Fruit.Enabled and CFG.Fruit.AutoList) then return "Off", false end
    local now = os.clock()
    if health.active == kind and now >= row.deadline then
        return "Stalled • " .. row.message, true
    end
    if not health.active and health.tick and now-health.tick > 120 + (tonumber(CFG.Seller.ScanInterval) or 15) then
        return "Scan overdue", true
    end
    if (row.failures or 0) >= 3 then
        return tostring(row.failures) .. " failures • " .. row.lastFailure, true
    end
    return row.message or "Waiting for scan", false
end

local function autoList(scan)
    if CFG.Seller.PreviewOnly or not CFG.Seller.AutoList then return end

    scan = scan or buildCandidates()
    reportNoListingCandidates(scan)
    -- V17.5: no candidate means there is nothing to list, so do not perform
    -- any booth ownership/network check on this tick.
    State.CheckStock("pet", scan)
    State.SellerScan("pet", scan)
    if #scan.Candidates == 0 then return end

    local boothReady = ensureBoothForListing()
    if not boothReady then State.SellerStep("pet", "No booth")
        log("AutoList blocked", "no booth")
        return
    end

    local i = 1
    while i <= #scan.Candidates and (not State.IsCurrent or State.IsCurrent()) do
        local c = scan.Candidates[i]
        local serverWait = createWaitRemaining()
        if serverWait > 0 then State.SellerStep("pet", "Server wait", serverWait)
            task.wait(math.min(serverWait, 1))
            continue
        end

        local can, why = canListNow()
        if not can then State.SellerStep("pet", why)
            if os.clock() - (State.LastAutoListWaitLogAt or 0) >= 10 then
                State.LastAutoListWaitLogAt = os.clock()
                log("AutoList waiting", tostring(why))
            end
            break
        end
        State.SellerStep("pet", "Listing " .. tostring(c.Pet.Name))
        local ok, whyList = listPet(c.Pet, c.Filter.Price, true, c.Filter)
        State.SellerResult("pet", c.Pet.Name, ok, whyList)
        if ok then
            i += 1
        elseif whyList == "server wait" then
            task.wait(math.min(math.max(createWaitRemaining(), 0.15), 1))
        else
            i += 1
        end

        local waitTime = tonumber(CFG.Seller.ListCooldown) or 0
        if waitTime > 0 then task.wait(waitTime) else task.wait() end
    end
end

local function listOnce(maxCount)
    maxCount = toInt(maxCount) or CFG.Seller.ListOnceMax or 50
    local boothReady = ensureBoothForListing()
    if not boothReady then
        log("List until booth full blocked", "no booth")
        return 0
    end

    local scan = buildCandidates()
    local done = 0

    log("List until booth full started", "max=" .. tostring(maxCount), "candidates=" .. tostring(#scan.Candidates))

    local i = 1
    while i <= #scan.Candidates and (not State.IsCurrent or State.IsCurrent()) do
        local c = scan.Candidates[i]
        if done >= maxCount then break end

        local serverWait = createWaitRemaining()
        if serverWait > 0 then
            task.wait(math.min(serverWait, 1))
            continue
        end

        local can, why = canListNow()
        if not can then
            log("List Once paused", tostring(why))
            break
        end

        local ok, whyList = listPet(c.Pet, c.Filter.Price, true, c.Filter)
        if ok then
            done += 1
            i += 1
        elseif whyList == "server wait" then
            task.wait(math.min(math.max(createWaitRemaining(), 0.15), 1))
        else
            i += 1
        end

        local waitTime = tonumber(CFG.Seller.ListCooldown) or 0
        if waitTime > 0 then task.wait(waitTime) else task.wait() end
    end

    log("List until booth full done", done)
    return done
end

local function rebuildBooth()
    local restoreAutoList = CFG.Seller.AutoList == true
    if restoreAutoList then
        CFG.Seller.AutoList = false
        log("Rebuild Booth paused Auto List")
    end

    log("Rebuild Booth started", "remove old listings first")
    removeAllMyListings(CFG.Listings.RemoveAllMax or 50)

    task.wait(1)

    local maxCount = tonumber(CFG.Seller.BoothCap) or 50
    log("Rebuild Booth listing", "max=" .. tostring(maxCount))
    local done = listOnce(maxCount)

    log("Rebuild Booth done", "listed=" .. tostring(done), "booth=" .. tostring(#getMyListings()) .. "/" .. tostring(CFG.Seller.BoothCap or 50))
    if restoreAutoList then
        CFG.Seller.AutoList = true
        State.LastSellerScanAt = os.clock()
        log("Rebuild Booth restored Auto List")
    end
    return done
end

local function smartRebuildBoothUnlocked()
    local restoreAutoList = CFG.Seller.AutoList == true
    if restoreAutoList then
        CFG.Seller.AutoList = false
        log("Smart Rebuild paused Auto List")
    end

    local filters = getFilters()
    local my = getMyListings()
    local keepCounts = {}
    local removeList = {}
    local kept = 0

    log("Smart Rebuild started", "my=" .. tostring(#my), "filters=" .. tostring(#filters))

    for _, l in ipairs(my) do
        local f, pseudo, why = findFilterForListing(l, filters, true)
        local removeReason = why

        if f then
            local key = filterKey(f)
            local cap = tonumber(f.MaxListedPet) or 0
            local current = keepCounts[key] or 0

            if cap > 0 and current >= cap then
                removeReason = "over filter cap"
            else
                keepCounts[key] = current + 1
                kept += 1
                removeReason = nil
            end
        end

        if removeReason then
            table.insert(removeList, {
                Listing = l,
                Reason = removeReason,
            })
        end
    end

    log("Smart Rebuild keep/remove", "keep=" .. tostring(kept), "remove=" .. tostring(#removeList))

    local removed = 0
    for _, r in ipairs(removeList) do
        if State.IsCurrent and not State.IsCurrent() then break end
        local l = r.Listing
        log("Smart remove", tostring(l.PetType), "price", tostring(l.Price), "|", tostring(r.Reason))
        if removeListingUUID(l.ListingUUID) then
            removed += 1
        end
        task.wait(tonumber(CFG.Listings.RemoveCooldown) or 1.2)
    end

    if removed > 0 then
        task.wait(1)
    end

    local boothCap = tonumber(CFG.Seller.BoothCap) or 50
    if State.IsCurrent and not State.IsCurrent() then
        log("Smart Rebuild stopped", "script reloaded")
        return {Kept = kept, Removed = removed, Listed = 0, Booth = 0, Stale = true}
    end
    local current = #getMyListings()
    local missing = math.max(0, boothCap - current)
    local listed = 0

    if missing > 0 then
        log("Smart Rebuild fill missing", tostring(missing), "slots")
        listed = listOnce(missing)
    else
        log("Smart Rebuild booth already full/capped")
    end

    log("Smart Rebuild done", "kept=" .. tostring(kept), "removed=" .. tostring(removed), "listed=" .. tostring(listed), "booth=" .. tostring(#getMyListings()) .. "/" .. tostring(boothCap))
    if restoreAutoList then
        CFG.Seller.AutoList = true
        State.LastSellerScanAt = os.clock()
        log("Smart Rebuild restored Auto List")
    end
    return {
        Kept = kept,
        Removed = removed,
        Listed = listed,
        Booth = #getMyListings(),
    }
end

-- V17.9: every Smart Rebuild path (manual/startup/hourly/config refresh) shares
-- the same booth-mutation owner as AutoSeller. This prevents remove/relist races.
local function smartRebuildBooth()
    local owner = "smart-rebuild:" .. tostring(os.clock())
    local locked, heldBy = State.BeginBoothMutation(owner)
    if not locked then
        log("Smart Rebuild skipped", "booth mutation busy", tostring(heldBy or "unknown"))
        return {Skipped = true, Reason = "booth mutation busy"}
    end
    local ok, result = pcall(smartRebuildBoothUnlocked)
    State.EndBoothMutation(owner)
    if not ok then error(result) end
    return result
end

--//====================================================--
--// Sniper data-table dry run
--//====================================================--

local function addWatch(pet, maxPrice)
    local exactPet = resolveExactPetName(pet)
    if CFG.Sniper.RequireExactPetName and not exactPet then
        log("Sniper watch blocked", "unknown pet name:", tostring(pet), "| select from dropdown")
        return false
    end

    local price = clampPrice(maxPrice)
    if (not price or price <= 0) and not CFG.Sniper.AllowNoMaxPrice then
        log("Sniper watch blocked", "max price required for safety")
        return false
    end

    CFG.Sniper.Watchlist = CFG.Sniper.Watchlist or {}
    CFG.Sniper.Watchlist[tostring(exactPet or pet)] = {
        MaxPrice = price or 0,
        MinWeight = toNumber(CFG.Sniper.MinWeight) or 0,
        MaxWeight = toNumber(CFG.Sniper.MaxWeight),
        WeightMode = CFG.Sniper.WeightMode or "Base",
        MaxMatchesPerPet = 0,
    }
    local ok = State.SaveSniperWatchlist()
    log("Added sniper watch", tostring(exactPet or pet), "max", tostring(price or 0), "saved=" .. tostring(ok))
    return true
end

local function clearWatch()
    CFG.Sniper.Watchlist = {}
    local ok = State.SaveSniperWatchlist()
    log("Cleared sniper watchlist", "saved=" .. tostring(ok))
end

local function getSniperFilterPath()
    return joinConfigPath(getConfigFolder(), "sniper_filters.json")
end

State.SaveSniperWatchlist = function()
    local data = { version = 1, sniper = {} }
    for name, cfg in pairs(CFG.Sniper.Watchlist or {}) do
        table.insert(data.sniper, {
            pet = tostring(name),
            price = type(cfg) == "table" and (cfg.MaxPrice or cfg.maxPrice or cfg.Price or cfg.price) or cfg,
            weightMode = type(cfg) == "table" and tostring(cfg.WeightMode or cfg.weightMode or CFG.Sniper.WeightMode or "Base") or tostring(CFG.Sniper.WeightMode or "Base"),
            minKg = type(cfg) == "table" and (toNumber(cfg.MinWeight or cfg.minWeight or cfg.MinKG or cfg.minKG or cfg.minKg or cfg.MinBaseWeight) or 0) or 0,
            maxKg = type(cfg) == "table" and toNumber(cfg.MaxWeight or cfg.maxWeight or cfg.MaxKG or cfg.maxKG or cfg.maxKg or cfg.MaxBaseWeight) or nil,
            priority = type(cfg) == "table" and toInt(cfg.Priority or cfg.priority) or nil,
        })
    end
    return saveJson(getSniperFilterPath(), data)
end

local function extractSniperWatchSource(data)
    if type(data) ~= "table" then
        return nil, nil, false
    end

    -- V17.13: presence is authoritative even when the table is empty. This lets
    -- remote/local `sniper = {}` mean CLEAR, rather than falling back to stale watches.
    if type(data.sniper) == "table" then
        return data.sniper, "sniper", true
    end
    if type(data.Sniper) == "table" and type(data.Sniper.Watchlist) ~= "table" then
        return data.Sniper, "sniper", true
    end

    if type(data.Watchlist) == "table" then
        return data.Watchlist, "legacy-watchlist", true
    end
    if type(data.watchlist) == "table" then
        return data.watchlist, "legacy-watchlist", true
    end

    return nil, nil, false
end

local function importSniperWatchlist(path, dataOverride, quiet)
    path = tostring(path or getSniperFilterPath())
    local data = type(dataOverride) == "table" and dataOverride or readJson(path)
    local source, usedId, authoritative = extractSniperWatchSource(data)
    if type(source) ~= "table" then
        if not quiet then
            log("Sniper config import failed", "no sniper entries", path)
        end
        return false, 0
    end

    local imported, skipped = 0, 0
    local nextWatch = {}

    local function addImportedWatch(name, cfg)
        name = tostring(name or "")
        if name == "" then
            skipped += 1
            return
        end

        local exactPet = resolveExactPetName(name)
        if CFG.Sniper.RequireExactPetName and not exactPet then
            skipped += 1
            log("Sniper config skipped", "unknown pet:", name)
            return
        end

        local maxPrice = cfg
        if type(cfg) == "table" then
            maxPrice = cfg.MaxPrice or cfg.maxPrice or cfg.Price or cfg.price
        end

        local price = clampPrice(maxPrice)
        if (not price or price <= 0) and not CFG.Sniper.AllowNoMaxPrice then
            skipped += 1
            log("Sniper config skipped", tostring(exactPet or name), "bad max price")
            return
        end

        local minWeight, maxWeight, weightMode
        if type(cfg) == "table" then
            minWeight = toNumber(cfg.MinWeight or cfg.minWeight or cfg.MinKG or cfg.minKG or cfg.minKg or cfg.MinBaseWeight) or 0
            maxWeight = toNumber(cfg.MaxWeight or cfg.maxWeight or cfg.MaxKG or cfg.maxKG or cfg.maxKg or cfg.MaxBaseWeight)
            weightMode = tostring(cfg.WeightMode or cfg.weightMode or CFG.Sniper.WeightMode or "Base")
        end
        weightMode = weightMode:gsub("%s+", "")
        if weightMode == "BaseWeight" or weightMode == "BaseKG" then weightMode = "Base" end
        if weightMode == "VisualWeight" or weightMode == "DisplayWeight" or weightMode == "VisualKG" then weightMode = "Visual" end
        if weightMode ~= "Visual" then weightMode = "Base" end

        nextWatch[tostring(exactPet or name)] = {
            MaxPrice = price or 0,
            MinWeight = minWeight or 0,
            MaxWeight = maxWeight,
            WeightMode = weightMode,
            MaxMatchesPerPet = 0,
            Priority = type(cfg) == "table" and toInt(cfg.Priority or cfg.priority) or nil,
        }
        imported += 1
    end

    for key, cfg in pairs(source) do
        if type(key) == "number" and type(cfg) == "table" then
            addImportedWatch(cfg.Pet or cfg.pet or cfg.Name or cfg.name, cfg)
        else
            addImportedWatch(key, cfg)
        end
    end

    -- An explicit source replaces the old watchlist even when zero valid entries
    -- remain. Fail-closed is safer than silently retaining an old buy target.
    if authoritative then
        CFG.Sniper.Watchlist = nextWatch
        if imported <= 0 then
            log("Sniper config cleared", "id", tostring(usedId), "skipped", tostring(skipped), path)
        else
            log("Sniper config imported", tostring(imported), "watch(es)", "skipped", tostring(skipped), "id", tostring(usedId), path)
        end
        return true, imported, true
    end

    return false, 0, false
end

State.ReloadSniperConfig = function()
    local sharedData, sharedSource = getSharedConfig(false, false)
    if type(sharedData) == "table" then
        local ok, count, authoritative = importSniperWatchlist("shared:" .. tostring(sharedSource or "config"), sharedData, true)
        if ok and authoritative then
            log("Shared sniper config loaded", tostring(count or 0) .. " watch(es)", tostring(sharedSource or "config"))
            return true
        end
    end

    local path = getSniperFilterPath()
    local ok, count, authoritative = importSniperWatchlist(path)
    if ok and authoritative then
        return true
    end

    local fallback = "Nomo/sniper_filters.json"
    if path ~= fallback then
        local fbOk, fbCount, fbAuthoritative = importSniperWatchlist(fallback)
        if fbOk and fbAuthoritative then
            CFG.Seller.ListingFilterPath = "Nomo"
            State.PendingRuntimeDefaultsSave = true
            log("Sniper config fallback", fallback, tostring(fbCount or 0) .. " watch(es)")
            return true
        end
    end

    return false
end

State.ReloadRemoteConfig = function(forceFresh, ignoreBackoff)
    if State.IsCurrent and not State.IsCurrent() then return false, false end
    local sharedData, sharedSource, changed = getSharedConfig(forceFresh == true, ignoreBackoff == true)
    if State.IsCurrent and not State.IsCurrent() then
        log("Shared config refresh discarded", "script reloaded while request was in flight")
        return false, false
    end
    if type(sharedData) ~= "table" then
        log("Shared config refresh", tostring(sharedSource or "no data"))
        return false, false
    end

    -- Fresh fetch succeeded but content is identical: only cache timestamp changed.
    -- Do NOT re-apply filters, rewrite local files, reset scans, or trigger Smart Rebuild.
    if forceFresh == true and changed == false then
        log("Shared config unchanged", tostring(sharedSource or "cache"), "no apply/rebuild")
        return true, false
    end

    local listingOk, listingCount = applyRemoteConfig(sharedData)
    if listingOk then
        State.RemoteConfigApplied = true
        State.LastFilterPath = getFilterPath()
        State.LastFilterLoadAt = os.clock()
    end
    local sniperOk, sniperCount, sniperAuthoritative = importSniperWatchlist("shared:" .. tostring(State.SharedConfigSource or "config"), sharedData, true)
    if sniperOk and sniperAuthoritative then
        log("Shared sniper config loaded", tostring(sniperCount or 0) .. " watch(es)", tostring(State.SharedConfigSource or "config"))
    end

    State.LastSellerScanAt = 0
    State.LastSniperScanAt = 0
    pcall(function() refreshSellerLog(false) end)
    pcall(State.RefreshSniperLog)
    pcall(refreshPills)
    pcall(State.RefreshDashboard)
    log("Shared config applied", "listing", tostring(listingCount or 0), "sniper", tostring(sniperCount or 0), "changed", tostring(changed ~= false))
    return listingOk == true or sniperOk == true, changed ~= false
end

local function removeWatch(name)
    CFG.Sniper.Watchlist = CFG.Sniper.Watchlist or {}
    local target = norm(name)
    for watchName in pairs(CFG.Sniper.Watchlist) do
        if norm(watchName) == target then
            CFG.Sniper.Watchlist[watchName] = nil
            local ok = State.SaveSniperWatchlist()
            log("Removed sniper watch", tostring(watchName), "saved=" .. tostring(ok))
            return true
        end
    end
    log("Sniper watch not found", tostring(name))
    return false
end

local validateSniperMatch

local function normalizeSniperWeightMode(mode)
    mode = tostring(mode or CFG.Sniper.WeightMode or "Base"):gsub("%s+", "")
    if mode == "BaseWeight" or mode == "BaseKG" then return "Base" end
    if mode == "VisualWeight" or mode == "DisplayWeight" or mode == "VisualKG" then return "Visual" end
    if mode == "Visual" then return "Visual" end
    return "Base"
end

local function formatSniperMax(price)
    price = tonumber(price) or 0
    if price <= 0 then
        return "Any"
    end
    return tostring(price)
end

local function getSniperPriority(cfg)
    if type(cfg) ~= "table" then return 0 end
    return toInt(cfg.Priority or cfg.priority) or 0
end

local function getSniperMinWeight(cfg)
    if type(cfg) ~= "table" then return 0 end
    return toNumber(cfg.MinWeight or cfg.minWeight or cfg.MinKG or cfg.minKG or cfg.minKg or cfg.MinBaseWeight) or 0
end

local function getSniperMaxWeight(cfg)
    if type(cfg) ~= "table" then return nil end
    return toNumber(cfg.MaxWeight or cfg.maxWeight or cfg.MaxKG or cfg.maxKG or cfg.maxKg or cfg.MaxBaseWeight)
end

State.FormatSniperKgRange = function(mode, minKg, maxKg)
    local upper = tonumber(maxKg)
    return tostring(mode or "Base") .. " KG " .. tostring(tonumber(minKg) or 0) .. "-" .. (upper and tostring(upper) or "unli")
end

State.GetSortedSniperWatches = function()
    local out = {}
    for name, cfg in pairs(CFG.Sniper.Watchlist or {}) do
        table.insert(out, {Name = tostring(name), Config = cfg})
    end
    table.sort(out, function(a, b)
        local ap = getSniperPriority(a.Config)
        local bp = getSniperPriority(b.Config)
        if ap ~= bp then return ap > bp end
        return a.Name:lower() < b.Name:lower()
    end)
    return out
end

local function getSniperWeightForListing(l, watch)
    local pseudo = listingToPseudoPet(l)
    local mode = normalizeSniperWeightMode(type(watch) == "table" and watch.WeightMode or CFG.Sniper.WeightMode)
    if mode == "Visual" then
        return pseudo.VisualWeight or pseudo.BaseWeight, pseudo, mode
    end
    return pseudo.BaseWeight or pseudo.VisualWeight, pseudo, mode
end

local function snipeDryRun(force)
    local myId = tostring(getPlayerId())
    local watchNorm = {}
    local skipReasons, skipTotal = {}, 0

    local function recordSkip(l, why)
        skipTotal += 1
        if #skipReasons < 8 then
            table.insert(skipReasons, string.format("%s | price %s | %s",
                tostring(l and l.PetType or "?"),
                tostring(l and l.Price or "?"),
                tostring(why or "skipped")
            ))
        end
    end

    local watchCount = 0
    for name, cfg in pairs(CFG.Sniper.Watchlist or {}) do
        local key = norm(name)
        if key ~= "" then
            watchCount += 1
            watchNorm[key] = {
                Name = name,
                MaxPrice = tonumber(type(cfg) == "table" and cfg.MaxPrice or cfg) or 0,
                MinWeight = getSniperMinWeight(cfg),
                MaxWeight = getSniperMaxWeight(cfg),
                WeightMode = type(cfg) == "table" and normalizeSniperWeightMode(cfg.WeightMode or cfg.weightMode) or normalizeSniperWeightMode(CFG.Sniper.WeightMode),
                MaxMatchesPerPet = 0,
                Priority = getSniperPriority(cfg),
            }
        end
    end

    if watchCount <= 0 then
        State.LastSniperMatches = {}
        State.LastSniperRawCount = 0
        State.LastSniperSkipReasons = {}
        State.LastSniperSkipTotal = 0
        local now = os.clock()
        if (now - (State.LastSniperEmptyWatchLogAt or 0)) >= 30 then
            State.LastSniperEmptyWatchLogAt = now
            log("Sniper scan skipped", "empty watchlist")
        end
        return {}
    end

    local raw = {}

    for _, l in ipairs(getAllListings(force)) do
        local isOwnListing = tostring(l.OwnerId) == myId
        if (not CFG.Sniper.SkipOwnListings or not isOwnListing) and tostring(l.ItemType) == "Pet" then
            local w = watchNorm[norm(l.PetType)]

            if w then
                local match = {
                    Listing = l,
                    Watch = w,
                }
                local safe, why = validateSniperMatch and validateSniperMatch(match)
                if safe then
                    table.insert(raw, match)
                else
                    recordSkip(l, why)
                    dlog("sniper scan skipped", tostring(l.PetType), tostring(why))
                end
            end
        end
    end

    table.sort(raw, function(a, b)
        local apr = tonumber(a.Watch and a.Watch.Priority) or 0
        local bpr = tonumber(b.Watch and b.Watch.Priority) or 0
        if apr ~= bpr then
            return apr > bpr
        end

        local ap = tonumber(a.Listing.Price) or 999999999
        local bp = tonumber(b.Listing.Price) or 999999999

        if ap ~= bp then
            return ap < bp
        end

        local an = tostring(a.Listing.PetType)
        local bn = tostring(b.Listing.PetType)

        if an ~= bn then
            return an < bn
        end

        return tostring(a.Listing.ListingUUID) < tostring(b.Listing.ListingUUID)
    end)

    local maxShown = tonumber(CFG.Sniper.MaxMatchesShown) or 20
    local petCounts = {}
    local filtered = {}

    for _, m in ipairs(raw) do
        local petKey = norm(m.Listing.PetType)
        local maxPerPet = 0

        petCounts[petKey] = petCounts[petKey] or 0

        local petOk = maxPerPet <= 0 or petCounts[petKey] < maxPerPet

        if petOk then
            table.insert(filtered, m)
            petCounts[petKey] += 1
        end

        if maxShown > 0 and #filtered >= maxShown then
            break
        end
    end

    State.LastSniperMatches = filtered
    State.LastSniperRawCount = #raw
    State.LastSniperSkipReasons = skipReasons
    State.LastSniperSkipTotal = skipTotal

    local scanSig = tostring(#filtered) .. "/" .. tostring(#raw)
    local now = os.clock()
    if State.LastSniperScanLogSig ~= scanSig or (now - (State.LastSniperScanLogAt or 0)) >= 15 then
        State.LastSniperScanLogSig = scanSig
        State.LastSniperScanLogAt = now
        log("Sniper dry-run matches", #filtered, "shown from raw", #raw)
    end
    return filtered
end

local function canBuyNow(price)
    State.BuyTimes = cleanupTimes(State.BuyTimes)
    if #State.BuyTimes >= (tonumber(CFG.Sniper.MaxBuyPerMinute) or 1) then
        return false, "max buys/min"
    end

    if os.clock() - (State.LastBuyAt or 0) < (tonumber(CFG.Sniper.BuyCooldown) or 8) then
        return false, "buy cooldown"
    end

    price = tonumber(price) or 0
    local minAfter = tonumber(CFG.Sniper.MinTokensAfterBuy) or 0
    if minAfter > 0 and (getTokenBalance(true) - price) < minAfter then
        return false, "token reserve"
    end

    return true
end

local function getCurrentSniperWatch(petType)
    local target = norm(petType)
    if target == "" then return nil end

    for name, cfg in pairs(CFG.Sniper.Watchlist or {}) do
        if norm(name) == target then
            return {
                Name = tostring(name),
                MaxPrice = tonumber(type(cfg) == "table" and cfg.MaxPrice or cfg) or 0,
                MinWeight = getSniperMinWeight(cfg),
                MaxWeight = getSniperMaxWeight(cfg),
                WeightMode = type(cfg) == "table" and normalizeSniperWeightMode(cfg.WeightMode or cfg.weightMode) or normalizeSniperWeightMode(CFG.Sniper.WeightMode),
                MaxMatchesPerPet = 0,
                Priority = getSniperPriority(cfg),
            }
        end
    end

    return nil
end

validateSniperMatch = function(m)
    if type(m) ~= "table" or type(m.Listing) ~= "table" then
        return false, "bad match"
    end

    local l = m.Listing
    if tostring(l.ItemType) ~= "Pet" then
        return false, "not pet"
    end

    if CFG.Sniper.SkipOwnListings and tostring(l.OwnerId) == tostring(getPlayerId()) then
        return false, "own listing"
    end

    if not l.OwnerPlayer then
        return false, "missing owner"
    end

    if tostring(l.ListingUUID or "") == "" then
        return false, "missing listing id"
    end

    local watch = type(m.Watch) == "table" and m.Watch or nil
    if not watch or norm(watch.Name) ~= norm(l.PetType) then
        watch = getCurrentSniperWatch(l.PetType)
    end
    if not watch then
        return false, "not in current watchlist"
    end
    m.Watch = watch

    local price = clampPrice(l.Price)
    if not price then
        return false, "bad price"
    end

    if watch.MaxPrice > 0 and price > watch.MaxPrice then
        return false, "above max price"
    end

    if watch.MaxPrice <= 0 and not CFG.Sniper.AllowNoMaxPrice then
        return false, "no max price"
    end

    local weight, pseudo, weightMode = getSniperWeightForListing(l, watch)
    local minWeight = toNumber(watch.MinWeight) or 0
    local maxWeight = toNumber(watch.MaxWeight)
    if minWeight > 0 and (not weight or weight < minWeight) then
        return false, "below min kg"
    end
    if maxWeight and (not weight or weight > maxWeight) then
        return false, "above max kg"
    end

    m.SniperWeight = weight
    m.SniperWeightMode = weightMode
    m.SniperPseudo = pseudo

    return true, watch
end

local function findFreshSniperMatch(wanted)
    if not wanted or not wanted.Listing then return nil end
    local wl = wanted.Listing
    local wantedUUID = tostring(wl.ListingUUID or "")
    local wantedOwner = tostring(wl.OwnerId or "")
    local wantedPrice = clampPrice(wl.Price)

    for _, fresh in ipairs(snipeDryRun(true)) do
        local fl = fresh.Listing
        local stillSafe = validateSniperMatch(fresh)
        if stillSafe
            and tostring(fl.ListingUUID or "") == wantedUUID
            and tostring(fl.OwnerId or "") == wantedOwner
            and clampPrice(fl.Price) == wantedPrice
        then
            return fresh
        end
    end

    return nil
end

local function buyFirstMatch()
    if State.SniperBuyBusy then
        dlog("Buy deferred", "another sniper purchase is already in flight")
        return false
    end
    State.SniperBuyBusy = true

    local okRun, resultA, resultB = pcall(function()
        if CFG.Sniper.DryRun ~= false then
            log("Buy blocked: Sniper DryRun true")
            return false
        end
    local matches = State.LastSniperMatches
    if not matches[1] then matches = snipeDryRun() end
    local m
    for _, candidate in ipairs(matches) do
        local id = tostring((candidate.Listing or {}).ListingUUID or "")
        if id ~= "" and not (State.BuyOutcomes or {})[id] then
            m = candidate
            break
        end
    end
    if not m then log("No match to buy") return false end
    local firstListing = m.Listing or {}

    local safeBefore, whyBefore = validateSniperMatch(m)
    if not safeBefore then
        log("Buy blocked:", tostring(whyBefore), tostring(firstListing.PetType), "price", tostring(firstListing.Price))
        return false
    end

    if CFG.Sniper.RescanBeforeBuy then
        local fresh = findFreshSniperMatch(m)
        if not fresh then
            log("Buy blocked: listing no longer matches after rescan", tostring(firstListing.PetType), "price", tostring(firstListing.Price))
            return false
        end
        m = fresh
    end

    local l = m.Listing
    local safeAfter, whyAfter = validateSniperMatch(m)
    if not safeAfter then
        log("Buy blocked:", tostring(whyAfter), tostring(l.PetType), "price", tostring(l.Price))
        return false
    end

    local canBuy, why = canBuyNow(l.Price)
    if not canBuy then
        log("Buy blocked:", tostring(why), tostring(l.PetType), "price", tostring(l.Price))
        return false
    end

    if not l.OwnerPlayer then log("No OwnerPlayer for listing") return false end
    local id = tostring(l.ListingUUID or "")
    State.BuyOutcomes = State.BuyOutcomes or {}
    if id == "" or State.BuyOutcomes[id] or not State.MarketSessionReady() then return false end
    State.BuyOutcomes[id] = "unconfirmed"
    State.LastBuyAt = os.clock()
    table.insert(State.BuyTimes, State.LastBuyAt)
    local ok, a, b = pcall(function()
        return BuyListing:InvokeServer(l.OwnerPlayer, l.ListingUUID)
    end)
    State.InvalidateListingCache()
    State.LastSniperMatches = {}
    if not State.MarketSessionReady() then return false end
    if ok and a == false then
        State.BuyOutcomes[id] = nil
        log("Buy rejected", id)
        return false, b
    end
    if not ok or a ~= true then
        log("Buy unconfirmed, automatic retry blocked for this listing", id)
        return false, "unconfirmed"
    end
    State.BuyOutcomes[id] = "confirmed"
    State.SnipedThisSession = (State.SnipedThisSession or 0) + 1
    State.SendSnipeWebhook(m)
    return true, b
    end)

    State.SniperBuyBusy = false
    if not okRun then
        log("Buy worker error", tostring(resultA))
        return false
    end
    return resultA, resultB
end


-- NOMO-style Hub UI V3.2 (private Obsidian-style, mini presets)
-- Single file: library + demo (Seller page) at the bottom.

local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")

local SCALE = 0.76 -- compact Redfinger 2x2 window target

local T = {
	BG        = Color3.fromRGB(8, 12, 22),
	Sidebar   = Color3.fromRGB(11, 16, 28),
	Card      = Color3.fromRGB(13, 19, 34),
	Card2     = Color3.fromRGB(18, 26, 44),
	Border    = Color3.fromRGB(32, 46, 78),
	Accent    = Color3.fromRGB(56, 132, 255),
	AccentSoft= Color3.fromRGB(19, 34, 62),
	Text      = Color3.fromRGB(230, 237, 248),
	Sub       = Color3.fromRGB(164, 178, 205),
	Green     = Color3.fromRGB(52, 199, 123),
	Yellow    = Color3.fromRGB(235, 190, 80),
	Red       = Color3.fromRGB(240, 85, 85),
	Toggle0   = Color3.fromRGB(45, 55, 75),
}

local function make(class, props, parent)
	if CFG and CFG.Performance and CFG.Performance.NoUI and State and State.NoopWidget then
		return State.NoopWidget()
	end
	if parent ~= nil and typeof(parent) ~= "Instance" then
		if State and State.NoopWidget then
			return State.NoopWidget()
		end
		parent = nil
	end
	local o = Instance.new(class)
	pcall(function() o.AutoLocalize = false end)
	for k, v in pairs(props) do o[k] = v end
	pcall(function() o.AutoLocalize = false end)
	o.Parent = parent
	return o
end
State.DisableAutoLocalize = function(root)
    pcall(function() root.AutoLocalize = false end)
    pcall(function() root.RootLocalizationTable = nil end)
    if typeof(root) == "Instance" then
        for _, child in ipairs(root:GetDescendants()) do
            pcall(function() child.AutoLocalize = false end)
        end
    end
end
local function corner(p, r) make("UICorner", {CornerRadius = UDim.new(0, r or 8)}, p) end
local function stroke(p, c, tr) make("UIStroke", {Color = c or T.Border, Thickness = 1, Transparency = tr or 0}, p) end
local function pad(p, t, b, l, r)
	make("UIPadding", {
		PaddingTop = UDim.new(0, t), PaddingBottom = UDim.new(0, b or t),
		PaddingLeft = UDim.new(0, l or t), PaddingRight = UDim.new(0, r or l or t),
	}, p)
end
local function vlist(p, gap)
	return make("UIListLayout", {Padding = UDim.new(0, gap or 6), SortOrder = Enum.SortOrder.LayoutOrder}, p)
end

local win

State.OpenConfirmPopup = function(titleText, bodyText, confirmText, onConfirm)
    if not win or not win.Gui then
        if onConfirm then onConfirm() end
        return
    end

    local overlay = make("Frame", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundColor3 = Color3.new(0, 0, 0),
        BackgroundTransparency = 0.35,
        BorderSizePixel = 0,
        ZIndex = 120,
    }, win.Gui)

    local modal = make("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0.5, 0),
        Size = UDim2.fromOffset(360, 160),
        BackgroundColor3 = T.Card,
        BorderSizePixel = 0,
        ZIndex = 121,
    }, overlay)
    corner(modal, 10); stroke(modal); pad(modal, 12)

    make("TextLabel", {
        Size = UDim2.new(1, -8, 0, 24),
        BackgroundTransparency = 1,
        Text = tostring(titleText or "Confirm"),
        TextColor3 = T.Text,
        Font = Enum.Font.GothamBold,
        TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 122,
    }, modal)

    make("TextLabel", {
        Size = UDim2.new(1, -8, 0, 48),
        Position = UDim2.fromOffset(0, 34),
        BackgroundTransparency = 1,
        Text = tostring(bodyText or "Are you sure?"),
        TextColor3 = T.Sub,
        Font = Enum.Font.Gotham,
        TextSize = 12,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top,
        ZIndex = 122,
    }, modal)

    local cancelBtn = make("TextButton", {
        Size = UDim2.fromOffset(130, 30),
        Position = UDim2.new(1, -272, 1, -34),
        BackgroundColor3 = T.Card2,
        Text = "Cancel",
        TextColor3 = T.Text,
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        BorderSizePixel = 0,
        ZIndex = 122,
    }, modal)
    corner(cancelBtn, 7); stroke(cancelBtn)

    local okBtn = make("TextButton", {
        Size = UDim2.fromOffset(130, 30),
        Position = UDim2.new(1, -134, 1, -34),
        BackgroundColor3 = T.Red,
        Text = tostring(confirmText or "Confirm"),
        TextColor3 = Color3.new(1, 1, 1),
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        BorderSizePixel = 0,
        ZIndex = 122,
    }, modal)
    corner(okBtn, 7)

    cancelBtn.Activated:Connect(function()
        overlay:Destroy()
    end)
    okBtn.Activated:Connect(function()
        overlay:Destroy()
        if onConfirm then onConfirm() end
    end)
end

local function clampGuiPosition(frame, pos)
	local cam = workspace.CurrentCamera
	local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)

	-- AbsoluteSize can ignore UIScale in some executors, so multiply by SCALE.
	local sx = (frame.AbsoluteSize.X > 0 and frame.AbsoluteSize.X or 820) * (SCALE or 1)
	local sy = (frame.AbsoluteSize.Y > 0 and frame.AbsoluteSize.Y or 500) * (SCALE or 1)

	local maxX = math.max(0, vp.X - sx - 6)
	local maxY = math.max(0, vp.Y - sy - 6)

	local x = math.clamp(pos.X.Offset, 0, maxX)
	local y = math.clamp(pos.Y.Offset, 0, maxY)

	return UDim2.new(0, x, 0, y)
end


local Library = {}

local function resolveAsset(pathOrId)
	if not pathOrId or pathOrId == "" then return nil end
	if tostring(pathOrId):match("^rbxassetid://") or tostring(pathOrId):match("^http") then
		return pathOrId
	end
	if type(getcustomasset) == "function" then
		local ok, asset = pcall(getcustomasset, pathOrId)
		if ok then return asset end
	end
	return pathOrId
end

function Library:CreateWindow(cfg)
	cfg = cfg or {}
	local cam = workspace.CurrentCamera
	local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
	local windowScale = SCALE or 1
	local windowW = math.clamp(math.floor((vp.X - 18) / windowScale), 520, 690)
	local windowH = math.clamp(math.floor((vp.Y - 18) / windowScale), 300, 380)
	local windowX = math.max(4, math.floor((vp.X - (windowW * windowScale)) / 2))
	local windowY = math.max(4, math.floor((vp.Y - (windowH * windowScale)) / 2))
	local compactHeader = vp.X < 740 or windowW < 650
	local compactRows = windowW < 600
	local sidebarW = compactHeader and 126 or 150
	local contentX = sidebarW + 8
	State.UiWindowW = windowW
	State.UiWindowH = windowH
	State.UiCompactRows = compactRows
	State.UiModalW = math.max(320, math.min(500, windowW - 24))
	State.UiModalH = math.max(220, math.min(270, windowH - 34))
	local gui = Instance.new("ScreenGui")
	gui.Name = "NomoHub"
	pcall(function() gui.AutoLocalize = false end)
	pcall(function() gui.RootLocalizationTable = nil end)
	gui.ResetOnSpawn = false
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.DescendantAdded:Connect(function(child)
		pcall(function() child.AutoLocalize = false end)
	end)
	-- Arceus-safe: PlayerGui first. CoreGui can trigger capability errors on some executors.
	local pg = Players.LocalPlayer:WaitForChild("PlayerGui", 20)
	if not pg then error("PlayerGui not ready") end
	gui.Parent = pg

	local main = make("Frame", {
		Size = UDim2.fromOffset(windowW, windowH),
		Position = UDim2.fromOffset(windowX, windowY),
		BackgroundColor3 = T.BG,
		BorderSizePixel = 0,
		Active = true,
		ClipsDescendants = true,
	}, gui)
	corner(main, 12)
	stroke(main, T.Border)
	make("UIScale", {Scale = SCALE}, main)

	----------------------------------------------------------------
	-- TOP BAR
	----------------------------------------------------------------
	local top = make("Frame", {Size = UDim2.new(1, 0, 0, 52), BackgroundTransparency = 1}, main)

	local search = make("TextBox", {
		Size = UDim2.fromOffset(compactHeader and 1 or 185, 32),
		Position = UDim2.fromOffset(contentX + 6, 10),
		BackgroundColor3 = T.Card,
		Text = "",
		PlaceholderText = "  Search pets, UUIDs, users...",
		PlaceholderColor3 = T.Sub,
		TextColor3 = T.Text,
		Font = Enum.Font.Gotham,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		ClearTextOnFocus = false,
		BorderSizePixel = 0,
		Visible = not compactHeader,
	}, top)
	corner(search, 8); stroke(search); pad(search, 0, 0, 8, 8)

	-- status pills (right side)
	local pillHolder = make("Frame", {
		Size = compactHeader and UDim2.new(1, -(contentX + 84), 0, 32) or UDim2.new(1, -430, 0, 32),
		Position = compactHeader and UDim2.fromOffset(contentX + 6, 10) or UDim2.new(1, -74, 0, 10),
		AnchorPoint = compactHeader and Vector2.new(0, 0) or Vector2.new(1, 0),
		BackgroundTransparency = 1,
	}, top)
	make("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Right,
		Padding = UDim.new(0, compactHeader and 5 or 8),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, pillHolder)

	local function makePill(label, value, color)
		local f = make("Frame", {Size = UDim2.fromOffset(compactHeader and 74 or 86, 32), BackgroundColor3 = T.Card, BorderSizePixel = 0}, pillHolder)
		corner(f, 8); stroke(f)
		make("TextLabel", {
			Size = UDim2.new(1, -8, 0, 12), Position = UDim2.fromOffset(8, 4),
			BackgroundTransparency = 1, Text = label, TextColor3 = T.Sub,
			Font = Enum.Font.GothamMedium, TextSize = compactHeader and 9 or 9, TextXAlignment = Enum.TextXAlignment.Left,
		}, f)
		local v = make("TextLabel", {
			Size = UDim2.new(1, -8, 0, 12), Position = UDim2.fromOffset(8, 16),
			BackgroundTransparency = 1, Text = value, TextColor3 = color or T.Text,
			Font = Enum.Font.GothamBold, TextSize = compactHeader and 10 or 11, TextXAlignment = Enum.TextXAlignment.Left,
		}, f)
		return {Set = function(_, txt, col) v.Text = txt if col then v.TextColor3 = col end end}
	end

	local pills = {
        Status  = makePill("STATUS", "● Online", T.Green),
		Booth   = makePill("BOOTH", "Active", T.Green),
        Balance = makePill("BALANCE", "0¢", T.Yellow),
	}

	-- window buttons
	local function winBtn(txt, x, cb)
		local b = make("TextButton", {
			Size = UDim2.fromOffset(26, 26), Position = UDim2.new(1, x, 0, 13),
			BackgroundColor3 = T.Card, Text = txt, TextColor3 = T.Sub,
			Font = Enum.Font.GothamBold, TextSize = 14, BorderSizePixel = 0,
		}, top)
		corner(b, 6)
		b.Activated:Connect(cb)
		return b
	end
    winBtn("×", -36, function() State.Stop("window close") end)

	-- Hydra/Holy-style minimize: hide full window and show compact floating button.
	local mini = make("TextButton", {
		Size = UDim2.fromOffset(cfg.MiniSize or 58, cfg.MiniSize or 58),
		-- top-center like Hydra/Holy floating button
		Position = cfg.MiniPosition or UDim2.new(0.5, -160, 0, 2),
		BackgroundColor3 = T.Card,
		Text = "",
		TextColor3 = T.Accent,
		Font = Enum.Font.GothamBold,
		TextSize = 13,
		BorderSizePixel = 0,
		Visible = false,
		Active = true,
	}, gui)
	corner(mini, cfg.MiniCorner or 14)
	stroke(mini, T.Accent, 0)
	make("UIGradient", {
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, T.AccentSoft),
			ColorSequenceKeypoint.new(1, T.Card),
		}),
		Rotation = 90,
	}, mini)

	local miniImageAsset = resolveAsset(cfg.MiniImage)
	if miniImageAsset then
		local img = make("ImageLabel", {
			Size = UDim2.new(1, -10, 1, -10),
			Position = UDim2.fromOffset(5, 5),
			BackgroundTransparency = 1,
			Image = miniImageAsset,
			ScaleType = Enum.ScaleType.Fit,
		}, mini)
	else
		make("TextLabel", {
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
			Text = cfg.MiniText or "NOMO",
			TextColor3 = T.Accent,
			Font = Enum.Font.GothamBold,
			TextSize = 13,
		}, mini)
	end

	local clonePanel = make("Frame", {
		Size = UDim2.fromOffset(260, 168),
		Position = cfg.ClonePanelPosition or UDim2.new(0.5, -130, 0.5, -84),
		BackgroundColor3 = T.Card,
		BorderSizePixel = 0,
		Visible = false,
	}, gui)
	corner(clonePanel, 10); stroke(clonePanel, T.Accent, 0); pad(clonePanel, 10)
	make("UIGradient", {
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(8, 17, 31)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(5, 11, 22)),
		}),
		Rotation = 90,
	}, clonePanel)
	make("TextLabel", {
		Size = UDim2.new(1, -22, 0, 20),
		BackgroundTransparency = 1,
		Text = "NOMO MARKET",
		TextColor3 = T.Text,
		Font = Enum.Font.GothamBold,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, clonePanel)
	local cloneClose = make("TextButton", {
		Size = UDim2.fromOffset(20, 20),
		Position = UDim2.new(1, -20, 0, 0),
		BackgroundTransparency = 1,
		Text = "-",
		TextColor3 = T.Accent,
		Font = Enum.Font.GothamBold,
		TextSize = 16,
		BorderSizePixel = 0,
	}, clonePanel)
	local cloneText = make("TextLabel", {
		Size = UDim2.new(1, 0, 1, -44),
		Position = UDim2.fromOffset(0, 28),
		BackgroundTransparency = 1,
		RichText = true,
		Text = "Loading...",
		TextColor3 = T.Text,
		Font = Enum.Font.Code,
		TextSize = 12,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
	}, clonePanel)
	local cloneFooter = make("TextLabel", {
		Size = UDim2.new(1, 0, 0, 16),
		Position = UDim2.new(0, 0, 1, -16),
		BackgroundTransparency = 1,
		RichText = true,
		Text = "",
		TextColor3 = T.Sub,
		Font = Enum.Font.Code,
		TextSize = 10,
		TextXAlignment = Enum.TextXAlignment.Center,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, clonePanel)
	cloneClose.Activated:Connect(function()
		clonePanel.Visible = false
	end)

	local function setMinimized(v)
		main.Visible = not v
		mini.Visible = v
		clonePanel.Visible = v
		State.UiMinimized = v == true
		State.UiRefreshDirty = true
        if not v and State.PerfActivePage == "Settings" and State.RefreshActivityLog then
            State.RefreshActivityLog(true)
        end
	end

    winBtn("–", -66, function()
		setMinimized(true)
	end)

	mini.Activated:Connect(function()
		setMinimized(false)
	end)

	if cfg.AutoMinimized then
		task.defer(function()
			setMinimized(true)
		end)
	end

	-- drag mini button
	do
		local draggingMini, dragStartMini, miniStartPos
		mini.InputBegan:Connect(function(i)
			if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
				draggingMini, dragStartMini, miniStartPos = true, i.Position, mini.Position
			end
		end)
		State.Connect(UserInputService.InputChanged, function(i)
			if draggingMini and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
				local d = i.Position - dragStartMini
				local newPos = UDim2.new(miniStartPos.X.Scale, miniStartPos.X.Offset + d.X, miniStartPos.Y.Scale, miniStartPos.Y.Offset + d.Y)
				mini.Position = clampGuiPosition(mini, newPos)
			end
		end)
		State.Connect(UserInputService.InputEnded, function(i)
			if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then draggingMini = false end
		end)
	end

	-- drag via top bar
	do
		local dragging, dragStart, startPos
		top.InputBegan:Connect(function(i)
			if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
				dragging, dragStart, startPos = true, i.Position, main.Position
			end
		end)
		State.Connect(UserInputService.InputChanged, function(i)
			if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
				local d = i.Position - dragStart
				local newPos = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
				main.Position = clampGuiPosition(main, newPos)
			end
		end)
		State.Connect(UserInputService.InputEnded, function(i)
			if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dragging = false end
		end)
	end

	----------------------------------------------------------------
	-- SIDEBAR
	----------------------------------------------------------------
	local side = make("Frame", {
		Size = UDim2.new(0, sidebarW, 1, 0),
		BackgroundColor3 = T.Sidebar,
		BorderSizePixel = 0,
	}, main)

	make("TextLabel", {
		Size = UDim2.new(1, -20, 0, 20), Position = UDim2.fromOffset(16, 16),
		BackgroundTransparency = 1, RichText = true,
		Text = ('<font color="#%s"><b>%s</b></font> <b>%s</b>'):format(T.Accent:ToHex(), cfg.TitleAccent or "NOMO", cfg.Title or "MARKET"),
		TextColor3 = T.Text, Font = Enum.Font.GothamBold, TextSize = 16,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, side)
	make("TextLabel", {
		Size = UDim2.new(1, -20, 0, 12), Position = UDim2.fromOffset(16, 36),
		BackgroundTransparency = 1, Text = cfg.Subtitle or "SELLER LITE",
		TextColor3 = T.Accent, Font = Enum.Font.GothamBold, TextSize = 10,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, side)

	local navHolder = make("ScrollingFrame", {
		Size = UDim2.new(1, -16, 1, -140), Position = UDim2.fromOffset(8, 64),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 3,
		ScrollBarImageColor3 = T.Border,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
	}, side)
	vlist(navHolder, 4)

	-- profile box (bottom)
	local prof = make("Frame", {
		Size = UDim2.new(1, -16, 0, 58), Position = UDim2.new(0, 8, 1, -68),
		BackgroundColor3 = T.Card, BorderSizePixel = 0,
	}, side)
	corner(prof, 8); stroke(prof)
	make("TextLabel", {
		Size = UDim2.new(1, -12, 0, 16), Position = UDim2.fromOffset(12, 8),
		BackgroundTransparency = 1, Text = Players.LocalPlayer and Players.LocalPlayer.Name or "Player",
		TextColor3 = T.Text, Font = Enum.Font.GothamBold, TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, prof)
	make("TextLabel", {
		Size = UDim2.new(1, -12, 0, 12), Position = UDim2.fromOffset(12, 23),
		BackgroundTransparency = 1, Text = cfg.PlanText or "LITE PLAN",
		TextColor3 = T.Sub, Font = Enum.Font.GothamMedium, TextSize = 9,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, prof)
	make("TextLabel", {
		Size = UDim2.new(1, -12, 0, 12), Position = UDim2.fromOffset(12, 34),
		BackgroundTransparency = 1, Text = cfg.VersionText or "",
		TextColor3 = T.Accent, Font = Enum.Font.GothamBold, TextSize = 9,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, prof)

	----------------------------------------------------------------
	-- CONTENT / PAGES
	----------------------------------------------------------------
	local content = make("Frame", {
		Size = UDim2.new(1, -(contentX + 8), 1, -100), Position = UDim2.fromOffset(contentX, 60),
		BackgroundTransparency = 1,
	}, main)

	local runtimeFooter = make("Frame", {
		Size = UDim2.new(1, -(contentX + 16), 0, 26),
		Position = UDim2.new(0, contentX, 1, -34),
		BackgroundColor3 = T.Card,
		BorderSizePixel = 0,
	}, main)
	corner(runtimeFooter, 8); stroke(runtimeFooter)
	local runtimeFooterText = make("TextLabel", {
		Size = UDim2.new(1, -16, 1, 0),
		Position = UDim2.fromOffset(8, 0),
		BackgroundTransparency = 1,
		RichText = true,
		Text = "Session: ...",
		TextColor3 = T.Text,
		Font = Enum.Font.Code,
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Center,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, runtimeFooter)

	local window = {Pills = pills, SearchBox = search, CloneStatusText = cloneText, CloneFooterText = cloneFooter, RuntimeFooterText = runtimeFooterText}
	local pages = {}

	local function selectPage(name)
        State.PerfActivePage = name
        State.UiRefreshDirty = true
        if name == "Settings" and State.RefreshActivityLog then State.RefreshActivityLog(true) end
		for n, p in pairs(pages) do
			p.frame.Visible = (n == name)
			p.btn.BackgroundColor3 = (n == name) and T.AccentSoft or T.Sidebar
			p.btn.BackgroundTransparency = (n == name) and 0 or 1
			p.btn.TextColor3 = (n == name) and T.Accent or T.Sub
		end
	end
	window.SelectPage = function(_, name) selectPage(name) end

	function window:CreatePage(name)
		local btn = make("TextButton", {
			Size = UDim2.new(1, 0, 0, 34),
			BackgroundColor3 = T.Sidebar, BackgroundTransparency = 1,
			Text = name, TextColor3 = T.Sub,
			Font = Enum.Font.GothamBold, TextSize = 13, BorderSizePixel = 0,
		}, navHolder)
		corner(btn, 8)
		pad(btn, 0, 0, 12, 0)
		btn.TextXAlignment = Enum.TextXAlignment.Left

		local frame = make("ScrollingFrame", {
			Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1,
			ScrollBarThickness = 3, ScrollBarImageColor3 = T.Border,
			CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
			Visible = false, BorderSizePixel = 0,
		}, content)
		vlist(frame, 10)

		pages[name] = {btn = btn, frame = frame}
		btn.Activated:Connect(function() selectPage(name) end)
		if not next(pages, next(pages)) and #navHolder:GetChildren() <= 2 then selectPage(name) end

		local page = {}

		-- row = horizontal container for side-by-side sections
		function page:AddRow()
			local row = make("Frame", {
				Size = UDim2.new(1, -6, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
			}, frame)
			make("UIListLayout", {
				FillDirection = compactRows and Enum.FillDirection.Vertical or Enum.FillDirection.Horizontal,
				Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder,
			}, row)
			row:SetAttribute("NomoCompactRow", compactRows)
			return row
		end

		local function newSection(parent, title, widthScale)
			local forceFullWidth = parent and parent:GetAttribute("NomoCompactRow") == true
			local card = make("Frame", {
				Size = forceFullWidth and UDim2.new(1, -6, 0, 0) or UDim2.new(widthScale or 1, widthScale and -6 or -6, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundColor3 = T.Card, BorderSizePixel = 0,
			}, parent)
			corner(card, 10); stroke(card); pad(card, 12)
			vlist(card, 8)
			make("TextLabel", {
				Size = UDim2.new(1, 0, 0, 18), BackgroundTransparency = 1,
				Text = title, TextColor3 = T.Text, Font = Enum.Font.GothamBold,
				TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left,
				LayoutOrder = -1,
			}, card)

			local sec = {Frame = card}

			local function baseRow(h)
				return make("Frame", {Size = UDim2.new(1, 0, 0, h or 30), BackgroundTransparency = 1}, card)
			end
			local function rowLabel(row, text)
				make("TextLabel", {
					Size = UDim2.new(1, -150, 1, 0), BackgroundTransparency = 1,
					Text = text, TextColor3 = T.Text, Font = Enum.Font.GothamMedium,
					TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left,
				}, row)
			end

			function sec:AddToggle(text, default, cb)
				local state = default or false
				local row = baseRow(28)
				rowLabel(row, text)
				local hit = make("TextButton", {Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = ""}, row)
				local bg = make("Frame", {
					Size = UDim2.fromOffset(36, 18), Position = UDim2.new(1, -36, 0.5, -9),
					BackgroundColor3 = state and T.Accent or T.Toggle0, BorderSizePixel = 0,
				}, row)
				corner(bg, 9)
				local knob = make("Frame", {
					Size = UDim2.fromOffset(14, 14),
					Position = state and UDim2.new(1, -16, 0.5, -7) or UDim2.new(0, 2, 0.5, -7),
					BackgroundColor3 = T.Text, BorderSizePixel = 0,
				}, bg)
				corner(knob, 7)
				local function set(v)
					state = v
					-- Arceus-safe: no TweenService on executor-created UI.
					bg.BackgroundColor3 = state and T.Accent or T.Toggle0
					knob.Position = state and UDim2.new(1, -16, 0.5, -7) or UDim2.new(0, 2, 0.5, -7)
					if cb then cb(state) end
				end
				hit.Activated:Connect(function() set(not state) end)
				return {Set = function(_, v) set(v) end, Get = function() return state end}
			end

			function sec:AddStepper(text, default, min, max, cb)
				local val = default or 0
				local row = baseRow(28)
				rowLabel(row, text)
				local box = make("TextBox", {
					Size = UDim2.fromOffset(48, 24), Position = UDim2.new(1, -76, 0.5, -12),
					BackgroundColor3 = T.Card2, Text = tostring(val), TextColor3 = T.Text,
					Font = Enum.Font.GothamMedium, TextSize = 12, BorderSizePixel = 0,
				}, row)
				corner(box, 6); stroke(box)
				local function set(v)
					v = math.clamp(v, min or -math.huge, max or math.huge)
					val = v
					box.Text = tostring(v)
					if cb then cb(v) end
				end
				local function stepBtn(txt, x, delta)
					local b = make("TextButton", {
						Size = UDim2.fromOffset(24, 24), Position = UDim2.new(1, x, 0.5, -12),
						BackgroundColor3 = T.Card2, Text = txt, TextColor3 = T.Accent,
						Font = Enum.Font.GothamBold, TextSize = 14, BorderSizePixel = 0,
					}, row)
					corner(b, 6); stroke(b)
					b.Activated:Connect(function() set(val + delta) end)
				end
                stepBtn("–", -104, -1)
				stepBtn("+", -24, 1)
				box.FocusLost:Connect(function() set(tonumber(box.Text) or val) end)
				return {Set = function(_, v) set(v) end, Get = function() return val end}
			end

			function sec:AddInput(text, default, cb)
				local row = baseRow(28)
				rowLabel(row, text)
				local rawValue = tostring(default or "")
				local displayTransform, focused
				local box = make("TextBox", {
					Size = UDim2.fromOffset(130, 24), Position = UDim2.new(1, -130, 0.5, -12),
					BackgroundColor3 = T.Card2, Text = rawValue, TextColor3 = T.Text,
					Font = Enum.Font.Gotham, TextSize = 12, ClearTextOnFocus = false, BorderSizePixel = 0,
				}, row)
				corner(box, 6); stroke(box); pad(box, 0, 0, 6, 6)
				local function displayValue(v)
					if displayTransform then return displayTransform(v) end
					return tostring(v or "")
				end
				box.Focused:Connect(function()
					focused = true
				end)
				box.FocusLost:Connect(function()
					focused = false
					if displayTransform and tostring(box.Text or "") == "" then
						box.Text = displayValue(rawValue)
						return
					end
					rawValue = tostring(box.Text or "")
					if cb then cb(rawValue) end
					box.Text = displayValue(rawValue)
				end)
				return {
					Set = function(_, v)
						rawValue = tostring(v or "")
						box.Text = focused and rawValue or displayValue(rawValue)
					end,
					Get = function() return rawValue end,
					SetVisible = function(_, v) row.Visible = v end,
                    SetClearOnFocus = function(_, v) box.ClearTextOnFocus = v == true end,
					SetDisplayTransform = function(_, fn)
						displayTransform = fn
						box.Text = focused and rawValue or displayValue(rawValue)
					end,
				}
			end

			function sec:AddDropdown(text, options, default, cb)
                -- V5.9: all dropdowns use the same popup selector UI.
                -- This keeps small dropdowns and large API dropdowns consistent.
                return sec:AddSearchDropdown(text, options or {}, default, cb)
            end

            function sec:AddSearchDropdown(text, options, default, cb, multi)
                options = options or {}
                local current = default or options[1] or ""

                local function nrm(s)
                    s = tostring(s or ""):lower()
                    s = s:gsub("%b[]", ""):gsub("%b()", ""):gsub("_", " "):gsub("%s+", " ")
                    return s:gsub("^%s+", ""):gsub("%s+$", "")
                end

                local holder = make("Frame", {
                    Size = UDim2.new(1, 0, 0, 28),
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundTransparency = 1,
                }, card)

                local row = make("Frame", {Size = UDim2.new(1, 0, 0, 28), BackgroundTransparency = 1}, holder)
                rowLabel(row, text)

                local openBtn = make("TextButton", {
                    Size = UDim2.fromOffset(130, 24),
                    Position = UDim2.new(1, -130, 0.5, -12),
                    BackgroundColor3 = T.Card2,
                    Text = tostring(current),
                    TextColor3 = T.Text,
                    Font = Enum.Font.Gotham,
                    TextSize = 12,
                    BorderSizePixel = 0,
                    AutoButtonColor = false,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                }, row)
                corner(openBtn, 6); stroke(openBtn); pad(openBtn, 0, 0, 6, 6)

                local overlay = make("Frame", {
                    Size = UDim2.new(1, 0, 1, 0),
                    BackgroundColor3 = Color3.new(0, 0, 0),
                    BackgroundTransparency = 0.35,
                    Visible = false,
                    BorderSizePixel = 0,
                    ZIndex = 80,
                }, gui)

                local modal = make("Frame", {
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Position = UDim2.new(0.5, 0, 0.5, 0),
                    Size = multi and UDim2.fromOffset(math.min(470,windowW-32), math.min(360,windowH-12)) or UDim2.fromOffset(470, 360),
                    BackgroundColor3 = T.Card,
                    BorderSizePixel = 0,
                    ZIndex = 81,
                }, overlay)
                corner(modal, 12); stroke(modal, T.Border); pad(modal, 12)

                local titleRow = make("Frame", {
                    Size = UDim2.new(1, 0, 0, 28),
                    BackgroundTransparency = 1,
                    ZIndex = 81,
                }, modal)
                make("TextLabel", {
                    Size = UDim2.new(1, -88, 1, 0),
                    BackgroundTransparency = 1,
                    Text = text,
                    TextColor3 = T.Text,
                    Font = Enum.Font.GothamBold,
                    TextSize = 14,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    ZIndex = 81,
                }, titleRow)
                local doneBtn = make("TextButton", {
                    Size = UDim2.fromOffset(72, 26),
                    Position = UDim2.new(1, -72, 0, 1),
                    BackgroundColor3 = T.Accent,
                    Text = "Done",
                    TextColor3 = Color3.new(1,1,1),
                    Font = Enum.Font.GothamBold,
                    TextSize = 12,
                    BorderSizePixel = 0,
                    ZIndex = 81,
                }, titleRow)
                corner(doneBtn, 8)

                local searchBox = make("TextBox", {
                    Size = UDim2.new(1, 0, 0, 32),
                    Position = UDim2.fromOffset(0, 36),
                    BackgroundColor3 = T.Card2,
                    PlaceholderText = "Search items...",
                    PlaceholderColor3 = T.Sub,
                    Text = "",
                    TextColor3 = T.Text,
                    Font = Enum.Font.Gotham,
                    TextSize = 13,
                    ClearTextOnFocus = false,
                    BorderSizePixel = 0,
                    ZIndex = 81,
                }, modal)
                corner(searchBox, 8); stroke(searchBox); pad(searchBox, 0, 0, 10, 10)

                local listWrap = make("Frame", {
                    Size = UDim2.new(1, 0, 1, -76),
                    Position = UDim2.fromOffset(0, 76),
                    BackgroundColor3 = T.BG,
                    BorderSizePixel = 0,
                    ZIndex = 81,
                }, modal)
                corner(listWrap, 10); stroke(listWrap)

                local list = make("ScrollingFrame", {
                    Size = UDim2.new(1, -8, 1, -8),
                    Position = UDim2.fromOffset(4, 4),
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    ScrollBarThickness = 4,
                    ScrollBarImageColor3 = T.Border,
                    CanvasSize = UDim2.new(0,0,0,0),
                    AutomaticCanvasSize = Enum.AutomaticSize.Y,
                    ZIndex = 82,
                }, listWrap)
                local listLayout = vlist(list, 2)
                pad(list, 4, 4, 4, 4)

                local function clearList()
                    for _, child in ipairs(list:GetChildren()) do
                        if child:IsA("TextButton") or child:IsA("TextLabel") then
                            child:Destroy()
                        end
                    end
                end

                local function filtered(query)
                    local q = nrm(query)
                    local start, contain = {}, {}
                    for _, opt in ipairs(options) do
                        local name = tostring(opt)
                        local nn = nrm(name)
                        if q == "" or nn:find(q, 1, true) then
                            if q ~= "" and nn:sub(1, #q) == q then
                                table.insert(start, name)
                            else
                                table.insert(contain, name)
                            end
                        end
                    end
                    table.sort(start)
                    table.sort(contain)
                    for _, v in ipairs(contain) do table.insert(start, v) end
                    return start
                end

                local function refreshButton()
                    if multi then openBtn.Text=multi.summary() return end
                    openBtn.Text = tostring(current ~= "" and current or "Select")
                    if current == "" then openBtn.TextColor3 = T.Sub else openBtn.TextColor3 = T.Text end
                end

                local function rebuildList()
                    clearList()
                    local vals = filtered(searchBox.Text)
                    if #vals == 0 then
                        make("TextLabel", {
                            Size = UDim2.new(1, 0, 0, 28),
                            BackgroundTransparency = 1,
                            Text = multi and #options==0 and "Add names in Missing items below" or "No match",
                            TextColor3 = T.Sub,
                            Font = Enum.Font.Gotham,
                            TextSize = 12,
                            ZIndex = 82,
                        }, list)
                        return
                    end

                    local maxRows = multi and #vals or math.max(20, toInt(CFG.UI.MaxDropdownRows) or 80)
                    for i, name in ipairs(vals) do
                        if i > maxRows then
                            make("TextLabel", {
                                Size = UDim2.new(1, 0, 0, 28),
                                BackgroundTransparency = 1,
                                Text = "... +" .. tostring(#vals - maxRows) .. " more, type to narrow",
                                TextColor3 = T.Sub,
                                Font = Enum.Font.Gotham,
                                TextSize = 12,
                                TextXAlignment = Enum.TextXAlignment.Left,
                                ZIndex = 82,
                            }, list)
                            break
                        end

                        local selected = multi and multi.has(name) or (not multi and tostring(name) == tostring(current))
                        local b = make("TextButton", {
                            Size = UDim2.new(1, 0, 0, 28),
                            BackgroundColor3 = selected and T.AccentSoft or T.Card2,
                            Text = multi and multi.label(name) or tostring(name),
                            TextColor3 = selected and T.Accent or T.Text,
                            Font = Enum.Font.Gotham,
                            TextSize = 12,
                            TextXAlignment = Enum.TextXAlignment.Left,
                            BorderSizePixel = 0,
                            AutoButtonColor = false,
                            ZIndex = 82,
                        }, list)
                        corner(b, 6)
                        pad(b, 0, 0, 10, 10)
                        b.Activated:Connect(function()
                            if multi then
                                multi.toggle(name)
                                b.Text = multi.label(name)
                                b.BackgroundColor3 = multi.has(name) and T.AccentSoft or T.Card2
                                b.TextColor3 = multi.has(name) and T.Accent or T.Text
                                refreshButton()
                                return
                            end
                            current = tostring(name)
                            refreshButton()
                            if cb then cb(current) end
                            overlay.Visible = false
                        end)
                    end
                end

                openBtn.Activated:Connect(function()
                    overlay.Visible = true
                    if State.DisableAutoLocalize then State.DisableAutoLocalize(overlay) end
                    searchBox.Text = ""
                    rebuildList()
                    if multi then return end
                    task.defer(function()
                        pcall(function() searchBox:CaptureFocus() end)
                    end)
                end)

                doneBtn.Activated:Connect(function()
                    if multi then multi.save() end
                    overlay.Visible = false
                end)

                overlay.InputBegan:Connect(function(inp)
                    if inp.UserInputType == Enum.UserInputType.MouseButton1 then
                        local pos = UserInputService:GetMouseLocation()
                        local mpos, msize = modal.AbsolutePosition, modal.AbsoluteSize
                        if pos.X < mpos.X or pos.X > mpos.X + msize.X or pos.Y < mpos.Y or pos.Y > mpos.Y + msize.Y then
                            if multi then multi.save() end
                            overlay.Visible = false
                        end
                    end
                end)

                searchBox:GetPropertyChangedSignal("Text"):Connect(function()
                    if overlay.Visible then rebuildList() end
                end)

                refreshButton()

                return {
                    Get = function() return current end,
                    Set = function(_, v) current = tostring(v or ""); refreshButton() end,
                    SetOptions = function(_, opts) options = opts or {}; refreshButton(); if overlay.Visible then rebuildList() end end,
                    Open = function() overlay.Visible = true; if State.DisableAutoLocalize then State.DisableAutoLocalize(overlay) end; searchBox.Text = ""; rebuildList() end,
                }
            end

			function sec:AddButton(text, cb, style)
				local filled = style ~= "outline"
				local b = make("TextButton", {
					Size = UDim2.new(1, 0, 0, 32),
					BackgroundColor3 = filled and T.Accent or T.Card,
					Text = text, TextColor3 = filled and Color3.new(1, 1, 1) or T.Accent,
					Font = Enum.Font.GothamBold, TextSize = 13, BorderSizePixel = 0,
				}, card)
				corner(b, 8)
				if not filled then stroke(b, T.Accent, 0.4) end
				b.Activated:Connect(function() if cb then cb() end end)
				return b
			end

			function sec:AddNote(text)
				make("TextLabel", {
					Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
					BackgroundTransparency = 1, Text = text, TextColor3 = T.Sub,
					Font = Enum.Font.Gotham, TextSize = 11, TextWrapped = true,
					TextXAlignment = Enum.TextXAlignment.Left,
				}, card)
			end

            function sec:AddLabel(text, color)
                local lbl = make("TextLabel", {
                    Size = UDim2.new(1, 0, 0, 18),
                    BackgroundTransparency = 1,
                    Text = tostring(text or ""),
                    TextColor3 = color or T.Text,
                    Font = Enum.Font.Gotham,
                    TextSize = 12,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                }, card)
                return {
                    Set = function(_, value, col)
                        local newText = tostring(value or "")
                        if lbl.Text ~= newText then lbl.Text = newText end
                        if col and lbl.TextColor3 ~= col then lbl.TextColor3 = col end
                    end,
                    Label = lbl,
                }
            end

			-- Table: columns = {{name, widthScale}, ...}; row status = {text, color}
			function sec:AddTable(columns)
				local header = make("Frame", {Size = UDim2.new(1, 0, 0, 22), BackgroundTransparency = 1}, card)
				local x = 0.06
				for _, col in ipairs(columns) do
					make("TextLabel", {
						Size = UDim2.new(col[2], 0, 1, 0), Position = UDim2.new(x, 0, 0, 0),
						BackgroundTransparency = 1, Text = col[1], TextColor3 = T.Sub,
						Font = Enum.Font.GothamMedium, TextSize = 11,
						TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
					}, header)
					x += col[2]
				end
				local tbl = {}
				function tbl:AddRow(values, status)
					local r = make("Frame", {Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = T.Card2, BorderSizePixel = 0}, card)
					corner(r, 6)
					local checked = false
					local cb = make("TextButton", {
						Size = UDim2.fromOffset(14, 14), Position = UDim2.new(0, 10, 0.5, -7),
						BackgroundColor3 = T.Card, Text = "", BorderSizePixel = 0,
					}, r)
					corner(cb, 4); stroke(cb)
					cb.Activated:Connect(function()
						checked = not checked
						cb.BackgroundColor3 = checked and T.Accent or T.Card
					end)
					local cx = 0.06
					for i, col in ipairs(columns) do
						local isStatus = (i == #columns and status)
						make("TextLabel", {
							Size = UDim2.new(col[2], -4, 1, 0), Position = UDim2.new(cx, 0, 0, 0),
							BackgroundTransparency = 1,
                            Text = isStatus and ("● " .. status[1]) or tostring(values[i] or ""),
							TextColor3 = isStatus and status[2] or T.Text,
							Font = Enum.Font.Gotham, TextSize = 11,
							TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
						}, r)
						cx += col[2]
					end
					return {IsChecked = function() return checked end, Frame = r}
				end
				return tbl
			end

			function sec:AddLog(height)
				local logFrame = make("ScrollingFrame", {
					Size = UDim2.new(1, 0, 0, height or 110),
					BackgroundColor3 = T.Card2, BorderSizePixel = 0,
					ScrollBarThickness = 3, CanvasSize = UDim2.new(),
					AutomaticCanvasSize = Enum.AutomaticSize.Y,
				}, card)
				corner(logFrame, 6); pad(logFrame, 6); vlist(logFrame, 2)
				local log = {}
				function log:Add(text)
					make("TextLabel", {
						Size = UDim2.new(1, 0, 0, 14), BackgroundTransparency = 1,
						RichText = false,
						Text = ("%s  %s"):format(os.date("%H:%M:%S"), tostring(text or ""):gsub("<.->", "")),
						Font = Enum.Font.Code, TextSize = 11, TextColor3 = T.Sub,
						TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
					}, logFrame)
					logFrame.CanvasPosition = Vector2.new(0, 1e6)
				end
				function log:AddRich(text)
					make("TextLabel", {
						Size = UDim2.new(1, 0, 0, 14), BackgroundTransparency = 1,
						RichText = true,
						Text = ("%s  %s"):format(os.date("%H:%M:%S"), tostring(text or "")),
						Font = Enum.Font.Code, TextSize = 11, TextColor3 = T.Sub,
						TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
					}, logFrame)
					logFrame.CanvasPosition = Vector2.new(0, 1e6)
				end
				function log:Clear()
					for _, c in ipairs(logFrame:GetChildren()) do
						if c:IsA("TextLabel") then c:Destroy() end
					end
				end
				return log
			end

			return sec
		end

	function page:AddSection(title) return newSection(frame, title) end
	function page:AddSectionInRow(row, title, widthScale) return newSection(row, title, widthScale) end

	return page
	end

    window.SetMinimized = setMinimized
    window.Gui = gui
	return window
end

--//====================================================--
--// NOMO Market V6.1 List Verify Guard
--// Uses private NOMO Hub UI V3.2
--//====================================================--

State.NoopWidget = function(default)
    local obj = {}
    setmetatable(obj, {
        __index = function(_, key)
            if key == "Get" then
                return function() return default or "" end
            elseif key == "Set" or key == "Add" or key == "Clear" or key == "Refresh" then
                return function() end
            elseif key == "GetChildren" then
                return function() return {} end
            elseif key == "IsA" then
                return function() return false end
            elseif key == "Destroy" then
                return function() end
            elseif key == "Activated" or key == "MouseButton1Click" or key == "FocusLost" or key == "InputBegan" or key == "InputChanged" or key == "Changed" then
                return {Connect = function() end}
            end
            return function() return State.NoopWidget(default) end
        end,
    })
    return obj
end

State.ApplyPerformanceMode = function()
    if CFG.Performance.FpsLimitSet and type(setfpscap) == "function" then
        pcall(setfpscap, CFG.Performance.FpsLimit)
    end

    if CFG.Performance.FullPerformanceMode then
        pcall(function()
            game:GetService("RunService"):Set3dRenderingEnabled(false)
        end)
        pcall(function()
            local lighting = game:GetService("Lighting")
            lighting.GlobalShadows = false
            lighting.FogEnd = 100000
        end)
    end

    if CFG.Performance.RemoveWeatherVisuals or CFG.Performance.RemovePlants then
        pcall(function()
            for _, inst in ipairs(workspace:GetDescendants()) do
                local className = inst.ClassName
                local name = tostring(inst.Name or ""):lower()
                if CFG.Performance.RemoveWeatherVisuals and (className == "ParticleEmitter" or className == "Trail" or className == "Beam" or className == "Smoke" or className == "Fire" or className == "Sparkles") then
                    inst.Enabled = false
                elseif CFG.Performance.RemovePlants and (name:find("plant", 1, true) or name:find("fruit", 1, true)) and inst:IsA("BasePart") then
                    inst.LocalTransparencyModifier = 1
                    inst.CanCollide = false
                elseif CFG.Performance.FullPerformanceMode and (className == "Decal" or className == "Texture") then
                    inst.Transparency = 1
                end
            end
        end)
    end
end

State.CreateHeadlessWindow = function()
    State.ApplyPerformanceMode()

    local gui = Instance.new("ScreenGui")
    gui.Name = "NomoHeadless"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    local pg = Players.LocalPlayer:WaitForChild("PlayerGui", 20)
    if not pg then error("PlayerGui not ready") end
    gui.Parent = pg

    local bg = Instance.new("Frame")
    bg.Size = UDim2.fromScale(1, 1)
    bg.BackgroundColor3 = Color3.new(0, 0, 0)
    bg.BorderSizePixel = 0
    bg.Parent = gui

    local panel = Instance.new("TextLabel")
    panel.AnchorPoint = Vector2.new(0.5, 0)
    panel.Position = UDim2.new(0.5, 0, 0, 26)
    panel.Size = UDim2.fromOffset(520, 220)
    panel.BackgroundTransparency = 1
    panel.TextColor3 = Color3.fromRGB(235, 241, 255)
    panel.Font = Enum.Font.GothamBold
    panel.TextSize = 24
    panel.TextWrapped = true
    panel.TextYAlignment = Enum.TextYAlignment.Top
    panel.Text = "NOMO Market loading..."
    panel.Parent = gui
    State.PerfStatsLabel = panel

    local section = State.NoopWidget()
    local page = State.NoopWidget()
    page.AddSection = function() return section end
    page.AddSectionInRow = function() return section end

    return {
        Gui = gui,
        Pills = {Status = State.NoopWidget(), Booth = State.NoopWidget(), Balance = State.NoopWidget()},
        CreatePage = function() return page end,
        SelectPage = function() end,
    }
end

State.UpdatePerfStats = function()
    if not State.PerfStatsLabel then return end
    local session = math.floor(os.clock())
    local mins = math.floor(session / 60)
    local secs = session % 60
    State.PerfStatsLabel.Text = table.concat({
        "NOMO MARKET",
        "Mode: PERFORMANCE / NO UI",
        "Booth: " .. tostring(State.LastBooth and State.LastBooth.Id or "?"),
        "Tokens: " .. commaNumber(getTokenBalance()),
        "Listed Session: " .. tostring(State.ListedThisSession or 0),
        "Listings Cached: " .. tostring(type(State.ListingsCache) == "table" and #State.ListingsCache or 0),
        "Sniper Matches: " .. tostring(type(State.LastSniperMatches) == "table" and #State.LastSniperMatches or 0),
        string.format("Session: %dm %02ds", mins, secs),
        "Version: " .. VERSION,
    }, "\n")
end

win = (CFG.Performance.NoUI and State.CreateHeadlessWindow() or Library:CreateWindow({
    TitleAccent = "NOMO",
    Title = "MARKET",
    Subtitle = "SELLER LITE",
    PlanText = "PRIVATE DATA CORE",
    VersionText = VERSION,
    MiniText = "NOMO",
    AutoMinimized = CFG.UI.AutoMinimized == true or CFG.Performance.Profile == "Ultra",

    -- bottom-left: avoids the game's top and center UI.
    MiniPosition = UDim2.new(0, 12, 1, -210),

    -- Optional later:
    -- MiniImage = "rbxassetid://YOUR_IMAGE_ID",
    -- MiniImage = "Nomo/blue_rose.png",
}))
State.Gui = win.Gui

State.SetBootStatus = function(step)
    State.LastBootStep = tostring(step or "?")
    local text = "Boot: " .. State.LastBootStep
    if not State.BootComplete and win and win.CloneStatusText then
        pcall(function()
            win.CloneStatusText.Text = text
        end)
    end
    if win and win.Pills and win.Pills.Status and win.Pills.Status.Set then
        pcall(function()
            win.Pills.Status:Set(State.LastBootStep, T.Accent)
        end)
    end
end

State.SetBootStatus("window ready")

if not CFG.Performance.NoUI then
    State.SetBootStatus("performance")
    State.ApplyPerformanceMode()
end

State.SetBootStatus("pills")
win.Pills.Status:Set("Boot", T.Accent)
win.Pills.Booth:Set("Data", T.Accent)
win.Pills.Balance:Set("...", T.Sub)
task.defer(function()
    local okBalance, balance = pcall(getTokenBalance)
    if okBalance then
        win.Pills.Balance:Set(commaNumber(balance), T.Green)
    end
end)

local function richEscape(v)
    return tostring(v or ""):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;")
end

local function formatEventLine(line)
    line = tostring(line or "")
        :gsub("^%d%d:%d%d:%d%d%s*|%s*", "")
        :gsub("^%[%d%d:%d%d:%d%d%]%s*", "")
    local low = line:lower()
    local tag, col
    if low:find("failed", 1, true) or low:find("unsafe", 1, true) or low:find("error", 1, true) then
        tag, col = "ERR", T.Red
    elseif low:find("warn", 1, true) or low:find("wait", 1, true) or low:find("skip", 1, true) then
        tag, col = "WARN", T.Yellow
    elseif low:find("started", 1, true) or low:find("attempt", 1, true) or low:find("scan", 1, true) then
        tag, col = "RUN", T.Accent
    elseif low:find("ok", 1, true) or low:find("done", 1, true) or low:find("complete", 1, true) or low:find("verified", 1, true) then
        tag, col = "OK", T.Green
    else
        tag, col = "INFO", T.Sub
    end
    return ('<font color="#%s">[%s]</font> %s'):format(col:ToHex(), tag, richEscape(line))
end

local function addLines(logObj, lines, colorEvents)
    logObj:Clear()
    for _, line in ipairs(lines) do
        if colorEvents and logObj.AddRich then
            logObj:AddRich(formatEventLine(line))
        else
            logObj:Add(line)
        end
    end
end

local function safeLine(v)
    return tostring(v or "-")
end

local refreshSellerLog

-- ===== PERFORMANCE MONITOR AND DISPLAY CACHE (V17.25) =====
State.PerfBoothStatus = function()
    local now = os.clock()
    if State.PerfBoothAt and now - State.PerfBoothAt < State.PerfPolicy().booth then
        return State.PerfBoothText or "..."
    end
    local ok, best, status = pcall(findBestBooth)
    local text = ok and (status or (best and best.Status))
    if not text then text = State.LastBooth and State.LastBooth.Status or "..." end
    State.PerfBoothText, State.PerfBoothAt = text, now
    return text
end
State.PerfFrameCount, State.PerfFrameTime = 0, 0
do
    local ok, run = pcall(function() return game:GetService("RunService") end)
    if ok and run then
        State.Connect(run.Heartbeat, function(dt)
            State.PerfFrameCount = State.PerfFrameCount + 1
            State.PerfFrameTime = State.PerfFrameTime + dt
        end)
    end
end
State.PerfDisplay = function()
    local now = os.clock()
    if not State.PerfUpdatedAt or now - State.PerfUpdatedAt >= State.PerfPolicy().monitor then
        State.PerfUpdatedAt = now
        if State.PerfFrameTime > 0 then
            State.PerfFPS = State.PerfFrameCount / State.PerfFrameTime
        end
        State.PerfFrameCount, State.PerfFrameTime = 0, 0
        local okRam, ram = pcall(function() return game:GetService("Stats"):GetTotalMemoryUsageMb() end)
        local okPing, ping = pcall(function() return LocalPlayer:GetNetworkPing() * 1000 end)
        State.PerfRAM = okRam and type(ram) == "number" and ram or nil
        State.PerfPing = okPing and type(ping) == "number" and ping or nil
    end
    local function fmt(n) return type(n) == "number" and string.format("%.0f", n) or "--" end
    local stats = "FPS~ " .. fmt(State.PerfFPS) .. " | RAM " .. fmt(State.PerfRAM) .. " MB | Ping~ " .. fmt(State.PerfPing) .. " ms"
    if State.PerfMonitorLabel and not State.UiMinimized and State.PerfActivePage == "Settings" then State.PerfMonitorLabel:Set(stats, T.Text) end
    if State.PerfTimingLabel and not State.UiMinimized and State.PerfActivePage == "Settings" then
        local values = {}
        for _, name in ipairs({"Pet scan", "Fruit scan", "Booth fetch", "UI refresh"}) do
            local row = State.PerfSamples[name]
            table.insert(values, name .. ": " .. (row and string.format("%.1f ms (%d calls)", row.avg, row.calls) or "--"))
        end
        State.PerfTimingLabel:Set(table.concat(values, "\n"), T.Sub)
    end
    return stats
end
-- ===== END V17.25 =====

State.RefreshCloneStatus = function(forceInventory)
    if not win.CloneStatusText then return end
    local boothText = State.PerfBoothStatus()
    local listings = State.LastMyListings
    if type(listings) ~= "table" then
        local okListings, listingResult = pcall(getMyListings)
        listings = (okListings and type(listingResult) == "table") and listingResult or {}
    end
    local device = tostring(CFG.Webhook.DeviceName or getgenv().nomo_device_name or getgenv().NOMO_DEVICE_NAME or "")
    if device == "" then device = tostring(LocalPlayer.Name or "NOMO") end
    local uptime = math.max(0, math.floor(os.clock() - (State.StartedAt or os.clock())))
    local session = string.format("%02d:%02d", math.floor(uptime / 60), uptime % 60)
    local seller = CFG.Seller.AutoList and "ON" or (CFG.Seller.PreviewOnly and "PREVIEW" or "OFF")
    local sniper = CFG.Sniper.Enabled and (CFG.Sniper.DryRun and "DRY" or "ON") or "OFF"
    local webhook = CFG.Webhook.Enabled and "ON" or "OFF"
    if forceInventory or State.CloneInventoryDirty or os.clock() - (State.LastCloneInventoryAt or 0) >= State.PerfPolicy().count then
        State.LastCloneInventoryAt = os.clock()
        local okPets, count = pcall(State.PetCount)
        State.CloneInventoryCount = okPets and count or "?"
        State.CloneInventoryDirty = false
    end
    State.ClonePanelDirty = false
    State.LastClonePanelAt = os.clock()
    local function miniPad(label)
        label = tostring(label or "")
        return label .. string.rep(" ", math.max(1, 9 - #label))
    end
    local function miniRow(label, value, color)
        return ('<font color="#%s">%s</font><font color="#%s">%s</font>'):format(
            T.Sub:ToHex(),
            miniPad(label),
            (color or T.Text):ToHex(),
            tostring(value)
        )
    end
    win.CloneStatusText.Text = table.concat({
        miniRow("Device", device, T.Text),
        miniRow("Booth", boothText .. "  " .. tostring(#listings) .. "/50", boothText == "MINE" and T.Green or T.Sub),
        miniRow("Pets", tostring(State.CloneInventoryCount or 0), T.Red),
        miniRow("Seller", seller .. "  +" .. tostring(State.ListedThisSession or 0), CFG.Seller.AutoList and T.Green or T.Sub),
        miniRow("Sniper", sniper .. "  +" .. tostring(State.SnipedThisSession or 0), CFG.Sniper.Enabled and T.Green or T.Sub),
        miniRow("Webhook", webhook, CFG.Webhook.Enabled and T.Green or T.Sub),
        miniRow("Session", session, T.Accent),
    }, "\n")
    if win.CloneFooterText then
        win.CloneFooterText.Text = State.PerfDisplay()
    end
end

State.RefreshDashboard = function()
    if State.DashFruitStatusLabel then
        local scan = State.LastFruitScan
        local ready = type(scan) == "table" and #(scan.Candidates or {}) or nil
        local filters = type(scan) == "table" and #(scan.Filters or {}) or nil
        local text, color
        if CFG.Fruit.Enabled ~= true then
            text, color = "OFF", T.Sub
        elseif ready then
            text = "Ready " .. tostring(ready) .. " | F" .. tostring(filters or 0)
            color = ready > 0 and T.Green or T.Sub
        else
            text, color = "No Scan", T.Sub
        end
        State.DashFruitStatusLabel:Set(text, color)
    end

    if State.DashLog and (not State.PerfActivePage or State.PerfActivePage == "Dashboard")
        and State.PerfDashboardLogRevision ~= (State.PerfLogRevision or 0) then
        State.PerfDashboardLogRevision = State.PerfLogRevision or 0
        State.DashLog:Clear()
        for i = 1, math.min(5, #State.Logs) do
            State.DashLog:AddRich(formatEventLine(State.Logs[i]))
        end
    end
    if win.RuntimeFooterText then
        local session = math.floor(os.clock())
        local mins = math.floor(session / 60)
        local secs = session % 60
        local boothText = State.PerfBoothStatus()
        win.RuntimeFooterText.Text = ('<font color="#%s">Session:</font> <font color="#%s">%dm %02ds</font>   |   <font color="#%s">Seller:</font> <font color="#%s">%s/%s</font>   |   <font color="#%s">Sniper:</font> <font color="#%s">%s/%s</font>   |   <font color="#%s">Booth:</font> <font color="#%s">%s</font>   |   <font color="#%s">Pets:</font> <font color="#%s">%s</font>'):format(
            T.Sub:ToHex(),
            T.Accent:ToHex(),
            mins,
            secs,
            T.Sub:ToHex(),
            (CFG.Seller.AutoList and T.Green or T.Sub):ToHex(),
            CFG.Seller.AutoList and "ON" or "OFF",
            tostring(State.ListedThisSession or 0),
            T.Sub:ToHex(),
            (CFG.Sniper.Enabled and T.Green or T.Sub):ToHex(),
            CFG.Sniper.Enabled and "ON" or "OFF",
            tostring(State.SnipedThisSession or 0),
            T.Sub:ToHex(),
            (boothText == "MINE" and T.Green or T.Sub):ToHex(),
            tostring(boothText),
            T.Sub:ToHex(),
            T.Text:ToHex(),
            tostring(State.CloneInventoryCount or 0)
        )
    end
end

local function refreshPills()
    local now = os.clock()
    local minimized = State.UiMinimized == true
    local perfStarted = os.clock()
    local policy = State.PerfPolicy()
    local pillInterval = minimized and policy.mini or policy.pill
    local cloneInterval = minimized and policy.mini or policy.clone
    local dashboardInterval = policy.dashboard

    if State.UiRefreshDirty or now - (State.LastPillRefreshAt or 0) >= pillInterval then
        State.LastPillRefreshAt = now
        local boothText = State.PerfBoothStatus()
        if not minimized or State.UiRefreshDirty then
            win.Pills.Booth:Set(boothText, boothText == "MINE" and T.Green or (boothText == "FREE" and T.Yellow or T.Sub))
            local okBalance, balance = pcall(getTokenBalance)
            win.Pills.Balance:Set(commaNumber(okBalance and balance or 0), T.Green)
        end
        State.UpdatePerfStats()
        if not minimized then State.PerfDisplay() end
    end

    if State.ClonePanelDirty or now - (State.LastClonePanelAt or 0) >= cloneInterval then
        if State.RefreshShopStatus then pcall(State.RefreshShopStatus) end
        local okClone, cloneErr = pcall(State.RefreshCloneStatus, State.CloneInventoryDirty)
        if not okClone then
            State.LastClonePanelAt = now
            if win.CloneStatusText then
                win.CloneStatusText.Text = '<font color="#ff5c7a">Status refresh paused</font>\nScript still running'
            end
            dlog("Clone status refresh error", tostring(cloneErr))
        end
    end

    if (not minimized) and (State.UiRefreshDirty or now - (State.LastDashboardRefreshAt or 0) >= dashboardInterval) then
        State.LastDashboardRefreshAt = now
        local okDash, dashErr = pcall(State.RefreshDashboard)
        if not okDash then dlog("Dashboard refresh error", tostring(dashErr)) end
    end

    State.UiRefreshDirty = false
    State.PerfRecord("UI refresh", perfStarted)
end


--// DASHBOARD PAGE
State.SetBootStatus("dashboard ui")
State.DashboardPage = win:CreatePage("Dashboard")
State.DashToggleRow = State.DashboardPage:AddRow()
State.DashAutoSec = State.DashboardPage:AddSectionInRow(State.DashToggleRow, "Auto List", 1 / 3)
State.DashSniperSec = State.DashboardPage:AddSectionInRow(State.DashToggleRow, "Sniper", 1 / 3)
State.DashWebhookSec = State.DashboardPage:AddSectionInRow(State.DashToggleRow, "Webhook", 1 / 3)

State.DashAutoSec:AddToggle("Enabled", CFG.Seller.AutoList, function(v)
    CFG.Seller.AutoList = v
    CFG.Seller.PreviewOnly = not v
    State.SaveRuntimeSettings()
    log("Dashboard AutoList", tostring(v))
end)
State.DashSniperSec:AddToggle("Enabled", CFG.Sniper.Enabled, function(v)
    CFG.Sniper.Enabled = v
    if v then CFG.Sniper.DryRun = false end
    State.SaveRuntimeSettings()
    log("Dashboard Sniper", tostring(v), "DryRun", tostring(CFG.Sniper.DryRun))
end)
State.DashWebhookSec:AddToggle("Enabled", CFG.Webhook.Enabled == true, function(v)
    CFG.Webhook.Enabled = v
    State.SaveRuntimeSettings()
    log("Dashboard Webhook", tostring(v))
end)

State.DashActionRow = State.DashboardPage:AddRow()
State.DashRebuildSec = State.DashboardPage:AddSectionInRow(State.DashActionRow, "Rebuild", 0.20)
State.DashListingsSec = State.DashboardPage:AddSectionInRow(State.DashActionRow, "My Listing", 0.20)
State.DashFiltersSec = State.DashboardPage:AddSectionInRow(State.DashActionRow, "Filters", 0.20)
State.DashSniperNavSec = State.DashboardPage:AddSectionInRow(State.DashActionRow, "Sniper", 0.20)
State.DashFruitSec = State.DashboardPage:AddSectionInRow(State.DashActionRow, "Fruit", 0.20)
State.DashFruitStatusLabel = State.DashFruitSec:AddLabel("No Scan", T.Sub)

State.DashRebuildSec:AddButton("Smart Rebuild", function()
    task.spawn(function()
        smartRebuildBooth()
        task.wait(0.5)
        State.RefreshDashboard()
    end)
end)
State.DashListingsSec:AddButton("Manage", function()
    if State.OpenMyListingsManager then
        State.OpenMyListingsManager()
    else
        win:SelectPage("Listings")
    end
end, "outline")
State.DashFiltersSec:AddButton("Manage", function()
    if State.OpenFilterManager then
        State.OpenFilterManager()
    else
        win:SelectPage("Seller")
    end
end, "outline")
State.DashSniperNavSec:AddButton("Manage", function()
    if State.OpenSniperWatchlistManager then
        State.OpenSniperWatchlistManager()
    else
        win:SelectPage("Sniper")
    end
end, "outline")

State.DashFruitSec:AddButton("Manage", function()
    if State.OpenFruitFilterManager then
        State.OpenFruitFilterManager()
    else
        win:SelectPage("Fruit")
    end
end, "outline")
State.DashEventsSec = State.DashboardPage:AddSection("Recent Events")
State.DashLog = State.DashEventsSec:AddLog(64)

--// BOOTH PAGE
State.SetBootStatus("booth ui")
local boothPage = win:CreatePage("Booth")
State.BoothControlRow = boothPage:AddRow()
State.BoothAutoSec = boothPage:AddSectionInRow(State.BoothControlRow, "Auto Claim", 1 / 3)
State.BoothReclaimSec = boothPage:AddSectionInRow(State.BoothControlRow, "Smart Reclaim", 1 / 3)
State.BoothDistanceSec = boothPage:AddSectionInRow(State.BoothControlRow, "Distance", 1 / 3)

State.BoothAutoSec:AddToggle("Enabled", CFG.Booth.AutoClaim, function(v)
    CFG.Booth.AutoClaim = v
    State.SaveRuntimeSettings()
    log("AutoClaim", tostring(v))
end)


State.BoothReclaimSec:AddToggle("Enabled", CFG.Booth.SmartReclaim, function(v)
    CFG.Booth.SmartReclaim = v
    State.SaveRuntimeSettings()
    log("SmartReclaim", tostring(v))
end)

local boothMaxDist = State.BoothDistanceSec:AddInput("Max Middle", tostring(CFG.Booth.MaxMiddleDistance), function(v)
    CFG.Booth.MaxMiddleDistance = toNumber(v) or CFG.Booth.MaxMiddleDistance
end)

State.BoothActionRow = boothPage:AddRow()
State.BoothClaimSec = boothPage:AddSectionInRow(State.BoothActionRow, "Claim", 1 / 3)
State.BoothRefreshSec = boothPage:AddSectionInRow(State.BoothActionRow, "Refresh", 1 / 3)
State.BoothRebuildSec = boothPage:AddSectionInRow(State.BoothActionRow, "Rebuild", 1 / 3)

State.BoothInfoRow = boothPage:AddRow()
State.BoothStatusSec = boothPage:AddSectionInRow(State.BoothInfoRow, "Booth Status", 0.42)
State.BoothDataSec = boothPage:AddSectionInRow(State.BoothInfoRow, "Booth Data", 0.58)

State.BoothStatusLabel = State.BoothStatusSec:AddLabel("Booth: checking...", T.Sub)
State.BoothListingLabel = State.BoothStatusSec:AddLabel("Listings: ...", T.Text)
State.BoothSkinLabel = State.BoothStatusSec:AddLabel("Skin: " .. tostring(CFG.Booth.BoothSkin or "Default"), T.Text)
State.BoothClaimLabel = State.BoothStatusSec:AddLabel("Claim: every " .. tostring(CFG.Booth.ClaimInterval or 10) .. "s", T.Sub)

local boothLog = State.BoothDataSec:AddLog(112)

local function refreshBoothLog()
    refreshPills()
    CFG.Booth.MaxMiddleDistance = toNumber(boothMaxDist:Get()) or CFG.Booth.MaxMiddleDistance
    CFG.Booth.BoothSkin = tostring(CFG.Booth.BoothSkin or "Default")
    CFG.Booth.ClaimInterval = tonumber(CFG.Booth.ClaimInterval) or 10

    local items = getBoothSnapshot(true)
    local target, status = findBestBooth(true)
    local myListings = getMyListings(false)
    if State.BoothStatusLabel then
        State.BoothStatusLabel:Set("Booth: " .. tostring(status) .. " | " .. tostring(target and tostring(target.Id):sub(1, 8) or "none"), status == "MINE" and T.Green or (status == "FREE" and T.Yellow or T.Sub))
        State.BoothListingLabel:Set("Listings: " .. tostring(#myListings) .. "/50", T.Text)
        State.BoothSkinLabel:Set("Skin: " .. tostring(CFG.Booth.BoothSkin or "Default"), T.Text)
        State.BoothClaimLabel:Set("Claim: every " .. tostring(CFG.Booth.ClaimInterval or 10) .. "s | max d" .. tostring(CFG.Booth.MaxMiddleDistance), T.Sub)
    end
    local lines = {
        "Booths: " .. tostring(#items),
        "Best: " .. tostring(target and (target.Id:sub(1, 8) .. "...") or "None") .. " / " .. tostring(status),
        "------------------------------",
    }

    local displayItems = {}
    local hasMineInDisplay = false
    for i, item in ipairs(items) do
        if i <= 8 then
            table.insert(displayItems, item)
            if item.Status == "MINE" then hasMineInDisplay = true end
        elseif item.Status == "MINE" and not hasMineInDisplay then
            table.insert(displayItems, item)
            hasMineInDisplay = true
        end
    end

    for i, item in ipairs(displayItems) do

        local shortId = tostring(item.Id):sub(1, 8)
        local status = item.Status
        local owner = item.OwnerText

        if status == "FREE" then
            owner = "-"
        elseif status == "MINE" then
            owner = "YOU"
        else
            owner = tostring(owner):gsub("^Player_", "P_")
            if #owner > 10 then owner = owner:sub(1, 10) end
        end

        if CFG.UI and CFG.UI.CompactBoothData ~= false then
            table.insert(lines, string.format(
                "%02d. %-5s d%-3d %s",
                i,
                status,
                math.floor(item.MiddleDistance or 0),
                shortId
            ))
        else
            table.insert(lines, string.format(
                "%02d. %s | %s | owner %s | dist %d",
                i,
                item.Id,
                status,
                owner,
                math.floor(item.MiddleDistance or 0)
            ))
        end
    end
    if #items > #displayItems then
        table.insert(lines, "... +" .. tostring(#items - #displayItems) .. " more")
    end

    addLines(boothLog, lines)
end

State.BoothClaimSec:AddButton("Claim Best Free", function()
    claimBestFreeBooth()
    refreshBoothLog()
end)
State.BoothRefreshSec:AddButton("Refresh Data", refreshBoothLog, "outline")
State.BoothRebuildSec:AddButton("Smart Rebuild", function()
    task.spawn(function()
        smartRebuildBooth()
        task.wait(0.6)
        refreshBoothLog()
    end)
end)
task.defer(function()
    task.wait(1)
    if State.Running then
        pcall(refreshBoothLog)
    end
end)

--// SELLER PAGE
State.SetBootStatus("seller ui")
State.SellerPage = win:CreatePage("Seller")
State.SellerCtrl = State.SellerPage:AddSection("Seller Control")
State.SellerCtrl.Frame.LayoutOrder = 30
State.Sales.label = State.SellerCtrl:AddLabel("Session sales")
State.Sales.stockLabel = State.SellerCtrl:AddLabel("Checking stock")
State.SellerHealth.pet.label = State.SellerCtrl:AddLabel("Pets • Waiting")
State.SellerHealth.fruit.label = State.SellerCtrl:AddLabel("Fruit • Waiting")
State.SellerFilterRow = State.SellerPage:AddRow()
State.SellerFilterRow.LayoutOrder = 10
State.SellerFilterSec = State.SellerPage:AddSectionInRow(State.SellerFilterRow, "Filter Builder", 0.5)
State.SellerFilterRangeSec = State.SellerPage:AddSectionInRow(State.SellerFilterRow, "Filter Limits", 0.5)

State.SellerCompactRow = function(section, height)
    local row = make("Frame", {
        Size = UDim2.new(1, 0, 0, height or 30),
        BackgroundTransparency = 1,
    }, section.Frame)
    make("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        Padding = UDim.new(0, 8),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, row)
    return row
end

State.SellerCompactToggle = function(row, text, default, cb)
    local state = default == true
    local btn = make("TextButton", {
        Size = UDim2.new(0.5, -4, 1, 0),
        BackgroundColor3 = T.Card2,
        Text = "",
        BorderSizePixel = 0,
        AutoButtonColor = false,
    }, row)
    corner(btn, 7); stroke(btn)
    make("TextLabel", {
        Size = UDim2.new(1, -52, 1, 0),
        Position = UDim2.fromOffset(10, 0),
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = T.Text,
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, btn)
    local bg = make("Frame", {
        Size = UDim2.fromOffset(34, 18),
        Position = UDim2.new(1, -42, 0.5, -9),
        BackgroundColor3 = state and T.Accent or T.Toggle0,
        BorderSizePixel = 0,
    }, btn)
    corner(bg, 9)
    local knob = make("Frame", {
        Size = UDim2.fromOffset(14, 14),
        Position = state and UDim2.new(1, -16, 0.5, -7) or UDim2.new(0, 2, 0.5, -7),
        BackgroundColor3 = T.Text,
        BorderSizePixel = 0,
    }, bg)
    corner(knob, 7)
    local function set(v)
        state = v == true
        bg.BackgroundColor3 = state and T.Accent or T.Toggle0
        knob.Position = state and UDim2.new(1, -16, 0.5, -7) or UDim2.new(0, 2, 0.5, -7)
        if cb then cb(state) end
    end
    btn.Activated:Connect(function() set(not state) end)
    return {Set = function(_, v) set(v) end, Get = function() return state end}
end

State.SellerCompactButton = function(row, text, cb, style)
    local filled = style ~= "outline"
    local btn = make("TextButton", {
        Size = UDim2.new(1 / 3, -6, 1, 0),
        BackgroundColor3 = filled and T.Accent or T.Card2,
        Text = text,
        TextColor3 = filled and Color3.new(1, 1, 1) or T.Accent,
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        BorderSizePixel = 0,
    }, row)
    corner(btn, 7)
    if not filled then stroke(btn, T.Accent, 0.45) end
    btn.Activated:Connect(function() if cb then cb() end end)
    return btn
end

State.SellerToggleRow = State.SellerCompactRow(State.SellerCtrl, 30)
State.SellerCompactToggle(State.SellerToggleRow, "Auto List", CFG.Seller.AutoList, function(v)
    CFG.Seller.AutoList = v
    CFG.Seller.PreviewOnly = not v
    State.SaveRuntimeSettings()
    log("AutoList", tostring(v))
end)

State.SellerCompactToggle(State.SellerToggleRow, "Preview Only", CFG.Seller.PreviewOnly, function(v)
    CFG.Seller.PreviewOnly = v
    if v then CFG.Seller.AutoList = false end
    State.SaveRuntimeSettings()
    log("PreviewOnly", tostring(v))
end)

State.SellerActionRow = State.SellerCompactRow(State.SellerCtrl, 32)
State.SellerCompactButton(State.SellerActionRow, "LIST UNTIL BOOTH FULL", function()
    CFG.Seller.BoothCap = 50
    CFG.Seller.ListOnceMax = 50
    CFG.Seller.MaxAutoListSession = 50
    task.spawn(function()
        State.RunBoothMutation("manual-list-full:" .. tostring(os.clock()), function()
            listOnce(50)
        end)
    end)
end)

State.SellerCompactButton(State.SellerActionRow, "REMOVE ALL LISTINGS", function()
    task.spawn(function()
        State.RunBoothMutation("manual-remove-all:" .. tostring(os.clock()), function()
            removeAllMyListings(CFG.Listings.RemoveAllMax or 50)
            task.wait(0.6)
            refreshSellerLog(true)
        end)
    end)
end, "outline")

State.SellerCompactButton(State.SellerActionRow, "RELOAD CONFIG", function()
    task.spawn(function()
        local ok, err = pcall(function()
            State.ReloadRemoteConfig(true, true) -- manual = fresh fetch, intentionally bypass timer/backoff
        end)
        if not ok then log("Manual remote reload error", tostring(err)) end
        task.wait(0.2)
        refreshSellerLog(true)
    end)
end, "outline")


State.SellerFilterSec:AddDropdown("Listing Weight Mode", {"Base", "Visual"}, CFG.Seller.WeightMode or "Base", function(v)
    CFG.Seller.WeightMode = tostring(v or "Base")
    log("ListingWeightMode", CFG.Seller.WeightMode)
end)

State.PetNameInput = State.SellerFilterSec:AddSearchDropdown("Pet", State.PetList or {}, "Ankylosaurus")
State.SellerPriceInput = State.SellerFilterSec:AddInput("Price", "111")
State.MutationInput = State.SellerFilterSec:AddSearchDropdown("Mutation", State.MutationList or {"Any", "Normal", "Mutated Only"}, "Any")
State.SellerMinKgInput = State.SellerFilterRangeSec:AddInput("Min Base KG", "0")
State.SellerMaxKgInput = State.SellerFilterRangeSec:AddInput("Max Base KG", "3")
State.SellerMinAgeInput = State.SellerFilterRangeSec:AddInput("Min Age", "1")
State.SellerMaxAgeInput = State.SellerFilterRangeSec:AddInput("Max Age", "100")
State.SellerVariantInput = { Get = function() return "Any" end } -- hatch type is part of Pet name, e.g. GIANT Barn Owl
State.SellerMaxListedInput = State.SellerFilterRangeSec:AddInput("Per Filter Cap", "5")
State.SellerFilterRangeSec:AddButton("Manage Filters", function()
    if State.OpenFilterManager then
        State.OpenFilterManager()
    end
end)

State.OpenFilterEditPopup = function(index, managerOverlay)
    State.LoadLocalFilters()
    index = toInt(index)
    local f = index and State.FilterData.Filters and State.FilterData.Filters[index]
    if not f then
        log("Edit filter failed", "bad index", tostring(index))
        return
    end

    local overlay = make("Frame", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundColor3 = Color3.new(0, 0, 0),
        BackgroundTransparency = 0.3,
        BorderSizePixel = 0,
        ZIndex = 100,
    }, win.Gui)
    local modal = make("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0.5, 0),
        Size = UDim2.fromOffset(420, 260),
        BackgroundColor3 = T.Card,
        BorderSizePixel = 0,
        ZIndex = 101,
    }, overlay)
    corner(modal, 10); stroke(modal); pad(modal, 12)

    make("TextLabel", {
        Size = UDim2.new(1, 0, 0, 28),
        BackgroundTransparency = 1,
        Text = "Edit Filter - " .. tostring(f.Pet or "?"),
        TextColor3 = T.Text,
        Font = Enum.Font.GothamBold,
        TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 102,
    }, modal)

    make("TextLabel", {
        Size = UDim2.new(1, 0, 0, 50),
        Position = UDim2.fromOffset(0, 32),
        BackgroundTransparency = 1,
        Text = string.format("Base KG %s-%s | Age %s-%s | Mutation %s",
            tostring(f.MinWeight or 0),
            tostring(f.MaxWeight or "?"),
            tostring(f.MinLevel or 1),
            tostring(f.MaxLevel or 100),
            tostring(f.Mutation or "Any")
        ),
        TextColor3 = T.Sub,
        Font = Enum.Font.Code,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextWrapped = true,
        ZIndex = 102,
    }, modal)

    make("TextLabel", {
        Size = UDim2.new(0, 120, 0, 26),
        Position = UDim2.fromOffset(0, 92),
        BackgroundTransparency = 1,
        Text = "Price",
        TextColor3 = T.Sub,
        Font = Enum.Font.Gotham,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 102,
    }, modal)
    local priceBox = make("TextBox", {
        Size = UDim2.new(1, -130, 0, 26),
        Position = UDim2.fromOffset(130, 92),
        BackgroundColor3 = T.Card2,
        Text = tostring(f.Price or ""),
        TextColor3 = T.Text,
        Font = Enum.Font.Gotham,
        TextSize = 12,
        ClearTextOnFocus = false,
        BorderSizePixel = 0,
        ZIndex = 102,
    }, modal)
    corner(priceBox, 6); stroke(priceBox); pad(priceBox, 0, 0, 6, 6)

    make("TextLabel", {
        Size = UDim2.new(0, 120, 0, 26),
        Position = UDim2.fromOffset(0, 126),
        BackgroundTransparency = 1,
        Text = "Max Listing",
        TextColor3 = T.Sub,
        Font = Enum.Font.Gotham,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 102,
    }, modal)
    local maxBox = make("TextBox", {
        Size = UDim2.new(1, -130, 0, 26),
        Position = UDim2.fromOffset(130, 126),
        BackgroundColor3 = T.Card2,
        Text = tostring(f.MaxListedPet or 5),
        TextColor3 = T.Text,
        Font = Enum.Font.Gotham,
        TextSize = 12,
        ClearTextOnFocus = false,
        BorderSizePixel = 0,
        ZIndex = 102,
    }, modal)
    corner(maxBox, 6); stroke(maxBox); pad(maxBox, 0, 0, 6, 6)

    local saveBtn = make("TextButton", {
        Size = UDim2.fromOffset(130, 30),
        Position = UDim2.new(1, -272, 1, -34),
        BackgroundColor3 = T.Accent,
        Text = "Save",
        TextColor3 = Color3.new(1, 1, 1),
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        BorderSizePixel = 0,
        ZIndex = 102,
    }, modal)
    corner(saveBtn, 7)
    local cancelBtn = make("TextButton", {
        Size = UDim2.fromOffset(130, 30),
        Position = UDim2.new(1, -134, 1, -34),
        BackgroundColor3 = T.Card2,
        Text = "Cancel",
        TextColor3 = T.Text,
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        BorderSizePixel = 0,
        ZIndex = 102,
    }, modal)
    corner(cancelBtn, 7); stroke(cancelBtn)

    cancelBtn.Activated:Connect(function()
        overlay:Destroy()
    end)
    saveBtn.Activated:Connect(function()
        State.LoadLocalFilters()
        local row = State.FilterData.Filters and State.FilterData.Filters[index]
        if row then
            row.Price = clampPrice(priceBox.Text) or row.Price
            row.MaxListedPet = toInt(maxBox.Text) or row.MaxListedPet or 5
            local ok = saveFilters()
            if CFG.Seller.RemoteConfigEnabled and tostring(CFG.Seller.RemoteConfigURL or "") ~= "" then
                CFG.Seller.RemoteConfigEnabled = false
                log("Remote config disabled after local filter edit")
            end
            log("Updated filter", tostring(index), tostring(row.Pet or "?"), "price", tostring(row.Price), "max", tostring(row.MaxListedPet), "saved=" .. tostring(ok), getFilterPath())
            refreshSellerLog(true)
        end
        overlay:Destroy()
        if managerOverlay then managerOverlay:Destroy() end
        State.OpenFilterManager()
    end)
end

State.OpenFilterManager = function()
    State.LoadLocalFilters()
    local overlay = make("Frame", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundColor3 = Color3.new(0, 0, 0),
        BackgroundTransparency = 0.35,
        BorderSizePixel = 0,
        ZIndex = 90,
    }, win.Gui)
    local modal = make("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0.5, 0),
        Size = UDim2.fromOffset(State.UiModalW or 500, State.UiModalH or 270),
        BackgroundColor3 = T.Card,
        BorderSizePixel = 0,
        ZIndex = 91,
    }, overlay)
    corner(modal, 10); stroke(modal); pad(modal, 10)

    local title = make("TextLabel", {
        Size = UDim2.new(1, -74, 0, 26),
        BackgroundTransparency = 1,
        Text = "Manage Listing Filters",
        TextColor3 = T.Text,
        Font = Enum.Font.GothamBold,
        TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 92,
    }, modal)
    local closeBtn = make("TextButton", {
        Size = UDim2.fromOffset(64, 24),
        Position = UDim2.new(1, -64, 0, 0),
        BackgroundColor3 = T.Card2,
        Text = "Done",
        TextColor3 = T.Text,
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        BorderSizePixel = 0,
        ZIndex = 92,
    }, modal)
    corner(closeBtn, 7); stroke(closeBtn)

    local list = make("ScrollingFrame", {
        Size = UDim2.new(1, 0, 1, -34),
        Position = UDim2.fromOffset(0, 32),
        BackgroundColor3 = T.Card2,
        BorderSizePixel = 0,
        ScrollBarThickness = 4,
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        CanvasSize = UDim2.new(),
        ZIndex = 92,
    }, modal)
    corner(list, 8); pad(list, 5); vlist(list, 4)

    closeBtn.Activated:Connect(function() overlay:Destroy() end)

    for i, f in ipairs(getFilters()) do
        local row = make("Frame", {
            Size = UDim2.new(1, 0, 0, 46),
            BackgroundColor3 = T.Card,
            BorderSizePixel = 0,
            ZIndex = 93,
        }, list)
        corner(row, 7); stroke(row)
        make("TextLabel", {
            Size = UDim2.new(1, -116, 0, 20),
            Position = UDim2.fromOffset(8, 5),
            BackgroundTransparency = 1,
            RichText = true,
            Text = string.format('%02d. %s | <font color="#%s">P %s</font> | <font color="#%s">KG %s-%s</font> | Age %s-%s',
                i,
                tostring(f.Pet or "?"):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"),
                T.Yellow:ToHex(),
                tostring(f.Price or "?"),
                T.Accent:ToHex(),
                tostring(f.MinWeight or 0),
                tostring(f.MaxWeight or "?"),
                tostring(f.MinLevel or 1),
                tostring(f.MaxLevel or 100)
            ),
            TextColor3 = T.Text,
            Font = Enum.Font.Code,
            TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 94,
        }, row)
        make("TextLabel", {
            Size = UDim2.new(1, -116, 0, 18),
            Position = UDim2.fromOffset(8, 24),
            BackgroundTransparency = 1,
            RichText = true,
            Text = string.format('Mutation <font color="#%s">%s</font> | <font color="#%s">Max %s</font> per filter',
                T.Text:ToHex(),
                tostring(f.Mutation or "Any"):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"),
                T.Green:ToHex(),
                tostring(f.MaxListedPet or 5)
            ),
            TextColor3 = T.Sub,
            Font = Enum.Font.Code,
            TextSize = 10,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 94,
        }, row)
        local editBtn = make("TextButton", {
            Size = UDim2.fromOffset(50, 24),
            Position = UDim2.new(1, -104, 0.5, -12),
            BackgroundColor3 = T.Card2,
            Text = "Edit",
            TextColor3 = T.Accent,
            Font = Enum.Font.GothamBold,
            TextSize = 11,
            BorderSizePixel = 0,
            ZIndex = 94,
        }, row)
        corner(editBtn, 6); stroke(editBtn)
        local delBtn = make("TextButton", {
            Size = UDim2.fromOffset(36, 24),
            Position = UDim2.new(1, -44, 0.5, -12),
            BackgroundColor3 = Color3.fromRGB(255, 72, 86),
            Text = "X",
            TextColor3 = Color3.new(1, 1, 1),
            Font = Enum.Font.GothamBold,
            TextSize = 12,
            BorderSizePixel = 0,
            ZIndex = 94,
        }, row)
        corner(delBtn, 6)

        editBtn.Activated:Connect(function()
            State.OpenFilterEditPopup(f.Row or i, overlay)
        end)
        delBtn.Activated:Connect(function()
            State.OpenConfirmPopup("Delete Filter", "Remove this listing filter from config?", "Delete", function()
                deleteFilter(f.Row or i)
                refreshSellerLog(true)
                overlay:Destroy()
                State.OpenFilterManager()
            end)
        end)
    end
end

State.SellerFilterLogSec = State.SellerPage:AddSection("Active Filters / Candidates")
State.SellerFilterLogSec.Frame.LayoutOrder = 20
State.SellerLog = State.SellerFilterLogSec:AddLog(125)

State.DiagnosePetFilter = function(petName)
    petName = tostring(petName or "")
    local target = norm(petName)
    local pets = getInventoryPets()
    local myCounts = countMyListingsByPet()
    local scan = buildCandidates()

    local lines = {
        "Diagnose: " .. petName,
        "Listing Weight Mode: " .. tostring(CFG.Seller.WeightMode or "Base"),
        "Already in booth: " .. tostring(myCounts[target] or 0),
        "------------------------------",
        "Owned matching name:",
    }

    local found = 0
    for _, p in ipairs(pets) do
        if target == "" or p.NameNorm == target then
            found += 1
            local flags = ""
            if p.Locked then flags ..= " LOCKED" end
            if p.Favorite then flags ..= " FAV" end
            if p.AlreadyListed then flags ..= " LISTED" end

            table.insert(lines, string.format(
                "%02d. Base %.2f | Visual %.2f | Age %s%s",
                found,
                tonumber(p.BaseWeight or p.Weight) or 0,
                tonumber(p.VisualWeight or p.Weight) or 0,
                tostring(p.Age or "?"),
                flags
            ))
        end
    end

    local cand, skipped = 0, 0
    for _, c in ipairs(scan.Candidates or {}) do
        if c.Pet and c.Pet.NameNorm == target then cand += 1 end
    end
    for _, s in ipairs(scan.Skipped or {}) do
        if s.Pet and s.Pet.NameNorm == target then skipped += 1 end
    end

    table.insert(lines, "------------------------------")
    table.insert(lines, "Candidates: " .. tostring(cand))
    table.insert(lines, "Skipped: " .. tostring(skipped))
    table.insert(lines, "Skipped detail:")

    local shown = 0
    for _, s in ipairs(scan.Skipped or {}) do
        if s.Pet and s.Pet.NameNorm == target then
            shown += 1
            if shown > 14 then
                table.insert(lines, "... +" .. tostring(skipped - 14) .. " more")
                break
            end
            local p = s.Pet or {}
            table.insert(lines, string.format(
                "%02d. Base %.2f | Visual %.2f | Age %s | %s",
                shown,
                tonumber(p.BaseWeight or p.Weight) or 0,
                tonumber(p.VisualWeight or p.Weight) or 0,
                tostring(p.Age or "?"),
                tostring(s.Reason or "?")
            ))
        end
    end

    return lines
end

refreshSellerLog = function(showCandidates)
    local filters = getFilters()
    local myListings = getMyListings(false)
    local lines = {
        "Filters: " .. tostring(#filters),
        "Booth listings: " .. tostring(#myListings) .. " / " .. tostring(CFG.Seller.BoothCap or 50),
        "Listed this run: " .. tostring(State.ListedThisSession or 0),
        "Listing weight mode: " .. tostring(CFG.Seller.WeightMode or "Base") .. " KG",
        "Per filter cap: enabled",
        "Auto smart rebuild: " .. tostring(CFG.Seller.AutoSmartRebuildOnStart),
        "Remote config: " .. tostring(CFG.Seller.RemoteConfigEnabled) .. " | " .. tostring((CFG.Seller.RemoteConfigURL ~= "" and "URL set") or "no URL"),
        "Verify after list: " .. tostring(CFG.Seller.VerifyAfterList),
        "------------------------------",
    }

    for i, f in ipairs(filters) do
        if i > 10 then
            table.insert(lines, "... +" .. tostring(#filters - 10) .. " more filters")
            break
        end
        table.insert(lines, string.format(
            "%02d. %s | Price %s | Base KG %s-%s | Age %s-%s | Mut %s | Max %s",
            i,
            f.Pet,
            tostring(f.Price),
            fmtKg(f.MinWeight),
            fmtKg(f.MaxWeight),
            tostring(f.MinLevel),
            tostring(f.MaxLevel),
            tostring(f.Mutation or "Any"),
            tostring(f.MaxListedPet or 5)
        ))
    end

    if showCandidates then
        local scan = buildCandidates()
        table.insert(lines, "------------------------------")
        table.insert(lines, string.format(
            "Pets %d | Candidates %d | Skipped %d",
            #scan.Pets,
            #scan.Candidates,
            #scan.Skipped
        ))

        for i, c in ipairs(scan.Candidates) do
            if i > 12 then
                table.insert(lines, "... +" .. tostring(#scan.Candidates - 12) .. " more candidates")
                break
            end
            table.insert(lines, string.format(
                "%02d. %s | Base %s | Visual %s | Age %s | Mut %s | price %s %s",
                i,
                c.Pet.Name,
                fmtKg(c.Pet.BaseWeight),
                fmtKg(c.Pet.VisualWeight),
                tostring(c.Pet.Age or "?"),
                tostring(c.Pet.Mutation or "Normal"),
                tostring(c.Filter.Price),
                filterRiskText(c.Filter)
            ))
        end

        if CFG.Seller.ShowSkipReasons and #scan.Skipped > 0 then
            table.insert(lines, "------------------------------")
            table.insert(lines, "Skipped sample:")
            for i, s in ipairs(scan.Skipped) do
                if i > 8 then
                    table.insert(lines, "... +" .. tostring(#scan.Skipped - 8) .. " more skipped")
                    break
                end
                local p = s.Pet or {}
                table.insert(lines, string.format(
                    "%02d. %s | Base %s | Visual %s | Age %s | Mut %s | %s",
                    i,
                    tostring(p.Name or "?"),
                    fmtKg(p.BaseWeight or p.Weight),
                    fmtKg(p.VisualWeight or p.Weight),
                    tostring(p.Age or "?"),
                    tostring(p.Mutation or "Normal"),
                    tostring(s.Reason or "?")
                ))
            end
        end
    end

    addLines(State.SellerLog, lines)
end

State.SellerFilterSec:AddButton("+ Add Filter", function()
    addFilter(
        State.PetNameInput:Get(),
        State.SellerPriceInput:Get(),
        State.SellerMinKgInput:Get(),
        State.SellerMaxKgInput:Get(),
        State.SellerMinAgeInput:Get(),
        State.SellerMaxAgeInput:Get(),
        State.MutationInput:Get(),
        State.SellerMaxListedInput:Get(),
        State.SellerVariantInput:Get()
    )
    refreshSellerLog(true)
end)

State.SellerFilterSec:AddButton("Preview Candidates", function()
    refreshSellerLog(true)
end, "outline")

State.SellerFilterLogSec:AddButton("Clear All Filters", function()
    State.OpenConfirmPopup("Clear Filters", "Remove every listing filter from config?", "Clear", function()
        clearFilters()
        refreshSellerLog(false)
    end)
end, "outline")

--// LISTINGS PAGE
State.SetBootStatus("listings ui")
State.ListingsPage = win:CreatePage("Listings")
State.ListingActionRow = State.ListingsPage:AddRow()
State.ListingManageSec = State.ListingsPage:AddSectionInRow(State.ListingActionRow, "My Listing", 0.25)
State.ListingRefreshSec = State.ListingsPage:AddSectionInRow(State.ListingActionRow, "Refresh", 0.25)
State.ListingRemoveSec = State.ListingsPage:AddSectionInRow(State.ListingActionRow, "Remove All", 0.25)
State.ListingMarketSec = State.ListingsPage:AddSectionInRow(State.ListingActionRow, "Compare", 0.25)
State.ListingRow = State.ListingsPage:AddRow()
State.MyListingSec = State.ListingsPage:AddSectionInRow(State.ListingRow, "My Listings", 0.55)
State.AllListingSec = State.ListingsPage:AddSectionInRow(State.ListingRow, "Price Compare", 0.45)

State.MyListingList = make("ScrollingFrame", {
    Size = UDim2.new(1, 0, 0, 156),
    BackgroundColor3 = T.BG,
    BorderSizePixel = 0,
    ScrollBarThickness = 4,
    ScrollBarImageColor3 = T.Border,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
}, State.MyListingSec.Frame)
corner(State.MyListingList, 8); stroke(State.MyListingList); pad(State.MyListingList, 6, 6, 6, 6); vlist(State.MyListingList, 4)

State.MarketLog = State.AllListingSec:AddLog(156)

function State.ClearListingRows()
    for _, child in ipairs(State.MyListingList:GetChildren()) do
        if child:IsA("Frame") or child:IsA("TextLabel") then
            child:Destroy()
        end
    end
end

function State.MakeListingRow(i, l)
    local row = make("Frame", {
        Size = UDim2.new(1, -4, 0, 34),
        BackgroundColor3 = T.Card2,
        BorderSizePixel = 0,
    }, State.MyListingList)
    corner(row, 7)

    local xBtn = make("TextButton", {
        Size = UDim2.fromOffset(24, 24),
        Position = UDim2.new(0, 6, 0.5, -12),
        BackgroundColor3 = T.Red,
        Text = "X",
        TextColor3 = Color3.new(1, 1, 1),
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        BorderSizePixel = 0,
        AutoButtonColor = false,
    }, row)
    corner(xBtn, 6)

    local info = make("TextLabel", {
        Size = UDim2.new(1, -40, 1, 0),
        Position = UDim2.fromOffset(36, 0),
        BackgroundTransparency = 1,
        Text = string.format(
            "%02d. %s | %s | %s | id %s",
            i,
            tostring(l.PetType or "?"),
            tostring(l.ItemType or "?"),
            commaNumber(l.Price),
            tostring(l.ListingUUID or ""):sub(1, 8)
        ),
        TextColor3 = T.Text,
        Font = Enum.Font.Gotham,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }, row)

    xBtn.Activated:Connect(function()
        xBtn.Text = "..."
        task.spawn(function()
            local ran = State.RunBoothMutation("manual-remove-one:" .. tostring(l.ListingUUID), function()
                local ok = removeListingUUID(l.ListingUUID)
                task.wait(0.35)
                refreshMyListingsLog()
                if not ok then
                    log("X remove failed", tostring(l.ListingUUID))
                end
            end)
            if not ran and xBtn and xBtn.Parent then xBtn.Text = "X" end
        end)
    end)
end

function refreshMyListingsLog()
    local my = getMyListings()
    State.TrackSoldListings(my)
    State.ClearListingRows()

    make("TextLabel", {
        Size = UDim2.new(1, 0, 0, 22),
        BackgroundTransparency = 1,
        Text = "My listings: " .. tostring(#my) .. "   |   tap X to remove",
        TextColor3 = T.Sub,
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, State.MyListingList)

    for i, l in ipairs(my) do
        if i > 50 then
            make("TextLabel", {
                Size = UDim2.new(1, 0, 0, 22),
                BackgroundTransparency = 1,
                Text = "... +" .. tostring(#my - 50) .. " more",
                TextColor3 = T.Sub,
                Font = Enum.Font.Gotham,
                TextSize = 11,
                TextXAlignment = Enum.TextXAlignment.Left,
            }, State.MyListingList)
            break
        end
        State.MakeListingRow(i, l)
    end
end

State.OpenMyListingsManager = function()
    local my = getMyListings()
    State.TrackSoldListings(my)

    local overlay = make("Frame", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundColor3 = Color3.new(0, 0, 0),
        BackgroundTransparency = 0.35,
        BorderSizePixel = 0,
        ZIndex = 90,
    }, win.Gui)
    local modal = make("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0.5, 0),
        Size = UDim2.fromOffset(State.UiModalW or 500, State.UiModalH or 270),
        BackgroundColor3 = T.Card,
        BorderSizePixel = 0,
        ZIndex = 91,
    }, overlay)
    corner(modal, 10); stroke(modal); pad(modal, 10)

    make("TextLabel", {
        Size = UDim2.new(1, -74, 0, 26),
        BackgroundTransparency = 1,
        Text = "Manage My Listings",
        TextColor3 = T.Text,
        Font = Enum.Font.GothamBold,
        TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 92,
    }, modal)
    local closeBtn = make("TextButton", {
        Size = UDim2.fromOffset(64, 24),
        Position = UDim2.new(1, -64, 0, 0),
        BackgroundColor3 = T.Card2,
        Text = "Done",
        TextColor3 = T.Text,
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        BorderSizePixel = 0,
        ZIndex = 92,
    }, modal)
    corner(closeBtn, 7); stroke(closeBtn)

    local list = make("ScrollingFrame", {
        Size = UDim2.new(1, 0, 1, -34),
        Position = UDim2.fromOffset(0, 32),
        BackgroundColor3 = T.Card2,
        BorderSizePixel = 0,
        ScrollBarThickness = 4,
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        CanvasSize = UDim2.new(),
        ZIndex = 92,
    }, modal)
    corner(list, 8); pad(list, 5); vlist(list, 4)

    closeBtn.Activated:Connect(function() overlay:Destroy() end)

    if #my == 0 then
        make("TextLabel", {
            Size = UDim2.new(1, 0, 0, 32),
            BackgroundTransparency = 1,
            Text = "No active booth listings found.",
            TextColor3 = T.Sub,
            Font = Enum.Font.Gotham,
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 93,
        }, list)
        return
    end

    for i, l in ipairs(my) do
        if i > 50 then
            make("TextLabel", {
                Size = UDim2.new(1, 0, 0, 26),
                BackgroundTransparency = 1,
                Text = "... +" .. tostring(#my - 50) .. " more",
                TextColor3 = T.Sub,
                Font = Enum.Font.Gotham,
                TextSize = 11,
                TextXAlignment = Enum.TextXAlignment.Left,
                ZIndex = 93,
            }, list)
            break
        end

        local row = make("Frame", {
            Size = UDim2.new(1, 0, 0, 46),
            BackgroundColor3 = T.Card,
            BorderSizePixel = 0,
            ZIndex = 93,
        }, list)
        corner(row, 7); stroke(row)
        make("TextLabel", {
            Size = UDim2.new(1, -54, 0, 20),
            Position = UDim2.fromOffset(8, 5),
            BackgroundTransparency = 1,
            RichText = true,
            Text = string.format('%02d. %s | <font color="#%s">%s Tokens</font>',
                i,
                tostring(l.PetType or "?"):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"),
                T.Yellow:ToHex(),
                commaNumber(l.Price)
            ),
            TextColor3 = T.Text,
            Font = Enum.Font.Code,
            TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 94,
        }, row)
        make("TextLabel", {
            Size = UDim2.new(1, -54, 0, 18),
            Position = UDim2.fromOffset(8, 24),
            BackgroundTransparency = 1,
            RichText = true,
            Text = string.format('%s | <font color="#%s">id %s</font>',
                tostring(l.ItemType or "?"):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"),
                T.Accent:ToHex(),
                tostring(l.ListingUUID or ""):sub(1, 8)
            ),
            TextColor3 = T.Sub,
            Font = Enum.Font.Code,
            TextSize = 10,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 94,
        }, row)
        local delBtn = make("TextButton", {
            Size = UDim2.fromOffset(36, 24),
            Position = UDim2.new(1, -44, 0.5, -12),
            BackgroundColor3 = T.Red,
            Text = "X",
            TextColor3 = Color3.new(1, 1, 1),
            Font = Enum.Font.GothamBold,
            TextSize = 12,
            BorderSizePixel = 0,
            ZIndex = 94,
        }, row)
        corner(delBtn, 6)
        delBtn.Activated:Connect(function()
            delBtn.Text = "..."
            task.spawn(function()
                local ran = State.RunBoothMutation("manual-popup-remove:" .. tostring(l.ListingUUID), function()
                    local ok = removeListingUUID(l.ListingUUID)
                    task.wait(0.35)
                    refreshMyListingsLog()
                    if not ok then
                        log("Popup remove failed", tostring(l.ListingUUID))
                    end
                    overlay:Destroy()
                    State.OpenMyListingsManager()
                end)
                if not ran and delBtn and delBtn.Parent then delBtn.Text = "X" end
            end)
        end)
    end
end

function State.RefreshMarketSample()
    local all = getAllListings()
    local my = getMyListings()
    local myId = tostring(getPlayerId())
    local wanted, wantedCount, mineByKey, nameByKey = {}, 0, {}, {}
    for _, l in ipairs(my) do
        local key = norm(l.PetType)
        if key ~= "" and not wanted[key] then
            wanted[key] = true
            wantedCount += 1
        end
        if key ~= "" then
            mineByKey[key] = mineByKey[key] or {}
            table.insert(mineByKey[key], tonumber(l.Price) or 0)
            nameByKey[key] = tostring(l.PetType or "?")
        end
    end

    local sample, marketByKey = {}, {}
    if wantedCount > 0 then
        for _, l in ipairs(all) do
            local key = norm(l.PetType)
            if wanted[key] then
                table.insert(sample, l)
                if tostring(l.OwnerId or "") ~= myId then
                    marketByKey[key] = marketByKey[key] or {}
                    table.insert(marketByKey[key], tonumber(l.Price) or 0)
                    nameByKey[key] = nameByKey[key] or tostring(l.PetType or "?")
                end
            end
        end
        table.sort(sample, function(a, b)
            local an, bn = tostring(a.PetType or ""), tostring(b.PetType or "")
            if an == bn then return (tonumber(a.Price) or 0) < (tonumber(b.Price) or 0) end
            return an < bn
        end)
    else
        sample = all
    end

    local lines = {}
    if wantedCount > 0 then
        table.insert(lines, "Price compare: " .. tostring(wantedCount) .. " listed pet type(s) | market rows " .. tostring(#sample))
        table.insert(lines, "------------------------------")

        local keys = {}
        for key in pairs(mineByKey) do table.insert(keys, key) end
        table.sort(keys, function(a, b) return tostring(nameByKey[a] or a) < tostring(nameByKey[b] or b) end)

        for i, key in ipairs(keys) do
            if i > 8 then
                table.insert(lines, "... +" .. tostring(#keys - 8) .. " more pet type(s)")
                break
            end

            local minePrices = mineByKey[key] or {}
            table.sort(minePrices)
            local mineLow = minePrices[1] or 0
            local mineHigh = minePrices[#minePrices] or mineLow
            local mineText = mineLow == mineHigh and commaNumber(mineLow) or (commaNumber(mineLow) .. "-" .. commaNumber(mineHigh))

            local prices = marketByKey[key] or {}
            table.sort(prices)
            if #prices == 0 then
                table.insert(lines, string.format("%02d. [NO DATA] %s | mine %s | market none",
                    i,
                    tostring(nameByKey[key] or "?"),
                    mineText
                ))
            else
                local sum = 0
                for _, p in ipairs(prices) do sum += tonumber(p) or 0 end
                local low = prices[1] or 0
                local high = prices[#prices] or low
                local avg = math.floor((sum / math.max(1, #prices)) + 0.5)
                local verdict = "FAIR"
                if mineLow > math.max(low, avg * 1.2) then
                    verdict = "HIGH"
                elseif mineHigh < avg * 0.85 then
                    verdict = "LOW"
                end
                table.insert(lines, string.format("%02d. [%s] %s | mine %s | mkt %s-%s avg %s",
                    i,
                    verdict,
                    tostring(nameByKey[key] or "?"),
                    mineText,
                    commaNumber(low),
                    commaNumber(high),
                    commaNumber(avg)
                ))
                table.insert(lines, "    samples " .. tostring(math.min(#prices, 5)) .. "/" .. tostring(#prices) .. ": " .. table.concat((function()
                    local out = {}
                    for j = 1, math.min(#prices, 5) do table.insert(out, commaNumber(prices[j])) end
                    return out
                end)(), ", "))
            end
        end
    else
        table.insert(lines, "All listings: " .. tostring(#all) .. " (no booth listings to match)")
        table.insert(lines, "------------------------------")

        for i, l in ipairs(sample) do
            if i > 10 then
                table.insert(lines, "... +" .. tostring(#sample - 10) .. " more")
                break
            end
            table.insert(lines, string.format(
                "%02d. %s | price %s | owner %s",
                i,
                tostring(l.PetType or "?"),
                commaNumber(l.Price),
                tostring(l.OwnerName or "?")
            ))
        end
    end
    if #sample == 0 and wantedCount > 0 then
        table.insert(lines, "No matching market listings found for your booth pets.")
    end

    addLines(State.MarketLog, lines)
end

State.ListingManageSec:AddButton("Manage", function()
    if State.OpenMyListingsManager then
        State.OpenMyListingsManager()
    else
        refreshMyListingsLog()
    end
end)
State.ListingRefreshSec:AddButton("Refresh", refreshMyListingsLog, "outline")
State.ListingRemoveSec:AddButton("Remove All", function()
    task.spawn(function()
        State.RunBoothMutation("listing-page-remove-all:" .. tostring(os.clock()), function()
            removeAllMyListings(CFG.Listings.RemoveAllMax or 50)
            task.wait(0.6)
            refreshMyListingsLog()
        end)
    end)
end, "outline")
State.ListingMarketSec:AddButton("Price Check", State.RefreshMarketSample, "outline")

--// SNIPER PAGE
State.SetBootStatus("sniper ui")
State.SniperPage = win:CreatePage("Sniper")
State.SniperConfigRow = State.SniperPage:AddRow()
State.SniperWatchSec = State.SniperPage:AddSectionInRow(State.SniperConfigRow, "Watch Builder", 0.5)
State.SniperLimitSec = State.SniperPage:AddSectionInRow(State.SniperConfigRow, "Watch Limits", 0.5)
State.SniperResultSec = State.SniperPage:AddSection("Current Server Matches")

State.SniperWatchSec:AddToggle("Enabled", CFG.Sniper.Enabled, function(v)
    CFG.Sniper.Enabled = v
    if v then CFG.Sniper.DryRun = false end
    State.SaveRuntimeSettings()
    log("Sniper Enabled", tostring(v), "DryRun", tostring(CFG.Sniper.DryRun))
end)

State.SniperWatchSec:AddToggle("Dry Run", CFG.Sniper.DryRun, function(v)
    CFG.Sniper.DryRun = v
    State.SaveRuntimeSettings()
    log("Sniper DryRun", tostring(v))
end)

State.SniperWatchSec:AddToggle("Rescan Before Buy", CFG.Sniper.RescanBeforeBuy, function(v)
    CFG.Sniper.RescanBeforeBuy = v
    State.SaveRuntimeSettings()
    log("Sniper RescanBeforeBuy", tostring(v))
end)

State.SniperPetInput = State.SniperWatchSec:AddSearchDropdown("Pet", State.PetList or {}, "Red Fox")
State.SniperMaxPriceInput = State.SniperWatchSec:AddInput("Max Price", "6")
State.SniperWeightModeInput = State.SniperLimitSec:AddDropdown("Weight Mode", {"Base", "Visual"}, CFG.Sniper.WeightMode or "Base", function(v)
    CFG.Sniper.WeightMode = normalizeSniperWeightMode(v)
    log("SniperWeightMode", CFG.Sniper.WeightMode)
end)
State.SniperMinKgInput = State.SniperLimitSec:AddInput("Min KG", "0", function(v)
    CFG.Sniper.MinWeight = toNumber(v) or 0
end)
State.SniperMaxKgInput = State.SniperLimitSec:AddInput("Max KG", "", function(v)
    CFG.Sniper.MaxWeight = toNumber(v)
end)
State.SniperShowInput = State.SniperLimitSec:AddInput("Show", tostring(CFG.Sniper.MaxMatchesShown or 20), function(v)
    CFG.Sniper.MaxMatchesShown = toInt(v) or CFG.Sniper.MaxMatchesShown or 20
end)
State.SniperLog = State.SniperResultSec:AddLog(138)

State.ApplySniperLimits = function()
    CFG.Sniper.BuyCooldown = 0
    CFG.Sniper.WeightMode = normalizeSniperWeightMode(State.SniperWeightModeInput:Get())
    CFG.Sniper.MinWeight = toNumber(State.SniperMinKgInput:Get()) or 0
    CFG.Sniper.MaxWeight = toNumber(State.SniperMaxKgInput:Get())
    CFG.Sniper.MaxMatchesShown = toInt(State.SniperShowInput:Get()) or CFG.Sniper.MaxMatchesShown or 20
    CFG.Sniper.MaxMatchesPerPet = 0
end

State.FindSellerLog = function(...)
    local parts = {}
    for i = 1, select("#", ...) do
        table.insert(parts, tostring(select(i, ...)))
    end
    local ok, err = pcall(log, ...)
    if not ok then
        print("[NOMO FIND SELLER LOG ERROR]", tostring(err))
    end
    if State.RefreshActivityLog then
        pcall(State.RefreshActivityLog, true)
    end
end

if not State.TeleportTruthHooksInstalled then
    State.TeleportTruthHooksInstalled = true
    pcall(function()
        if LocalPlayer and LocalPlayer.OnTeleport then
            State.Connect(LocalPlayer.OnTeleport, function(teleportState)
                State.LastTeleportStartedAt = os.clock()
                State.LastTeleportState = tostring(teleportState)
                -- Any real teleport start satisfies a pending manual rejoin.
                State.RejoinRequested = false
            end)
        end
    end)
    pcall(function()
        if State.TeleportService and State.TeleportService.TeleportInitFailed then
            State.Connect(State.TeleportService.TeleportInitFailed, function(player, result, message)
                if player ~= LocalPlayer then return end
                State.LastFindSellerTeleportFailAt = os.clock()
                State.LastFindSellerTeleportFailReason = tostring(result) .. " " .. tostring(message)
                -- V17.12: asynchronous failure must release the manual Rejoin
                -- latch too; a successful pcall is not proof of teleport success.
                State.RejoinRequested = false
                State.FindSellerLog("Teleport failed", State.LastFindSellerTeleportFailReason)
            end)
        end
    end)
end

State.FindIndexSellerForItem = function(itemType, itemName, bypassCooldown)
    itemType = trim(itemType or "Pet")
    itemName = trim(itemName)
    if itemName == "" then
        State.FindSellerLog("Find Seller blocked", "empty item")
        return false
    end
    if not bypassCooldown and os.clock() - (tonumber(State.LastFindSellerAt) or 0) < 10 then
        State.FindSellerLog("Find Seller cooldown", tostring(itemName))
        return false
    end
    if not bypassCooldown then
        State.LastFindSellerAt = os.clock()
    end

    if not State.TokenRAPUtil then
        local okUtil, tokenRapUtil = pcall(function()
            return require(ReplicatedStorage:WaitForChild("Modules"):WaitForChild("TradeTokens"):WaitForChild("TokenRAPUtil"))
        end)
        if okUtil and tokenRapUtil then
            State.TokenRAPUtil = tokenRapUtil
        else
            State.FindSellerLog("Find Seller util failed", tostring(tokenRapUtil))
            return false
        end
    end
    if type(State.TokenRAPUtil.GetDefaultItemData) ~= "function" then
        State.FindSellerLog("Find Seller util missing GetDefaultItemData")
        return false
    end

    local okData, defaultData = pcall(function()
        return State.TokenRAPUtil.GetDefaultItemData(itemType, itemName)
    end)
    if not okData or not defaultData then
        State.FindSellerLog("Find Seller default data failed", tostring(itemType), tostring(itemName), tostring(defaultData))
        return false
    end

    local tradeEvents = GameEvents:FindFirstChild("TradeEvents")
    local tokenRaps = tradeEvents and tradeEvents:FindFirstChild("TokenRAPs")
    local findSellers = tokenRaps and tokenRaps:FindFirstChild("FindSellers")
    local teleportToListing = tokenRaps and tokenRaps:FindFirstChild("TeleportToListing")
    if not findSellers or not teleportToListing then
        State.FindSellerLog("Find Seller failed", "remote missing")
        return false
    end

    local ok, hasSeller, listingId = pcall(function()
        return findSellers:InvokeServer(itemType, defaultData)
    end)
    if not ok then
        if tostring(hasSeller):lower():find("not yieldable",1,true) then
            State.SellerYieldPause=os.clock()+60
            State.FindSellerLog("Find Seller paused 60s", "thread is not yieldable")
            return false
        end
        State.FindSellerLog("Find Seller error", tostring(hasSeller))
        return false
    end
    if hasSeller and listingId then
        State.FindSellerLog("Find Seller teleporting", tostring(itemName))
        local startedAt = os.clock()
        local startingJobId = tostring(game.JobId or "")
        State.LastFindSellerTeleportFailAt = 0
        State.LastFindSellerTeleportFailReason = nil
        if State.MarkFindSellerLanding then
            State.MarkFindSellerLanding(itemType, itemName)
        end
        local okTeleport, teleportResult = pcall(function()
            return teleportToListing:InvokeServer(listingId, true)
        end)
        if not okTeleport or teleportResult == false then
            if State.ClearFindSellerLanding then State.ClearFindSellerLanding() end
            return false
        end

        -- V17.12: wait for positive teleport-start evidence, not merely the
        -- absence of TeleportInitFailed. This prevents multiple FindSeller
        -- teleports from being fired while Roblox is already transitioning.
        local waitUntil = os.clock() + 12
        while State.Running and os.clock() < waitUntil do
            if (tonumber(State.LastFindSellerTeleportFailAt) or 0) >= startedAt then
                State.FindSellerLog("Find Seller server full", tostring(itemName), "waiting 2s")
                if State.ClearFindSellerLanding then State.ClearFindSellerLanding() end
                task.wait(2)
                State.FindSellerLog("Find Seller retry next", tostring(itemName))
                return false
            end
            if (tonumber(State.LastTeleportStartedAt) or 0) >= startedAt
                or tostring(game.JobId or "") ~= startingJobId
            then
                State.FindSellerLog("Find Seller teleport accepted", tostring(itemName))
                return true
            end
            task.wait(0.25)
        end

        if State.ClearFindSellerLanding then State.ClearFindSellerLanding() end
        State.FindSellerLog("Find Seller no teleport start", tostring(itemName), "retry next")
        return false
    end

    State.FindSellerLog("Find Seller no seller", tostring(itemName))
    return false
end

State.FindIndexSellerForPet = function(petName, bypassCooldown)
    return State.FindIndexSellerForItem("Pet", petName, bypassCooldown)
end

State.FindSellerHopWatchlist = function()
    if os.clock() < (State.SellerYieldPause or 0) then return false end
    if State.FindSellerLoopRunning then
        State.FindSellerLog("Find Seller already running")
        return false
    end
    if os.clock() - (tonumber(State.LastFindSellerAt) or 0) < 5 then
        State.FindSellerLog("Find Seller watchlist cooldown")
        return false
    end

    State.FindSellerLoopRunning = true
    State.LastFindSellerAt = os.clock()
    State.FindSellerBusyUntil = os.clock() + 90
    State.AutoSmartRebuildPausedUntil = math.max(tonumber(State.AutoSmartRebuildPausedUntil) or 0, State.FindSellerBusyUntil)

    task.spawn(function()
        local okLoop, errLoop = pcall(function()
            local maxPasses = 8
            for pass = 1, maxPasses do
                if not State.Running then break end
                local watches = State.GetSortedSniperWatches and State.GetSortedSniperWatches() or {}
                if #watches == 0 then
                    State.FindSellerLog("Find Seller watchlist empty")
                    break
                end

                if pass == 1 then State.FindSellerLog("Find Seller scan", tostring(#watches), "watch(es)") end
                for i, watch in ipairs(watches) do
                    if not State.Running then break end
                    local petName = tostring(watch.Name or "")
                    dlog("Find Seller try", tostring(i) .. "/" .. tostring(#watches), petName, "prio", tostring(getSniperPriority(watch.Config)))
                    if petName ~= "" and State.FindIndexSellerForPet(petName, true) then
                        State.FindSellerLog("Find Seller found", petName)
                        State.FindSellerLoopRunning = false
                        return
                    end
                    if os.clock() < (State.SellerYieldPause or 0) then return end
                    task.wait(0.6)
                end

                if pass < maxPasses then
                    dlog("Find Seller pass done", "waiting 4s")
                    task.wait(4)
                end
            end
            State.FindSellerLog("Find Seller fallback hop mode")
            local fallback = State.FindSellerFallbackTargets or {
                {Type = "Pet", Name = "Red Fox"},
                {Type = "Pet", Name = "Mimic Octopus"},
                {Type = "Pet", Name = "Butterfly"},
                {Type = "Pet", Name = "Bacon Pig"},
                {Type = "Pet", Name = "Ankylosaurus"},
                {Type = "Holdable", Name = "Bone Blossom"},
                {Type = "Holdable", Name = "Candy Blossom"},
                {Type = "Holdable", Name = "Beanstalk"},
            }
            local fallbackPasses = 3
            for pass = 1, fallbackPasses do
                for i, target in ipairs(fallback) do
                    if not State.Running then break end
                    local itemType = tostring(target.Type or "Pet")
                    local itemName = tostring(target.Name or "")
                    dlog("Find Seller fallback", tostring(pass) .. "/" .. tostring(fallbackPasses), tostring(i) .. "/" .. tostring(#fallback), itemName)
                    if itemName ~= "" and State.FindIndexSellerForItem(itemType, itemName, true) then
                        State.FindSellerLog("Find Seller fallback found", itemName)
                        State.FindSellerLoopRunning = false
                        return
                    end
                    if os.clock() < (State.SellerYieldPause or 0) then return end
                    task.wait(0.6)
                end
                if pass < fallbackPasses then
                    dlog("Find Seller fallback wait", "4s")
                    task.wait(4)
                end
            end
            State.FindSellerLog("Find Seller no sellers after retry")
        end)
        if not okLoop then
            State.FindSellerLog("Find Seller loop error", tostring(errLoop))
        end
        State.FindSellerLoopRunning = false
        State.FindSellerBusyUntil = os.clock() + 5
    end)

    return true
end
getgenv().NOMO_FIND_SELLER = State.FindIndexSellerForPet
_G.NOMO_FIND_SELLER = State.FindIndexSellerForPet
log("Find Seller hook registered", "use NOMO_FIND_SELLER('Pet Name')")

State.GetServerPlayerCount = function()
    local ok, count = pcall(function()
        return #Players:GetPlayers()
    end)
    if ok then return tonumber(count) or 0 end
    return 0
end

State.MaybeLowPlayerIndexHop = function(now)
    if not CFG.Server or CFG.Server.LowPlayerHop ~= true then return end
    if State.FindSellerLoopRunning then return end

    -- V17.9: never teleport in the middle of a booth mutation. CreateListing /
    -- RemoveListing can yield, and hopping during those calls can leave listing
    -- state ambiguous or make the post-hop script race an old worker.
    local pendingList = type(State.PendingListUUIDs) == "table" and next(State.PendingListUUIDs) ~= nil
    if State.AutoSellerWorkerRunning or State.AutoSmartRebuildRunning or State.SniperBuyBusy or State.BoothMutationBusy() or pendingList then
        if now - (tonumber(State.LastBoothMutationBusyLogAt) or 0) >= 30 then
            State.LastBoothMutationBusyLogAt = now
            dlog("Low player hop deferred", "booth mutation active", tostring(State.BoothMutationOwner or "seller"))
        end
        return
    end

    local minPlayers = tonumber(CFG.Server.MinPlayers) or 10
    local grace = tonumber(CFG.Server.GraceSeconds) or 180
    local cooldown = tonumber(CFG.Server.CooldownSeconds) or 600
    local count = State.GetServerPlayerCount()

    if count <= 0 or count >= minPlayers then
        State.LowPlayerSince = nil
        return
    end

    if now - (tonumber(State.LastLowPlayerHopAt) or 0) < cooldown then
        return
    end

    State.LowPlayerSince = tonumber(State.LowPlayerSince) or now
    local waited = now - State.LowPlayerSince
    if waited < grace then
        if now - (tonumber(State.LastLowPlayerLogAt) or 0) >= 60 then
            State.LastLowPlayerLogAt = now
            log("Low player server", tostring(count) .. "/" .. tostring(Players.MaxPlayers or "?"), "waiting", tostring(math.floor(grace - waited)) .. "s")
        end
        return
    end

    if os.clock() < (State.SellerYieldPause or 0) then return end
    log("Low player server", tostring(count) .. "/" .. tostring(Players.MaxPlayers or "?"), "index hop")
    local started = State.FindSellerHopWatchlist()
    if started then
        State.LowPlayerSince = nil
        State.LastLowPlayerHopAt = now
    else
        -- V17.12: do not burn the full low-player cooldown when the Find Seller
        -- loop was never started (for example its own short cooldown was active).
        dlog("Low player hop deferred", "Find Seller loop did not start")
    end
end

State.OpenSniperWatchEditPopup = function(name, managerOverlay)
    local cfg = CFG.Sniper.Watchlist and CFG.Sniper.Watchlist[name]
    if not cfg then
        log("Edit watch failed", tostring(name))
        return
    end
    local maxPrice = type(cfg) == "table" and cfg.MaxPrice or cfg
    local minKg = getSniperMinWeight(cfg)
    local maxKg = getSniperMaxWeight(cfg)
    local mode = type(cfg) == "table" and normalizeSniperWeightMode(cfg.WeightMode) or normalizeSniperWeightMode(CFG.Sniper.WeightMode)
    local priority = getSniperPriority(cfg)

    local overlay = make("Frame", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundColor3 = Color3.new(0, 0, 0),
        BackgroundTransparency = 0.3,
        BorderSizePixel = 0,
        ZIndex = 100,
    }, win.Gui)
    local modal = make("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0.5, 0),
        Size = UDim2.fromOffset(420, 290),
        BackgroundColor3 = T.Card,
        BorderSizePixel = 0,
        ZIndex = 101,
    }, overlay)
    corner(modal, 10); stroke(modal); pad(modal, 12)

    make("TextLabel", {
        Size = UDim2.new(1, 0, 0, 28),
        BackgroundTransparency = 1,
        Text = "Edit Watch - " .. tostring(name),
        TextColor3 = T.Text,
        Font = Enum.Font.GothamBold,
        TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 102,
    }, modal)

    make("TextLabel", {
        Size = UDim2.new(1, 0, 0, 24),
        Position = UDim2.fromOffset(0, 32),
        BackgroundTransparency = 1,
        Text = tostring(mode) .. " weight mode",
        TextColor3 = T.Sub,
        Font = Enum.Font.Code,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 102,
    }, modal)

    local function label(text, y)
        make("TextLabel", {
            Size = UDim2.new(0, 120, 0, 26),
            Position = UDim2.fromOffset(0, y),
            BackgroundTransparency = 1,
            Text = text,
            TextColor3 = T.Sub,
            Font = Enum.Font.Gotham,
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 102,
        }, modal)
    end
    local function box(text, y)
        local b = make("TextBox", {
            Size = UDim2.new(1, -130, 0, 26),
            Position = UDim2.fromOffset(130, y),
            BackgroundColor3 = T.Card2,
            Text = tostring(text or ""),
            TextColor3 = T.Text,
            Font = Enum.Font.Gotham,
            TextSize = 12,
            ClearTextOnFocus = false,
            BorderSizePixel = 0,
            ZIndex = 102,
        }, modal)
        corner(b, 6); stroke(b); pad(b, 0, 0, 6, 6)
        return b
    end

    label("Price", 70)
    local priceBox = box(maxPrice, 70)
    label("Min KG", 104)
    local minBox = box(minKg, 104)
    label("Max KG", 138)
    local maxBox = box(maxKg or "", 138)
    local saveBtn = make("TextButton", {
        Size = UDim2.fromOffset(130, 30),
        Position = UDim2.new(1, -272, 1, -34),
        BackgroundColor3 = T.Accent,
        Text = "Save",
        TextColor3 = Color3.new(1, 1, 1),
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        BorderSizePixel = 0,
        ZIndex = 102,
    }, modal)
    corner(saveBtn, 7)
    local cancelBtn = make("TextButton", {
        Size = UDim2.fromOffset(130, 30),
        Position = UDim2.new(1, -134, 1, -34),
        BackgroundColor3 = T.Card2,
        Text = "Cancel",
        TextColor3 = T.Text,
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        BorderSizePixel = 0,
        ZIndex = 102,
    }, modal)
    corner(cancelBtn, 7); stroke(cancelBtn)

    cancelBtn.Activated:Connect(function()
        overlay:Destroy()
    end)
    saveBtn.Activated:Connect(function()
        CFG.Sniper.Watchlist = CFG.Sniper.Watchlist or {}
        CFG.Sniper.Watchlist[name] = {
            MaxPrice = clampPrice(priceBox.Text) or maxPrice or 0,
            MinWeight = toNumber(minBox.Text) or 0,
            MaxWeight = toNumber(maxBox.Text),
            WeightMode = mode,
            MaxMatchesPerPet = 0,
            Priority = priority,
        }
        local ok = State.SaveSniperWatchlist()
        log("Updated watch", tostring(name), "price", tostring(CFG.Sniper.Watchlist[name].MaxPrice), "saved=" .. tostring(ok), getSniperFilterPath())
        State.RefreshSniperLog()
        overlay:Destroy()
        if managerOverlay then managerOverlay:Destroy() end
        State.OpenSniperWatchlistManager()
    end)
end

State.OpenSniperWatchlistManager = function()
    State.ReloadSniperConfig()
    local watches = State.GetSortedSniperWatches()
    local overlay = make("Frame", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundColor3 = Color3.new(0, 0, 0),
        BackgroundTransparency = 0.35,
        BorderSizePixel = 0,
        ZIndex = 90,
    }, win.Gui)
    local modal = make("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0.5, 0),
        Size = UDim2.fromOffset(State.UiModalW or 500, State.UiModalH or 270),
        BackgroundColor3 = T.Card,
        BorderSizePixel = 0,
        ZIndex = 91,
    }, overlay)
    corner(modal, 10); stroke(modal); pad(modal, 10)

    make("TextLabel", {
        Size = UDim2.new(1, -74, 0, 26),
        BackgroundTransparency = 1,
        Text = "Manage Sniper Watchlist (" .. tostring(#watches) .. ")",
        TextColor3 = T.Text,
        Font = Enum.Font.GothamBold,
        TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 92,
    }, modal)
    local closeBtn = make("TextButton", {
        Size = UDim2.fromOffset(64, 24),
        Position = UDim2.new(1, -64, 0, 0),
        BackgroundColor3 = T.Card2,
        Text = "Done",
        TextColor3 = T.Text,
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        BorderSizePixel = 0,
        ZIndex = 92,
    }, modal)
    corner(closeBtn, 7); stroke(closeBtn)

    local list = make("ScrollingFrame", {
        Size = UDim2.new(1, 0, 1, -34),
        Position = UDim2.fromOffset(0, 32),
        BackgroundColor3 = T.Card2,
        BorderSizePixel = 0,
        ScrollBarThickness = 4,
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        CanvasSize = UDim2.new(),
        ZIndex = 92,
    }, modal)
    corner(list, 8); pad(list, 5); vlist(list, 4)

    closeBtn.Activated:Connect(function() overlay:Destroy() end)

    local idx = 0
    for _, watch in ipairs(watches) do
        local name, cfg = watch.Name, watch.Config
        idx += 1
        local maxPrice = type(cfg) == "table" and cfg.MaxPrice or cfg
        local minKg = getSniperMinWeight(cfg)
        local maxKg = getSniperMaxWeight(cfg)
        local mode = type(cfg) == "table" and normalizeSniperWeightMode(cfg.WeightMode) or normalizeSniperWeightMode(CFG.Sniper.WeightMode)
        local row = make("Frame", {
            Size = UDim2.new(1, 0, 0, 46),
            BackgroundColor3 = T.Card,
            BorderSizePixel = 0,
            ZIndex = 93,
        }, list)
        corner(row, 7); stroke(row)
        make("TextLabel", {
            Size = UDim2.new(1, -116, 0, 20),
            Position = UDim2.fromOffset(8, 5),
            BackgroundTransparency = 1,
            RichText = true,
            Text = string.format('%02d. %s | <font color="#%s">Price %s</font> | <font color="#%s">%s</font>',
                idx,
                tostring(name):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"),
                T.Yellow:ToHex(),
                formatSniperMax(maxPrice),
                T.Accent:ToHex(),
                State.FormatSniperKgRange(mode, minKg, maxKg)
            ),
            TextColor3 = T.Text,
            Font = Enum.Font.Code,
            TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 94,
        }, row)
        local editBtn = make("TextButton", {
            Size = UDim2.fromOffset(50, 24),
            Position = UDim2.new(1, -104, 0.5, -12),
            BackgroundColor3 = T.Card2,
            Text = "Edit",
            TextColor3 = T.Accent,
            Font = Enum.Font.GothamBold,
            TextSize = 11,
            BorderSizePixel = 0,
            ZIndex = 94,
        }, row)
        corner(editBtn, 6); stroke(editBtn)
        local delBtn = make("TextButton", {
            Size = UDim2.fromOffset(36, 24),
            Position = UDim2.new(1, -44, 0.5, -12),
            BackgroundColor3 = Color3.fromRGB(255, 72, 86),
            Text = "X",
            TextColor3 = Color3.new(1, 1, 1),
            Font = Enum.Font.GothamBold,
            TextSize = 12,
            BorderSizePixel = 0,
            ZIndex = 94,
        }, row)
        corner(delBtn, 6)

        editBtn.Activated:Connect(function()
            State.OpenSniperWatchEditPopup(name, overlay)
        end)
        delBtn.Activated:Connect(function()
            State.OpenConfirmPopup("Delete Watch", "Remove this sniper watch from config?", "Delete", function()
                removeWatch(name)
                State.RefreshSniperLog()
                overlay:Destroy()
                State.OpenSniperWatchlistManager()
            end)
        end)
    end
end

State.RefreshSniperLog = function()
    local lines = {
        "Mode: current server scan | buys watchlist matches only",
        "Safety: exact pet " .. tostring(CFG.Sniper.RequireExactPetName) .. " | max price required " .. tostring(not CFG.Sniper.AllowNoMaxPrice),
        "Rescan before buy: " .. tostring(CFG.Sniper.RescanBeforeBuy) .. " | DryRun: " .. tostring(CFG.Sniper.DryRun),
        "------------------------------",
        "Watchlist:",
    }

    local watchCount = 0
    local watches = State.GetSortedSniperWatches()
    for _, watch in ipairs(watches) do
        local name, cfg = watch.Name, watch.Config
        watchCount += 1
        local maxPrice = type(cfg) == "table" and cfg.MaxPrice or cfg
        local minKg = getSniperMinWeight(cfg)
        local maxKg = getSniperMaxWeight(cfg)
        local mode = type(cfg) == "table" and normalizeSniperWeightMode(cfg.WeightMode) or normalizeSniperWeightMode(CFG.Sniper.WeightMode)
        local priority = getSniperPriority(cfg)
        local priorityText = priority > 0 and (" | P" .. tostring(priority)) or ""
        if watchCount <= 8 then
            table.insert(lines, "- " .. tostring(name) .. " | Price " .. formatSniperMax(maxPrice) .. " | " .. State.FormatSniperKgRange(mode, minKg, maxKg) .. priorityText)
        end
    end
    if watchCount > 8 then
        table.insert(lines, "... +" .. tostring(watchCount - 8) .. " more watches")
    end

    table.insert(lines, "------------------------------")
    table.insert(lines, "Matches: " .. tostring(#State.LastSniperMatches) .. " shown / raw " .. tostring(State.LastSniperRawCount or #State.LastSniperMatches))

    if #State.LastSniperMatches == 0 and (tonumber(State.LastSniperSkipTotal) or 0) > 0 then
        table.insert(lines, "Skipped: " .. tostring(State.LastSniperSkipTotal) .. " safety reject(s)")
        local reasonCounts, reasonOrder = {}, {}
        for _, why in ipairs(State.LastSniperSkipReasons or {}) do
            local reason = tostring(why):match("|%s*price%s+[^|]+|%s*(.+)$") or tostring(why)
            if not reasonCounts[reason] then table.insert(reasonOrder, reason) end
            reasonCounts[reason] = (reasonCounts[reason] or 0) + 1
        end
        if #reasonOrder > 0 then
            local summary = {}
            for i, reason in ipairs(reasonOrder) do
                if i > 4 then break end
                table.insert(summary, tostring(reason) .. " x" .. tostring(reasonCounts[reason] or 0))
            end
            table.insert(lines, "Why: " .. table.concat(summary, " | "))
        end
        for i, why in ipairs(State.LastSniperSkipReasons or {}) do
            table.insert(lines, string.format("%02d. %s", i, tostring(why)))
        end
    end

    for i, m in ipairs(State.LastSniperMatches) do
        if i > 18 then
            table.insert(lines, "... +" .. tostring(#State.LastSniperMatches - 18) .. " more shown")
            break
        end

        local l = m.Listing
        table.insert(lines, string.format(
            "%02d. %s | Price %s | %s KG %.2f | owner %s",
            i,
            l.PetType,
            tostring(l.Price),
            tostring(m.SniperWeightMode or ""),
            tonumber(m.SniperWeight) or 0,
            l.OwnerName
        ))
    end

    addLines(State.SniperLog, lines)
end

State.SniperWatchSec:AddButton("Add Watch", function()
    State.ApplySniperLimits()
    addWatch(State.SniperPetInput:Get(), State.SniperMaxPriceInput:Get())
    State.RefreshSniperLog()
end)

State.SniperWatchSec:AddButton("Manage Watchlist", function()
    State.OpenSniperWatchlistManager()
end, "outline")

State.SniperWatchSec:AddButton("Dry Run Scan", function()
    State.ApplySniperLimits()
    snipeDryRun()
    State.RefreshSniperLog()
end, "outline")

State.SniperWatchSec:AddButton("Find Seller (Index)", function()
    log("Find Seller watchlist button")
    State.FindSellerHopWatchlist()
end, "outline")

State.SniperLimitSec:AddButton("Clear Watchlist", function()
    State.OpenConfirmPopup("Clear Watchlist", "Remove every sniper watch from config?", "Clear", function()
        clearWatch()
        State.LastSniperMatches = {}
        State.LastSniperRawCount = 0
        State.RefreshSniperLog()
    end)
end, "outline")

State.SniperLimitSec:AddButton("Buy First", function()
    buyFirstMatch()
    State.RefreshSniperLog()
end, "outline")

--// FRUIT PAGE
State.SetBootStatus("fruit ui")
State.FruitPage = win:CreatePage("Fruit")
State.FruitTopRow = State.FruitPage:AddRow()
State.FruitControlSec = State.FruitPage:AddSectionInRow(State.FruitTopRow, "Auto Fruit", 0.36)
State.FruitFilterSec = State.FruitPage:AddSectionInRow(State.FruitTopRow, "Filter Builder", 0.64)
State.FruitLogSec = State.FruitPage:AddSection("Fruit Status")
State.FruitLog = State.FruitLogSec:AddLog(112)

State.FruitControlSec:AddToggle("Enabled", CFG.Fruit.Enabled == true, function(v)
    CFG.Fruit.Enabled = v == true
    CFG.Fruit.AutoList = v == true
    State.SaveRuntimeSettings()
    log("FruitListing", tostring(v), "path", State.GetFruitFilterPath())
end)
State.FruitControlSec:AddButton("Scan Fruits", function()
    if State.BuildFruitCandidates then
        local ok, scan = pcall(State.BuildFruitCandidates)
        if ok and type(scan) == "table" then
            State.RefreshFruitLog(scan)
            log("Fruit scan", "filters", tostring(#(scan.Filters or {})), "fruits", tostring(#(scan.Fruits or {})), "candidates", tostring(#(scan.Candidates or {})))
        else
            log("Fruit scan error", tostring(scan))
        end
    else
        log("Fruit scan unavailable")
    end
end)
State.FruitControlSec:AddButton("Reload Config", function()
    if State.ReloadFruitFilters then State.ReloadFruitFilters(true) end
    if State.BuildFruitCandidates then
        local ok, scan = pcall(State.BuildFruitCandidates)
        if ok then State.RefreshFruitOptions(scan); State.RefreshFruitLog(scan) end
    end
end, "outline")
State.FruitControlSec:AddButton("Manage Fruit Filters", function()
    if State.OpenFruitFilterManager then
        State.OpenFruitFilterManager()
    else
        log("Fruit filter manager not ready")
    end
end, "outline")

State.RefreshFruitOptions = function(scan)
    local seen, names = {}, {}
    local function addName(v)
        v = trim(v)
        if v ~= "" and not seen[v] then
            seen[v] = true
            table.insert(names, v)
        end
    end

    if type(State.FruitSeedData) == "table" then
        for name in pairs(State.FruitSeedData) do
            addName(name)
        end
    end

    if type(scan) == "table" then
        for _, fruit in ipairs(scan.Fruits or {}) do
            addName(fruit.Name)
        end
        for _, f in ipairs(scan.Filters or {}) do
            addName(f.Fruit)
        end
    end

    if State.FruitFilterData and type(State.FruitFilterData.Fruit) == "table" then
        for _, row in ipairs(State.FruitFilterData.Fruit) do
            if type(row) == "table" then
                addName(row.Fruit or row.fruit or row.Name or row.name)
            end
        end
    end

    for _, l in ipairs(getAllListings(false, true)) do
        if tostring(l.ItemType or "") == tostring(CFG.Fruit.ItemType or "Holdable") then
            local item = l.Item or {}
            addName(item.FruitName or item.Fruit or item.ItemName or item.Name or l.PetType)
        end
    end

    table.sort(names)
    State.FruitNameOptions = names
    if State.FruitNameInput and State.FruitNameInput.SetOptions then
        State.FruitNameInput:SetOptions(names)
    end
    return names
end

State.FruitNameInput = State.FruitFilterSec:AddSearchDropdown("Fruit", State.RefreshFruitOptions(), "Bone Blossom")
State.FruitPriceInput = State.FruitFilterSec:AddInput("Price", "11")
State.FruitMinInput = State.FruitFilterSec:AddInput("Min KG", "0")
State.FruitMaxInput = State.FruitFilterSec:AddInput("Max KG", "")
State.FruitMutInput = State.FruitFilterSec:AddInput("Variant", "Any")
State.FruitCapInput = State.FruitFilterSec:AddInput("Max Listed", "5")
State.FruitFilterSec:AddButton("+ Add Fruit Filter", function()
    if State.AddFruitFilter then
        State.AddFruitFilter(
            State.FruitNameInput:Get(),
            State.FruitPriceInput:Get(),
            State.FruitMinInput:Get(),
            State.FruitMaxInput:Get(),
            State.FruitMutInput:Get(),
            State.FruitCapInput:Get()
        )
    end
    if State.BuildFruitCandidates then
        local ok, scan = pcall(State.BuildFruitCandidates)
        if ok then State.RefreshFruitOptions(scan); State.RefreshFruitLog(scan) end
    end
end)


State.RefreshFruitLog = function(scan)
    scan = scan or State.LastFruitScan
    local lines = {
        string.format("Auto %s | Filters %s | Inventory %s | Ready %s",
            CFG.Fruit.Enabled == true and "ON" or "OFF",
            tostring(type(scan) == "table" and #(scan.Filters or {}) or 0),
            tostring(type(scan) == "table" and #(scan.Fruits or {}) or 0),
            tostring(type(scan) == "table" and #(scan.Candidates or {}) or 0)
        ),
        "Config: " .. tostring(State.GetFruitFilterPath()),
    }
    if type(scan) == "table" then
        if #(scan.Candidates or {}) > 0 then
            table.insert(lines, "Ready:")
            for i, c in ipairs(scan.Candidates or {}) do
                if i > 6 then table.insert(lines, "... +" .. tostring(#scan.Candidates - 6) .. " more ready") break end
                local fruit = c.Fruit or {}
                local filter = c.Filter or {}
                table.insert(lines, string.format("%02d. %s | %s KG | %s tokens", i, tostring(fruit.Name or "?"), fmtKg(fruit.Weight), tostring(filter.Price or "?")))
            end
        else
            table.insert(lines, "Ready: 0")
        end

        local reasonCounts, reasonOrder = {}, {}
        for _, s in ipairs(scan.Skipped or {}) do
            local reason = tostring(s.Reason or "unknown")
            if not reasonCounts[reason] then table.insert(reasonOrder, reason) end
            reasonCounts[reason] = (reasonCounts[reason] or 0) + 1
        end
        if #reasonOrder > 0 then
            table.insert(lines, "Skipped summary:")
            for i, reason in ipairs(reasonOrder) do
                if i > 5 then table.insert(lines, "... +" .. tostring(#reasonOrder - 5) .. " more reason(s)") break end
                table.insert(lines, string.format("- %s: %s", reason, tostring(reasonCounts[reason] or 0)))
            end
        end
    else
        table.insert(lines, "Press Scan Fruits to inspect current inventory fruit.")
    end
    addLines(State.FruitLog, lines)
    if State.RefreshDashboard then pcall(State.RefreshDashboard) end
end
State.RefreshFruitLog()
--// WEBHOOK PAGE
State.SetBootStatus("webhook ui")
-- NOMO shop planner. No network calls, timers or purchases.
-- Read only explicit inventory amounts. Missing items may be unreported.
function State.ShopSnapshot(raw)
    local out={}
    local function collect(shop,root)
        if type(root)~="table" then return end
        local rows=root.Stocks or root.Items or root
        if type(rows)~="table" then return end
        local items={}
        for k,v in pairs(rows) do
            local name,count=k,v
            if type(v)=="table" then
                name=v.ItemName or v.EggName or v.SeedName or v.Name or k
                count=v.Stock or v.Amount or v.Quantity
            end
            count=tonumber(count)
            if type(name)=="string" and name~="" and count and count>=0 and count%1==0
                and not name:find("[%c]") and #name<=100
                and not (rows==root and (name=="LastRestock" or name=="NextRestock" or name=="Timestamp" or name=="RestockTime")) then
                items[name]=count
            end
        end
        if next(items) then out[shop]=items end
    end
    collect("Seeds",raw.SeedStock)
    collect("Gear",raw.GearStock)
    collect("Eggs",raw.PetEggStock or raw.EggStock)
    collect("Cosmetics",raw.CosmeticStock or raw.CosmeticsStock or raw.CosmeticShopStock)
    local events=raw.EventShopStock or raw.EventShopStocks
    if type(events)=="table" then
        for shop,root in pairs(events) do
            if type(shop)=="string" and not out[shop] and #shop<=80 and not shop:find("[%c]") then
                collect(shop,root)
            end
        end
    end
    return out
end

function State.ShopStatus(pref,items)
    if not pref or not pref.enabled then return "Off","Sub" end
    local selected,missing,available=0,0,{}
    for name,on in pairs(pref.selected or {}) do
        if on then
            selected=selected+1
            local count=items and items[name]
            if count==nil then missing=missing+1
            elseif count>0 then table.insert(available,name.." ×"..count) end
        end
    end
    if selected==0 then return "Select items","Yellow" end
    if #available>0 then
        table.sort(available)
        local more=#available>1 and (" +"..(#available-1)) or ""
        return "In stock · "..available[1]..more,"Green"
    end
    if missing>0 then return missing==selected and "Stock unavailable" or "Partial stock data","Sub" end
    return "Waiting for restock","Yellow"
end

function State.ShopLines(shops,pickers,snapshot)
    local rows={}
    for _,name in ipairs(shops) do
        local pref=pickers[name]
        if pref and pref.enabled then
            local label=State.ShopStatus(pref,snapshot[name])
            table.insert(rows,name.." · "..label)
        end
    end
    return rows
end

function State.CurrencyRows(raw)
    local amounts, extra = {}, {}
    local aliases = {
        gardencoins="Garden Coins", gardencoin="Garden Coins",
        ascensioncoins="Garden Coins", ascensioncoin="Garden Coins",
        sheckles="Sheckles", sheckle="Sheckles", tokens="Tokens", tradetokens="Tokens",
        tradingtokens="Tokens",
    }
    local function add(name,value,allowExtra)
        if type(name)~="string" or #name>60 or name:find("[%c]") then return end
        local key=name:lower():gsub("[%s_%-]","")
        local label=aliases[key]
        if not label and (not allowExtra or key=="" or key=="timestamp" or key=="lastupdate") then return end
        if type(value)=="table" then value=value.Balance or value.Amount or value.Value or value.Count end
        local n=tonumber(value)
        if not n or n<0 or n~=n or n==math.huge or amounts[key] then return end
        if label then
            amounts[label]=amounts[label] or n
        else
            amounts[key]=n
            extra[#extra+1]={name=name:gsub("_"," "):gsub("(%l)(%u)","%1 %2"),value=n}
        end
    end
    if type(raw.TradeData)=="table" then add("Tokens",raw.TradeData.Tokens) end
    add("Garden Coins",raw.GardenCoins or raw.GardenCoin)
    add("Sheckles",raw.Sheckles or raw.ShecklesCount or raw.ShecklesBalance)
    for _,field in ipairs({"GardenCoinData","RebirthData","AscensionData","CurrencyData","Currencies","EventCurrencies","SpecialCurrency","Wallet"}) do
        local group=raw[field]
        if type(group)=="table" then
            if field=="GardenCoinData" then add("Garden Coins",group) end
            for name,value in pairs(group) do
                if type(name)=="number" and type(value)=="table" then name=value.CurrencyName or value.Name end
                add(name,value,field=="Currencies" or field=="EventCurrencies" or field=="Wallet" or field=="SpecialCurrency" or field=="CurrencyData")
            end
        end
    end
    local function fmt(n)
        if not n then return "—" end
        local units={"","K","M","B","T","Qa","Qi","Sx","Sp","Oc","No","Dc"}
        local i=1
        while n>=1000 and i<#units do n=n/1000 i=i+1 end
        return (string.format("%.3f",n):gsub("0+$",""):gsub("%.$",""))..units[i]
    end
    local main={}
    for _,name in ipairs({"Garden Coins","Sheckles","Tokens"}) do
        main[#main+1]=name.." "..fmt(amounts[name])
    end
    table.sort(extra,function(a,b) return a.name<b.name end)
    local rows={}
    for _,entry in ipairs(extra) do rows[#rows+1]=entry.name.." "..fmt(entry.value) end
    return table.concat(main,"   ·   "),rows,amounts
end

-- User-initiated only. Roblox owns eligibility, cooldown and confirmation.
function State.AscensionDelta(before,after)
    local coins, cash = "Garden Coins","Sheckles"
    if not before[coins] or not after[coins] or not before[cash] or not after[cash] then
        return "Balance data incomplete. Check the game."
    end
    local gain=after[coins]-before[coins]
    local spent=before[cash]-after[cash]
    if gain==0 and spent==0 then return "No balance change observed." end
    return string.format("Garden Coins %+.0f   ·   Sheckles %+.0f",gain,-spent)
end

-- ===== TRADE WORLD ASCENSION SUPPORT CHECK (V17.24) =====
-- Read-only: no remote calls, GUI opening, confirmation, purchase or teleport.
function State.AscensionSupport(raw, placeId, playerGui)
    raw = type(raw) == "table" and raw or {}
    local r = type(raw.RebirthData) == "table" and raw.RebirthData or {}
    local n = tonumber(r.TotalRebirths)
    if not n or n < 0 or n >= math.huge or n % 1 ~= 0 then n = nil end
    local _, _, balances = State.CurrencyRows(raw)
    local function show(value)
        return value ~= nil and tostring(value) or "Not reported"
    end
    local lines = {
        "Place ID: " .. tostring(placeId),
        "Ascensions: " .. show(n),
        "Lifetime coins: " .. show(n and n * 10),
        "Garden Coins: " .. show(balances["Garden Coins"]),
        "Sheckles: " .. show(balances["Sheckles"]),
        "Last ascension: " .. show(tonumber(r.LastRebirthTime)),
    }
    if not playerGui then
        lines[#lines + 1] = "PlayerGui unavailable. Try after loading."
    else
        local found = playerGui:FindFirstChild("RebirthConfirmation")
        lines[#lines + 1] = "RebirthConfirmation: " ..
            (found and (found:IsA("ScreenGui") and "ScreenGui found" or "Unexpected GUI class") or "Not found")
        local candidates = {}
        for _, gui in ipairs(playerGui:GetChildren()) do
            if gui:IsA("ScreenGui") then
                local name = gui.Name
                local key = name:lower():gsub("[%s_%-]", "")
                if key:find("rebirth", 1, true) or key:find("ascen", 1, true)
                    or key:find("gardencoin", 1, true) or key:find("shop", 1, true) then
                    if #name <= 100 and not name:find("[%c]") then
                        candidates[#candidates + 1] = name .. (gui.Enabled and " [open]" or " [closed]")
                    end
                end
            end
        end
        table.sort(candidates)
        lines[#lines + 1] = "Relevant game screens:"
        for i = 1, math.min(#candidates, 25) do lines[#lines + 1] = "  " .. candidates[i] end
        if #candidates == 0 then lines[#lines + 1] = "  None found" end
        if #candidates > 25 then lines[#lines + 1] = "  Additional screens omitted" end
    end
    lines[#lines + 1] = "GUI presence and balances do not confirm server support."
    return table.concat(lines, "\n")
end
-- ===== END V17.24 =====

function State.BuildAscension(page)
    local sec=page:AddSection("Garden Ascension")
    sec:AddNote("Review the price and cooldown in the game. Only Confirm spends Sheckles.")
    local status=sec:AddLabel("Checking for the game window…")
    local delta=sec:AddLabel("No attempt recorded.")
    local before,opening
    local function window()
        local pg=LocalPlayer:FindFirstChildOfClass("PlayerGui")
        return pg and pg:FindFirstChild("RebirthConfirmation")
    end
    local function balances()
        local ok,raw=pcall(function() return DataService:GetData() end)
        local _,_,values=State.CurrencyRows(ok and type(raw)=="table" and raw or {})
        return values
    end
    local function check()
        local ui=window()
        status:Set(not ui and "Ascension window unavailable" or
            (ui.Enabled and "Window enabled. Review in game." or "Window found. Eligibility unknown."))
        if before then delta:Set(State.AscensionDelta(before,balances())) end
    end
    sec:AddButton("Open Garden Ascension",function()
        if opening then return end
        local ui=window()
        if not ui then check() return end
        opening=true
        task.spawn(function()
            local ok=pcall(function()
                local start=balances()
                if not ui.Enabled then
                    local modules=ReplicatedStorage:FindFirstChild("Modules")
                    local controller=modules and modules:FindFirstChild("GuiController")
                    if not controller then return end
                    local gui=require(controller)
                    if not State.Running or window()~=ui then return end
                    gui:Open(ui)
                end
                if ui.Enabled and State.Running then
                    before=start
                    delta:Set("Starting balances saved. Check after closing.")
                    win.SetMinimized(true)
                end
            end)
            opening=false
            if not State.Running then return end
            if not ok or not ui.Enabled then
                status:Set("Could not open. Try again after loading.")
            else
                status:Set("Review the game's Confirm or Cancel options.")
            end
        end)
    end)
    sec:AddButton("Check balance changes",check)
    -- ===== ASCENSION DIAGNOSTIC UI (V17.24) =====
    local diagnostic = sec:AddLabel("Trade World support: not checked.")
    if diagnostic.Label then
        diagnostic.Label.TextWrapped = true
        diagnostic.Label.TextTruncate = Enum.TextTruncate.None
        diagnostic.Label.AutomaticSize = Enum.AutomaticSize.Y
    end
    local checking = false
    sec:AddButton("Check Trade World support", function()
        if checking then return end
        checking = true
        diagnostic:Set("Reading current game screens and balances…")
        task.spawn(function()
            local ok, result = pcall(function()
                local raw = DataService:GetData()
                return State.AscensionSupport(raw, game.PlaceId,
                    LocalPlayer:FindFirstChildOfClass("PlayerGui"))
            end)
            checking = false
            if not State.Running then return end
            diagnostic:Set(ok and result or "Read failed. Retry after loading.")
        end)
    end, "outline")
    -- ===== END V17.24 =====
    check()
end

function State.BuildShopPreview()
    local catalog = {
        Eggs = {"Bug Egg", "Common Egg", "Jungle Egg", "Legendary Egg", "Mythical Egg", "Rare Egg", "Uncommon Egg"},
        Gear = {"Advanced Sprinkler", "Basic Sprinkler", "Cleaning Spray", "Cleansing Pet Shard", "Favorite Tool", "Godly Sprinkler", "Grandmaster Sprinkler", "Harvest Tool", "Levelup Lollipop", "Magnifying Glass", "Master Sprinkler", "Medium Toy", "Medium Treat", "Pet Lead", "Pet Name Reroller", "Recall Wrench", "Trading Ticket", "Trowel", "Watering Can"},
        Seeds = {"Alien Apple", "Apple", "Avocado", "Bamboo", "Banana", "Beanstalk", "Bell Pepper", "Blueberry", "Burning Bud", "Buttercup", "Cacao", "Cactus", "Carrot", "Cauliflower", "Coconut", "Corn", "Crimson Thorn", "Daffodil", "Dragon Fruit", "Elder Strawberry", "Ember Lily", "Feijoa", "Firefly Spiral", "Giant Pinecone", "Grape", "Green Apple", "Kiwi", "Loquat", "Mango", "Mushroom", "Octobloom", "Orange Tulip", "Pepper", "Peppermint Delight", "Pineapple", "Pitcher Plant", "Prickly Pear", "Pumpkin", "Rafflesia", "Romanesco", "Slushy Snowdrop", "Strawberry", "Sugar Apple", "Sunflower", "Tomato", "Watermelon", "Zebrazinkle"},
        Cosmetics = {},
        ["Royal Jelly Shop"] = {}, ["Ghostly Gadgets"] = {},
        ["Fall Market Shop"] = {}, ["Christmas Shop"] = {},
    }
    local details = {
        Eggs = {
            ["Common Egg"]="Common · 50K", ["Uncommon Egg"]="Uncommon · 150K",
            ["Rare Egg"]="Rare · 600K", ["Legendary Egg"]="Legendary · 3M",
            ["Mythical Egg"]="Mythical · 8M", ["Bug Egg"]="Divine · 50M",
            ["Jungle Egg"]="Divine · 60M",
        },
        Seeds = {
            ["Alien Apple"]="Transcendent · 1Qa", ["Crimson Thorn"]="Transcendent · 10T",
            Octobloom="Transcendent · 500T", ["Peppermint Delight"]="Transcendent · 5T",
            ["Slushy Snowdrop"]="Transcendent · 10T", Zebrazinkle="Transcendent · 200T",
            Beanstalk="Prismatic · 10M",
        }
    }
    local shops={"Eggs","Seeds","Gear","Cosmetics","Royal Jelly Shop","Ghostly Gadgets","Fall Market Shop","Christmas Shop"}
    local path=joinConfigPath(getConfigFolder(),"shops_"..tostring(LocalPlayer.UserId)..".json")
    local data,status=readJson(path)
    data.pickers=data.pickers or {}
    local seen={}
    local function add(shop,name)
        if not catalog[shop] then
            table.insert(shops,shop)
            catalog[shop]={}
        end
        if not seen[shop] then
            seen[shop]={}
            for _,v in ipairs(catalog[shop]) do seen[shop][v]=true end
        end
        if seen[shop][name] then return end
        seen[shop][name]=true
        table.insert(catalog[shop],name)
        return true
    end
    for shop,prefs in pairs(data.pickers) do
        for name,on in pairs(prefs.selected or {}) do if on then add(shop,name) end end
        for name in pairs(prefs.custom or {}) do add(shop,name) end
    end
    -- Preserve V17.14 rules and import their selections once.
    if not data.pickerImported then
        for _,r in pairs(data.rules or {}) do
            local shop=r.category=="Event" and r.event or r.category
            if shop and r.item then
                data.pickers[shop]=data.pickers[shop] or {selected={},custom={}}
                local prefs=data.pickers[shop]
                prefs.custom[r.item]=true
                prefs.selected[r.item]=r.enabled~=false
                add(shop,r.item)
            end
        end
        data.pickerImported=true
    end
    local page=win:CreatePage("Shops")
    State.BuildAscension(page)
    local sec=page:AddSection("Shopping • preview")
    sec:AddLabel("Stock monitoring only. Example prices. No purchases.")
    local shop, prefs, picker, enable, guard, minimum, loading
    local message=sec:AddLabel("Choose a shop, then select items.")
    local line=sec:AddLabel("Shop off")
    local hud
    if win.Gui then
        hud=make("TextLabel",{
            Name="ShopStatus", Visible=false, Active=false,
            Position=UDim2.new(0,10,0.28,0), Size=UDim2.new(0.58,0,0,24),
            BackgroundTransparency=1, TextXAlignment=Enum.TextXAlignment.Left,
            Font=Enum.Font.GothamBold, TextSize=13, TextStrokeTransparency=0.15,
            TextTruncate=Enum.TextTruncate.AtEnd, Text="", ZIndex=1,
        },win.Gui)
    end
    local wallet=page:AddSection("Currencies")
    local balances=wallet:AddLabel("Loading balances…")
    if balances.Label then
        balances.Label.TextTruncate=Enum.TextTruncate.None
        balances.Label.TextWrapped=true
        balances.Label.AutomaticSize=Enum.AutomaticSize.Y
    end
    local summary,extra=State.CurrencyRows({})
    local lastRead, snapshot = -math.huge, {}
    State.RefreshShopStatus=function(request)
        local active=false
        for _,p in pairs(data.pickers) do if p.enabled then active=true break end end
        local interval = active and 5 or State.PerfPolicy().shopIdle
        if request or ((active or data.showBalances~=false) and os.clock()-lastRead>=interval) then
            lastRead=os.clock()
            local ok,current=pcall(function() return DataService:GetData() end)
            current=ok and type(current)=="table" and current or {}
            summary,extra=State.CurrencyRows(current)
            balances:Set(summary..(#extra>0 and "\n"..table.concat(extra,"\n") or ""))
            snapshot=(active or request) and State.ShopSnapshot(current) or {}
            local changed=false
            for group,items in pairs(snapshot) do
                for name in pairs(items) do
                    if add(group,name) and group==shop then changed=true end
                end
            end
            if changed and picker then picker:SetOptions(catalog[shop]) end
        end
        if hud then
            local rows=data.showShopStatus~=false and State.ShopLines(shops,data.pickers,snapshot) or {}
            if data.showBalances~=false then table.insert(rows,1,summary) end
            local visible, size, text = #rows>0, UDim2.new(0.78,0,0,18*#rows+6), table.concat(rows,"\n")
            if hud.Visible ~= visible then hud.Visible=visible end
            if hud.Size ~= size then hud.Size=size end
            if hud.Text ~= text then hud.Text=text end
            if hud.TextColor3 ~= T.Text then hud.TextColor3=T.Text end
        end
        local detail,color=State.ShopStatus(prefs,snapshot[shop])
        if #catalog[shop]==0 then detail="Catalog unavailable" end
        line:Set(shop.." · "..detail,T[color])
    end
    local function save()
        if loading then return end
        State.RefreshShopStatus()
        if status=="corrupt" then message:Set("Corrupt settings. Saving blocked.") return end
        local ok=saveJson(path,data,true)
        message:Set(ok and "Saved for this account" or "Save failed. Changes are local only.")
    end
    local function switch(name)
        loading=true
        shop=name
        data.pickers[name]=data.pickers[name] or {selected={},custom={}}
        prefs=data.pickers[name]
        if picker then
            picker:SetOptions(catalog[shop])
            enable:Set(prefs.enabled==true)
            guard:Set(prefs.guard==true)
            minimum:Set(prefs.reserve or "0")
        end
        loading=false
        State.RefreshShopStatus(true)
    end
    wallet:AddToggle("Show balances",data.showBalances~=false,function(v) data.showBalances=v save() end)
    wallet:AddButton("Refresh balances",function() lastRead=-math.huge State.RefreshShopStatus(true) end)
    switch("Eggs")
    sec:AddDropdown("Shop",shops,shop,switch)
    local multi={save=save}
    function multi.has(name) return prefs.selected[name]==true end
    function multi.label(name)
        local detail=(details[shop] or {})[name]
        return (multi.has(name) and "✓   " or "     ")..name..(detail and "   ·   "..detail.." Sheckles" or "")
    end
    function multi.toggle(name) prefs.selected[name]=not multi.has(name) end
    function multi.summary()
        if #catalog[shop]==0 then return "No catalog" end
        local n=0
        for _,name in ipairs(catalog[shop]) do if multi.has(name) then n=n+1 end end
        return n.." / "..#catalog[shop].." selected"
    end
    picker=sec:AddSearchDropdown("Select items",catalog[shop],"",nil,multi)
    local function bulk(on)
        for _,name in ipairs(catalog[shop]) do prefs.selected[name]=on end
        picker:SetOptions(catalog[shop])
        save()
    end
    sec:AddButton("Select all",function() bulk(true) end)
    sec:AddButton("Clear",function() bulk(false) end)
    sec:AddButton("Refresh stock and items",function() lastRead=-math.huge State.RefreshShopStatus(true) end)
    enable=sec:AddToggle("Monitor shop",false,function(v) prefs.enabled=v save() end)
    guard=sec:AddToggle("Balance guard",false,function(v)
        prefs.guard=v
        if minimum then minimum:SetVisible(v) end
        save()
    end)
    minimum=sec:AddInput("Minimum balance","0",function(v)
        if not v:match("^%d+$") then
            minimum:Set(prefs.reserve or "0")
            message:Set("Use whole numbers for the reserve.")
            return
        end
        prefs.reserve=v
        save()
    end)
    minimum:SetVisible(false)
    sec:AddToggle("Show shop status",data.showShopStatus~=false,function(v) data.showShopStatus=v save() end)
    local extra=page:AddSection("Missing items • optional")
    extra:AddNote("For incomplete event and cosmetic lists, add names once, separated by commas.")
    local custom=extra:AddInput("Names","",nil)
    extra:AddButton("Add to this shop",function()
        for raw in custom:Get():gmatch("[^,]+") do
            local name=raw:match("^%s*(.-)%s*$")
            if name~="" then add(shop,name) prefs.custom[name]=true end
        end
        custom:Set("")
        picker:SetOptions(catalog[shop])
        save()
    end)
end

State.BuildShopPreview()

State.WebhookPage = win:CreatePage("Webhook")
State.WebhookTopRow = State.WebhookPage:AddRow()
State.WebhookSec = State.WebhookPage:AddSectionInRow(State.WebhookTopRow, "Delivery", 0.35)
State.WebhookRouteSec = State.WebhookPage:AddSectionInRow(State.WebhookTopRow, "Routes", 0.65)
State.WebhookTestSec = State.WebhookPage:AddSection("Tests")

State.WebhookSec:AddToggle("Enabled", CFG.Webhook.Enabled == true, function(v)
    CFG.Webhook.Enabled = v
    State.SaveRuntimeSettings()
    log("Webhook", tostring(v))
end)

State.WebhookSec:AddToggle("Successful Snipes", CFG.Webhook.SuccessfulSnipe ~= false, function(v)
    CFG.Webhook.SuccessfulSnipe = v
    State.SaveRuntimeSettings()
end)

State.WebhookSec:AddToggle("Hourly Market Summary", CFG.Webhook.HourlySummary == true, function(v)
    CFG.Webhook.HourlySummary = v
    State.Sales.due = nil
    State.SaveRuntimeSettings()
end)

State.WebhookSec:AddToggle("Booth Sales", CFG.Webhook.PetSold ~= false, function(v)
    CFG.Webhook.PetSold = v
    State.SaveRuntimeSettings()
end)

State.WebhookMaskValue = function(v)
    local s = tostring(v or "")
    if s == "" then return "" end
    if #s <= 18 then return s end
    return "..." .. s:sub(-14)
end

State.SnipeWebhookUrlInput = State.WebhookRouteSec:AddInput("Snipe Webhook URL", tostring(CFG.Webhook.SnipeUrl or CFG.Webhook.Url or ""), function(v)
    CFG.Webhook.SnipeUrl = tostring(v or "")
    State.SaveRuntimeSettings()
end)
State.SnipeWebhookUrlInput:SetClearOnFocus(true)
State.SnipeWebhookUrlInput:SetDisplayTransform(State.WebhookMaskValue)

State.SoldWebhookUrlInput = State.WebhookRouteSec:AddInput("Booth Sale Webhook URL", tostring(CFG.Webhook.SoldUrl or CFG.Webhook.Url or ""), function(v)
    CFG.Webhook.SoldUrl = tostring(v or "")
    State.SaveRuntimeSettings()
end)
State.SoldWebhookUrlInput:SetClearOnFocus(true)
State.SoldWebhookUrlInput:SetDisplayTransform(State.WebhookMaskValue)

State.WebhookDeviceNameInput = State.WebhookRouteSec:AddInput("Device Name", tostring(CFG.Webhook.DeviceName or ""), function(v)
    CFG.Webhook.DeviceName = tostring(v or "")
    State.SaveRuntimeSettings()
end)

State.WebhookTestSec:AddButton("Test Snipe Webhook", function()
    CFG.Webhook.SnipeUrl = State.SnipeWebhookUrlInput:Get()
    CFG.Webhook.SoldUrl = State.SoldWebhookUrlInput:Get()
    CFG.Webhook.IconUrl = tostring(CFG.Webhook.IconUrl or "")
    CFG.Webhook.DeviceName = State.WebhookDeviceNameInput:Get()
    State.SaveRuntimeSettings()
    local wasEnabled = CFG.Webhook.Enabled
    CFG.Webhook.Enabled = true
    local sample = {
        PetType = "Golden Mimic Octopus",
        Price = 6,
        OwnerName = "sample_seller",
        ListingUUID = "sample-snipe",
        ItemId = "sample-pet",
        Item = {
            PetType = "Golden Mimic Octopus",
            BaseWeight = 1.64,
            PetData = {Level = 19},
            Mutation = "Golden",
        },
    }
    local sent = State.WebhookPost(State.WebhookEmbedForListing("snipe", sample, {User = "sample_seller"}), "snipe")
    CFG.Webhook.Enabled = wasEnabled
    log("Snipe webhook test sent", tostring(sent))
end, "outline")

State.WebhookTestSec:AddButton("Test Sale Webhook", function()
    CFG.Webhook.SnipeUrl = State.SnipeWebhookUrlInput:Get()
    CFG.Webhook.SoldUrl = State.SoldWebhookUrlInput:Get()
    CFG.Webhook.IconUrl = tostring(CFG.Webhook.IconUrl or "")
    CFG.Webhook.DeviceName = State.WebhookDeviceNameInput:Get()
    State.SaveRuntimeSettings()
    local wasEnabled = CFG.Webhook.Enabled
    CFG.Webhook.Enabled = true
    local sample = {
        PetType = "Mimic Octopus",
        Price = 26,
        ListingUUID = "sample-sale",
        ItemId = "sample-pet",
        Item = {
            PetType = "Mimic Octopus",
            BaseWeight = 1.88,
            PetData = {Level = 1},
            Mutation = "Normal",
        },
    }
    local sent = State.WebhookPost(State.WebhookEmbedForListing("sold", sample, {User = "sample_buyer"}), "sold")
    CFG.Webhook.Enabled = wasEnabled
    log("Sale webhook test sent", tostring(sent))
end, "outline")

--// SETTINGS PAGE
State.SetBootStatus("settings ui")
State.SettingsPage = win:CreatePage("Settings")
State.SettingsTopRow = State.SettingsPage:AddRow()
State.SettingPathSec = State.SettingsPage:AddSectionInRow(State.SettingsTopRow, "Paths", 0.36)
State.SettingUiSec = State.SettingsPage:AddSectionInRow(State.SettingsTopRow, "UI", 0.31)
State.SettingActionSec = State.SettingsPage:AddSectionInRow(State.SettingsTopRow, "Actions", 0.33)
State.SettingsServerRow = State.SettingsPage:AddRow()
State.SettingServerSec = State.SettingsPage:AddSectionInRow(State.SettingsServerRow, "Server Hop", 1)

State.FilterPathInput = State.SettingPathSec:AddInput("Filter Folder", getConfigFolder(), function(v)
    CFG.Seller.ListingFilterPath = v
    reloadFilters()
end)

State.SettingUiSec:AddToggle("Compact Booth Data", CFG.UI.CompactBoothData ~= false, function(v)
    CFG.UI.CompactBoothData = v
    State.SaveRuntimeSettings()
    log("CompactBoothData", tostring(v))
end)

State.SettingUiSec:AddToggle("Auto Minimized", CFG.UI.AutoMinimized == true, function(v)
    CFG.UI.AutoMinimized = v
    State.SaveRuntimeSettings()
    log("AutoMinimized", tostring(v), "applies on next reload")
end)

State.SettingUiSec:AddToggle("Fruit Listing", CFG.Fruit.Enabled == true, function(v)
    CFG.Fruit.Enabled = v == true
    CFG.Fruit.AutoList = v == true
    State.SaveRuntimeSettings()
    log("FruitListing", tostring(v), "path", State.GetFruitFilterPath())
end)

State.SettingServerSec:AddToggle("Low Player Hop", CFG.Server.LowPlayerHop == true, function(v)
    CFG.Server.LowPlayerHop = v == true
    State.LowPlayerSince = nil
    State.SaveRuntimeSettings()
    log("LowPlayerHop", tostring(v))
end)

State.SettingServerSec:AddInput("Min Players", tostring(CFG.Server.MinPlayers or 10), function(v)
    CFG.Server.MinPlayers = math.max(2, toNumber(v) or CFG.Server.MinPlayers or 10)
    State.LowPlayerSince = nil
    State.SaveRuntimeSettings()
end)

State.SettingServerSec:AddInput("Grace Sec", tostring(CFG.Server.GraceSeconds or 180), function(v)
    CFG.Server.GraceSeconds = math.max(30, toNumber(v) or CFG.Server.GraceSeconds or 180)
    State.LowPlayerSince = nil
    State.SaveRuntimeSettings()
end)

State.SettingServerSec:AddInput("Cooldown Sec", tostring(CFG.Server.CooldownSeconds or 600), function(v)
    CFG.Server.CooldownSeconds = math.max(180, toNumber(v) or CFG.Server.CooldownSeconds or 600)
    State.SaveRuntimeSettings()
end)

State.SettingsRemoteRow = State.SettingsPage:AddRow()
State.SettingRemoteSec = State.SettingsPage:AddSectionInRow(State.SettingsRemoteRow, "Remote Config", 1)
State.SettingRemoteSec:AddToggle("Auto Refresh", CFG.Seller.RemoteConfigEnabled == true, function(v)
    CFG.Seller.RemoteConfigEnabled = v == true
    State.SaveRuntimeSettings()
    log("RemoteConfigAutoRefresh", tostring(v))
end)
State.SettingRemoteSec:AddInput("Refresh Sec (locked 21600)", "21600", function(v)
    CFG.Seller.RemoteConfigRefreshSeconds = 21600
    State.SaveRuntimeSettings()
    log("RemoteConfigRefresh", "locked at 21600s / 6h")
end)
State.SettingRemoteSec:AddToggle("Hourly Rebuild", CFG.Seller.AutoRebuildAfterConfigRefresh == true, function(v)
    CFG.Seller.AutoRebuildAfterConfigRefresh = v == true
    State.SaveRuntimeSettings()
    log("HourlyRebuild", tostring(v))
end)
State.SettingRemoteSec:AddInput("Rebuild Sec", tostring(CFG.Seller.AutoRebuildEverySeconds or 3600), function(v)
    CFG.Seller.AutoRebuildEverySeconds = math.max(600, toNumber(v) or CFG.Seller.AutoRebuildEverySeconds or 3600)
    State.SaveRuntimeSettings()
end)
State.SettingRemoteSec:AddButton("Refresh Config Now", function()
    local ok, err = pcall(function()
        State.ReloadRemoteConfig(true, true)
    end)
    if not ok then log("Remote refresh error", tostring(err)) end
end, "primary")
State.SettingActionSec:AddButton("Reload Pet List", function()
    loadGamePetList()
    log("PetList reloaded", tostring(#State.PetList))
end, "outline")

State.SettingActionSec:AddButton("Rejoin Server", function()
    State.OpenConfirmPopup("Rejoin Server", "Reload this clone in the current trade server?", "Rejoin", function()
        State.Rejoin("settings rejoin")
    end)
end, "outline")

State.SettingPathSec:AddButton("Save / Reload Path", function()
    CFG.Seller.ListingFilterPath = State.FilterPathInput:Get()
    State.SaveRuntimeSettings()
    reloadFilters()
    State.ReloadSniperConfig()
    log("Config path set", tostring(CFG.Seller.ListingFilterPath), "listing", getFilterPath(), "sniper", getSniperFilterPath())
end)

State.SettingActionSec:AddButton("Stop Script", function()
    State.Stop("settings stop")
end, "outline")

-- ===== PERFORMANCE SETTINGS (V17.25) =====
State.PerfSection = State.SettingsPage:AddSection("Performance")
State.PerfSection:AddDropdown("Profile", {"Normal", "Balanced", "Ultra"}, CFG.Performance.Profile, function(v)
    if State.PerfSetProfile(v) then
        State.SaveRuntimeSettings()
        if v == "Ultra" and win.SetMinimized then win.SetMinimized(true) end
        log("Performance profile", v)
    end
end)
State.PerfSection:AddLabel("Ultra: compact view on startup; tap NOMO to reopen.", T.Sub)
State.PerfMonitorLabel = State.PerfSection:AddLabel("Waiting for measurement…", T.Text)
State.PerfTimingLabel = State.PerfSection:AddLabel("Timing: waiting for measurement…", T.Sub)
if State.PerfTimingLabel.Label then
    State.PerfTimingLabel.Label.TextWrapped = true
    State.PerfTimingLabel.Label.TextTruncate = Enum.TextTruncate.None
    State.PerfTimingLabel.Label.AutomaticSize = Enum.AutomaticSize.Y
end
State.PerfSection:AddLabel("FPS~ = heartbeat rate estimate; timings include data waits.", T.Sub)
-- ===== END V17.25 =====
State.ActivitySec = State.SettingsPage:AddSection("Activity Log")
State.ActivityLog = State.ActivitySec:AddLog(170)

State.RefreshActivityLog = function(force)
    if not State.ActivityLog then return end
    local now = os.clock()
    if not force and CFG.Performance.Profile ~= "Normal" and
        (State.UiMinimized or State.PerfActivePage ~= "Settings") then return end
    if not force and not State.ActivityLogDirty then return end
    if not force and now - (State.LastActivityLogRefreshAt or 0) < 0.75 then return end
    State.LastActivityLogRefreshAt = now
    State.ActivityLogDirty = false
    addLines(State.ActivityLog, State.Logs, true)
end

State.RefreshActivityLog(true)

State.ActivitySec:AddButton("Refresh Activity", function()
    State.RefreshActivityLog(true)
end)

--// Public helpers
getgenv().NOMO_V32_REFRESH_BOOTH = refreshBoothLog
getgenv().NOMO_V32_REFRESH_SELLER = function() refreshSellerLog(true) end
getgenv().NOMO_V32_REFRESH_LISTINGS = function() refreshMyListingsLog(); State.RefreshMarketSample() end
getgenv().NOMO_V39_REMOVE_ALL_MY_LISTINGS = removeAllMyListings
getgenv().NOMO_V40_LIST_ONCE = listOnce
getgenv().NOMO_V42_LIST_UNTIL_BOOTH_FULL = listOnce
getgenv().NOMO_V49_REBUILD_BOOTH = rebuildBooth
getgenv().NOMO_V50_SMART_REBUILD_BOOTH = smartRebuildBooth
getgenv().NOMO_V61_VERIFY_LISTING = function(petName)
    petName = norm(petName or "")
    for _, l in ipairs(getMyListings()) do
        if petName == "" or norm(l.PetType) == petName then
            print("[NOMO LISTING]", tostring(l.PetType), "price", tostring(l.Price), "item", tostring(l.ItemId), "uuid", tostring(l.ListingUUID))
        end
    end
end

getgenv().NOMO_V57_MUTATION_LIST = function()
    for i, name in ipairs(getMutationList()) do print("[NOMO MUTATION]", i, name) end
    return getMutationList()
end

getgenv().NOMO_V52_DUMP_PET_TRAITS = function(petName)
    petName = norm(petName or "")
    for _, p in ipairs(getInventoryPets()) do
        if petName == "" or p.NameNorm == petName then
            print("[NOMO TRAIT]", p.Name, "Base", fmtKg(p.BaseWeight), "Visual", fmtKg(p.VisualWeight), "Age", tostring(p.Age), "RawVariant", tostring(p.Variant), "Mutation", tostring(p.Mutation))
        end
    end
end

getgenv().NOMO_V51_RELOAD_REMOTE_CONFIG = function(url)
    if url then CFG.Seller.RemoteConfigURL = tostring(url) end
    return reloadFilters()
end
getgenv().NOMO_V46_DIAGNOSE_PET = function(name)
    local lines = State.DiagnosePetFilter(name)
    for _, line in ipairs(lines) do print("[NOMO DIAG]", line) end
    return lines
end

getgenv().NOMO_V45_SET_WEIGHT_MODE = function(mode)
    mode = tostring(mode or "Base")
    if mode ~= "Visual" then mode = "Base" end
    CFG.Seller.WeightMode = mode
    log("WeightMode", mode)
end
getgenv().NOMO_V40_RESET_SESSION_COUNT = function()
    State.ListedThisSession = 0
    log("Session list count reset")
end
getgenv().NOMO_V32_REFRESH_SNIPER = State.RefreshSniperLog
getgenv().NOMO_V32_STOP = function() State.Stop("manual") end

--// startup
State.SetBootStatus("startup")
ensureFolder()
State.BootStep = function(name, fn)
    log("Boot step", tostring(name))
    local ok, result = pcall(fn)
    if ok then
        log("Boot ok", tostring(name))
        return result
    end
    log("Boot failed", tostring(name), tostring(result))
    return nil
end

State.BootStep("ListingFilters", reloadFilters)
State.BootStep("WarnFilter", installWarnFilter)

log("Started", VERSION .. " PRIVATE UI")
State.SetBootStatus("select dashboard")

win:SelectPage("Dashboard")

if State.PendingRuntimeDefaultsSave then
    State.PendingRuntimeDefaultsSave = false
    State.SaveRuntimeSettings()
end
task.defer(function()
    pcall(refreshPills)
end)
log("PetList", #State.PetList, "| ConfigFolder", getConfigFolder(), "| Listing", getFilterPath())
State.SetBootStatus("fruit install")

State.InstallFruitListing = function()
local function normalizeFruitConfigData(data)
    if type(data) ~= "table" then return {Fruit = {}} end
    if type(data.fruit) == "table" then data.Fruit = data.fruit end
    if type(data.Fruits) == "table" then data.Fruit = data.Fruits end
    if type(data.filters) == "table" then data.Fruit = data.filters end
    if type(data.Filters) == "table" then data.Fruit = data.Filters end
    if type(data[1]) == "table" then data.Fruit = data end
    data.Fruit = type(data.Fruit) == "table" and data.Fruit or {}
    return data
end

local function reloadFruitFilters(force)
    local path = State.GetFruitFilterPath()
    local now = os.clock()
    if not force and State.FruitFilterData and State.LastFruitFilterPath == path and now - (State.LastFruitFilterLoadAt or 0) < 5 then
        return State.FruitFilterData
    end

    State.FruitFilterData = normalizeFruitConfigData(readJson(path))
    State.LastFruitFilterPath = path
    State.LastFruitFilterLoadAt = now

    local countNow = #(State.FruitFilterData.Fruit or {})
    if force or State.LastFruitFilterLogCount ~= countNow or State.LastFruitFilterLogPath ~= path then
        State.LastFruitFilterLogCount = countNow
        State.LastFruitFilterLogPath = path
        log("Fruit filters loaded", path, tostring(countNow) .. " filters")
    end
    return State.FruitFilterData
end

State.ReloadFruitFilters = reloadFruitFilters

local getFruitFilters

local function saveFruitFilters()
    State.FruitFilterData = normalizeFruitConfigData(State.FruitFilterData)
    return saveJson(State.GetFruitFilterPath(), {
        version = 1,
        fruit = State.FruitFilterData.Fruit or {},
    })
end

State.AddFruitFilter = function(fruit, price, minKg, maxKg, variant, cap)
    State.FruitFilterData = normalizeFruitConfigData(State.FruitFilterData or readJson(State.GetFruitFilterPath()))
    local row = {
        Enabled = true,
        Fruit = tostring(fruit or ""),
        Price = clampPrice(price) or 1,
        MinWeight = toNumber(minKg) or 0,
        MaxWeight = toNumber(maxKg),
        Variant = tostring(variant or "Any"),
        MaxListedFruit = toInt(cap) or 5,
    }
    local editIndex = toInt(State.EditingFruitFilterRow)
    if editIndex and State.FruitFilterData.Fruit and State.FruitFilterData.Fruit[editIndex] then
        State.FruitFilterData.Fruit[editIndex] = row
        State.EditingFruitFilterRow = nil
        saveFruitFilters()
        log("Updated fruit filter", tostring(fruit), "price", tostring(price), "saved=true")
    else
        State.EditingFruitFilterRow = nil
        table.insert(State.FruitFilterData.Fruit, row)
        saveFruitFilters()
        log("Added fruit filter", tostring(fruit), "price", tostring(price), "saved=true")
    end
end
State.OpenFruitFilterEditPopup = function(index, managerOverlay)
    reloadFruitFilters(true)
    index = toInt(index)
    local row = index and State.FruitFilterData and State.FruitFilterData.Fruit and State.FruitFilterData.Fruit[index]
    if not row then
        log("Edit fruit filter failed", "bad index", tostring(index))
        return
    end

    local overlay = make("Frame", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundColor3 = Color3.new(0, 0, 0),
        BackgroundTransparency = 0.3,
        BorderSizePixel = 0,
        ZIndex = 100,
    }, win.Gui)
    local modal = make("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0.5, 0),
        Size = UDim2.fromOffset(420, 230),
        BackgroundColor3 = T.Card,
        BorderSizePixel = 0,
        ZIndex = 101,
    }, overlay)
    corner(modal, 10); stroke(modal); pad(modal, 12)

    make("TextLabel", {
        Size = UDim2.new(1, 0, 0, 28),
        BackgroundTransparency = 1,
        Text = "Edit Fruit Filter - " .. tostring(row.Fruit or row.fruit or "?"),
        TextColor3 = T.Text,
        Font = Enum.Font.GothamBold,
        TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 102,
    }, modal)

    local function label(y, text)
        make("TextLabel", {
            Size = UDim2.new(0, 120, 0, 26),
            Position = UDim2.fromOffset(0, y),
            BackgroundTransparency = 1,
            Text = text,
            TextColor3 = T.Sub,
            Font = Enum.Font.Gotham,
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 102,
        }, modal)
    end
    local function box(y, value)
        local b = make("TextBox", {
            Size = UDim2.new(1, -130, 0, 26),
            Position = UDim2.fromOffset(130, y),
            BackgroundColor3 = T.Card2,
            Text = tostring(value or ""),
            TextColor3 = T.Text,
            Font = Enum.Font.Gotham,
            TextSize = 12,
            ClearTextOnFocus = false,
            BorderSizePixel = 0,
            ZIndex = 102,
        }, modal)
        corner(b, 6); stroke(b); pad(b, 0, 0, 6, 6)
        return b
    end

    label(50, "Price")
    local priceBox = box(50, row.Price or row.price or "")
    label(90, "Min KG")
    local minBox = box(90, row.MinWeight or row.minWeight or row.MinKG or row.minKG or 0)
    label(130, "Max KG")
    local maxBox = box(130, row.MaxWeight or row.maxWeight or row.MaxKG or row.maxKG or "")

    local saveBtn = make("TextButton", {
        Size = UDim2.fromOffset(130, 30),
        Position = UDim2.new(1, -272, 1, -34),
        BackgroundColor3 = T.Accent,
        Text = "Save",
        TextColor3 = Color3.new(1, 1, 1),
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        BorderSizePixel = 0,
        ZIndex = 102,
    }, modal)
    corner(saveBtn, 7)
    local cancelBtn = make("TextButton", {
        Size = UDim2.fromOffset(130, 30),
        Position = UDim2.new(1, -134, 1, -34),
        BackgroundColor3 = T.Card2,
        Text = "Cancel",
        TextColor3 = T.Text,
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        BorderSizePixel = 0,
        ZIndex = 102,
    }, modal)
    corner(cancelBtn, 7); stroke(cancelBtn)

    cancelBtn.Activated:Connect(function()
        overlay:Destroy()
    end)
    saveBtn.Activated:Connect(function()
        reloadFruitFilters(true)
        local target = State.FruitFilterData and State.FruitFilterData.Fruit and State.FruitFilterData.Fruit[index]
        if target then
            target.Enabled = true
            target.Price = clampPrice(priceBox.Text) or target.Price or 1
            target.MinWeight = toNumber(minBox.Text) or 0
            target.MaxWeight = toNumber(maxBox.Text)
            local ok = saveFruitFilters()
            log("Updated fruit filter", tostring(index), tostring(target.Fruit or "?"), "price", tostring(target.Price), "max", tostring(target.MaxListedFruit), "saved=" .. tostring(ok))
            if State.BuildFruitCandidates then
                local scanOk, scan = pcall(State.BuildFruitCandidates)
                if scanOk and State.RefreshFruitLog then State.RefreshFruitLog(scan) end
            end
        end
        overlay:Destroy()
        if managerOverlay then managerOverlay:Destroy() end
        State.OpenFruitFilterManager()
    end)

    if State.DisableAutoLocalize then State.DisableAutoLocalize(overlay) end
end
State.OpenFruitFilterManager = function()
    reloadFruitFilters(true)
    local filters = getFruitFilters()
    local overlay = make("Frame", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundColor3 = Color3.new(0, 0, 0),
        BackgroundTransparency = 0.35,
        BorderSizePixel = 0,
        ZIndex = 90,
    }, win.Gui)
    local modal = make("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0.5, 0),
        Size = UDim2.fromOffset(State.UiModalW or 500, State.UiModalH or 270),
        BackgroundColor3 = T.Card,
        BorderSizePixel = 0,
        ZIndex = 91,
    }, overlay)
    corner(modal, 10); stroke(modal); pad(modal, 10)

    make("TextLabel", {
        Size = UDim2.new(1, -74, 0, 26),
        BackgroundTransparency = 1,
        Text = "Fruit Filters (" .. tostring(#filters) .. ")",
        TextColor3 = T.Text,
        Font = Enum.Font.GothamBold,
        TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 92,
    }, modal)
    local closeBtn = make("TextButton", {
        Size = UDim2.fromOffset(64, 24),
        Position = UDim2.new(1, -64, 0, 0),
        BackgroundColor3 = T.Card2,
        Text = "Done",
        TextColor3 = T.Text,
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        BorderSizePixel = 0,
        ZIndex = 92,
    }, modal)
    corner(closeBtn, 7); stroke(closeBtn)

    local list = make("ScrollingFrame", {
        Size = UDim2.new(1, 0, 1, -34),
        Position = UDim2.fromOffset(0, 32),
        BackgroundColor3 = T.Card2,
        BorderSizePixel = 0,
        ScrollBarThickness = 4,
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        CanvasSize = UDim2.new(),
        ZIndex = 92,
    }, modal)
    corner(list, 8); pad(list, 5); vlist(list, 4)
    closeBtn.Activated:Connect(function() overlay:Destroy() end)

    for i, f in ipairs(filters) do
        local row = make("Frame", {
            Size = UDim2.new(1, 0, 0, 46),
            BackgroundColor3 = T.Card,
            BorderSizePixel = 0,
            ZIndex = 93,
        }, list)
        corner(row, 7); stroke(row)
        make("TextLabel", {
            Size = UDim2.new(1, -116, 0, 20),
            Position = UDim2.fromOffset(8, 5),
            BackgroundTransparency = 1,
            RichText = true,
            Text = string.format('%02d. %s | <font color="#%s">P %s</font> | <font color="#%s">KG %s-%s</font>',
                i,
                tostring(f.Fruit or "?"):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"),
                T.Yellow:ToHex(),
                tostring(f.Price or "?"),
                T.Accent:ToHex(),
                tostring(f.MinWeight or 0),
                tostring(f.MaxWeight or "unli")
            ),
            TextColor3 = T.Text,
            Font = Enum.Font.Code,
            TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 94,
        }, row)
        make("TextLabel", {
            Size = UDim2.new(1, -116, 0, 18),
            Position = UDim2.fromOffset(8, 24),
            BackgroundTransparency = 1,
            RichText = true,
            Text = string.format('Var <font color="#%s">%s</font> | <font color="#%s">Cap %s</font>',
                T.Text:ToHex(),
                tostring(f.Variant or "Any"):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"),
                T.Green:ToHex(),
                tostring(f.MaxListedFruit or 5)
            ),
            TextColor3 = T.Sub,
            Font = Enum.Font.Code,
            TextSize = 10,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 94,
        }, row)
        local editBtn = make("TextButton", {
            Size = UDim2.fromOffset(50, 24),
            Position = UDim2.new(1, -104, 0.5, -12),
            BackgroundColor3 = T.Card2,
            Text = "Edit",
            TextColor3 = T.Accent,
            Font = Enum.Font.GothamBold,
            TextSize = 11,
            BorderSizePixel = 0,
            ZIndex = 94,
        }, row)
        corner(editBtn, 6); stroke(editBtn)
        local delBtn = make("TextButton", {
            Size = UDim2.fromOffset(36, 24),
            Position = UDim2.new(1, -44, 0.5, -12),
            BackgroundColor3 = Color3.fromRGB(255, 72, 86),
            Text = "X",
            TextColor3 = Color3.new(1, 1, 1),
            Font = Enum.Font.GothamBold,
            TextSize = 12,
            BorderSizePixel = 0,
            ZIndex = 94,
        }, row)
        corner(delBtn, 6)
        editBtn.Activated:Connect(function()
            State.OpenFruitFilterEditPopup(f.Row or i, overlay)
        end)
        delBtn.Activated:Connect(function()
            State.OpenConfirmPopup("Delete Fruit Filter", "Remove this fruit filter from config?", "Delete", function()
                reloadFruitFilters(true)
                if State.FruitFilterData and State.FruitFilterData.Fruit then
                    table.remove(State.FruitFilterData.Fruit, f.Row or i)
                    saveFruitFilters()
                    log("Deleted fruit filter", tostring(f.Fruit or "?"))
                end
                overlay:Destroy()
                State.OpenFruitFilterManager()
            end)
        end)
    end

    if State.DisableAutoLocalize then State.DisableAutoLocalize(overlay) end
end
getFruitFilters = function()
    reloadFruitFilters(false)
    local out = {}
    for i, row in ipairs(State.FruitFilterData.Fruit or {}) do
        if type(row) == "table" and row.Enabled ~= false then
            local fruit = row.Fruit or row.fruit or row.Name or row.name or row.ItemName or row.itemName
            if fruit and tostring(fruit) ~= "" then
                table.insert(out, {
                    Row = i,
                    Fruit = tostring(fruit),
                    FruitNorm = norm(fruit),
                    Price = clampPrice(row.Price or row.price or row.Tokens or row.tokens),
                    MinWeight = toNumber(row.MinWeight or row.minWeight or row.MinKG or row.minKG or row.minKg or row.MinSize or row.minSize),
                    MaxWeight = toNumber(row.MaxWeight or row.maxWeight or row.MaxKG or row.maxKG or row.maxKg or row.MaxSize or row.maxSize),
                    Variant = normalizeMutationConfig(row.Variant or row.variant or row.Mutation or row.mutation or "Any"),
                    MaxListedFruit = toInt(row.MaxListedFruit or row.maxListedFruit or row.MaxListedPet or row.maxListedPet or row.MaxListed or row.maxListed) or 0,
                    Raw = row,
                })
            end
        end
    end
    return out
end

local function calculateFruitWeight(itemData)
    if type(itemData) ~= "table" then return nil end
    local seed = itemData.Seed
    local itemName = itemData.ItemName or itemData.Name
    local multiplier = toNumber(itemData.WeightMultiplier) or 1

    if State.FruitWeightCalculator and type(State.FruitWeightCalculator.Calculate_Weight) == "function" then
        local ok, base = pcall(State.FruitWeightCalculator.Calculate_Weight, seed, itemName)
        if ok and tonumber(base) then
            return (tonumber(base) or 0) * multiplier
        end
    elseif type(State.FruitWeightCalculator) == "function" then
        local ok, base = pcall(State.FruitWeightCalculator, seed, itemName)
        if ok and tonumber(base) then
            return (tonumber(base) or 0) * multiplier
        end
    end

    return toNumber(itemData.Weight or itemData.KG or itemData.Kilo or itemData.SizeMulti or itemData.WeightMultiplier)
end

local function getFruitMutationText(itemData)
    if type(itemData) ~= "table" then return "Normal" end
    local mutation = itemData.MutationString or itemData.Mutation or itemData.Mutations or ""
    mutation = tostring(mutation or "")
    if mutation == "" then mutation = "Normal" end
    return mutation
end

local function getOwnFruitsFromInventoryData(wanted)
    local okData, data = pcall(function() return DataService:GetData() end)
    if not okData or type(data) ~= "table" then
        log("Fruit inventory data failed", tostring(data))
        return {}, true
    end

    local listed = {}
    if data.TradeData and type(data.TradeData.Listings) == "table" then
        for _, l in pairs(data.TradeData.Listings) do
            if type(l) == "table" and l.ItemId then listed[tostring(l.ItemId)] = true end
        end
    end

    local out = {}
    local inventory = data.InventoryData
    if type(inventory) ~= "table" then return out, true end

    for id, item in pairs(State.InventorySlice(inventory, wanted)) do
        if type(item) == "table" and tostring(item.ItemType or "") == tostring(CFG.Fruit.ItemType or "Holdable") then
            local itemData = item.ItemData or {}
            local name = itemData.ItemName or itemData.Name
            if type(name) == "string" and name ~= "" then
                local tradeLock = data.TradeData and data.TradeData.TradeLocks and data.TradeData.TradeLocks[item.ItemType] and data.TradeData.TradeLocks[item.ItemType][id]
                local variant = tostring(itemData.Variant or "Normal")
                if variant == "" then variant = "Normal" end
                table.insert(out, {
                    UUID = tostring(id),
                    Type = tostring(item.ItemType or "Holdable"),
                    Name = tostring(name),
                    NameNorm = norm(name),
                    Weight = calculateFruitWeight(itemData),
                    Variant = variant,
                    Mutation = getFruitMutationText(itemData),
                    Favorited = itemData.IsFavorite == true,
                    Locked = (tradeLock == true or type(tradeLock) == "table" or type(tradeLock) == "string"),
                    AlreadyListed = listed[tostring(id)] == true,
                    Raw = item,
                    ItemData = itemData,
                })
            end
        end
    end

    if wanted then return out end
    table.sort(out, function(a, b)
        if a.NameNorm ~= b.NameNorm then return a.NameNorm < b.NameNorm end
        return (a.Weight or 999999) < (b.Weight or 999999)
    end)
    return out
end
local function fruitMatchesFilter(fruit, f)
    if not fruit or not f then return false, "missing" end
    if fruit.NameNorm ~= f.FruitNorm then return false, "name" end
    if f.MinWeight ~= nil and (fruit.Weight == nil or fruit.Weight < f.MinWeight) then return false, "min kg" end
    if f.MaxWeight ~= nil and (fruit.Weight == nil or fruit.Weight > f.MaxWeight) then return false, "max kg" end
    if not traitWantedAny(f.Variant) and norm(fruit.Variant) ~= norm(f.Variant) then return false, "variant" end
    return true
end

local function listingToPseudoFruit(l)
    local item = l and l.Item or {}
    local name = item.ItemName or item.Name or item.FruitName or item.Fruit or l.PetType or "Unknown"
    return {
        UUID = tostring(l and l.ItemId or ""),
        Name = tostring(name),
        NameNorm = norm(name),
        Weight = toNumber(item.Weight or item.KG or item.Kilo or item.SizeMulti),
        Variant = tostring(item.Variant or item.Mutation or "Normal"),
    }
end

local function findFruitFilterForListing(l, filters, requirePrice)
    if tostring(l and l.ItemType or "") ~= tostring(CFG.Fruit.ItemType or "Holdable") then return nil, nil, "wrong item type" end
    local pseudo = listingToPseudoFruit(l)
    for _, f in ipairs(filters or getFruitFilters()) do
        local ok = fruitMatchesFilter(pseudo, f)
        if ok then
            if requirePrice then
                local listingPrice = clampPrice(l.Price)
                local filterPrice = clampPrice(f.Price)
                if not listingPrice or not filterPrice or listingPrice ~= filterPrice then
                    return nil, pseudo, "wrong price"
                end
            end
            return f, pseudo, nil
        end
    end
    return nil, pseudo, "no filter"
end

local function countMyGoodFruitListingsByFilter(filters, myListings)
    local counts = {}
    for _, l in ipairs(myListings or getMyListings()) do
        local f = findFruitFilterForListing(l, filters, true)
        if f then
            local key = tostring(f.FruitNorm) .. "|" .. tostring(f.Price) .. "|" .. tostring(f.MinWeight) .. "|" .. tostring(f.MaxWeight) .. "|" .. tostring(f.Variant)
            counts[key] = (counts[key] or 0) + 1
        end
    end
    return counts
end

local function buildFruitCandidates()
    local perfStarted = os.clock()
    local fruits, unavailable = getOwnFruitsFromInventoryData()
    local filters = getFruitFilters()
    local myListings = getMyListings(false)
    local alreadyListedByFilter = countMyGoodFruitListingsByFilter(filters, myListings)
    local currentBoothListings = #myListings

    local chosenFilter = {}
    local candidates, skipped = {}, {}

    for _, fruit in ipairs(fruits) do
        local reason, matched = nil, nil
        if fruit.Favorited then
            reason = "favorited"
        elseif fruit.Locked then
            reason = "trade locked"
        elseif fruit.AlreadyListed then
            reason = "already listed"
        else
            for _, f in ipairs(filters) do
                local ok, why = fruitMatchesFilter(fruit, f)
                if ok then matched, reason = f, nil; break end
                reason = why or "no filter"
            end
            if not matched then reason = "no filter" end
        end

        if matched and not matched.Price then reason = "filter no price" end
        if matched and not reason then
            local boothCap = tonumber(CFG.Seller.BoothCap) or 50
            local remainingBoothSlots = math.max(0, boothCap - currentBoothListings)
            local key = tostring(matched.FruitNorm) .. "|" .. tostring(matched.Price) .. "|" .. tostring(matched.MinWeight) .. "|" .. tostring(matched.MaxWeight) .. "|" .. tostring(matched.Variant)
            local maxListed = tonumber(matched.MaxListedFruit) or 0
            local currentListed = alreadyListedByFilter[key] or 0
            local chosen = chosenFilter[key] or 0

            if remainingBoothSlots <= 0 then
                reason = "booth full"
            elseif maxListed > 0 and currentListed >= maxListed then
                reason = "filter cap reached"
            elseif maxListed > 0 and chosen >= math.max(0, maxListed - currentListed) then
                reason = "filter cap"
            else
                chosenFilter[key] = chosen + 1
                table.insert(candidates, {Fruit = fruit, Filter = matched})
            end
        end

        if reason then table.insert(skipped, {Fruit = fruit, Reason = reason}) end
    end

    State.LastFruitScan = {Fruits = fruits, Filters = filters, Candidates = candidates, Skipped = skipped, Listed = currentBoothListings, Unavailable = unavailable}
    State.PerfRecord("Fruit scan", perfStarted)
    return State.LastFruitScan
end

local function verifyFruitListingAfterList(fruit, price, f)
    local targetId = tostring(fruit and fruit.UUID or "")
    local targetPrice = clampPrice(price)
    local attempts = math.max(1, toInt(CFG.Seller.VerifyAfterListAttempts) or 4)
    local delay = tonumber(CFG.Seller.VerifyAfterListDelay) or 0.75

    for attempt = 1, attempts do
        task.wait(delay)
        if not State.MarketSessionReady() then return false, "inactive session" end
        local listing = findMyListingByItem(targetId, true, true)
        if not State.MarketSessionReady() then return false, "inactive session" end
        if listing and clampPrice(listing.Price) == targetPrice then
            local pseudo = listingToPseudoFruit(listing)
            local listingPrice = clampPrice(listing.Price)
            local filterPrice = clampPrice(f and f.Price)
            if tostring(listing.ItemType or "") ~= tostring(CFG.Fruit.ItemType or "Holdable") or pseudo.NameNorm ~= tostring(f and f.FruitNorm or "") or not listingPrice or not filterPrice or listingPrice ~= filterPrice then
                log("UNSAFE fruit listing verified mismatch, removing", tostring(pseudo.Name), "price", tostring(listing.Price), "uuid", tostring(listing.ListingUUID))
                removeListingUUID(listing.ListingUUID)
                clearPendingList(targetId)
                return false, "verified fruit listing failed exact id/name/price check"
            end
            clearPendingList(targetId)
            return true, listing
        end

        local wrongPrice = listing
        if wrongPrice and clampPrice(wrongPrice.Price) then
            log("UNSAFE fruit listing wrong price, removing", tostring(wrongPrice.PetType), "expected", tostring(targetPrice), "got", tostring(wrongPrice.Price), "uuid", tostring(wrongPrice.ListingUUID))
            removeListingUUID(wrongPrice.ListingUUID)
            clearPendingList(targetId)
            return false, "listed at wrong price"
        end
    end

    return false, "not found in booth data"
end

local function listFruit(fruit, price, boothReady, f)
    if not fruit or not fruit.UUID then return false, "missing fruit id" end
    local fruitId = tostring(fruit.UUID)
    if not f or fruit.NameNorm ~= f.FruitNorm then return false, "fruit safety mismatch" end
    expireMap(State.PendingListUUIDs)
    if State.PendingListUUIDs[fruitId] then return false, "pending" end
    local canSession, sessionWhy = canListSession()
    if not canSession then return false, sessionWhy end
    if CFG.Seller.RequireBoothBeforeList and not boothReady and not ensureBoothForListing() then return false, "no booth" end

    if clampPrice(price) ~= clampPrice(f.Price) then return false, "price changed" end
    local fresh
    for _, candidate in ipairs(getOwnFruitsFromInventoryData(fruitId)) do
        if candidate.UUID == fruitId then fresh = candidate break end
    end
    if not fresh or fresh.Favorited or fresh.Locked or fresh.AlreadyListed
        or not fruitMatchesFilter(fresh, f) then return false, "fruit inventory changed" end
    if findMyListingByItem(fruitId, true, true) then return false, "already listed" end
    return State.CreateChecked(tostring(CFG.Fruit.ItemType or "Holdable"), fresh, price, f, verifyFruitListingAfterList)
end

local function autoListFruits(scan)
    if not CFG.Fruit.Enabled or not CFG.Fruit.AutoList or CFG.Seller.PreviewOnly or not CFG.Seller.AutoList then return end
    scan = scan or buildFruitCandidates()
    State.CheckStock("fruit", scan)
    State.SellerScan("fruit", scan)
    if #scan.Filters == 0 or #scan.Candidates == 0 then return end
    local boothReady = ensureBoothForListing()
    if not boothReady then
        State.SellerStep("fruit", "No booth")
        log("Fruit AutoList blocked", "no booth")
        return
    end

    local i = 1
    while i <= #scan.Candidates and (not State.IsCurrent or State.IsCurrent()) do
        local c = scan.Candidates[i]
        local serverWait = createWaitRemaining()
        if serverWait > 0 then
            State.SellerStep("fruit", "Server wait", serverWait)
            task.wait(math.min(serverWait, 1))
            continue
        end
        local can, why = canListNow()
        if not can then
            State.SellerStep("fruit", why)
            dlog("fruit list wait", why)
            break
        end
        State.SellerStep("fruit", "Listing " .. tostring(c.Fruit.Name))
        local ok, whyList = listFruit(c.Fruit, c.Filter.Price, true, c.Filter)
        State.SellerResult("fruit", c.Fruit.Name, ok, whyList)
        if ok then i += 1 elseif whyList == "server wait" then task.wait(math.min(math.max(createWaitRemaining(), 0.15), 1)) else i += 1 end
        local waitTime = tonumber(CFG.Seller.ListCooldown) or 0
        if waitTime > 0 then task.wait(waitTime) else task.wait() end
    end
end

State.BuildFruitCandidates = buildFruitCandidates
State.AutoListFruits = autoListFruits
_G.NOMO_FRUIT_SCAN = buildFruitCandidates
getgenv().NOMO_FRUIT_SCAN = buildFruitCandidates
end
State.InstallFruitListing()
State.SetBootStatus("post fruit")

State.RunAfterHopSniperBoost = function(reason)
    if State.AfterHopSniperBoostRunning then return false end
    State.AfterHopSniperBoostRunning = true
    task.spawn(function()
        task.wait(2)
        local ok, err = pcall(function()
            if not State.Running then return end
            if CFG.Sniper.Enabled ~= true then
                log("After-hop sniper skipped", "sniper off")
                return
            end
            if CFG.Sniper.DryRun ~= false then
                log("After-hop sniper skipped", "dry run")
                return
            end
            State.LastSniperScanAt = 0
            if State.ApplySniperLimits then State.ApplySniperLimits() end
            local matches = snipeDryRun(true)
            if State.RefreshSniperLog then pcall(State.RefreshSniperLog) end
            if #matches > 0 then
                log("After-hop sniper", tostring(reason or "landing"), "matches", tostring(#matches))
                buyFirstMatch()
            else
                log("After-hop sniper", tostring(reason or "landing"), "no matches")
            end
        end)
        if not ok then log("After-hop sniper error", tostring(err)) end
        State.AfterHopSniperBoostRunning = false
    end)
    return true
end



task.spawn(function()
    task.wait(4)
    if not State.Running then return end

    local okFilters, filterData = pcall(reloadFilters)
    local filterCount = 0
    if okFilters and type(filterData) == "table" and type(filterData.Filters) == "table" then
        filterCount = #filterData.Filters
    end

    local okSniper, sniperResult = pcall(State.ReloadSniperConfig)
    local sniperOk = okSniper and sniperResult == true and type(CFG.Sniper.Watchlist) == "table" and next(CFG.Sniper.Watchlist) ~= nil

    if State.PendingRuntimeDefaultsSave then
        State.PendingRuntimeDefaultsSave = false
        State.SaveRuntimeSettings()
    end

    State.LastSellerScanAt = 0
    State.LastSniperScanAt = 0
    pcall(function() refreshSellerLog(false) end)
    pcall(State.RefreshSniperLog)
    pcall(refreshPills)
    pcall(State.RefreshDashboard)
    log("Startup delayed reload", "folder", getConfigFolder(), "filters", tostring(filterCount), "sniper", tostring(sniperOk))
    local landing = State.ConsumeFindSellerLanding and State.ConsumeFindSellerLanding()
    if landing then
        log("Find Seller landing", tostring(landing.ItemName or "?"), "boost sniper")
        State.RunAfterHopSniperBoost(tostring(landing.ItemName or "landing"))
    end
end)

--// Auto smart rebuild once per server/job after first execution.
task.spawn(function()
    local autoKey = "__NOMO_MARKET_SMART_REBUILD_DONE_" .. tostring(game.JobId)
    local runningKey = "__NOMO_MARKET_SMART_REBUILD_RUNNING_" .. tostring(game.JobId)
    if not CFG.Seller.AutoSmartRebuildOnStart then
        log("Auto Smart Rebuild", "disabled")
        return
    end
    if getgenv()[autoKey] then
        log("Auto Smart Rebuild", "already done for this server")
        return
    end
    if getgenv()[runningKey] then
        log("Auto Smart Rebuild", "already running")
        return
    end

    getgenv()[runningKey] = true
    local delayTime = tonumber(CFG.Seller.StartupSmartRebuildDelay) or 8
    log("Auto Smart Rebuild scheduled", tostring(delayTime) .. "s")
    task.wait(delayTime)

    local retries = math.max(1, toInt(CFG.Seller.StartupSmartRebuildRetries) or 5)
    local retryDelay = tonumber(CFG.Seller.StartupSmartRebuildRetryDelay) or 4

    for attempt = 1, retries do
        if not State.Running then break end

        local pauseUntil = tonumber(State.AutoSmartRebuildPausedUntil) or 0
        if os.clock() < pauseUntil then
            local waitLeft = math.min(8, math.max(1, pauseUntil - os.clock()))
            log("Auto Smart Rebuild paused", "find seller", string.format("%.1fs", waitLeft))
            task.wait(waitLeft)
        end

        local boothReady = ensureBoothForListing()
        local filtersReady = #(getFilters() or {}) > 0
        if not boothReady then
            log("Auto Smart Rebuild waiting", "no booth", "try", tostring(attempt) .. "/" .. tostring(retries))
        elseif not filtersReady then
            log("Auto Smart Rebuild waiting", "no filters", "try", tostring(attempt) .. "/" .. tostring(retries))
        else
            local ok, result = pcall(smartRebuildBooth)
            local skippedBusy = ok and type(result) == "table" and result.Skipped == true
            if ok and not skippedBusy then
                getgenv()[autoKey] = true
                getgenv()[runningKey] = nil
                log("Auto Smart Rebuild complete", "try", tostring(attempt), "listed", tostring(type(result) == "table" and result.Listed or "?"))
                return
            elseif skippedBusy then
                log("Auto Smart Rebuild waiting", tostring(result.Reason or "booth mutation busy"), "try", tostring(attempt) .. "/" .. tostring(retries))
            else
                log("Auto Smart Rebuild error", tostring(result), "try", tostring(attempt) .. "/" .. tostring(retries))
            end
        end

        task.wait(retryDelay)
    end

    getgenv()[runningKey] = nil
    log("Auto Smart Rebuild gave up", "will retry next reload/server")
end)

State.MaybeHourlySmartRebuild = function(now, reason)
    if CFG.Seller.AutoRebuildAfterConfigRefresh ~= true then return false end
    local interval = math.max(600, tonumber(CFG.Seller.AutoRebuildEverySeconds) or 3600)
    if State.AutoSmartRebuildRunning then return false end
    if now - (tonumber(State.LastAutoConfigRebuildAt) or 0) < interval then return false end
    State.LastAutoConfigRebuildAt = now
    State.AutoSmartRebuildRunning = true
    log("Hourly Smart Rebuild queued", tostring(reason or "timer"), tostring(interval) .. "s")
    task.spawn(function()
        local ok, err = pcall(function()
            if ensureBoothForListing() and #(getFilters() or {}) > 0 then
                local result = smartRebuildBooth()
                if type(result) == "table" and result.Skipped == true then
                    State.LastAutoConfigRebuildAt = 0
                    log("Hourly Smart Rebuild deferred", tostring(result.Reason or "booth mutation busy"))
                end
            else
                log("Hourly Smart Rebuild skipped", "no booth/filters")
            end
        end)
        State.AutoSmartRebuildRunning = false
        if not ok then log("Hourly Smart Rebuild error", tostring(err)) end
    end)
    return true
end

State.MaybeAutoRemoteRefresh = function(now)
    if CFG.Seller.RemoteConfigEnabled ~= true then return false end
    local interval = 21600
    local nowUnix = os.time()
    local lastUnix = tonumber(State.LastRemoteConfigUnix) or 0

    -- Persistent hard backoff (429/1027/network failure) wins over scheduled refresh.
    if nowUnix < (tonumber(State.RemoteConfigBackoffUntil) or 0) then return false end

    -- V17.7 global-Arceus coordination: before deciding this clone must fetch,
    -- re-read the shared disk cache. Another clone on the same device may have
    -- refreshed it seconds ago. If so, adopt/apply that cache and skip Cloudflare.
    if State.GetRemoteConfigCachePath then
        local diskCache = readJson(State.GetRemoteConfigCachePath())
        local diskFetchedAt = tonumber(diskCache and diskCache.FetchedAt) or 0
        local diskBackoffUntil = tonumber(diskCache and diskCache.BackoffUntil) or 0
        if diskBackoffUntil > (tonumber(State.RemoteConfigBackoffUntil) or 0) then
            State.RemoteConfigBackoffUntil = diskBackoffUntil
            if nowUnix < diskBackoffUntil then return false end
        end
        if diskFetchedAt > lastUnix and (nowUnix - diskFetchedAt) < interval then
            local diskSig = tostring(diskCache and diskCache.Signature or "")
            local currentSig = tostring(State.RemoteConfigSignature or "")
            State.LastRemoteConfigUnix = diskFetchedAt
            if diskSig ~= "" and diskSig ~= currentSig and State.ReloadRemoteConfig then
                State.ReloadRemoteConfig(false, false)
            end
            return false
        end
    end

    -- Wall-clock cadence survives Roblox rejoin/teleport/script restart. Add a
    -- deterministic per-UID 0..179s spread so four clones sharing one Workspace
    -- do not all wake up on the exact same second. The first successful refresher
    -- updates the shared cache; the others then adopt it via the check above.
    local userIdNum = tonumber(LocalPlayer and LocalPlayer.UserId) or 0
    local refreshJitter = userIdNum % 180
    if lastUnix > 0 and (nowUnix - lastUnix) < (interval + refreshJitter) then return false end
    if lastUnix <= 0 and now < (interval + refreshJitter) then return false end

    local retrySeconds = tonumber(CFG.Seller.RemoteConfigRetrySeconds) or 1800
    if now - (tonumber(State.LastScheduledRemoteAttemptAt) or -math.huge) < retrySeconds then return false end
    State.LastScheduledRemoteAttemptAt = now

    -- V17.8: never run game:HttpGet synchronously inside the 1-second
    -- Seller/Sniper loop. One worker owns the scheduled refresh; the loop stays
    -- responsive while a slow Worker/network call is in flight.
    if State.RemoteConfigRefreshRunning then return false end
    State.RemoteConfigRefreshRunning = true
    task.spawn(function()
        local okCall, ok, changed = pcall(function()
            if State.ReloadRemoteConfig then
                -- Fresh scheduled request, but unlike manual reload it MUST obey Cloudflare backoff.
                return State.ReloadRemoteConfig(true, false)
            end
            local localOk = reloadFilters(false) == true
            return localOk, localOk
        end)
        State.RemoteConfigRefreshRunning = false
        if not State.Running then return end
        if not okCall then
            log("Remote scheduled refresh error", tostring(ok))
            return
        end
        if ok then
            State.LastAutoRemoteRefreshAt = os.clock()
            if changed then
                State.MaybeHourlySmartRebuild(os.clock(), "remote config changed")
            else
                log("Remote scheduled refresh", "unchanged", "no rebuild")
            end
        end
    end)
    return true
end

--// Main background loops
task.spawn(function()
    while State.IsCurrent() do
        if not CFG.Seller.Enabled or not CFG.Seller.AutoList or CFG.Seller.PreviewOnly then
            State.SellerHealth.tick = nil
        elseif not State.SellerHealth.tick then
            State.SellerHealth.tick = os.clock()
        end
        State.Sales.label:Set(State.SalesLine())
        local pets, lowPet = State.StockLine("pet")
        local fruits, lowFruit = State.StockLine("fruit")
        State.Sales.stockLabel:Set("Last scan • Pets " .. pets .. " • Fruit " .. fruits,
            (lowPet or lowFruit) and T.Red or T.Sub)
        local okSummary, err = pcall(State.SummaryTick)
        if not okSummary then dlog("Summary error", tostring(err)) end
        for _, kind in ipairs({"pet","fruit"}) do
            local row = State.SellerHealth[kind]
            local message, warning = State.SellerReport(kind)
            if warning and not row.warning then log("Seller warning", kind, message) end
            row.warning = warning
            row.label:Set((kind == "pet" and "Pets • " or "Fruit • ") .. message, warning and T.Red or T.Sub)
        end
        task.wait(5)
    end
end)
State.SetBootStatus("automation loop")
State.BootComplete = true
win.Pills.Status:Set("Ready", T.Green)
State.ClonePanelDirty = true
pcall(State.RefreshCloneStatus, true)
task.spawn(function()
    while State.Running do
        local now = os.clock()

        if CFG.Booth.AutoClaim
            and not State.AutoClaimWorkerRunning
            and now >= (tonumber(State.AutoClaimOwnedSleepUntil) or 0)
            and now - (State.LastAutoClaimAt or 0) >= (tonumber(CFG.Booth.ClaimInterval) or 10)
        then
            State.LastAutoClaimAt = now
            State.AutoClaimWorkerRunning = true
            task.spawn(function()
                local owner = "autoclaim:" .. tostring(os.clock())
                local locked, heldBy = State.BeginBoothMutation(owner)
                if not locked then
                    State.AutoClaimWorkerRunning = false
                    dlog("AutoClaim deferred", "booth mutation busy", tostring(heldBy or "unknown"))
                    return
                end
                local ok, err = pcall(function()
                    if State.IsCurrent and not State.IsCurrent() then return end
                    if os.clock() - (tonumber(State.LastAutoClaimCheckLogAt) or 0) > 60 then
                        State.LastAutoClaimCheckLogAt = os.clock()
                        log("AutoClaim checking booth position")
                    end
                    claimBestFreeBooth()
                    if State.BoothStatusLabel then
                        pcall(refreshBoothLog)
                    end
                end)
                State.EndBoothMutation(owner)
                State.AutoClaimWorkerRunning = false
                if not ok then log("AutoClaim error", tostring(err)) end
            end)
        end

        if CFG.Seller.Enabled and CFG.Seller.AutoList
            and not State.AutoSellerWorkerRunning
            and now - State.LastSellerScanAt >= State.PerfSellerInterval()
        then
            State.LastSellerScanAt = now
            State.AutoSellerWorkerRunning = true
            -- V17.8: list/verify operations yield (RemoteFunction + verification
            -- waits). Run them outside the main loop so Sniper, UI, low-player
            -- checks, and sold tracking keep their cadence while Seller works.
            task.spawn(function()
                local owner = "autoseller:" .. tostring(os.clock())
                local locked, heldBy = State.BeginBoothMutation(owner)
                if not locked then
                    State.AutoSellerWorkerRunning = false
                    State.SellerStep("pet", "Waiting for booth lock")
                    State.SellerStep("fruit", "Waiting for booth lock")
                    State.SellerHealth.active = nil
                    dlog("Seller scan deferred", "booth mutation busy", tostring(heldBy or "unknown"))
                    return
                end
                local okWorker, workerErr = pcall(function()
                    if State.IsCurrent and not State.IsCurrent() then return end
                    State.SellerStep("pet", "Scanning inventory")
                    local scan = buildCandidates()
                    State.PerfSellerIdle = false
                    autoList(scan)
                    if State.IsCurrent and not State.IsCurrent() then return end
                    local fruitIdle = not (CFG.Fruit.Enabled and CFG.Fruit.AutoList)
                    if State.AutoListFruits and CFG.Fruit.Enabled and CFG.Fruit.AutoList then
                        State.SellerStep("fruit", "Scanning inventory")
                        local priorFruitScan = State.LastFruitScan
                        local okFruit, fruitErr = pcall(State.AutoListFruits)
                        if not okFruit then
                            State.SellerResult("fruit", "scan", false, "Scan error")
                            log("Fruit scan error", tostring(fruitErr))
                        else
                            local fresh = State.LastFruitScan
                            fruitIdle = fresh ~= priorFruitScan and type(fresh) == "table"
                                and not fresh.Unavailable and #fresh.Candidates == 0
                        end
                    end
                    State.PerfSellerIdle = not scan.Unavailable and #scan.Candidates == 0 and fruitIdle
                end)
                State.EndBoothMutation(owner)
                State.AutoSellerWorkerRunning = false
                if not okWorker then
                    State.PerfSellerIdle = false
                    State.SellerResult("pet", "scan", false, "Scan error")
                    log("Seller scan error", tostring(workerErr))
                end
                State.SellerHealth.active = nil
                State.SellerHealth.tick = os.clock()
            end)
        end

        if CFG.Sniper.Enabled and now - State.LastSniperScanAt >= (tonumber(CFG.Sniper.ScanInterval) or 10) then
            State.LastSniperScanAt = now
            local ok, err = pcall(function()
                State.ApplySniperLimits()
                local matches = snipeDryRun()
                if CFG.Sniper.DryRun == false and #matches > 0 then
                    buyFirstMatch()
                end
            end)
            if not ok then log("Sniper scan error", tostring(err)) end
        end

        if now - (tonumber(State.LastLowPlayerCheckAt) or 0) >= (tonumber(CFG.Server.CheckInterval) or 10) then
            State.LastLowPlayerCheckAt = now
            local ok, err = pcall(function()
                State.MaybeLowPlayerIndexHop(now)
            end)
            if not ok then log("Low player hop error", tostring(err)) end
        end

        local okRemote, remoteErr = pcall(function()
            State.MaybeAutoRemoteRefresh(now)
        end)
        if not okRemote then log("Remote auto refresh error", tostring(remoteErr)) end

        if CFG.Webhook.Enabled and CFG.Webhook.PetSold and now - (State.LastSoldCheckAt or 0) >= 5 then
            State.LastSoldCheckAt = now
            local ok, err = pcall(function()
                -- V17.5: AddToHistory is the primary sale signal. The fallback
                -- detector can safely share the normal listing cache instead of
                -- forcing a second full booth fetch every 5 seconds.
                State.TrackSoldListings(getMyListings(false))
            end)
            if not ok then log("Sold webhook check error", tostring(err)) end
        end

        refreshPills()
        task.wait(1)
    end
end)