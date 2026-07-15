--!strict
--[[
	SegmentSpawner

	Clones track segments and chains them StartAttachment → EndAttachment.
	Straight-track placement uses world translation only (stable, no gaps).
]]

local SegmentSpawner = {
	_activeFolder = nil :: Instance?,
}

--[[
	Ensures Floor has Start (+local Z) and End (-local Z) attachments.
	Always rewrites Positions so Studio leftovers cannot swap them.
]]
function SegmentSpawner.EnsureAttachments(segment: Instance): boolean
	local floor = segment:FindFirstChild("Floor", true)
	if floor == nil or not floor:IsA("BasePart") then
		warn(string.format("[RushLegend] '%s' has no Floor BasePart.", segment:GetFullName()))
		return false
	end

	local halfLength = floor.Size.Z * 0.5

	local startAtt = floor:FindFirstChild("StartAttachment")
	if startAtt == nil then
		startAtt = Instance.new("Attachment")
		startAtt.Name = "StartAttachment"
		startAtt.Parent = floor
	elseif not startAtt:IsA("Attachment") then
		warn(string.format("[RushLegend] '%s'.StartAttachment is not an Attachment.", segment:GetFullName()))
		return false
	end

	local endAtt = floor:FindFirstChild("EndAttachment")
	if endAtt == nil then
		endAtt = Instance.new("Attachment")
		endAtt.Name = "EndAttachment"
		endAtt.Parent = floor
	elseif not endAtt:IsA("Attachment") then
		warn(string.format("[RushLegend] '%s'.EndAttachment is not an Attachment.", segment:GetFullName()))
		return false
	end

	-- Force correct local ends for -Z forward tracks.
	local startA = startAtt :: Attachment
	local endA = endAtt :: Attachment
	startA.Position = Vector3.new(0, 0, halfLength)
	endA.Position = Vector3.new(0, 0, -halfLength)
	startA.Axis = Vector3.new(1, 0, 0)
	endA.Axis = Vector3.new(1, 0, 0)

	return true
end

function SegmentSpawner.Init(activeFolder: Instance)
	SegmentSpawner._activeFolder = activeFolder
end

function SegmentSpawner.GetStartAttachment(segment: Instance): Attachment?
	local child = segment:FindFirstChild("StartAttachment", true)
	if child == nil or not child:IsA("Attachment") then
		warn(string.format("[RushLegend] '%s' missing StartAttachment.", segment:GetFullName()))
		return nil
	end
	return child
end

function SegmentSpawner.GetEndAttachment(segment: Instance): Attachment?
	local child = segment:FindFirstChild("EndAttachment", true)
	if child == nil or not child:IsA("Attachment") then
		warn(string.format("[RushLegend] '%s' missing EndAttachment.", segment:GetFullName()))
		return nil
	end
	return child
end

--[[
	Moves newSegment so its StartAttachment world position matches
	previousSegment EndAttachment. Translation-only (keeps rotation).
]]
function SegmentSpawner.PositionSegment(previousSegment: Instance?, newSegment: Instance): boolean
	if previousSegment == nil then
		return true
	end

	if not SegmentSpawner.EnsureAttachments(previousSegment) then
		return false
	end
	if not SegmentSpawner.EnsureAttachments(newSegment) then
		return false
	end

	local endAttachment = SegmentSpawner.GetEndAttachment(previousSegment)
	local startAttachment = SegmentSpawner.GetStartAttachment(newSegment)
	if endAttachment == nil or startAttachment == nil then
		return false
	end

	if not newSegment:IsA("Model") then
		warn("[RushLegend] TrackSegment must be a Model.")
		return false
	end

	local offset = endAttachment.WorldPosition - startAttachment.WorldPosition
	newSegment:PivotTo(newSegment:GetPivot() + offset)
	return true
end

--[[
	Clones, parents, positions. Returns nil on failure.
]]
function SegmentSpawner.Spawn(template: Instance, index: number, previousSegment: Instance?): Instance?
	local activeFolder = SegmentSpawner._activeFolder
	if activeFolder == nil then
		warn("[RushLegend] SegmentSpawner.Init must run before Spawn")
		return nil
	end

	if not SegmentSpawner.EnsureAttachments(template) then
		return nil
	end

	local segment = template:Clone()
	segment.Name = string.format("TrackSegment_%d", index)
	-- Clones must be playable even if the template was edited in Studio.
	for _, desc in segment:GetDescendants() do
		if desc:IsA("BasePart") then
			desc.Transparency = 0
			desc.CanCollide = true
			desc.Anchored = true
		end
	end
	segment.Parent = activeFolder

	if not SegmentSpawner.PositionSegment(previousSegment, segment) then
		warn(string.format("[RushLegend] Failed to position '%s'.", segment.Name))
		segment:Destroy()
		return nil
	end

	return segment
end

return SegmentSpawner
