local HttpService = game:GetService("HttpService")
local TeleportService = game:GetService("TeleportService")
local Players = game:GetService("Players")

local player = Players.LocalPlayer
local placeId = game.PlaceId
local currentJobId = game.JobId

-- cooldown in seconds (example: 10 minutes)
local SERVER_COOLDOWN = 10 * 60

-- table to track visited servers
-- [serverId] = lastVisitUnixTime
local visitedServers = visitedServers or {}

-- mark current server as visited
visitedServers[currentJobId] = os.time()

local function isOnCooldown(serverId)
	local lastVisit = visitedServers[serverId]
	if not lastVisit then
		return false
	end
	return (os.time() - lastVisit) < SERVER_COOLDOWN
end

local function getServers(cursor)
	local url = "https://games.roblox.com/v1/games/" .. placeId .. "/servers/Public?limit=100"
	if cursor then
		url = url .. "&cursor=" .. cursor
	end

	return HttpService:JSONDecode(game:HttpGet(url))
end

local function hopServer()
	local cursor = nil

	while true do
		local data = getServers(cursor)

		for _, server in ipairs(data.data) do
			if server.id ~= currentJobId
				and server.playing < server.maxPlayers
				and not isOnCooldown(server.id)
			then
				visitedServers[server.id] = os.time()
				TeleportService:TeleportToPlaceInstance(placeId, server.id, player)
				return
			end
		end

		if not data.nextPageCursor then
			break
		end

		cursor = data.nextPageCursor
	end

	warn("No available servers found outside cooldown")
end

local UserInputService = game:GetService("UserInputService")
local SERVER_HOP_KEY = Enum.KeyCode.H

UserInputService.InputBegan:Connect(function(input, gp)
	if gp then return end
	if input.KeyCode == SERVER_HOP_KEY then
		print("[SERVER HOP] Attempting to hop servers...")
		hopServer()
	end
end)
