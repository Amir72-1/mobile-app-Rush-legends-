--!strict
--[[
	Server entry (also overwrites any leftover Script named "Server").
]]

local ServerScriptService = game:GetService("ServerScriptService")
local systems = ServerScriptService:WaitForChild("Systems")
require(systems:WaitForChild("Bootstrap")).Start()
