--!strict
--[[
	CameraController

	Placeholder for future Rush Legend camera work.
	No gameplay or camera changes in this refactor.
]]

local PlayerContextModule = require(script.Parent.Parent.PlayerContext)

type PlayerContext = PlayerContextModule.PlayerContext

local CameraController = {
	_context = nil :: PlayerContext?,
}

function CameraController.Init(context: PlayerContext)
	CameraController._context = context
end

function CameraController.Start()
	-- Reserved: follow / rail camera. Intentionally empty for now.
end

function CameraController.OnCharacterBound(_character: Model)
	-- Reserved for character-scoped camera setup.
end

return CameraController
