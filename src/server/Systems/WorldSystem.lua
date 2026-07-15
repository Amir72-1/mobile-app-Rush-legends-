--!strict
--[[
	WorldSystem

	Coordinates Rush Legend world generation:
	folder prep, SegmentSelector / Spawner / Manager / Recycler.

	Attachment chaining and spawn behavior live in the World/* modules;
	this file only wires them together.

	Does not implement recycling, obstacles, or coins.
]]

local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local SegmentManager = require(script.Parent.World.SegmentManager)
local SegmentSpawner = require(script.Parent.World.SegmentSpawner)
local SegmentRecycler = require(script.Parent.World.SegmentRecycler)
local SegmentSelector = require(script.Parent.World.SegmentSelector)
local SegmentDetector = require(script.Parent.World.SegmentDetector)

local WorldSystem = {
	-- How many segments to place when the world starts.
	InitialSegments = 5,

	-- Same table owned by SegmentManager (kept for callers that read it here).
	ActiveSegmentsList = SegmentManager.ActiveSegmentsList,

	_initialized = false,
	_started = false,
}

--[[
	Returns an existing Folder under `parent`, or creates it when missing.
	Prints once per newly created folder. Never duplicates.
]]
local function ensureFolder(parent: Instance, name: string): Folder
	local existing = parent:FindFirstChild(name)
	if existing ~= nil then
		if existing:IsA("Folder") then
			return existing
		end
		error(string.format("[RushLegend] %s.%s exists but is not a Folder", parent:GetFullName(), name))
	end

	local folder = Instance.new("Folder")
	folder.Name = name
	folder.Parent = parent
	print(string.format("[RushLegend] Created folder: %s.%s", parent:GetFullName(), name))
	return folder
end

--[[
	Ensures Track (+ Templates / ActiveSegments) and world content folders exist.
]]
local function prepareWorkspaceFolders(): (Folder, Folder)
	local track = ensureFolder(Workspace, "Track")
	local templates = ensureFolder(track, "Templates")
	local activeFolder = ensureFolder(track, "ActiveSegments")

	ensureFolder(Workspace, "Obstacles")
	ensureFolder(Workspace, "Coins")
	ensureFolder(Workspace, "Decorations")

	return templates, activeFolder
end

--[[
	Prepares folders and initializes world modules. Does not spawn yet.
]]
function WorldSystem.Init()
	if WorldSystem._initialized then
		return
	end

	local templates, activeFolder = prepareWorkspaceFolders()
	local defaultTemplate = templates:WaitForChild("TrackSegment")

	SegmentSelector.Init(defaultTemplate)
	SegmentSpawner.Init(activeFolder)
	SegmentManager.Clear()
	SegmentRecycler.Init()
	SegmentDetector.Init()

	WorldSystem._initialized = true
	print("[RushLegend] WorldSystem initialized.")
end

--[[
	Spawns one segment chained to the current last active segment.
]]
function WorldSystem.SpawnSegment(index: number): Instance
	local template = SegmentSelector.SelectTemplate()
	local previous = SegmentManager.GetLastSegment()
	local segment = SegmentSpawner.Spawn(template, index, previous)
	SegmentManager.RegisterSegment(segment)
	return segment
end

--[[
	Spawns InitialSegments clones chained start-to-end by attachments.
]]
function WorldSystem.SpawnInitialSegments()
	SegmentManager.Clear()

	for index = 0, WorldSystem.InitialSegments - 1 do
		WorldSystem.SpawnSegment(index)
	end
end

--[[
	Spawns the initial connected track. Call after Init.
]]
function WorldSystem.Start()
	if not WorldSystem._initialized then
		error("[RushLegend] WorldSystem.Init must run before Start")
	end

	if WorldSystem._started then
		return
	end

	WorldSystem.SpawnInitialSegments()
	WorldSystem._started = true

	-- Detection only — no spawn / recycle side effects.
	RunService.Heartbeat:Connect(SegmentDetector.Update)

	print("[RushLegend] WorldSystem started.")
end

return WorldSystem
