--!strict
--[[
	SegmentDetector

	Watches player progress along the active track and notices when the
	first segment has been safely passed (beyond its EndAttachment).

	Does not recycle, spawn, or destroy segments — detection / logging only.
]]

local Players = game:GetService("Players")

local SegmentManager = require(script.Parent.SegmentManager)
local SegmentSpawner = require(script.Parent.SegmentSpawner)

local SegmentDetector = {
	-- Segment we already reported as passed (avoid spam).
	_reportedSegment = nil :: Instance?,
}

--[[
	Returns the HumanoidRootPart of the first available player character.
]]
local function getPlayerRootPart(): BasePart?
	for _, player in Players:GetPlayers() do
		local character = player.Character
		if character == nil then
			continue
		end

		local root = character:FindFirstChild("HumanoidRootPart")
		if root ~= nil and root:IsA("BasePart") then
			return root
		end
	end

	return nil
end

--[[
	True when `position` is beyond the segment's EndAttachment along track forward.
]]
local function hasPassedSegmentEnd(segment: Instance, position: Vector3): boolean
	local endAttachment = SegmentSpawner.GetEndAttachment(segment)
	if endAttachment == nil then
		return false
	end

	-- LookVector matches travel direction for our straight template (-Z).
	local travelDirection = endAttachment.WorldCFrame.LookVector
	local toPlayer = position - endAttachment.WorldPosition
	return toPlayer:Dot(travelDirection) > 0
end

--[[
	One-time setup before Update runs.
]]
function SegmentDetector.Init()
	SegmentDetector._reportedSegment = nil
end

--[[
	Checks whether the player has passed the first active segment.
	Prints once per segment when that happens.
]]
function SegmentDetector.Update()
	local firstSegment = SegmentManager.ActiveSegmentsList[1]
	if firstSegment == nil then
		return
	end

	if SegmentDetector._reportedSegment == firstSegment then
		return
	end

	local rootPart = getPlayerRootPart()
	if rootPart == nil then
		return
	end

	if not hasPassedSegmentEnd(firstSegment, rootPart.Position) then
		return
	end

	SegmentDetector._reportedSegment = firstSegment
	print("[RushLegend] Player passed segment.")
end

return SegmentDetector
