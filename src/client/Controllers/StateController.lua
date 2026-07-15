--!strict
--[[
	StateController

	Simple player state machine backed by PlayerContext.State.
	Listens to Humanoid.StateChanged for Jumping / Falling / land → Running.
	Sliding and Dead are valid states but have no transitions yet.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local PlayerState = require(ReplicatedStorage.Shared.Constants.PlayerState)
local PlayerContextModule = require(script.Parent.Parent.PlayerContext)

type PlayerContext = PlayerContextModule.PlayerContext

local StateController = {
	_context = nil :: PlayerContext?,
	_started = false,
	_humanoidConnection = nil :: RBXScriptConnection?,
}

--[[
	Maps a Humanoid physics state onto our PlayerState (or nil to ignore).
]]
local function playerStateFromHumanoid(humanoidState: Enum.HumanoidStateType): string?
	if humanoidState == Enum.HumanoidStateType.Jumping then
		return PlayerState.Jumping
	end

	if humanoidState == Enum.HumanoidStateType.Freefall then
		return PlayerState.Falling
	end

	-- Landed and normal locomotion count as back on the track.
	if humanoidState == Enum.HumanoidStateType.Landed
		or humanoidState == Enum.HumanoidStateType.Running
		or humanoidState == Enum.HumanoidStateType.RunningNoPhysics
		or humanoidState == Enum.HumanoidStateType.GettingUp
	then
		return PlayerState.Running
	end

	return nil
end

--[[
	Applies a new state to the context. No-op when unchanged or invalid.
]]
function StateController.SetState(state: string)
	local context = StateController._context
	if context == nil then
		return
	end

	if not PlayerState.isValid(state) then
		warn("[RushLegend] Ignored invalid PlayerState:", state)
		return
	end

	if context.State == state then
		return
	end

	context.State = state
end

--[[
	Returns the current PlayerState string (defaults to Running if uninitialized).
]]
function StateController.GetState(): string
	local context = StateController._context
	if context == nil then
		return PlayerState.Running
	end

	return context.State
end

--[[
	True when the current state matches `state`.
]]
function StateController.IsState(state: string): boolean
	return StateController.GetState() == state
end

--[[
	Humanoid.StateChanged → update our FSM (Jumping / Falling / Running).
]]
local function onHumanoidStateChanged(_old: Enum.HumanoidStateType, newState: Enum.HumanoidStateType)
	local nextState = playerStateFromHumanoid(newState)
	if nextState == nil then
		return
	end

	StateController.SetState(nextState)
end

--[[
	Disconnects any previous Humanoid.StateChanged listener.
]]
local function disconnectHumanoid()
	if StateController._humanoidConnection ~= nil then
		StateController._humanoidConnection:Disconnect()
		StateController._humanoidConnection = nil
	end
end

function StateController.Init(context: PlayerContext)
	StateController._context = context
	context.State = PlayerState.Running
end

function StateController.Start()
	if StateController._started then
		return
	end

	StateController._started = true
	-- Transitions are driven by OnCharacterBound → StateChanged; nothing per-frame.
end

--[[
	Resets to Running and listens to the newly bound Humanoid.
]]
function StateController.OnCharacterBound()
	local context = StateController._context
	if context == nil then
		return
	end

	disconnectHumanoid()
	StateController.SetState(PlayerState.Running)

	local humanoid = context.Humanoid
	if humanoid == nil then
		return
	end

	StateController._humanoidConnection = humanoid.StateChanged:Connect(onHumanoidStateChanged)
end

return StateController
