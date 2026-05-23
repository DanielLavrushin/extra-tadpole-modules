-- Minimal helpers: prefixed logging, pcall wrapper, validity probe.
-- Same shape as AlterraAudit/FloraResonator so behaviour is predictable.

local Config = require("config")

local M = {}

function M.logf(fmt, ...)
    print(string.format(Config.LOG_PREFIX .. " " .. fmt, ...))
end

function M.try(fn)
    local ok, r = pcall(fn)
    if ok then return r end
end

function M.is_valid(o)
    if o == nil then return false end
    local ok, v = pcall(function() return o.IsValid and o:IsValid() end)
    return ok and v == true
end

function M.now_ms()
    return math.floor(os.clock() * 1000)
end

return M
