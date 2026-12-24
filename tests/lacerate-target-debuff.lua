-- Run from the repository root: luajit tests/lacerate-target-debuff.lua
function CreateFrame() return {} end
function UnitRace() return "Test", "Test" end
function GetInventoryItemLink() end
local ranks = {[1328617] = true, [1328616] = true, [414644] = true, [1235826] = true, [1235827] = true}
function GetSpellInfo(id) return ranks[id] and "Lacerate" or "Spell"..id end
C_Spell = {GetSpellInfo = function(id) return {name = GetSpellInfo(id)} end}
C_SpellBook = {IsSpellKnown = function() return false end}
tinsert = table.insert
local config = setmetatable({enable = true}, {__index = function() return 24 end})
for _, key in ipairs({"buff_spells_list", "proc_spells_list", "debuff_spells_list", "aura_bar_spells_list", "aura_bar_player_spells_list", "cd_spells_list", "ignore_spells_list"}) do config[key] = {} end
local T, C = {class = "DRUID"}, {unitframe = {enable = true}, filger = config}
ShestakUI = {T, C, {}}
assert(loadfile("ShestakUI/Config/Filters/FilgerSpells.lua"))()
local seen = {}
for _, group in ipairs(C.filger_spells.DRUID) do
	for _, spell in ipairs(group) do
		if ranks[spell.spellID] then
			assert(group.Name == "T_DEBUFF_ICON" and spell.unitID == "target")
			assert(spell.caster == "player" and spell.filter == "DEBUFF" and spell.absID)
			assert(not seen[spell.spellID]); seen[spell.spellID] = true
		end
	end
end
for id in pairs(ranks) do assert(seen[id] and T.Filger_T_DEBUFF[id], "missing Lacerate rank "..id) end
print("Five Forever Lacerate ranks are tracked as target debuffs")
