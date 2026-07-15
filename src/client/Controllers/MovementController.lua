--!strict
--[[
	MovementController

	Owns all Rush Legend locomotion:
	- Auto-run via Humanoid:Move
	- Lane switching + smooth X interpolation
	- Single grounded jump via Humanoid.Jump

	Does not bind input; InputController calls SwitchLane / TryJump.
]]

local RunService = game:GetService("RunService")

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local PlayerState = require(ReplicatedStorage.Shared.Constants.PlayerState)
local PlayerContextModule = require(script.Parent.Parent.PlayerContext)
local StateController = require(script.Parent.StateController)

type PlayerContext = PlayerContextModule.PlayerContext

local MovementController = {
	_context = nil :: PlayerContext?,
	_started = false,
}

--[[
	Returns the world X coordinate for a lane index.
]]
local function getLaneX(context: PlayerContext, lane: number): number
	return context.Config.LanePositions[lane]
end

--[[
	Clamps a lane index into the configured valid range.
]]
local function clampLane(context: PlayerContext, lane: number): number
	return math.clamp(lane, context.Config.MinLane, context.Config.MaxLane)
end

--[[
	Smoothly eases the root part's X toward the target lane without teleporting.
	Preserves Y and Z. Exponential smoothing for frame-rate independence.
]]
local function applyLaneInterpolation(context: PlayerContext, rootPart: BasePart, deltaTime: number)
	local targetX = getLaneX(context, context.CurrentLane)
	local position = rootPart.Position
	local deltaX = targetX - position.X

	if math.abs(deltaX) < 0.01 then
		if math.abs(deltaX) > 1e-4 then
			rootPart.CFrame = rootPart.CFrame + Vector3.new(deltaX, 0, 0)
		end
		return
	end

	local alpha = 1 - math.exp(-context.Config.LaneLerpSpeed * deltaTime)
	local stepX = deltaX * alpha
	rootPart.CFrame = rootPart.CFrame + Vector3.new(stepX, 0, 0)
end

--[[
	Per-frame movement: auto-run forward, then ease into the active lane.
]]
local function updateMovement(context: PlayerContext, deltaTime: number)
	local humanoid = context.Humanoid
	local rootPart = context.HumanoidRootPart
	if humanoid == nil or humanoid.Parent == nil then
		return
	end
	if rootPart == nil or rootPart.Parent == nil then
		return
	end

	humanoid.WalkSpeed = context.Config.RunSpeed
	humanoid:Move(context.Config.Forward, false)

	applyLaneInterpolation(context, rootPart, deltaTime)
end

--[[
	Disables default PlayerModule controls so Humanoid:Move is not overwritten.
]]
local function takeMovementControl(localPlayer: Player)
	local playerScripts = localPlayer:FindFirstChild("PlayerScripts")
	if playerScripts == nil then
		return
	end

	local playerModuleScript = playerScripts:FindFirstChild("PlayerModule")
	if playerModuleScript == nil then
		warn("[RushLegend] PlayerModule missing — check Rojo $ignoreUnknownInstances on StarterPlayerScripts.")
		return
	end

	local ok, controlsOrErr = pcall(function()
		local playerModule = require(playerModuleScript)
		return playerModule:GetControls()
	end)

	if not ok then
		warn("[RushLegend] Failed to get controls:", controlsOrErr)
		return
	end

	controlsOrErr:Disable()
end

--[[
	Stores the shared context. Call before Start / BindCharacter.
]]
function MovementController.Init(context: PlayerContext)
	MovementController._context = context
end

--[[
	Caches character references and snaps onto the default lane.
]]
function MovementController.BindCharacter(character: Model)
	local context = MovementController._context
	if context == nil then
		return
	end

	context.Character = character
	context.CurrentLane = context.Config.DefaultLane

	local humanoid = character:WaitForChild("Humanoid") :: Humanoid
	context.Humanoid = humanoid
	humanoid.WalkSpeed = context.Config.RunSpeed

	local rootPart = character:WaitForChild("HumanoidRootPart") :: BasePart
	context.HumanoidRootPart = rootPart

	local laneX = getLaneX(context, context.CurrentLane)
	local position = rootPart.Position
	rootPart.CFrame = rootPart.CFrame + Vector3.new(laneX - position.X, 0, 0)
end

--[[
	Moves CurrentLane by deltaLane (-1 left, +1 right). Clamped to lane bounds.
]]
function MovementController.SwitchLane(deltaLane: number)
	local context = MovementController._context
	if context == nil then
		return
	end

	local nextLane = clampLane(context, context.CurrentLane + deltaLane)
	if nextLane == context.CurrentLane then
		return
	end

	context.CurrentLane = nextLane
end

--[[
	Triggers a built-in Humanoid jump while Running.
	Ignores input in Jumping / Falling / Sliding / Dead (no double jump).
]]
function MovementController.TryJump()
	local context = MovementController._context
	if context == nil then
		return
	end

	local humanoid = context.Humanoid
	if humanoid == nil or humanoid.Parent == nil then
		return
	end

	-- State machine gate replaces a grounded boolean flag.
	if not StateController.IsState(PlayerState.Running) then
		return
	end

	humanoid.Jump = true
end

--[[
	Takes default control away and begins the per-frame movement loop.
]]
function MovementController.Start()
	local context = MovementController._context
	if context == nil or MovementController._started then
		return
	end

	MovementController._started = true
	takeMovementControl(context.Player)

	RunService:BindToRenderStep(
		context.Config.RenderStepName,
		Enum.RenderPriority.Character.Value + 1,
		function(deltaTime)
			updateMovement(context, deltaTime)
		end
	)
end

return MovementController
