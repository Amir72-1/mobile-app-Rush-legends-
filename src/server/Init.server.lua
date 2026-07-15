--!strict
--[[
	Rush Legend - Server bootstrap (Init)

	Alternate entry that shares Systems.Bootstrap with Server.server.lua.
]]

local ServerScriptService = game:GetService("ServerScriptService")
local systems = ServerScriptService:WaitForChild("Systems")
require(systems:WaitForChild("Bootstrap")).Start()
