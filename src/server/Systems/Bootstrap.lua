--!strict
--[[
	Bootstrap (server)

	Single entry for all server startup scripts.
	Safe if both Server.server.lua and Init.server.lua call it.
]]

local Bootstrap = {
	_started = false,
}

--[[
	Initializes and starts WorldSystem once.
]]
function Bootstrap.Start()
	if Bootstrap._started then
		return
	end
	Bootstrap._started = true

	local systems = script.Parent
	local WorldSystem = require(systems:WaitForChild("WorldSystem"))

	print("[RushLegend] Server started.")
	WorldSystem.Init()
	WorldSystem.Start()
end

return Bootstrap
