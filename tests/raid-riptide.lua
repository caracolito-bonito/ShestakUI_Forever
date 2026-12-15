-- Run from the repository root: luajit tests/raid-riptide.lua
local methods = {}
local function object() return setmetatable({}, {__index = methods}) end
function methods:SetPoint(...) self.pointArgs = {...} end
function methods:AddGroup(filter, options) self.filter, self.options = filter, options end
function methods:SetCountdownMillisecondsThreshold(value) self.threshold = value end
function methods:SetHideCountdownNumbers(value) self.hideNumbers = value end
function methods:SetReverse(value) self.reverse = value end
function methods:CreateBorder() self.oborder = object() end
function methods:CreateTexture(_, layer) self.square = object(); self.square.layer = layer; return self.square end
function methods:CreateFontString() return object() end
function methods:SetTexture(texture) self.texture = texture end
function methods:SetVertexColor(...) self.color = {...} end
function methods:SetSize() end
function methods:SetAlpha(alpha) self.alpha = alpha end
function methods:SetOrientation(orientation) self.orientation = orientation end
function methods:SetFillStyle(style) self.fillStyle = style end
function methods:SetStatusBarTexture(texture) self.barTexture = texture end
function methods:SetStatusBarColor(...) self.barColor = {...} end
function methods:SetColorTexture(...) self.colorTexture = {...} end
function methods:SetDurationBar(bar, options)
	assert(not self.durationBinding, "bind once; native updates must handle ticks/refreshes")
	self.durationBinding = {bar = bar, options = options}
