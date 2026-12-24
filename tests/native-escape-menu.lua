-- Run: luajit tests/native-escape-menu.lua
-- No local mutations/hooks on the Esc menu; config remains available without it.
local function read(path)
	local file = assert(io.open(path))
	local source = file:read("*a")
	file:close()
	return source
end
local config = "ShestakUI_Config/Options.lua"
for _, path in ipairs({config, "ShestakUI/Modules/Skins/Blizzard/Others.lua", "ShestakUI/Modules/Blizzard/MoveBlizzFrames.lua", "ShestakUI/Modules/Skins/Aurora.lua"}) do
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
print("Native Esc menu is untouched and /cfg still toggles settings")
