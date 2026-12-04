-- Shared/producers/statsSlice.luau
--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Reflex = require(ReplicatedStorage.Packages.Reflex)
local Sift = require(ReplicatedStorage.Packages.Sift)
local Types = require(ReplicatedStorage.Shared.Types)

local Dictionary = Sift.Dictionary
local Merge = Dictionary.merge
local Set = Dictionary.set
local RemoveKey = Dictionary.removeKey

-- /// TYPES ///
type PlayerData = Types.PlayerData
export type StatsEntity = Types.StatsEntity

export type StatsState = {
	[string]: StatsEntity,
}

export type StatsActions = {}

-- /// INITIALIZATION ///
local initialState: StatsState = {}

-- /// REDUCERS ///
local actions = {
	startPlayerSession = function(state: StatsState, playerId: string, data: PlayerData)
		local stats = table.clone(data.Stats)
		stats.PlayerPhase = "mainMenu"
		stats.Upgrades = stats.Upgrades and table.clone(stats.Upgrades) or {}
		stats.OwnedGamePasses = stats.OwnedGamePasses and table.clone(stats.OwnedGamePasses) or {}
		stats.PurchasedProducts = stats.PurchasedProducts and table.clone(stats.PurchasedProducts) or {}
		stats.CashPurchases = stats.CashPurchases and table.clone(stats.CashPurchases) or {}
		stats.CashPurchased = stats.CashPurchased or 0
		stats.LifetimeCash = stats.LifetimeCash or 0
		stats.CustomersServed = stats.CustomersServed or 0
		stats.PerfectCupsServed = stats.PerfectCupsServed or 0
		stats.PlayerCustomersServed = stats.PlayerCustomersServed or 0
		stats.DailyPerfectCups = stats.DailyPerfectCups or 0
		stats.DailyPlayerCustomers = stats.DailyPlayerCustomers or 0
		stats.DailyKey = stats.DailyKey or ""
		local todayKey = os.date("!%Y-%m-%d")
		if stats.DailyKey ~= todayKey then
			stats.DailyKey = todayKey
			stats.DailyPerfectCups = 0
			stats.DailyPlayerCustomers = 0
		end
		stats.GroupRewardClaimed = stats.GroupRewardClaimed == true
		stats.FeedbackPromptedAt = stats.FeedbackPromptedAt or 0
		return Set(state, playerId, stats)
	end,
	endPlayerSession = function(state: StatsState, playerId: string, data: PlayerData)
		return RemoveKey(state, playerId)
	end,
	setDDCount = function(state: StatsState, playerId: string, count: number)
		local playerStats = state[playerId]
		return Set(
			state,
			playerId,
			Merge(playerStats, {
				DDCount = count,
			})
		)
	end,
	Add500 = function(state: StatsState, playerId: string)
		local playerStats = state[playerId]
		return Set(
			state,
			playerId,
			Merge(playerStats, {
				Cash = playerStats.Cash + 500000,
			})
		)
	end,
	toggleCafeOpen = function(state: StatsState, playerId: string)
		local playersStats = state[playerId]
		if not playersStats then
			return state
		end
		return Set(state, playerId, Set(playersStats, "CafeOpen", not playersStats.CafeOpen))
	end,
	toggleMusic = function(state: StatsState, playerId: string)
		local playersStats = state[playerId]
		if not playersStats then
			return state
		end
		return Set(state, playerId, Set(playersStats, "MusicOn", not playersStats.MusicOn))
	end,
	toggleSfx = function(state: StatsState, playerId: string)
		local playersStats = state[playerId]
		if not playersStats then
			return state
		end
		return Set(state, playerId, Set(playersStats, "SfxOn", not playersStats.SfxOn))
	end,
	toggleParticle = function(state: StatsState, playerId: string)
		local playersStats = state[playerId]
		if not playersStats then
			return state
		end
		return Set(state, playerId, Set(playersStats, "ParticleOn", not playersStats.ParticleOn))
	end,
	setMusicVolume = function(state: StatsState, playerId: string, volume: number)
		local playersStats = state[playerId]
		if not playersStats then
			return state
		end
		return Set(state, playerId, Set(playersStats, "MusicVolume", volume))
	end,
	setSfxVolume = function(state: StatsState, playerId: string, volume: number)
		local playersStats = state[playerId]
		if not playersStats then
			return state
		end
		return Set(state, playerId, Set(playersStats, "SfxVolume", volume))
	end,
	completeTutorial = function(state: StatsState, playerId: string)
		local playersStats = state[playerId]
		if not playersStats then
			return state
		end
		return Set(state, playerId, Set(playersStats, "TutorialCompleted", true))
	end,
	buyIngredient = function(
		state: StatsState,
		playerId: string,
		payload: { ingredientId: string, amount: number, cost: number }
	)
		local playersStats = state[playerId]
		if not playersStats then
			return state
		end

		return Set(state, playerId, Set(playersStats, "Cash", playersStats.Cash - payload.cost))
	end,
	playerReceivePayment = function(
		state: StatsState,
		playerId: string,
		payload: {
			customerUid: string,
			Cash: number,
		}
	)
		local playersStats = state[playerId]
		if not playersStats then
			return state
		end

		return Set(state, playerId, Set(playersStats, "Cash", playersStats.Cash + payload.Cash))
	end,
	grantCash = function(state: StatsState, playerId: string, payload: { Cash: number, Source: string? })
		local playersStats = state[playerId]
		if not playersStats then
			return state
		end

		return Set(state, playerId, Set(playersStats, "Cash", playersStats.Cash + payload.Cash))
	end,
	setGamePassOwnership = function(state: StatsState, playerId: string, payload: { passKey: string, owned: boolean })
		local playersStats = state[playerId]
		if not playersStats then
			return state
		end

		local ownedPasses = table.clone(playersStats.OwnedGamePasses or {})
		ownedPasses[payload.passKey] = payload.owned and true or nil

		return Set(state, playerId, Set(playersStats, "OwnedGamePasses", ownedPasses))
	end,
	markProductPurchased = function(state: StatsState, playerId: string, payload: { productKey: string })
		local playersStats = state[playerId]
		if not playersStats then
			return state
		end

		local purchasedProducts = table.clone(playersStats.PurchasedProducts or {})
		purchasedProducts[payload.productKey] = true

		return Set(state, playerId, Set(playersStats, "PurchasedProducts", purchasedProducts))
	end,
	markGroupRewardClaimed = function(state: StatsState, playerId: string)
		local playersStats = state[playerId]
		if not playersStats then
			return state
		end

		return Set(state, playerId, Set(playersStats, "GroupRewardClaimed", true))
	end,
	markFeedbackPrompted = function(state: StatsState, playerId: string, timestamp: number)
		local playersStats = state[playerId]
		if not playersStats then
			return state
		end

		return Set(state, playerId, Set(playersStats, "FeedbackPromptedAt", timestamp))
	end,
	recordCashPurchase = function(state: StatsState, playerId: string, payload: { productKey: string, cash: number })
		local playersStats = state[playerId]
		if not playersStats then
			return state
		end

		local cashPurchases = table.clone(playersStats.CashPurchases or {})
		cashPurchases[payload.productKey] = (cashPurchases[payload.productKey] or 0) + 1

		return Set(
			state,
			playerId,
			Merge(playersStats, {
				CashPurchased = (playersStats.CashPurchased or 0) + payload.cash,
				CashPurchases = cashPurchases,
			})
		)
	end,
	setPlayerPhase = function(state: StatsState, playerId: string, playerPhase: Types.PlayerPhase)
		local playersStats = state[playerId]
		if not playersStats then
			return state
		end

		return Set(state, playerId, Set(playersStats, "PlayerPhase", playerPhase))
	end,

	serveCustomer = function(state: StatsState, playerId: string, payload: Types.ServeCustomerPayload)
		local playersStats = state[playerId]
		if not playersStats then
			return state
		end

		local isPlayerServe = (payload.workerUid or "player") == "player"
		local dayKey = payload.dayKey or playersStats.DailyKey or ""
		local sameDay = dayKey == "" or dayKey == playersStats.DailyKey
		local dailyPerfectCups = if sameDay then playersStats.DailyPerfectCups or 0 else 0
		local dailyPlayerCustomers = if sameDay then playersStats.DailyPlayerCustomers or 0 else 0
		local earnedPerfectCup = isPlayerServe and payload.perfectCup == true

		return Set(
			state,
			playerId,
			Merge(playersStats, {
				Cash = playersStats.Cash + payload.cash,
				EXP = payload.EXP,
				Level = payload.level,
				CustomersServed = (playersStats.CustomersServed or 0) + 1,
				LifetimeCash = (playersStats.LifetimeCash or 0) + payload.cash,
				PerfectCupsServed = (playersStats.PerfectCupsServed or 0) + (earnedPerfectCup and 1 or 0),
				PlayerCustomersServed = (playersStats.PlayerCustomersServed or 0) + (isPlayerServe and 1 or 0),
				DailyPerfectCups = dailyPerfectCups + (earnedPerfectCup and 1 or 0),
				DailyPlayerCustomers = dailyPlayerCustomers + (isPlayerServe and 1 or 0),
				DailyKey = dayKey,
			})
		)
	end,
	buyItem = function(state: StatsState, playerId: string, payload: Types.BuyItemPayload)
		local playersStats = state[playerId]
		if not playersStats then
			return state
		end

		return Set(state, playerId, Set(playersStats, "Cash", math.max(0, playersStats.Cash - payload.totalCost)))
	end,
	expandPlot = function(state: StatsState, playerId: string, payload: Types.ExpandPlotPayload)
		local playersStats = state[playerId]
		if not playersStats then
			return state
		end

		return Set(state, playerId, Set(playersStats, "Cash", math.max(0, playersStats.Cash - payload.cost)))
	end,
	buyUpgrade = function(state: StatsState, playerId: string, payload: Types.BuyUpgradePayload)
		local playersStats = state[playerId]
		if not playersStats then
			return state
		end

		local currentUpgrades = playersStats.Upgrades or {}
		local currentLevel = currentUpgrades[payload.upgradeId] or 0
		local nextUpgrades = Set(currentUpgrades, payload.upgradeId, currentLevel + 1)

		return Set(
			state,
			playerId,
			Merge(playersStats, {
				Cash = math.max(0, playersStats.Cash - payload.cost),
				Upgrades = nextUpgrades,
			})
		)
	end,
	upgradeWorker = function(state: StatsState, playerId: string, payload: Types.UpgradeWorkerPayload)
		local playersStats = state[playerId]
		if not playersStats then
			return state
		end

		return Set(state, playerId, Set(playersStats, "Cash", math.max(0, playersStats.Cash - payload.cost)))
	end,
	_addExp = function(state: StatsState, playerId: string, exp, lvl)
		local playersStats = state[playerId]
		if not playersStats then
			return state
		end

		return Set(
			state,
			playerId,
			Merge(playersStats, {
				EXP = exp,
				Level = lvl,
			})
		)
	end,
}

return Reflex.createProducer(initialState, actions)