end
function methods:SetScript() error("duration fills must not poll in Lua") end
Enum = {
	StatusBarFillStyle = {StandardNoRangeFill = 1},
	StatusBarInterpolation = {Immediate = 0},
	StatusBarTimerDirection = {RemainingTime = 1},
}
function methods:GetFrameLevel() return 1 end
function methods:SetFrameLevel() end
for _, name in ipairs({"SetOutside", "SetTexCoord", "SetFont", "SetShadowOffset", "SetAllPoints", "SetJustifyH", "EnableMouse", "SetTooltipAnchorPoint", "SetHideTooltipInCombat", "SetDurationCooldown", "SetIcon", "SetApplicationCount"}) do methods[name] = function() end end
local T = {class = "SHAMAN", SkinCooldown = function(cooldown) assert(cooldown, "never style an absent cooldown") end}
local C = {
	raidframe = {plugins_buffs = true, plugins_debuffs = false, icon_multiplier = 1, plugins_buffs_timer = false},
	aura = {show_timer = false, show_spiral = true},
	media = {blank = "blank"},
	font = {unit_frames_font_size = 8},
}
ShestakUI = {T, C, {}}
tinsert = table.insert
assert(loadfile("ShestakUI/Config/Filters/RaidAuraWatch.lua"))()
local file = assert(io.open("ShestakUI/Modules/UnitFrames/Functions.lua"))
local source = file:read("*a")
file:close()
local functions = assert(source:match("(local CountOffSets =.-)\nT.CreateHealthPrediction ="))
assert(loadstring("local T, C = ...\n"..functions))(T, C)
local function indicators(class)
	T.class = class
	local self = {created = {}}
	function self:CreateAurasElement()
		local auras = object()
		self.created[#self.created + 1] = auras
		return auras
	end
	T.CreateAuraWatch(self)
	return self.created
end
local function find(list, id)
	for _, auras in ipairs(list) do
		if auras.options.candidateFilters.includeSpellIDs[id] then return auras end
	end
end
-- Use oUF's real widget factory: disabled Cooldown/Count are absent, not dummy objects.
local auraFile = assert(io.open("ShestakUI/Libs/oUF/Elements/Auras.lua"))
local auraSource = auraFile:read("*a")
auraFile:close()
local createDefinition = assert(auraSource:match("(local function CreateButton.-)\nlocal elementMixin"))
local createButton = assert(loadstring(createDefinition.."\nreturn CreateButton"))()
function CreateFrame(kind, _, parent)
	assert(kind == "Cooldown" or kind == "Frame" or kind == "StatusBar")
	local frame = object()
	frame.parent, frame.kind = parent, kind
	return frame
end
local function render(auras)
	local button = object()
	createButton(auras, auras.options, button)
	return button
end
local shaman = indicators("SHAMAN")
local riptide = assert(find(shaman, 408521))
assert(riptide.point == "TOPRIGHT" and riptide.pointArgs[1] == "TOPRIGHT")
assert(riptide.filter == "HELPFUL|PLAYER", "track only the player's Riptide")
assert(riptide.options.maxFrameCount == 1 and riptide.size == 7)
assert(riptide.showBuffTimer == true and not riptide.disableCooldown)
local button = render(riptide)
assert(button.square.color[1] == 0.2 and button.square.color[2] == 0.8 and button.square.color[3] == 0.2)
assert(button.Cooldown.hideNumbers == false and button.Cooldown.threshold == 0)
assert(button.Cooldown.reverse == true)
local fortitude = assert(find(shaman, 16177))
assert(fortitude.point == "TOPLEFT", "do not overlap the existing upper-left indicator")
assert(fortitude.disableCooldown and render(fortitude).Cooldown == nil, "other buffs keep existing timer settings")
local druid = indicators("DRUID")
local rejuvenation = assert(find(druid, 774))
assert(rejuvenation.point == "TOPRIGHT" and rejuvenation.filter == "HELPFUL|PLAYER")
assert(rejuvenation.options.candidateFilters.includeSpellIDs[25299], "keep druid HoT ranks")
assert(not find(druid, 408521), "do not add Riptide to another class's configuration")
local regrowth = assert(find(druid, 8936))
assert(regrowth.point == "BOTTOMLEFT" and regrowth.color[2] == 0.8)
assert(rejuvenation.color[1] == 0.8 and rejuvenation.color[3] == 0.8)
local wildGrowth = assert(find(druid, 408120))
assert(wildGrowth.point == "TOPLEFT" and wildGrowth.pointArgs[1] == "TOPLEFT")
assert(wildGrowth.filter == "HELPFUL|PLAYER", "track only the player's Wild Growth")
-- Wowhead Forever: rank 1 (level 40), rank 2 (level 50), rank 3 (level 60).
-- https://www.wowhead.com/forever/search?q=wild+growth
assert(find(druid, 1238214) == wildGrowth and find(druid, 1238215) == wildGrowth, "all three ranks must share the same yellow indicator")
assert(wildGrowth.showCount == false and wildGrowth.disableCooldown)
local wildButton = render(wildGrowth)
assert(wildButton.square.color[1] == 1 and wildButton.square.color[2] == 1 and wildButton.square.color[3] == 0)
assert(wildButton.Cooldown == nil and wildButton.Count == nil, "square-only indicator creates neither widget")
assert(wildButton.square.layer == "OVERLAY" and wildButton.square.texture == C.media.blank)
local regrowthButton = render(regrowth)
local function checkFill(element, rendered)
	local fill = assert(rendered.DurationFill)
	assert(element.durationFill and element.disableCooldown and not element.showCount)
	assert(rendered.Cooldown == nil and rendered.Count == nil and rendered.Icon.alpha == 0)
	assert(fill.kind == "StatusBar" and fill.parent == rendered)
	assert(fill.orientation == "VERTICAL" and fill.fillStyle == Enum.StatusBarFillStyle.StandardNoRangeFill)
	assert(fill.barTexture == C.media.blank)
	for i = 1, 3 do assert(fill.barColor[i] == element.color[i]) end
	assert(rendered.durationBinding.bar == fill)
	assert(rendered.durationBinding.options.direction == Enum.StatusBarTimerDirection.RemainingTime)
	assert(rendered.durationBinding.options.interpolation == Enum.StatusBarInterpolation.Immediate)
end
checkFill(regrowth, regrowthButton)
checkFill(rejuvenation, render(rejuvenation))
assert(regrowth.options.candidateFilters.includeSpellIDs[9858], "preserve Regrowth ranks")
assert(wildGrowth.size == regrowth.size and not wildGrowth.durationFill and wildButton.DurationFill == nil)
assert(not find(shaman, 408120), "Wild Growth must remain druid-only")
C.aura.show_timer = true
C.raidframe.plugins_buffs_timer = true
local druidWithTimers = assert(find(indicators("DRUID"), 774))
checkFill(druidWithTimers, render(druidWithTimers))
local regrowthWithTimers = assert(find(indicators("DRUID"), 8936))
checkFill(regrowthWithTimers, render(regrowthWithTimers))
local wildWithTimers = assert(find(indicators("DRUID"), 408120))
assert(wildWithTimers.disableCooldown and wildWithTimers.showCount == false)
assert(wildWithTimers.options.candidateFilters.includeSpellIDs[1238214] and wildWithTimers.options.candidateFilters.includeSpellIDs[1238215])
local wildWithTimersButton = render(wildWithTimers)
assert(wildWithTimersButton.Cooldown == nil and wildWithTimersButton.Count == nil and wildWithTimersButton.square.color[1] == 1, "Wild Growth stays square-only even with global timers enabled")
assert(riptide.showCount == true and not riptide.durationFill and button.DurationFill == nil)
assert(wildWithTimersButton.DurationFill == nil and not wildWithTimers.durationFill)
local priest = indicators("PRIEST")
assert(assert(find(priest, 6788)).filter == "HARMFUL", "Weakened Soul must use the upstream debuff filter")
local mending = assert(find(priest, 401877))
assert(mending.point == "BOTTOMRIGHT" and mending.filter == "HELPFUL|PLAYER")
assert(mending.options.candidateFilters.includeSpellIDs[1240848] and mending.options.candidateFilters.includeSpellIDs[1240849])
print("Native druid HoT duration fills, static Wild Growth ranks and unchanged shaman/priest indicators tests passed")
