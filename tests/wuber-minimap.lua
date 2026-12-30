-- Exercise the real minimap collector with both Wuber artwork variants.
local function noop() end
local function frame()
	return {
		SetSize = function(self, w, h) self.width, self.height = w, h end,
		SetScale = function(self, scale) self.scale = scale end,
		SetTemplate = function(self, template) self.template = template end,
		SetPoint = function(self, point, anchor) self.anchor = anchor end,
		ClearAllPoints = noop, Hide = function(self) self.hidden = true end,
		SetParent = function(self, parent) self.parent = parent end,
		GetObjectType = function() return "Button" end,
		GetName = function(self) return self.name end,
		GetNumRegions = function() return 2 end,
		IsShown = function(self) return not self.hidden end,
	}
end
local function check(portal, hidden, enabled)
	local b, other = frame(), frame()
	b.name, other.name = "WuberMinimapButton", "UnrelatedButton"
	b:SetSize(32, 32)
	b.face, b.shadow, b.hover = frame(), frame(), frame()
	b.hidden = hidden
	if portal then b.portal = frame() end
	local event, row
	local env = setmetatable({
		ShestakUI = {{dummy = noop}, {minimap = {enable = true, size = 160}, skins = {minimap_buttons = enabled}, position = {minimap_buttons = {"TOP"}}}},
		Minimap = {GetChildren = function() return b, other end}, WuberMinimapButton = b,
		C_Timer = {After = function(_, callback) callback() end}, tinsert = table.insert,
		CreateFrame = function(_, name)
			if name then row = frame(); return row end
			return {RegisterEvent = noop, UnregisterEvent = noop, SetScript = function(_, _, fn) event = fn end}
		end,
	}, {__index = _G})
	setfenv(assert(loadfile("ShestakUI/Modules/Maps/ButtonCollect.lua")), env)()
	if event then event() end
	assert(not other.parent and not other.template)
	if hidden or not enabled then
		assert(not b.parent and not b.scale and not b.template)
		return
	end
	assert(row and not row.hidden and b.parent == row and b.anchor == row)
	assert(b.template == "ClassColor" and b.width * b.scale == 20.8)
	assert(b.shadow.hidden and b.face.width * b.scale < 17 and b.hover.width * b.scale < 20.8)
	if portal then assert(b.portal.scale * 28 < b.face.width) end
end
check(true, false, true)
check(false, false, true)
check(true, true, true)
check(true, false, false)
print("Wuber portal, atlas fallback, hidden button and disabled collector tests passed")
