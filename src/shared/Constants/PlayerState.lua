--!strict
--[[
	PlayerState

	Named states for the Rush Legend player state machine.
	Sliding and Dead exist for future systems; they are not driven yet.
]]

local PlayerState = {
	-- Auto-running on the ground (default).
	Running = "Running",

	-- Ascending / in the Humanoid Jumping state.
	Jumping = "Jumping",

	-- Reserved: slide under obstacles (not implemented).
	Sliding = "Sliding",

	-- Airborne after Jumping, or any Humanoid Freefall.
	Falling = "Falling",

	-- Reserved: run failed / hit lethal obstacle (not implemented).
	Dead = "Dead",
}

export type PlayerStateName = "Running" | "Jumping" | "Sliding" | "Falling" | "Dead"

--[[
	Returns true if `value` is one of the known PlayerState strings.
]]
function PlayerState.isValid(value: string): boolean
	return value == PlayerState.Running
		or value == PlayerState.Jumping
		or value == PlayerState.Sliding
		or value == PlayerState.Falling
		or value == PlayerState.Dead
end

return PlayerState
