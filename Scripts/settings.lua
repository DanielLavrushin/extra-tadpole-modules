
local Config = require("config")
local U      = require("util")

local M = {}

local MOD_NAME      = "ExtraTadpoleModules"
local MANIFEST_PATH = "./ue4ss/Mods/SN2ModSettings/registrations/" .. MOD_NAME .. ".lua"
local MANIFEST_BODY = string.format([=[
return {
    name    = "ExtraTadpoleModules",
    display = "Extra Tadpole Modules",
    version = "%s",
    settings = {
        { key="TotalSlots", title="Total upgrade slots",
          description="Number of upgrade module slots on the Tadpole. Vanilla = 4. 7 fits one of each type plus four Engine Efficiency stacks.",
          type="slider", default=%d, min=4.0, max=12.0, step=1.0, format="integer" },
    },
}
]=], Config.VERSION, Config.TotalSlots)

local function write_manifest()
    local f = io.open(MANIFEST_PATH, "r")
    if f then
        local cur = f:read("*a"); f:close()
        if cur == MANIFEST_BODY then return end
    end
    local w = io.open(MANIFEST_PATH, "w")
    if not w then
        U.logf("settings: manifest write FAILED at %s", MANIFEST_PATH)
        return
    end
    w:write(MANIFEST_BODY); w:close()
    U.logf("settings: manifest written")
end
pcall(write_manifest)

M.values = {
    TotalSlots = Config.TotalSlots,
}

local function read_shared(key)
    if not ModRef then return nil end
    return U.try(function()
        return ModRef:GetSharedVariable("SN2ModSettings/" .. MOD_NAME .. "/" .. key)
    end)
end

local function coerce(key, v)
    if key == "TotalSlots" and type(v) == "number" then
        return math.floor(v + 0.5)
    end
    return v
end

function M.refresh()
    if not ModRef then return false end
    local changed = false
    for k, cur in pairs(M.values) do
        local v = coerce(k, read_shared(k))
        if v ~= nil and v ~= cur then
            M.values[k] = v
            changed = true
            U.logf("settings: %s = %s", k, tostring(v))
        end
    end
    return changed
end
M.refresh()

return M
