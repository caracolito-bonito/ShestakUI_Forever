-- Run: luajit tests/actionbar-paging.lua
local file = assert(io.open("ShestakUI/Modules/ActionBars/Bar1.lua"))
local source = file:read("*a")
file:close()
local definitions = assert(source:match("(local Page =.-)\nbar:RegisterEvent"))
local T = {class = "SHAMAN"}
local getBar = assert(loadstring("local T = ...\n"..definitions.."\nreturn GetBar"))(T)
local function contains(value, expected) assert(value:find(expected, 1, true), expected) end
local default = getBar()
for _, condition in ipairs({"[possessbar] 31;", "[shapeshift] 32;", "[overridebar] 33;", "[vehicleui] 31;", "[bar:2] 2;", "[bonusbar:5] 11;"}) do contains(default, condition) end
assert(default:sub(-2) == " 1")
T.class = "DRUID"
local druid = getBar()
for _, condition in ipairs({"[bonusbar:1,nostealth] 7;", "[bonusbar:1,stealth] 8;", "[bonusbar:2] 8;", "[bonusbar:3] 9;", "[bonusbar:4] 10;"}) do contains(druid, condition) end
contains(druid, "[vehicleui] 31;")
T.class = "ROGUE"
contains(getBar(), "[bonusbar:1] 7;")
T.class = "WARRIOR"
contains(getBar(), "[bonusbar:3] 9;")
print("Stable 1.2.2 vehicle/possess paging and preserved class form pages tests passed")
