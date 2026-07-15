--!strict
--[[
	MovementConfig

	Tuning values for Rush Legend player movement.
	Shared so client controllers read one source of truth.
]]

local MovementConfig = {
	-- Forward auto-run speed applied to Humanoid.WalkSpeed (studs/second).
	RunSpeed = 16,

	-- World-space forward direction for the track (-Z).
	Forward = Vector3.new(0, 0, -1),

	-- BindToRenderStep name for the per-frame movement update.
	RenderStepName = "RushLegend_PlayerController_Move",

	-- Exponential lane-slide rate (higher = snappier). Frame-rate independent.
	LaneLerpSpeed = 12,

	-- Fixed world X positions for lanes 1 (left), 2 (center), 3 (right).
	LanePositions = {
		[1] = -6,
		[2] = 0,
		[3] = 6,
	} :: { [number]: number },

	MinLane = 1,
	MaxLane = 3,

	-- Lane index used on spawn / respawn.
	DefaultLane = 2,
}

return MovementConfig
