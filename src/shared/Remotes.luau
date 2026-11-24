--!strict
-- ReplicatedStorage/Shared/Remotes.luau
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

local isRunning = RunService:IsRunning()
local isServer = RunService:IsServer()

-- /// pure-Lua Mock for UI Labs ///
local function CreateMockRemote(name: string)
	local listeners = {}

	return {
		Name = name,

		-- Client calls this in UI Labs
		FireServer = function(self, ...)
			-- Server logic expects a Player object as the first argument
			local dummyPlayer = Players.LocalPlayer or { Name = "MockUser", UserId = "MockUser" }
			for _, callback in ipairs(listeners) do
				task.spawn(callback, dummyPlayer, ...)
			end
		end,

		-- Server Logic connects to this
		OnServerEvent = {
			Connect = function(self, callback)
				table.insert(listeners, callback)
				return {
					Disconnect = function()
						local idx = table.find(listeners, callback)
						if idx then
							table.remove(listeners, idx)
						end
					end,
				}
			end,
		},

		-- Secret method to prevent duplicate connections on UI Labs hot-reloads
		_clearListeners = function()
			table.clear(listeners)
		end,
	}
end

local function CreateMockRemoteFunction(name: string)
	return {
		Name = name,

		-- Assigned by the server logic (e.g., Remote.OnServerInvoke = function(player, ...) return end)
		OnServerInvoke = nil :: any,

		-- Client calls this in UI Labs
		InvokeServer = function(self, ...)
			-- Server logic expects a Player object as the first argument
			local dummyPlayer = Players.LocalPlayer or { Name = "MockUser", UserId = "MockUser" }

			if type(self.OnServerInvoke) == "function" then
				-- RemoteFunctions yield and return a value, so we call it directly (no task.spawn)
				return self.OnServerInvoke(dummyPlayer, ...)
			else
				warn(`[MockRemoteFunction] {name} was invoked but has no OnServerInvoke callback.`)
				return nil
			end
		end,

		-- Secret method to prevent duplicate connections on UI Labs hot-reloads
		_clearListeners = function(self)
			self.OnServerInvoke = nil
		end,
	}
end

-- /// Standard Roblox Network ///
local function CreateRemote(name: string)
	-- If we are in Studio Edit Mode (UI Labs), use the local mock
	if not isRunning then
		return CreateMockRemote(name)
	end

	-- Otherwise, standard game behavior
	local eventsFolder = ReplicatedStorage.Shared:FindFirstChild("Events")
	if not eventsFolder then
		eventsFolder = Instance.new("Folder")
		eventsFolder.Name = "Events"
		eventsFolder.Parent = ReplicatedStorage.Shared
	end

	if isServer then
		local remote = eventsFolder:FindFirstChild(name) or Instance.new("RemoteEvent")
		remote.Name = name
		remote.Parent = eventsFolder
		return remote
	else
		return eventsFolder:WaitForChild(name)
	end
end

local function CreateRemoteFunction(name: string)
	-- If we are in Studio Edit Mode (UI Labs), use the local mock
	if not isRunning then
		return CreateMockRemoteFunction(name)
	end

	-- Otherwise, standard game behavior
	local eventsFolder = ReplicatedStorage.Shared:FindFirstChild("Events")
	if not eventsFolder then
		eventsFolder = Instance.new("Folder")
		eventsFolder.Name = "Events"
		eventsFolder.Parent = ReplicatedStorage.Shared
	end

	if isServer then
		-- Fixed: Now correctly creates a RemoteFunction instead of a RemoteEvent
		local remote = eventsFolder:FindFirstChild(name) or Instance.new("RemoteFunction")
		remote.Name = name
		remote.Parent = eventsFolder
		return remote
	else
		return eventsFolder:WaitForChild(name)
	end
end

return {
	dispatch = CreateRemote("dispatch"),
	start = CreateRemote("start"),
	SunriseBell = CreateRemote("SunriseBell"),

	MixDrink = CreateRemote("MixDrink"),
	PickUpDrink = CreateRemote("PickUpDrink"),
	PlaceDrink = CreateRemote("PlaceDrink"),
	TendCustomer = CreateRemote("TendCustomer"),
	BuyIngredient = CreateRemote("BuyIngredient"),
	LevelUp = CreateRemote("LevelUp"),
	ToggleCafeOpen = CreateRemote("ToggleCafeOpen"),
	-- Add500 = CreateRemote("Add500"),
	CompleteTutorial = CreateRemote("CompleteTutorial"),
	SkipMix = CreateRemote("SkipMix"),
	ClaimDaily = CreateRemote("ClaimDaily"),
	Restock = CreateRemote("Restock"),
	RollIngredient = CreateRemote("RollIngredient"),
	BuyIngredientFromSpawner = CreateRemote("BuyIngredientFromSpawner"),
	UpgradeLuck = CreateRemote("UpgradeLuck"),
	UpgradeCafeCapacity = CreateRemote("UpgradeCafeCapacity"),
	-- ShortenRollCooldown = CreateRemote("ShortenRollCooldown"),
	ClaimShelfCollector = CreateRemote("ClaimShelfCollector"),
	ToggleSfx = CreateRemote("ToggleSfx"),
	ToggleMusic = CreateRemote("ToggleMusic"),
	ToggleParticle = CreateRemote("ToggleParticle"),
	SetSfxVolume = CreateRemote("SetSfxVolume"),
	SetMusicVolume = CreateRemote("SetMusicVolume"),
	HireCashier = CreateRemote("HireCashier"),
	FireCashier = CreateRemote("FireCashier"),
	Place = CreateRemote("Place"),
	ServeCustomer = CreateRemote("ServeCustomer"),
	GetCup = CreateRemote("GetCup"),
	UseStation = CreateRemoteFunction("UseStation"),
	PlaceItem = CreateRemote("PlaceItem"),
	DestroyItem = CreateRemote("DestroyItem"),
	BuyItem = CreateRemote("BuyItem"),
	ExpandPlot = CreateRemote("ExpandPlot"),
	Play = CreateRemote("Play"),
	SubmitReport = CreateRemoteFunction("SubmitReport"),
	HireWorker = CreateRemote("HireWorker"),
	BuyUpgrade = CreateRemote("BuyUpgrade"),
	UpgradeWorker = CreateRemote("UpgradeWorker"),
	PaintItem = CreateRemote("PaintItem"),
	FetchReports = CreateRemoteFunction("FetchReports"),
	FetchLeaderboard = CreateRemoteFunction("FetchLeaderboard"),
	ClaimGroupReward = CreateRemoteFunction("ClaimGroupReward"),
	MarkFeedbackPrompted = CreateRemote("MarkFeedbackPrompted"),
	LogShopFunnel = CreateRemote("LogShopFunnel"),

	-- Example usage for RemoteFunction:
	-- GetServerData = CreateRemoteFunction("GetServerData"),
}
