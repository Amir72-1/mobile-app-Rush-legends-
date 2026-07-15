--!strict
--[[
	SegmentRecycler

	Spawn new end segment → register → remove/destroy oldest.
	Keeps ActiveSegmentsList at a fixed window size.
]]

local SegmentManager = require(script.Parent.SegmentManager)
local SegmentSpawner = require(script.Parent.SegmentSpawner)
local SegmentSelector = require(script.Parent.SegmentSelector)

local SegmentRecycler = {
	_nextIndex = 0,
}

function SegmentRecycler.Init()
	SegmentRecycler._nextIndex = 0
end

function SegmentRecycler.SeedIndex(nextIndex: number)
	SegmentRecycler._nextIndex = nextIndex
end

--[[
	Extends the track by one segment and removes the oldest.
	Returns true on success.
]]
function SegmentRecycler.Recycle(): boolean
	print("[World] Recycle() entered")

	local oldest = SegmentManager.GetOldestSegment()
	local last = SegmentManager.GetLastSegment()

	if oldest == nil or last == nil then
		warn("[RushLegend] Recycle failed: no active segments.")
		return false
	end

	if oldest == last then
		warn("[RushLegend] Recycle failed: need at least 2 segments.")
		return false
	end

	local template = SegmentSelector.SelectTemplate()
	local index = SegmentRecycler._nextIndex

	print("[World] Spawning new")
	local newSegment = SegmentSpawner.Spawn(template, index, last)
	if newSegment == nil then
		warn("[RushLegend] Recycle failed: Spawn returned nil.")
		return false
	end

	SegmentRecycler._nextIndex = index + 1

	print("[World] Registering")
	SegmentManager.RegisterSegment(newSegment)

	print("[World] Removing oldest")
	SegmentManager.RemoveSegment(oldest)
	oldest:Destroy()

	print("[World] Finished recycle")
	print(string.format(
		"[RushLegend] Recycled → ActiveSegments=%d (spawned %s)",
		SegmentManager.GetCount(),
		newSegment.Name
	))

	return true
end

return SegmentRecycler
