--!strict
--[[
	Init (compat)

	Same guarded bootstrap as RushLegendClient.
]]

local rushLegend = script.Parent:WaitForChild("RushLegend")
require(rushLegend:WaitForChild("Bootstrap")).Start()
