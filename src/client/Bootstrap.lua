--!strict
--[[
	Bootstrap (client)

	Single entry for all client startup scripts.
	Safe if both Client.client.lua and Init.client.lua call it.
]]

local Bootstrap = {
	_started = false,
}

--[[
	Initializes and starts PlayerController once.
]]
function Bootstrap.Start()
	if Bootstrap._started then
		return
	end
	Bootstrap._started = true

	local root = script.Parent
	local controllers = root:WaitForChild("Controllers")
	local PlayerController = require(controllers:WaitForChild("PlayerController"))

	print("[RushLegend] Client started.")
	PlayerController.Init()
	PlayerController.Start()
end

return Bootstrap
