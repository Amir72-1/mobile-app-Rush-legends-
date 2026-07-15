--!strict
--[[
	Rush Legend - sole server entry Script.
]]

print("[RushLegend] SYNC v4 — Init.server.lua from disk")

local ServerScriptService = game:GetService("ServerScriptService")
local systems = ServerScriptService:WaitForChild("Systems", 10)
if systems == nil then
	error("[RushLegend] ServerScriptService.Systems missing — Rojo did not sync. Disconnect/Connect Rojo.")
end

local bootstrap = systems:WaitForChild("Bootstrap", 10)
if bootstrap == nil then
	error("[RushLegend] Systems.Bootstrap missing — Rojo did not sync.")
end

require(bootstrap).Start()
