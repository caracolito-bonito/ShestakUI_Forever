-- Run from the repository root: luajit tests/real-links-whispers.lua
local filters = {}
ShestakUI = {{}, {chat = {enable = true}}, {}}
ChatFrameUtil = {AddMessageEventFilter = function(event, filter) filters[event] = filter end}
CreateFrame = function() error("RealLinks must not queue and replay messages") end
gmatch, gsub = string.gmatch, string.gsub
string.split = function(_, text) return text:match("^([^:]+):([^:]+)") end
C_Item = {
	GetItemInfo = function(id) if id == "2" then return "Cached", nil, 2 end end,
	GetItemQualityColor = function(quality) assert(quality == 2); return nil, nil, nil, "ff1eff00" end,
}
assert(loadfile("ShestakUI/Modules/Chat/RealLinks.lua"))()
local uncached = "|Hitem:1|h[Uncached]|h"
local cached = "|Hitem:2|h[Cached]|h"
local function check(expected, blocked, message, ...)
	assert(blocked == false and message == expected)
	assert(select("#", ...) == 17, "keep all event arguments including nil gaps")
	assert((...) == "Sender" and select(11, ...) == nil and select(12, ...) == 14)
	assert(select(17, ...).userID == 0, "forward Blizzard's arg18 Discord metadata")
end
for _, event in ipairs({"CHAT_MSG_BN_WHISPER", "CHAT_MSG_BN_WHISPER_INFORM"}) do
	local filter = assert(filters[event])
	local function run(message, expected)
		check(expected, filter({}, event, message, "Sender", "", "", "", "", 0, 0, "", 0, 761, nil, 14, false, nil, nil, nil, {userID = 0}))
	end
	run(uncached, uncached)
	run(uncached.." "..cached, uncached.." |cff1eff00"..cached.."|r")
	run("Plain text", "Plain text")
end
print("RealLinks passes uncached whispers through once with native metadata intact")
