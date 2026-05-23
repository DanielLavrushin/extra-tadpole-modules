-- Tunable constants. Edit, reload save (or restart mod).
--
-- TotalSlots is the *default* applied before SN2ModSettings is available; the
-- in-game slider in SN2ModSettings overrides this at runtime.

return {
    VERSION    = "1.0.0",
    LOG_PREFIX = "[ExtraTadpoleModules]",

    -- Slot count to write into the Tadpole's UpgradeInventoryComponent.
    -- Vanilla = 4. Natural ceiling = 7 (1 Strike + 1 Photo + 1 Depth + 4
    -- Engine Eff). Slider min/max in settings.lua bracket [4, 12].
    TotalSlots = 7,

    -- Inventory grid columns. 0 means leave whatever the game set; otherwise
    -- write the value (the PDA upgrade widget *may* honour this — needs in-
    -- game verification before exposing in SN2ModSettings).
    Columns = 0,

    -- How often to re-pull SN2ModSettings values and re-apply to any live
    -- Tadpole(s). Keeps the slider responsive without a save reload.
    SettingsRefreshMs = 2000,
}
