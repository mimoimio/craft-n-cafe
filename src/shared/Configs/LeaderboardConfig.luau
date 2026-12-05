local LeaderboardConfig = {}

LeaderboardConfig.RefreshSeconds = 60
LeaderboardConfig.CacheSeconds = 60
LeaderboardConfig.PageSize = 100
LeaderboardConfig.DisplayCount = 10

LeaderboardConfig.Physical = {
	Attribute = "LeaderboardBoardId",
	RefreshSeconds = 60,
	ThumbnailFallback = "rbxassetid://124229005620731",
	TitleColor = Color3.fromRGB(90, 205, 255),
}

LeaderboardConfig.Boards = {
	PerfectCups = {
		DisplayName = "Perfect Cups",
		Daily = false,
		StoreBase = "TopPerfectCups",
		StatKey = "PerfectCupsServed",
		ValueSuffix = " perfect",
	},
	Customers = {
		DisplayName = "Customers Served",
		Daily = false,
		StoreBase = "TopCustomers",
		StatKey = "PlayerCustomersServed",
		ValueSuffix = " served",
	},
	PerfectCupsDaily = {
		DisplayName = "Perfect Cups (Daily)",
		Daily = true,
		StoreBase = "DailyPerfectCups",
		StatKey = "DailyPerfectCups",
		ValueSuffix = " perfect",
	},
	CustomersDaily = {
		DisplayName = "Customers Served (Daily)",
		Daily = true,
		StoreBase = "DailyCustomers",
		StatKey = "DailyPlayerCustomers",
		ValueSuffix = " served",
	},
	TimePlayed = {
		DisplayName = "Time Played",
		Daily = false,
		StoreBase = "TopTimePlayed",
		KeyPrefix = "TimePlayed",
		ValueSuffix = " min",
	},
}

LeaderboardConfig.Order = { "PerfectCups", "Customers", "TimePlayed" }

function LeaderboardConfig.GetDayKey(): string
	return os.date("!%Y-%m-%d")
end

function LeaderboardConfig.GetBoard(boardId: string)
	return LeaderboardConfig.Boards[boardId]
end

return LeaderboardConfig

--[[
game.DataStoreService:GetDataStore("PLAYERS"):RemoveAsync("5470482596")
game.DataStoreService:GetDataStore("PLAYERS"):RemoveAsync("6131988185")
game.DataStoreService:GetDataStore("PLAYERS"):RemoveAsync("-1")
game.DataStoreService:GetDataStore("PLAYERS"):RemoveAsync("-2")


--TopTimePlayed
--TimePlayed
game.DataStoreService:GetOrderedDataStore("TopTimePlayed"):RemoveAsync("TimePlayed5470482596")
game.DataStoreService:GetOrderedDataStore("TopTimePlayed"):RemoveAsync("TimePlayed6131988185")
game.DataStoreService:GetOrderedDataStore("TopTimePlayed"):RemoveAsync("TimePlayed-1")
game.DataStoreService:GetOrderedDataStore("TopTimePlayed"):RemoveAsync("TimePlayed-2")

-- TopPerfectCups
-- PerfectCupsServed
game.DataStoreService:GetOrderedDataStore("TopPerfectCups"):RemoveAsync("PerfectCupsServed5470482596")
game.DataStoreService:GetOrderedDataStore("TopPerfectCups"):RemoveAsync("PerfectCupsServed6131988185")
game.DataStoreService:GetOrderedDataStore("TopPerfectCups"):RemoveAsync("PerfectCupsServed-1")
game.DataStoreService:GetOrderedDataStore("TopPerfectCups"):RemoveAsync("PerfectCupsServed-2")

-- TopCustomers
-- PlayerCustomersServed
game.DataStoreService:GetOrderedDataStore("TopCustomers"):RemoveAsync("PlayerCustomersServed5470482596")
game.DataStoreService:GetOrderedDataStore("TopCustomers"):RemoveAsync("PlayerCustomersServed6131988185")
game.DataStoreService:GetOrderedDataStore("TopCustomers"):RemoveAsync("PlayerCustomersServed-1")
game.DataStoreService:GetOrderedDataStore("TopCustomers"):RemoveAsync("PlayerCustomersServed-2")

-- DailyPerfectCups
-- DailyPerfectCups
game.DataStoreService:GetOrderedDataStore("DailyPerfectCups"):RemoveAsync("DailyPerfectCups5470482596")
game.DataStoreService:GetOrderedDataStore("DailyPerfectCups"):RemoveAsync("DailyPerfectCups6131988185")
game.DataStoreService:GetOrderedDataStore("DailyPerfectCups"):RemoveAsync("DailyPerfectCups-1")
game.DataStoreService:GetOrderedDataStore("DailyPerfectCups"):RemoveAsync("DailyPerfectCups-2")

-- DailyCustomers
-- DailyPlayerCustomers
game.DataStoreService:GetOrderedDataStore("DailyCustomers"):RemoveAsync("DailyPlayerCustomers5470482596")
game.DataStoreService:GetOrderedDataStore("DailyCustomers"):RemoveAsync("DailyPlayerCustomers6131988185")
game.DataStoreService:GetOrderedDataStore("DailyCustomers"):RemoveAsync("DailyPlayerCustomers-1")
game.DataStoreService:GetOrderedDataStore("DailyCustomers"):RemoveAsync("DailyPlayerCustomers-2")







]]
