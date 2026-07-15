--!strict
--[[
	SegmentSpawner

	Clones a track segment template, parents it under ActiveSegments,
	and positions it by aligning StartAttachment → previous EndAttachment.

	Expected segment layout (Attachments parent under a BasePart, e.g. Floor):
		TrackSegment
		├── Floor
		│   ├── StartAttachment
		│   └── EndAttachment
]]

local SegmentSpawner = {
	_activeFolder = nil :: Instance?,
}

--[[
	Stores the Workspace.Track.ActiveSegments folder used as clone parent.
]]
function SegmentSpawner.Init(activeFolder: Instance)
	SegmentSpawner._activeFolder = activeFolder
end

--[[
	Finds StartAttachment under a segment. Warns and returns nil when missing.
]]
function SegmentSpawner.GetStartAttachment(segment: Instance): Attachment?
	local child = segment:FindFirstChild("StartAttachment", true)
	if child == nil or not child:IsA("Attachment") then
		warn(
			string.format(
				"[RushLegend] TrackSegment '%s' is missing StartAttachment. Add an Attachment named StartAttachment (usually on Floor).",
				segment:GetFullName()
			)
		)
		return nil
	end

	return child
end

--[[
	Finds EndAttachment under a segment. Warns and returns nil when missing.
]]
function SegmentSpawner.GetEndAttachment(segment: Instance): Attachment?
	local child = segment:FindFirstChild("EndAttachment", true)
	if child == nil or not child:IsA("Attachment") then
		warn(
			string.format(
				"[RushLegend] TrackSegment '%s' is missing EndAttachment. Add an Attachment named EndAttachment (usually on Floor).",
				segment:GetFullName()
			)
		)
		return nil
	end

	return child
end

--[[
	Aligns newSegment.StartAttachment to previousSegment.EndAttachment.
	When previousSegment is nil (first piece), leaves newSegment at its template pose.
	Returns false if attachments are missing (does not crash).
]]
function SegmentSpawner.PositionSegment(previousSegment: Instance?, newSegment: Instance): boolean
	if previousSegment == nil then
		return true
	end

	local endAttachment = SegmentSpawner.GetEndAttachment(previousSegment)
	local startAttachment = SegmentSpawner.GetStartAttachment(newSegment)
	if endAttachment == nil or startAttachment == nil then
		return false
	end

	if not newSegment:IsA("Model") then
		warn(
			string.format(
				"[RushLegend] Cannot position '%s' via attachments — TrackSegment should be a Model.",
				newSegment:GetFullName()
			)
		)
		return false
	end

	local pivot = newSegment:GetPivot()
	local delta = endAttachment.WorldCFrame * startAttachment.WorldCFrame:Inverse()
	newSegment:PivotTo(delta * pivot)
	return true
end

--[[
	Clones `template`, parents under ActiveSegments, connects to previousSegment,
	and returns the clone. Does not register with SegmentManager.
]]
function SegmentSpawner.Spawn(template: Instance, index: number, previousSegment: Instance?): Instance
	local activeFolder = SegmentSpawner._activeFolder
	if activeFolder == nil then
		error("[RushLegend] SegmentSpawner.Init must run before Spawn")
	end

	local segment = template:Clone()
	segment.Name = string.format("TrackSegment_%d", index)
	segment.Parent = activeFolder

	SegmentSpawner.PositionSegment(previousSegment, segment)
	return segment
end

return SegmentSpawner
