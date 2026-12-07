-- Run: luajit tests/forever-bank-layout.lua
-- Exercises actual 1.2.2 bank container enumeration, pruning and bag-close code.
local file = assert(io.open("ShestakUI/Modules/Blizzard/Bags.lua"))
local source = file:read("*a")
file:close()
local definitions = assert(source:match("(local BAGS_BACKPACK.-)\nlocal ST_NORMAL"))
local function containers()
	return assert(loadstring(definitions.."\nreturn GetBankContainers, BANK_LAYOUT, BANK_CONTAINER_LAYOUT"))()
end
Enum = {BagIndex = {Characterbanktab = -2, Accountbanktab = -3}, BankType = {Character = 0, Account = 2}}
for i = 1, 9 do
	Enum.BagIndex["CharacterBankTab_"..i] = 5 + i
	Enum.BagIndex["AccountBankTab_"..i] = 14 + i
end
local get, layouts, mapping = containers()
assert(#layouts.bank.bags == 9 and layouts.bank.bags[9] == 14)
assert(#layouts.warband.bags == 9 and layouts.warband.bags[1] == 15 and layouts.warband.bags[9] == 23)
assert(layouts.bank.bankType == 0 and layouts.warband.bankType == 2)
assert(layouts.bank.bagIndex == -2 and layouts.warband.bagIndex == -3)
assert(mapping[6] == "bank" and mapping[14] == "bank" and mapping[15] == "warband" and mapping[23] == "warband")
Enum.BagIndex.TestTab_1, Enum.BagIndex.TestTab_2 = 42, 47
local custom = get("TestTab_", 100, 9)
assert(#custom == 2 and custom[1] == 42 and custom[2] == 47, "use client enums, not assumed contiguous IDs")
local saved = Enum
Enum = {BagIndex = {}}
local _, fallback = containers()
assert(#fallback.bank.bags == 9 and fallback.bank.bags[1] == 6 and fallback.bank.bags[9] == 14)
assert(fallback.warband.bags[1] == 15 and fallback.warband.bags[9] == 23)
assert(fallback.bank.bankType == 0 and fallback.warband.bankType == 2)
Enum = saved
local function definition(name)
	return assert(source:match("function Stuffing:"..name..".-\nend"))
end
local trashButton, trashBag = {}, {}
Stuffing = {}
local getFrame = assert(source:match("local function GetBankLayoutFrame.-\nend"))
assert(loadstring("local trashButton, trashBag = ...\n"..definitions.."\n"..getFrame.."\n"..definition("PruneSlots").."\n"..definition("UpdateBankLayout").."\n"..definition("BAG_CLOSED")))(trashButton, trashBag)
local function frame()
	local f = {shown = true, lock = true}
	function f:Hide() self.shown = false end
	function f:IsShown() return self.shown end
	return f
end
local function slot(bag, index) return {bag = bag, slot = index, frame = frame()} end
local sizes = {[6] = 2, [7] = 0, [8] = 4}
C_Container = {GetContainerNumSlots = function(id) return assert(sizes[id]) end}
local keep1, removed1, removed2, keep2 = slot(6, 1), slot(6, 3), slot(7, 1), slot(8, 4)
Stuffing.buttons = {keep1, removed1, removed2, keep2}
Stuffing:PruneSlots({6, 7})
assert(#Stuffing.buttons == 2 and Stuffing.buttons[1] == keep1 and Stuffing.buttons[2] == keep2)
assert(#trashButton == 2 and not removed1.frame.shown and not removed2.frame.lock)
Stuffing:PruneSlots({6, 7})
assert(#trashButton == 2, "do not recycle the same frame twice")
local bank7, bank8, bank9 = frame(), frame(), frame()
Stuffing.bags, Stuffing.bags_num = {[7] = bank7, [8] = bank8, [9] = bank9}, {[7] = 20}
Stuffing.buttons = {slot(7, 1), slot(8, 1), slot(7, 2)}
Stuffing.bankFrame, Stuffing.warbandFrame = frame(), frame()
Stuffing.warbandFrame:Hide()
local calls, updated = {}, {}
function Stuffing:Layout(layout) calls[#calls + 1] = layout end
function Stuffing:BagSlotUpdate(id) updated[#updated + 1] = id end
Stuffing:BAG_CLOSED(7)
assert(Stuffing.bags[7] == nil and Stuffing.bags[8] == bank8 and Stuffing.bags[9] == bank9, "bag IDs must not shift")
assert(not bank7.shown and Stuffing.bags_num[7] == -1 and #trashBag == 1)
assert(#Stuffing.buttons == 1 and Stuffing.buttons[1].bag == 8 and #trashButton == 4)
assert(#calls == 1 and calls[1] == "bank" and #updated == 9 and updated[9] == 14)
assert(Stuffing.bankFrame.shown, "removing a bank bag must not close the bank")
Stuffing:BAG_CLOSED(16)
assert(#calls == 1, "do not lay out a closed account-bank window")
print("Forever bank enum/fallback, removed-slot recycling and keyed bag-close tests passed")
