-- PlayerDataService.luau
local DATASTORENAME = "PLAYERS"
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ProfileStoreModule = require(game.ServerScriptService.Server.Modules.ProfileStore)
local Remotes = require(game.ReplicatedStorage.Shared.Remotes)
local Reflex = require(game.ReplicatedStorage.Packages.Reflex)
local Sift = require(game.ReplicatedStorage.Packages.Sift)

local GlobalState = require(ReplicatedStorage.Shared.producers.GlobalState)
local Types = require(ReplicatedStorage.Shared.Types)
local Signal = require(game.ReplicatedStorage.Packages.Signal)
local ShopCycle = require(game.ReplicatedStorage.Shared.ShopCycle)
local PlotConfig = require(game.ReplicatedStorage.Shared.Configs.PlotConfig)
local PlaytestConfig = require(ReplicatedStorage.Shared.Configs.PlaytestConfig)
local LeaderboardConfig = require(ReplicatedStorage.Shared.Configs.LeaderboardConfig)
local LeaderboardService = require(script.Parent.LeaderboardService)

type PlayerData = Types.PlayerData
type Profile = ProfileStoreModule.Profile<PlayerData> -- Typed Profile object
-- Helper to quickly generate our 32 shelves without cluttering the file!

local firstPlot = PlotConfig.FirstPlot
local PROFILE_TEMPLATE: PlayerData = {
	Stats = {
		SfxVolume = 0.8,
		SfxOn = true,
		MusicVolume = 0.8,
		MusicOn = true,
		Cash = 300,
		Level = 1,
		EXP = 0,
		CafeOpen = true,
		TutorialCompleted = false,
		CafeCapacity = 3,
		CustomersServed = 0,
		LifetimeCash = 0,
		CashPurchased = 0,
		CashPurchases = {},
		PerfectCupsServed = 0,
		PlayerCustomersServed = 0,
		DailyPerfectCups = 0,
		DailyPlayerCustomers = 0,
		DailyKey = "",
		GroupRewardClaimed = false,
		FeedbackPromptedAt = 0,
		OwnedGamePasses = {},
		PurchasedProducts = {},
		Upgrades = {},
		-- Luck = 1,
		-- SecondsPlayed = 0,
		-- RollCooldown = 3,
		-- Life = 1,
		-- SkipTickets = 0,
	},
	Cups = {},
	Ingredients = {},
	DiscoveredDrinks = { _Count = 0 },
	Customers = {},
	Workers = {},
	PurchaseHistory = {},
	Inventory = {
		-- ["Wall_Brick"] = 10,
		-- ["Counter"] = 5,
		-- ["Cashier"] = 1,
		-- ["espresso_station"] = 1,
		-- ["water_station"] = 1,
		-- cup_station = 1,
	},
	-- Leave the template empty so Reconcile() doesn't force items back!
	Plot = {
		grid = {},
		nextId = 1,
		placedItems = {},
		spatialItems = {},
		plotSize = 32,
	},

	-- Add this flag so can inject first time player
	IsNewProfile = true,
}

-- Recursively clones a table so we don't accidentally pass memory references
-- from the template into the player's actual data.
local function DeepCopy(target: any): any
	if type(target) ~= "table" then
		return target
	end

	local copy = {}
	for k, v in pairs(target) do
		copy[k] = DeepCopy(v)
	end

	return copy
end

-- Recursively scans the target against the template.
-- If the target is missing a nested key, it patches it in.
-- local function DeepReconcile(target: any, template: any): any
-- 	for k, v in pairs(template) do
-- 		if type(k) == "string" then
-- 			-- 1. The key is completely missing in the player's save
-- 			if target[k] == nil then
-- 				target[k] = DeepCopy(v)

-- 			-- 2. The key exists in both, and both are tables (Time to go deeper!)
-- 			elseif type(target[k]) == "table" and type(v) == "table" then
-- 				DeepReconcile(target[k], v)
-- 			end
-- 		end
-- 	end

-- 	return target
-- end

-- 3. Create the ProfileStore object using New()
local PlayerProfileStore = ProfileStoreModule.New(
	DATASTORENAME, -- Your DataStore name
	PROFILE_TEMPLATE
)
if PlaytestConfig.UseMockProfileStore then
	PlayerProfileStore = PlayerProfileStore.Mock
end

-- 4. Cache for active player profiles on this server
local Profiles: { [Player]: Profile } = {}

-- Service module to return
local PlayerDataService = {}
PlayerDataService.GlobalState = {}
PlayerDataService.PROFILE_TEMPLATE = PROFILE_TEMPLATE
function PlayerDataService:GetProfile(player: Player)
	return Profiles[player]
end

-- create bindable events
local ProfileCreated = Signal.new()
PlayerDataService.ProfileCreated = ProfileCreated

local ProfileSessionEnded = Signal.new()
PlayerDataService.ProfileSessionEnded = ProfileSessionEnded

