-- Run from repository root: luajit tests/action-bar-blizzard-hiding.lua
-- Exercise 1.2.1's actual startup hiding handler, without modifying its source.
local file = assert(io.open("ShestakUI/Modules/ActionBars/Core.lua"))
local source = file:read("*a")
file:close()
local startup = assert(source:match("^(.-)T:RegisterEvent%(\"PLAYER_LOGOUT\""))
local frameMethods = {}
local created
local function frame(parent)
	return setmetatable({parent = parent, shown = true, alpha = 1, attrs = {}}, {__index = frameMethods})
end
function frameMethods:Hide() self.shown = false end
function frameMethods:Show() self.shown = true end
function frameMethods:IsVisible() return self.shown and (not self.parent or self.parent:IsVisible()) end
function frameMethods:SetAlpha(alpha) self.alpha = alpha end
function frameMethods:SetParent(parent) self.parent = parent end
function frameMethods:EnableMouse(enabled) self.mouse = enabled end
function frameMethods:SetScale(scale) self.scale = scale end
function frameMethods:SetClampedToScreen(clamped) self.clamped = clamped end
function frameMethods:RegisterEvent(event) assert(event == "PLAYER_LOGIN") end
function frameMethods:SetScript(name, callback) assert(name == "OnEvent"); self.onEvent = callback end
function frameMethods:UnregisterAllEvents() self.unregistered = true end
function frameMethods:ClearAllPoints() self.clearedPoints = true end
function frameMethods:SetPoint(...) self.point = {...} end
function frameMethods:SetAttribute(key, value) self.attrs[key] = value end
function CreateFrame(kind)
	assert(kind == "Frame")
	local result = frame()
	created[#created + 1] = result
	return result
end
local function setup(enabled)
	created = {}
	UIParent = frame()
	local hider = frame(UIParent)
	hider:Hide()
	ShestakUI = {{Hider = hider}, {actionbar = {enable = enabled, show_grid = true}}, {}}
	for _, name in ipairs({"MainActionBar", "PetActionBar", "StanceBar", "MicroMenuContainer", "StatusTrackingBarManager", "BagsBar", "PlayerSpellsMicroButton", "OverrideActionBar", "PossessActionBar", "ActionButton1"}) do
		_G[name] = frame(UIParent)
	end
	for _, name in ipairs({"MultiBarBottomLeft", "MultiBarLeft", "MultiBarBottomRight", "MultiBarRight"}) do
		_G[name] = {QuickKeybindGlow = frame(UIParent)}
	end
	for i = 1, 10 do _G["PetActionButton"..i] = frame(PetActionBar) end
	assert(loadstring(startup))()
	return hider
end
setup(false)
assert(#created == 0, "leave native bars alone when custom action bars are disabled")
local hider = setup(true)
assert(#created == 1)
local backpack = frame(BagsBar)
created[1].onEvent(created[1], "PLAYER_LOGIN")
for _, object in ipairs({OverrideActionBar, PossessActionBar, StatusTrackingBarManager, BagsBar}) do
	assert(object.parent == hider and object.alpha == 0 and object.unregistered)
	object:Show() -- native Show must not defeat a hidden ancestor
	assert(not object:IsVisible())
end
assert(not backpack:IsVisible(), "toolbar children must remain invisible after native Show")
assert(ActionButton1.parent == UIParent and ActionButton1.alpha == 1)
assert(MultiBarBottomLeft.QuickKeybindGlow.parent == UIParent and MultiBarBottomLeft.QuickKeybindGlow.alpha == 1)
assert(MainActionBar.alpha == 0 and MainActionBar.mouse == false)
assert(PetActionButton1.attrs.showgrid == 1)
print("Upstream native bar hiding, hidden ancestor and custom-button isolation tests passed")
