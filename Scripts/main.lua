
local Config   = require("config")
local U        = require("util")
local Settings = require("settings")

local BP_TADPOLE_PATH = "/Game/Blueprints/Vehicle/BP_Tadpole.BP_Tadpole_C"

local function target_slots()
    return Settings.values.TotalSlots or Config.TotalSlots
end

local function apply_to(tadpole)
    if not U.is_valid(tadpole) then return false end
    local inv = U.try(function() return tadpole.UpgradeInventoryComponent end)
    if not U.is_valid(inv) then return false end

    local want    = target_slots()
    local current = U.try(function() return inv.MaxItems end)
    local changed = false

    if current ~= want then
        local ok = pcall(function() inv:SetMaxItems(want) end)
        if not ok then
            pcall(function() inv.MaxItems = want end)
        end
        changed = true
        U.logf("applied MaxItems %s -> %s", tostring(current), tostring(want))
    end

    if Config.Columns and Config.Columns > 0 then
        local cur_cols = U.try(function() return inv.Columns end)
        if cur_cols ~= Config.Columns then
            pcall(function() inv.Columns = Config.Columns end)
            U.logf("applied Columns %s -> %s", tostring(cur_cols), tostring(Config.Columns))
            changed = true
        end
    end

    return changed
end

local function apply_to_all_live()
    local list = U.try(function() return FindAllOf("SN2Tadpole") end) or {}
    local n, hits = 0, 0
    for _, tp in pairs(list) do
        n = n + 1
        if apply_to(tp) then hits = hits + 1 end
    end
    return n, hits
end

NotifyOnNewObject(BP_TADPOLE_PATH, function(tadpole)
    ExecuteWithDelay(250, function()
        ExecuteInGameThread(function() apply_to(tadpole) end)
    end)
end)

local function schedule_next()
    ExecuteWithDelay(Config.SettingsRefreshMs, function()
        ExecuteInGameThread(function()
            local changed = Settings.refresh()
            if changed then apply_to_all_live() end
        end)
        schedule_next()
    end)
end

RegisterConsoleCommandHandler("tadpoleslots", function(FullCommand, Parameters, OutputDevice)
    local arg = Parameters and Parameters[1]
    if arg and tostring(arg) ~= "" then
        local n = tonumber(arg)
        if not n then
            U.logf("usage: tadpoleslots [N]   (N in 4..12)")
            return true
        end
        n = math.floor(n + 0.5)
        if n < 1 or n > 64 then
            U.logf("refusing slot count %d (sane range 1..64)", n)
            return true
        end
        Settings.values.TotalSlots = n
        local total, changed = apply_to_all_live()
        U.logf("tadpoleslots %d — %d/%d tadpoles updated", n, changed, total)
    else
        local total, _ = apply_to_all_live()
        U.logf("v%s — TotalSlots=%d, %d tadpoles found", Config.VERSION, target_slots(), total)
    end
    return true
end)

U.logf("v%s loaded — default TotalSlots=%d, configurable via SN2ModSettings -> 'Extra Tadpole Modules'",
    Config.VERSION, target_slots())
schedule_next()