-- Function to handle when a player joins the game
local function OnPlayerAdded(player: Player)
	local profileKey = tostring(player.UserId)

	local profile: Profile? = PlayerProfileStore:StartSessionAsync(profileKey)
	if profile then
		profile:AddUserId(player.UserId)

		-- 1. Fills in missing stats safely (won't touch empty placedItems anymore)
		profile:Reconcile()

		-- 2. Check if this is a brand new save file
		if profile.Data.IsNewProfile then
			profile.Data.IsNewProfile = false -- Mark as not new so this never runs again

			-- Inject the starter plot manually
			profile.Data.Plot = DeepCopy(PlotConfig.FirstPlot)
		end

		Profiles[player] = profile
		ProfileCreated:Fire(player)
	else
		warn(`Critical error: Failed to load profile for {player.Name} ({player.UserId}). Kicking.`)
	end
end
-- Function to handle when a player leaves the game
local function OnPlayerRemoving(player: Player)
	local profile = Profiles[player]
	if profile then
		-- End the session - this saves the data and unlocks the session
		profile.Data.LastOnline = workspace:GetServerTimeNow()
		profile:EndSession()
		print(`Ending session profile for {player.Name} ({player.UserId}) on leave.`)
	end
end

-- Function to handle server shutdown
local function OnShutdown()
	-- warn("Server shutting down. Ending sessions for all active player profiles...")
	local startTime = os.clock()

	-- Iterate through all active profiles and end sessions concurrently
	local threads = {}
	for player, profile in pairs(Profiles) do
		-- Check if the profile session is still active before trying to end it
		if profile:IsActive() then -- IsActive() is still valid
			table.insert(
				threads,
				task.spawn(function()
					profile:EndSession() -- Yields until saved and released
					print(`Profile session for {player.Name} ended during shutdown.`)
				end)
			)
		end
	end

	-- Wait for all end session threads to complete
	repeat
		local complete = true
		for _, thread in ipairs(threads) do
			complete = complete and coroutine.status(thread) == "dead"
		end
		if complete then
			break
		end
		task.wait()
	until complete

	local duration = os.clock() - startTime
	warn(`All profile sessions ended. Shutdown process took {string.format("%.2f", duration)} seconds.`)
end

function PlayerDataService.initialize()
	PlayerDataService.initialized = true
	Players.PlayerAdded:Connect(OnPlayerAdded)
	Players.PlayerRemoving:Connect(OnPlayerRemoving)
	-- Bind the shutdown function
	game:BindToClose(OnShutdown)
end
type DispatchedAction = {
	arguments: {},
	name: string,
}
local broadcaster = Reflex.createBroadcaster({
	-- hydrateRate = 1,
	producers = {
		GlobalState = GlobalState,
	},
	beforeHydrate = function(
		player: Player --[[,state]]
	) -- somehow state here is an empty table
		local state = GlobalState:getState()
		local playerId = tostring(player.UserId)

		local filteredState = {}
		for sliceName, slice in state do
			if slice[playerId] then
				filteredState[sliceName] = {
					[playerId] = slice[playerId],
				}
				-- else
				-- 	slice[playerId] = {}
			end
		end

		-- warn(`beforeHydrate ran for {player.Name} ({player.UserId}), filteredState:`, filteredState, `state`, state)
		return filteredState
		-- return state
	end,
	--[[
	TODO: TEST REHYDRATION IN RUNNING MODE IF THIS WORKS REHYDRATING ONLY OWN PLAYER. FAILED IF REHYDRATE WITH OTHER PLAYERS AS WELL. IF FAILED THEN NOT NEED FIX. CHECK src\client\init.client.luau FOR CLIENT SIDE
	]]
	dispatch = function(player, actions)
		local playerId = tostring(player.UserId)

		local relevantActions = {}
		for _, action: DispatchedAction in actions :: { DispatchedAction } do
			if action.arguments[1] == playerId or action.name == "__hydrate__" then
				table.insert(relevantActions, action)
			end
		end

		if #relevantActions > 0 then
			Remotes.dispatch:FireClient(player, relevantActions)
			-- warn(
			-- 	"dispatching",
			-- 	table.concat(Sift.Array.reduce(relevantActions, function(u, action: DispatchedAction, i)
			-- 		table.insert(u, action.name)
			-- 		return u
			-- 	end, {}))
			-- )
		end
	end,
})

GlobalState:applyMiddleware(broadcaster.middleware)

Remotes.start.OnServerEvent:Connect(function(player)
	broadcaster:start(player)
	local profile
	local timeout = 10 -- seconds
	local elapsed = 0
	repeat
		profile = Profiles[player]
		task.wait(0.1)
		elapsed += 0.1
		if elapsed >= timeout then
			player:Kick("Failed to load your data. Please try rejoining.")
			return
		end
		print("waiting for", profile)
	until profile

	local playerId = tostring(player.UserId)
	local state = GlobalState:getState()
	if state.Stats[playerId] then
		warn(`player({playerId}) already started`)
		return
	end
	player:RequestStreamAroundAsync(Vector3.new())

	-- If the saved profile is from a previous day (e.g. the session ended without
	-- PlayerRemoving), flush those daily values to their correct store before
	-- startPlayerSession zeroes the counters.
	local savedDailyKey = profile.Data.Stats and profile.Data.Stats.DailyKey
	if savedDailyKey and savedDailyKey ~= "" and savedDailyKey ~= LeaderboardConfig.GetDayKey() then
		LeaderboardService.SyncStatsForDay(playerId, profile.Data.Stats, savedDailyKey, true)
	end

	GlobalState.startPlayerSession(playerId, profile.Data)

	local unsubscribe = GlobalState:subscribe(function(state, prevData)
		local newData = {}
		for key, slice in state do
			local playersSliceRecord = slice[playerId]
			if not playersSliceRecord then
				continue
			end
			newData[key] = playersSliceRecord
		end
		profile.Data = Sift.Dictionary.merge(profile.Data, newData)
	end)

	profile.OnSessionEnd:Connect(function()
		unsubscribe()
		warn(Profiles[player])
		Profiles[player] = nil
		GlobalState.endPlayerSession(playerId)

		player:Kick("Your data session has ended. Please rejoin.")
		ProfileSessionEnded:Fire()
	end)
end)

return PlayerDataService
