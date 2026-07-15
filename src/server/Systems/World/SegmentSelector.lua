--!strict
--[[
	SegmentSelector

	Chooses which TrackSegment template to spawn next.
	Currently always returns the default template; later can pick at random
	among curves, ramps, bridges, etc.
]]

local SegmentSelector = {
	_defaultTemplate = nil :: Instance?,
}

--[[
	Stores the default TrackSegment template (Workspace.Track.Templates.TrackSegment).
]]
function SegmentSelector.Init(defaultTemplate: Instance)
	SegmentSelector._defaultTemplate = defaultTemplate
end

--[[
	Returns the template to clone for the next segment.
	Always the default TrackSegment for now.
]]
function SegmentSelector.SelectTemplate(): Instance
	local template = SegmentSelector._defaultTemplate
	if template == nil then
		error("[RushLegend] SegmentSelector.Init must run before SelectTemplate")
	end

	return template
end

return SegmentSelector
