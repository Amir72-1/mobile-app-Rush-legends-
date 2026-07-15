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

	print("[RushLegend] Server Bootstrap.Start()")

	local systems = script.Parent
	local worldSystemModule = systems:WaitForChild("WorldSystem", 10)
	if worldSystemModule == nil then
		error("[RushLegend] ServerScriptService.Systems.WorldSystem ModuleScript missing — reconnect Rojo.")
	end

	local WorldSystem = require(worldSystemModule)

	local ok, err = pcall(function()
		WorldSystem.Init()
		WorldSystem.Start()
	end)

	if not ok then
		warn("[RushLegend] WorldSystem failed to start:\n" .. tostring(err))
		error(err)
	end

	print("[RushLegend] Server started.")
end

return Bootstrap
