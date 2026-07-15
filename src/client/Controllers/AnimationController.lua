--!strict
--[[
	AnimationController

	Placeholder for future Rush Legend animation playback.
	No gameplay or animation changes in this refactor.
]]

local PlayerContextModule = require(script.Parent.Parent.PlayerContext)

type PlayerContext = PlayerContextModule.PlayerContext

local AnimationController = {
	_context = nil :: PlayerContext?,
}

function AnimationController.Init(context: PlayerContext)
	AnimationController._context = context
end

function AnimationController.Start()
	-- Reserved: run / jump animation tracks. Intentionally empty for now.
end

function AnimationController.OnCharacterBound(_character: Model)
	-- Reserved for loading Animator tracks on respawn.
end

return AnimationController
