--!strict
--[[
	SegmentDetector

	Returns true when playerPosition has passed the oldest segment's EndAttachment
	along the track forward direction (-Z / Start→End).
]]

local SegmentManager = require(script.Parent.SegmentManager)
local SegmentSpawner = require(script.Parent.SegmentSpawner)

local SegmentDetector = {
	_warned = false,
}

function SegmentDetector.Init()
	SegmentDetector._warned = false
end

--[[
	Passed when the player is beyond End along Start→End.
	Also accepts pure -Z progress (player.Z < end.Z) as a fallback for this game.
	Must return a boolean — WorldSystem gates Recycle() on this value.
]]
function SegmentDetector.Update(playerPosition: Vector3): boolean
	local oldest = SegmentManager.GetOldestSegment()
	if oldest == nil then
		return false
	end

	if not SegmentSpawner.EnsureAttachments(oldest) then
		return false
	end

	local startAttachment = oldest:FindFirstChild("StartAttachment", true)
	local endAttachment = oldest:FindFirstChild("EndAttachment", true)
	if startAttachment == nil or endAttachment == nil
		or not startAttachment:IsA("Attachment")
		or not endAttachment:IsA("Attachment")
	then
		if not SegmentDetector._warned then
			SegmentDetector._warned = true
			warn("[RushLegend] Detector: oldest segment has no Start/End attachments.")
		end
		return false
	end

	local endPos = endAttachment.WorldPosition
	local startPos = startAttachment.WorldPosition
	local travel = endPos - startPos

	local passed = false
	if travel.Magnitude > 1e-3 then
		-- Beyond the end plane along the segment's own axis.
		if (playerPosition - endPos):Dot(travel.Unit) > 0 then
			passed = true
		end
	end

	-- Rush Legend forward is world -Z: past the end when Z is more negative.
	if not passed and playerPosition.Z < endPos.Z then
		passed = true
	end

	if passed then
		print("[RushLegend] Player passed segment.")
		return true
	end

	return false
end

return SegmentDetector
