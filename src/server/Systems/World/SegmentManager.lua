--!strict
--[[
	SegmentManager

	Owns the ordered list of active track segments in the world.
	WorldSystem / spawners register and remove instances here.
]]

local SegmentManager = {
	-- Spawned segments in chain order (oldest / start → newest / end).
	ActiveSegmentsList = {} :: { Instance },
}

--[[
	Resets the active list. Does not destroy instances.
]]
function SegmentManager.Clear()
	table.clear(SegmentManager.ActiveSegmentsList)
end

--[[
	Appends a spawned segment to the active list.
]]
function SegmentManager.RegisterSegment(segment: Instance)
	table.insert(SegmentManager.ActiveSegmentsList, segment)
end

--[[
	Removes a segment from the active list (instance is not destroyed).
	Returns true if it was found and removed.
]]
function SegmentManager.RemoveSegment(segment: Instance): boolean
	local list = SegmentManager.ActiveSegmentsList
	local index = table.find(list, segment)
	if index == nil then
		return false
	end

	table.remove(list, index)
	return true
end

--[[
	Returns the most recently registered segment, or nil when the list is empty.
]]
function SegmentManager.GetLastSegment(): Instance?
	local list = SegmentManager.ActiveSegmentsList
	local count = #list
	if count == 0 then
		return nil
	end

	return list[count]
end

--[[
	Returns the oldest active segment (front of the list), or nil when empty.
]]
function SegmentManager.GetOldestSegment(): Instance?
	return SegmentManager.ActiveSegmentsList[1]
end

--[[
	How many segments are currently tracked.
]]
function SegmentManager.GetCount(): number
	return #SegmentManager.ActiveSegmentsList
end

return SegmentManager
