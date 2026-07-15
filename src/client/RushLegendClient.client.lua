--!strict
--[[
	RushLegendClient

	Only client entry LocalScript. Starts RushLegend.Bootstrap.
]]

local rushLegend = script.Parent:WaitForChild("RushLegend")
require(rushLegend:WaitForChild("Bootstrap")).Start()
