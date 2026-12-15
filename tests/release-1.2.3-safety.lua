-- Run from repository root: luajit tests/release-1.2.3-safety.lua
-- Execute the actual upstream grid handler and deferred vendor-sale closure.
local function read(path)
	local file = assert(io.open(path))
	local source = file:read("*a")
	file:close()
	return source
end
local core = read("ShestakUI/Modules/ActionBars/Core.lua")
local grid = assert(core:match("(if not C.actionbar.show_grid then.-)\n%-%-+\n"))
local cursor, queue, listener, buttons
format, tinsert = string.format, table.insert
function GetCursorInfo() return cursor end
function CreateFrame(kind)
	assert(kind == "Frame" and listener == nil)
	listener = {}
	function listener:RegisterEvent() end
	function listener:SetScript(name, callback) assert(name == "OnEvent"); self.callback = callback end
	return listener
end
local function setup(showGrid)
	cursor, queue, listener, buttons = nil, {}, nil, {}
	C_Timer = {After = function(_, callback) queue[#queue + 1] = callback end}
	local C = {actionbar = {show_grid = showGrid}}
	for _, prefix in ipairs({"ActionButton", "MultiBarRightButton", "MultiBarBottomRightButton", "MultiBarLeftButton", "MultiBarBottomLeftButton", "MultiBar5Button", "MultiBar6Button", "MultiBar7Button"}) do
		for i = 1, 12 do
			local button = {alpha = 1, filled = i == 1}
			function button:SetAlpha(alpha) self.alpha = alpha end
			function button:HasAction() assert(not self.noRead, "must not inspect actions while dragging"); return self.filled end
			_G[prefix..i] = button
			buttons[#buttons + 1] = button
		end
	end
	assert(loadstring("local C = ...\n"..grid))(C)
end
local function fire(event)
	listener.callback(listener, event)
	local pending = queue
	queue = {}
	for _, callback in ipairs(pending) do callback() end
end
setup(true)
assert(listener == nil, "upstream hide-empty logic must leave the enabled-grid path alone")
setup(false)
fire("ACTIONBAR_SHOWGRID")
cursor = "spell"
for _, button in ipairs(buttons) do button.noRead = true end
fire("ACTIONBAR_HIDEGRID")
for _, button in ipairs(buttons) do assert(button.alpha == 1); button.noRead = false end
cursor = nil
fire("ACTIONBAR_HIDEGRID")
for _, button in ipairs(buttons) do assert(button.alpha == (button.filled and 1 or 0)) end
cursor = "item"
fire("ACTIONBAR_UPDATE_STATE")
for _, button in ipairs(buttons) do assert(button.alpha == 1) end
for _, excluded in ipairs({"money", "merchant"}) do
	cursor = excluded
	fire("ACTIONBAR_HIDEGRID")
	for _, button in ipairs(buttons) do assert(button.alpha == (button.filled and 1 or 0)) end
end
local stats = read("ShestakUI/Libs/LiteStats/LiteStats.lua")
local sale = assert(stats:match("C_Timer.After%(numItem/8, function%(%).-\n%s+end%)"))
local vendorOpen, currentLink, sold, delayed = true, "item:old", 0, nil
MerchantFrame = {IsShown = function() return vendorOpen end}
C_Container = {
	GetContainerItemLink = function(bag, slot) assert(bag == 0 and slot == 4); return currentLink end,
	UseContainerItem = function(bag, slot) assert(bag == 0 and slot == 4); sold = sold + 1 end,
}
C_Timer = {After = function(delay, callback) assert(delay == 0.25); delayed = callback end}
assert(loadstring("local numItem, bag, slot, link = ...\n"..sale))(2, 0, 4, "item:old")
vendorOpen = false
delayed()
assert(sold == 0, "must not use/equip the item after the vendor closes")
vendorOpen, currentLink = true, "item:replacement"
delayed()
assert(sold == 0, "must not sell a replacement item in the same slot")
currentLink = "item:old"
delayed()
assert(sold == 1)
print("1.2.3 drag-grid compatibility and deferred vendor-sale safety tests passed")
