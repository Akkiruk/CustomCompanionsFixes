local DISMISS_TAG = "21e93468-5cb6-4569-8597-95ba2b8a440b"
local INCAMP = "AT78_CC_INCAMP"

local function henchmen()
    local cc = Mods.CustomCompanions
    local pv = cc and cc.PersistentVars
    return pv and pv.Henchmen or {}
end

local function inParty(c)
    return Osi.DB_Players:Get(c)[1] ~= nil
end

-- only their Follow spell clears the camp tag, so a companion who rejoins another way
-- gets sent back to camp on every load
Ext.Osiris.RegisterListener("LevelGameplayStarted", 2, "before", function()
    for c in pairs(henchmen()) do
        if inParty(c) and Osi.IsTagged(c, DISMISS_TAG) == 1 then
            Osi.ClearTag(c, DISMISS_TAG)
            Ext.Utils.Print("[CustomCompanionsFixes] " .. c .. " is in the party, cleared stale camp tag")
        end
    end
end)

-- dying wipes the status that gives Set Camp Position and they never put it back
local function restoreCampSpell(c)
    local h = henchmen()[c]
    if h and h.camp and Osi.IsDead(c) == 0 and Osi.HasActiveStatus(c, INCAMP) == 0 then
        Osi.ApplyStatus(c, INCAMP, -1, 0, "NULL_00000000-0000-0000-0000-000000000000")
    end
end

Ext.Osiris.RegisterListener("Resurrected", 1, "after", restoreCampSpell)
Ext.Osiris.RegisterListener("TeleportedToCamp", 1, "after", restoreCampSpell)
Ext.Osiris.RegisterListener("LevelGameplayStarted", 2, "after", function()
    for c in pairs(henchmen()) do
        restoreCampSpell(c)
    end
end)
