--!strict
--[[
	PlayerController

	Orchestrates Rush Legend client player systems.
	Builds PlayerContext, inits child controllers, and wires character lifecycle.
	Exposes GetState / SetState for the player state machine.
	Does not implement movement or input itself.
]]

local Players = game:GetService("Players")

local PlayerContext = require(script.Parent.Parent.PlayerContext)
local MovementController = require(script.Parent.MovementController)
local InputController = require(script.Parent.InputController)
local StateController = require(script.Parent.StateController)
local CameraController = require(script.Parent.CameraController)
local AnimationController = require(script.Parent.AnimationController)

local PlayerController = {
	_context = nil :: PlayerContext.PlayerContext?,
	_started = false,
}

--[[
	Creates the shared context and initializes every child controller.
]]
function PlayerController.Init()
	if PlayerController._context ~= nil then
		return
	end

	local localPlayer = Players.LocalPlayer
	local context = PlayerContext.new(localPlayer)
	PlayerController._context = context

	StateController.Init(context)
	MovementController.Init(context)
	InputController.Init(context)
	CameraController.Init(context)
	AnimationController.Init(context)
end

--[[
	Returns the current player state (Running, Jumping, Sliding, Falling, or Dead).
]]
function PlayerController.GetState(): string
	return StateController.GetState()
end

--[[
	Sets the player state. Prefer letting StateController react to Humanoid events;
	use this for future systems (Sliding / Dead) or forced resets.
]]
function PlayerController.SetState(state: string)
	StateController.SetState(state)
end

--[[
	Binds a character to movement/state/camera/animation controllers.
]]
local function onCharacterAdded(character: Model)
	MovementController.BindCharacter(character)
	StateController.OnCharacterBound()
	CameraController.OnCharacterBound(character)
	AnimationController.OnCharacterBound(character)
end

--[[
	Starts input, movement, state, and placeholder camera/animation systems.
]]
function PlayerController.Start()
	if PlayerController._started then
		return
	end

	local context = PlayerController._context
	if context == nil then
		error("[RushLegend] PlayerController.Init must run before Start")
	end

	PlayerController._started = true

	MovementController.Start()
	InputController.Start()
	StateController.Start()
	CameraController.Start()
	AnimationController.Start()

	local character = context.Player.Character or context.Player.CharacterAdded:Wait()
	onCharacterAdded(character)

	context.Player.CharacterAdded:Connect(onCharacterAdded)

	print("[RushLegend] PlayerController running")
end

return PlayerController
