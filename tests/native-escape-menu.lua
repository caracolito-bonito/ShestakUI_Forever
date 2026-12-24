-- Run: luajit tests/native-escape-menu.lua
-- Cosmetic regions only; no addon-owned layout or click handlers in the Esc menu.
local function read(path)
	local file = assert(io.open(path))
	local source = file:read("*a")
	file:close()
	return source
end
local config = "ShestakUI_Config/Options.lua"
for _, path in ipairs({config, "ShestakUI/Modules/Blizzard/MoveBlizzFrames.lua", "ShestakUI/Modules/Skins/Aurora.lua"}) do
	local source = read(path)
	assert(not source:find("GameMenuFrame") and not source:find("GameMenuButton"), path.." must leave the native menu alone")
end
local command = assert(read(config):match("(function SlashCmdList%.CONFIG%(%).-\n\tend)"))
SlashCmdList = {}
SOUNDKIT = {IG_MAINMENU_OPTION = 1}
PlaySound = function(sound) assert(sound == 1) end
local options = {shown = false}
function options:IsShown() return self.shown end
function options:Show() self.shown = true end
function options:Hide() self.shown = false end
assert(loadstring("local options = ...\n"..command))(options)
SlashCmdList.CONFIG()
assert(options.shown, "/cfg must still open settings")
SlashCmdList.CONFIG()
assert(not options.shown, "/cfg must still close settings")
local source = read("ShestakUI/Modules/Skins/Blizzard/Others.lua")
local definition = assert(source:match("(local function SkinEscapeMenu.-\nend)"))
local _, references = source:gsub("GameMenuFrame", "")
assert(references == 1 and source:find("SkinEscapeMenu(GameMenuFrame)", 1, true))
assert(not source:find("GameMenuButton", 1, true))
local function texture()
	return {
		SetAllPoints = function() end,
		SetPoint = function() end,
		SetColorTexture = function(self, ...) self.color = {...} end,
		SetDesaturated = function(self, value) self.desaturated = value end,
		SetVertexColor = function(self, r, g, b) assert(r == g and g == b); self.tint = r end,
	}
end
local slices = {Left = texture(), Center = texture(), Right = texture()}
local posted, clicks = nil, 0
local nativeClick = function() clicks = clicks + 1 end
slices.OnClick = nativeClick
local active = {slices}
local menu = {
	Border = {SetAlpha = function(self, value) self.alpha = value end},
	buttonPool = {EnumerateActive = function()
		local i = 0
		return function() i = i + 1; return active[i] end
	end},
	CreateTexture = function() return texture() end,
}
hooksecurefunc = function(target, method, hook)
	assert(target == menu and method == "InitButtons" and not posted)
	posted = hook
end
local C = {media = {border_color = {0.37, 0.3, 0.3, 1}, backdrop_color = {0, 0, 0, 1}}}
local skin = assert(loadstring("local C = ...\n"..definition.."\nreturn SkinEscapeMenu"))(C)
skin(nil)
skin(menu)
assert(menu.Border.alpha == 0 and slices.Left.desaturated and slices.Right.tint == 0.65)
local recycled = {Left = texture(), Center = texture(), Right = texture(), OnClick = nativeClick}
active = {recycled}
posted(menu)
assert(recycled.Center.desaturated and recycled.OnClick == nativeClick)
recycled.OnClick()
assert(clicks == 1)
print("Esc menu cosmetic skin keeps native callbacks and /cfg still toggles settings")
