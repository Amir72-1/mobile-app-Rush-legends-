--!strict
--[[
	PlayerContext

	Shared runtime bag passed to every player-side controller.
	Holds character references, lane, state, and movement config.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local MovementConfig = require(ReplicatedStorage.Shared.Config.MovementConfig)
local PlayerState = require(ReplicatedStorage.Shared.Constants.PlayerState)

export type PlayerContext = {
	Player: Player,
	Character: Model?,
	Humanoid: Humanoid?,
	HumanoidRootPart: BasePart?,
	CurrentLane: number,
	-- PlayerState machine value (Running by default).
	State: string,
	Config: typeof(MovementConfig),
}

local PlayerContext = {}

--[[
	Creates a new context for the local player.
	Character fields stay nil until MovementController binds a character.
]]
function PlayerContext.new(player: Player): PlayerContext
	return {
		Player = player,
		Character = nil,
		Humanoid = nil,
		HumanoidRootPart = nil,
		CurrentLane = MovementConfig.DefaultLane,
		State = PlayerState.Running,
		Config = MovementConfig,
	}
end

return PlayerContext
