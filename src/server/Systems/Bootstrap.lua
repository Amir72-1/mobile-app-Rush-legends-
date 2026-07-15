--!strict
--[[
	Bootstrap (server)
]]

local Bootstrap = {
	_started = false,
}

function Bootstrap.Start()
	if Bootstrap._started then
		print("[RushLegend] SYNC v4 — Bootstrap.Start skipped (already started)")
		return
	end
	Bootstrap._started = true

	print("[RushLegend] SYNC v4 — Bootstrap.Start()")

	local systems = script.Parent
	local worldSystemModule = systems:WaitForChild("WorldSystem", 10)
	if worldSystemModule == nil then
		error("[RushLegend] Systems.WorldSystem missing — reconnect Rojo.")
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

	print("[RushLegend] SYNC v4 — Server started (WorldSystem running)")
end

return Bootstrap
