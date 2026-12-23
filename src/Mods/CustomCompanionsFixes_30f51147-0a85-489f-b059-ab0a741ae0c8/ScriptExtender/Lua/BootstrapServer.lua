local DISMISS_TAG = "21e93468-5cb6-4569-8597-95ba2b8a440b"
local INCAMP = "AT78_CC_INCAMP"

local function getHenchmen()
    local ccMod = Mods.CustomCompanions
    local vars = ccMod and ccMod.PersistentVars
    return vars and vars.Henchmen or {}
end

local function isInParty(charGuid)
    return Osi.DB_Players:Get(charGuid)[1] ~= nil
end

-- only their Follow spell clears the camp tag, so a companion who rejoins another way
-- gets sent back to camp on every load
Ext.Osiris.RegisterListener("LevelGameplayStarted", 2, "before", function()
    for charGuid in pairs(getHenchmen()) do
        if isInParty(charGuid) and Osi.IsTagged(charGuid, DISMISS_TAG) == 1 then
            Osi.ClearTag(charGuid, DISMISS_TAG)
            Ext.Utils.Print("[CustomCompanionsFixes] " .. charGuid .. " is in the party, cleared stale camp tag")
        end
    end
end)

-- dying wipes the status that gives Set Camp Position and they never put it back.
-- theirs doesn't count as active until a moment after they apply it, checking right away put on a second one
local function restoreCampSpell(charGuid)
    Ext.Timer.WaitFor(1000, function()
        local henchman = getHenchmen()[charGuid]
        if henchman and henchman.camp and Osi.IsDead(charGuid) == 0 and Osi.HasActiveStatus(charGuid, INCAMP) == 0 then
            Osi.ApplyStatus(charGuid, INCAMP, -1, 0, "NULL_00000000-0000-0000-0000-000000000000")
        end
    end)
end

Ext.Osiris.RegisterListener("Resurrected", 1, "after", restoreCampSpell)
Ext.Osiris.RegisterListener("TeleportedToCamp", 1, "after", restoreCampSpell)
Ext.Osiris.RegisterListener("LevelGameplayStarted", 2, "after", function()
    for charGuid in pairs(getHenchmen()) do
        restoreCampSpell(charGuid)
    end
end)
