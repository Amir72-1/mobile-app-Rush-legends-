--!strict
--[[
	Logger

	Small logging helper for Rush Legend. Every message is prefixed with
	`[RushLegend]`. Output can be globally toggled with the DEBUG flag.

	Usage:
		local Logger = require(path.to.Logger)
		Logger.Info("Player joined")
		Logger.Warn("Low health")
		Logger.Error("Something broke")
		Logger.DEBUG = false -- silence all output
]]

local Logger = {}

-- When false, all logging is suppressed.
Logger.DEBUG = true

local PREFIX = "[RushLegend]"

local function format(...): string
	local parts = table.pack(...)
	for index = 1, parts.n do
		parts[index] = tostring(parts[index])
	end
	return PREFIX .. " " .. table.concat(parts, " ", 1, parts.n)
end

-- Standard informational message.
function Logger.Info(...: any)
	if not Logger.DEBUG then
		return
	end
	print(format(...))
end

-- Non-fatal warning.
function Logger.Warn(...: any)
	if not Logger.DEBUG then
		return
	end
	warn(format(...))
end

-- Error message. Uses warn() so it never halts execution like error() would.
function Logger.Error(...: any)
	if not Logger.DEBUG then
		return
	end
	warn(format("ERROR:", ...))
end

return Logger
