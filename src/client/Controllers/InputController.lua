--!strict
--[[
	InputController

	Binds keyboard input for Rush Legend and forwards intents to MovementController.
	Does not implement movement itself.
]]

local UserInputService = game:GetService("UserInputService")

local MovementController = require(script.Parent.MovementController)
local PlayerContextModule = require(script.Parent.Parent.PlayerContext)

type PlayerContext = PlayerContextModule.PlayerContext

local InputController = {
	_context = nil :: PlayerContext?,
	_started = false,
	_connection = nil :: RBXScriptConnection?,
}

--[[
	Lane keys: A / Left → left, D / Right → right.
]]
local function handleLaneInput(keyCode: Enum.KeyCode)
	if keyCode == Enum.KeyCode.A or keyCode == Enum.KeyCode.Left then
		MovementController.SwitchLane(-1)
	elseif keyCode == Enum.KeyCode.D or keyCode == Enum.KeyCode.Right then
		MovementController.SwitchLane(1)
	end
end

--[[
	Jump key: Space → TryJump.
]]
local function handleJumpInput(keyCode: Enum.KeyCode)
	if keyCode == Enum.KeyCode.Space then
		MovementController.TryJump()
	end
end

--[[
	Routes keyboard InputBegan events to lane / jump helpers.
]]
local function onInputBegan(input: InputObject, gameProcessedEvent: boolean)
	if gameProcessedEvent then
		return
	end

	if input.UserInputType ~= Enum.UserInputType.Keyboard then
		return
	end

	handleLaneInput(input.KeyCode)
	handleJumpInput(input.KeyCode)
end

function InputController.Init(context: PlayerContext)
	InputController._context = context
end

--[[
	Connects UserInputService.InputBegan once.
]]
function InputController.Start()
	if InputController._started then
		return
	end

	InputController._started = true
	InputController._connection = UserInputService.InputBegan:Connect(onInputBegan)
end

return InputController
