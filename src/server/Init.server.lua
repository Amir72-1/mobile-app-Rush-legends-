--!strict
--[[
	Rush Legend - Server bootstrap

	Runs once on the server (ServerScriptService) when the game starts.
	Entry point for server-side initialization.
]]

local WorldSystem = require(script.Parent.Systems.WorldSystem)

print("[RushLegend] Server started.")

WorldSystem.Init()
WorldSystem.Start()
