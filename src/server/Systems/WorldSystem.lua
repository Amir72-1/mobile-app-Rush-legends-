--!strict
--[[
	WorldSystem

	Server-authoritative track lifecycle:
	Heartbeat → HumanoidRootPart.Position → Detector → Recycler.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local SegmentManager = require(script.Parent.World.SegmentManager)
local SegmentSpawner = require(script.Parent.World.SegmentSpawner)
local SegmentRecycler = require(script.Parent.World.SegmentRecycler)
local SegmentSelector = require(script.Parent.World.SegmentSelector)
local SegmentDetector = require(script.Parent.World.SegmentDetector)

local WorldSystem = {
	InitialSegments = 5,
	ActiveSegmentsList = SegmentManager.ActiveSegmentsList,

	_initialized = false,
	_started = false,
	_heartbeatCount = 0,
}

print("[RushLegend] SYNC v4 — WorldSystem.lua module loaded from disk")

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
	Legacy client remotes are no longer used — remove leftovers from older syncs.
]]
local function cleanupLegacyRemotes()
	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	if remotes ~= nil then
		remotes:Destroy()
		print("[RushLegend] Removed leftover ReplicatedStorage.Remotes")
	end
end

--[[
	Reads HumanoidRootPart.Position from the first player's character.
]]
local function getFirstPlayerRootPosition(): Vector3?
	local players = Players:GetPlayers()
	if #players == 0 then
		return nil
	end

	local player = players[1]
	local character = player.Character
	if character == nil then
		warn("[RushLegend] WorldSystem: first player has no Character yet.")
		return nil
	end

	local root = character:FindFirstChild("HumanoidRootPart")
	if root == nil or not root:IsA("BasePart") then
		warn("[RushLegend] WorldSystem: HumanoidRootPart cannot be found.")
		return nil
	end

	return root.Position
end

local function onHeartbeat()
	WorldSystem._heartbeatCount += 1
	-- Print Heartbeat once per second so Output stays readable.
	if WorldSystem._heartbeatCount == 1 or WorldSystem._heartbeatCount % 60 == 0 then
		print("[World] Heartbeat", WorldSystem._heartbeatCount)
	end

	local position = getFirstPlayerRootPosition()
	if position == nil then
		return
	end

	local passed = SegmentDetector.Update(position)
	if WorldSystem._heartbeatCount == 1 or passed or WorldSystem._heartbeatCount % 60 == 0 then
		print("[World] Player Position:", position)
		print("[World] Detector:", passed)
	end

	if passed then
		print("[World] Recycling...")
		if SegmentRecycler.Recycle() then
			print("[World] Recycle complete")
		else
			warn("[RushLegend] WorldSystem: Recycle() failed.")
		end
	end
end

local function prepareWorkspaceFolders(): (Folder, Folder)
	local track = ensureFolder(Workspace, "Track")
	local templates = ensureFolder(track, "Templates")
	local activeFolder = ensureFolder(track, "ActiveSegments")
	ensureFolder(Workspace, "Obstacles")
	ensureFolder(Workspace, "Coins")
	ensureFolder(Workspace, "Decorations")
	return templates, activeFolder
end

function WorldSystem.Init()
	if WorldSystem._initialized then
		return
	end

	print("[RushLegend] WorldSystem.Init starting...")
	cleanupLegacyRemotes()

	local templates, activeFolder = prepareWorkspaceFolders()

	-- Bounded wait — infinite WaitForChild hid missing Rojo TrackSegment sync.
	local defaultTemplate = templates:FindFirstChild("TrackSegment")
	if defaultTemplate == nil then
		print("[RushLegend] Waiting for Workspace.Track.Templates.TrackSegment (Rojo)...")
		defaultTemplate = templates:WaitForChild("TrackSegment", 10)
	end
	if defaultTemplate == nil then
		error(
			"[RushLegend] MISSING Workspace.Track.Templates.TrackSegment.\n"
				.. "In Studio Explorer you should see Track > Templates > TrackSegment (Model).\n"
				.. "Fix: stop Play, Rojo plugin Disconnect → Connect to localhost:34872, confirm TrackSegment appears, then Play again."
		)
	end

	print("[RushLegend] Found template:", defaultTemplate:GetFullName())

	SegmentSpawner.EnsureAttachments(defaultTemplate)
	SegmentSelector.Init(defaultTemplate)
	SegmentSpawner.Init(activeFolder)
	SegmentManager.Clear()
	SegmentRecycler.Init()
	SegmentDetector.Init()

	WorldSystem._initialized = true
	print("[RushLegend] WorldSystem initialized.")
end

function WorldSystem.SpawnSegment(index: number): Instance?
	local template = SegmentSelector.SelectTemplate()
	local previous = SegmentManager.GetLastSegment()
	local segment = SegmentSpawner.Spawn(template, index, previous)
	if segment == nil then
		warn(string.format("[RushLegend] SpawnSegment(%d) failed.", index))
		return nil
	end
	SegmentManager.RegisterSegment(segment)
	return segment
end

function WorldSystem.SpawnInitialSegments()
	SegmentManager.Clear()

	local track = Workspace:FindFirstChild("Track")
	local activeFolder = if track then track:FindFirstChild("ActiveSegments") else nil
	if activeFolder ~= nil then
		for _, child in activeFolder:GetChildren() do
			child:Destroy()
		end
	end

	for index = 0, WorldSystem.InitialSegments - 1 do
		if WorldSystem.SpawnSegment(index) == nil then
			warn("[RushLegend] Initial spawn failed at index", index)
			break
		end
	end

	SegmentRecycler.SeedIndex(WorldSystem.InitialSegments)
	print(string.format("[RushLegend] Initial segments: %d", SegmentManager.GetCount()))
end

function WorldSystem.Start()
	if not WorldSystem._initialized then
		error("[RushLegend] WorldSystem.Init must run before Start")
	end
	if WorldSystem._started then
		return
	end

	WorldSystem.SpawnInitialSegments()
	WorldSystem._started = true
	RunService.Heartbeat:Connect(onHeartbeat)
	print("[RushLegend] SYNC v4 — WorldSystem started (server Heartbeat → Detector → Recycle)")
end

return WorldSystem
