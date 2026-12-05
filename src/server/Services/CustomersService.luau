-- ServerScriptService/Server/Services/CustomersService.luau
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local GlobalState = require(ReplicatedStorage.Shared.producers.GlobalState)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local Promise = require(ReplicatedStorage.Packages.Promise)
local Sift = require(ReplicatedStorage.Packages.Sift)
local CoffeeModule = require(ReplicatedStorage.Shared.CoffeeModule)
local DrinkValue = require(ReplicatedStorage.Shared.Utils.DrinkValue)
local LevelConfig = require(ReplicatedStorage.Shared.Configs.LevelConfig)
local PatienceUtil = require(ReplicatedStorage.Shared.Utils.PatienceUtil)
local Types = require(ReplicatedStorage.Shared.Types)
local PlaceablesModule = require(ReplicatedStorage.Shared.PlaceablesModule)
local LeaderboardService = require(script.Parent.LeaderboardService)

local CUSTOMER_COOLDOWN = 5

local SPAWN_INTERVAL = 1
local MAX_WAITING_TIME = PatienceUtil.MAX_WAITING_TIME
local rng = Random.new()
local lastSpawnTimes = {}
local cooldowns = {}
local lastCashierSpawnTimes = {}

local LOGENABLED = true
local Log = LOGENABLED and print or function() end

local CustomersService = {}

function CustomersService.SpawnCustomer(playerId: string)
	local state = GlobalState:getState()
	local playerStats = state.Stats[playerId]
	local playersCustomers = state.Customers[playerId] or {}
	local plotState = state.Plot and state.Plot[playerId]

	if not playerStats or not plotState or not playerStats.CafeOpen then
		Log("not playerStats or not plotState or not playerStats.CafeOpen")
		return
	end

	local counterUuids = {}
	for uuid, item in pairs(plotState.placedItems) do
		local config = PlaceablesModule.GetConfig(item.id)
		if config and config.Category == "Cashier" then
			table.insert(counterUuids, uuid)
		end
	end
	for uuid, item in pairs(plotState.spatialItems) do
		local config = PlaceablesModule.GetConfig(item.id)
		if config and config.Category == "Cashier" then
			table.insert(counterUuids, uuid)
		end
	end

	if #counterUuids == 0 then
		Log("#counterUuids == 0")
		return
	end

	local occupiedCounters = {}
	for _, customer in pairs(playersCustomers) do
		local action = customer.customerAction
		if
			customer.targetCounterUuid
			and (action == "walking" or action == "entering" or action == "queuing" or action == "waiting")
		then
			occupiedCounters[customer.targetCounterUuid] = true
		end
	end

	local availableCounters = {}
	for _, uuid in ipairs(counterUuids) do
		if not occupiedCounters[uuid] then
			table.insert(availableCounters, uuid)
		end
	end

	if #availableCounters == 0 then
		return
	end

	local chosenCounterUuid = availableCounters[math.random(1, #availableCounters)]
	local uid = HttpService:GenerateGUID(false)

	GlobalState.spawnCustomer(playerId, {
		customerId = "",
		customerUid = uid,
		targetCounterUuid = chosenCounterUuid,
		timestamp = workspace:GetServerTimeNow(),
	})
	Log("#spawnedCustomer")

	-- lastSpawnTimes[playerId] = workspace:
	return uid
end

function CustomersService.ServeCustomer(player: Player?, uid: string, workerUid: string)
	workerUid = workerUid or "player"
	local playerId = tostring(player.UserId)
	local state = GlobalState:getState()

	local playersCustomers = state.Customers[playerId]
	local playersStats = state.Stats[playerId]
	local playersWorkers = state.Workers[playerId]
	local playersCups = state.Cups[playerId]

	local cup = playersCups and playersCups[workerUid]
	local worker

	for i, _worker in playersWorkers or {} do
		if _worker.id == workerUid then
			worker = _worker
		end
	end

	if
		not (playersCustomers and cup and cup.drinkId)
		or (not worker and workerUid ~= "player")
		or (cup and cup.drinkId == "none")
	then
		return
	end

	local found
	for _, customer in ipairs(playersCustomers) do
		if customer.id == uid then
			found = customer
			break
		end
	end

	if not (found and found.order and found.customerAction == "waiting" and found.servedBy == workerUid) then
		if workerUid ~= "player" then
			local WorkersService = require(script.Parent.WorkersService)
			local trashUuid = WorkersService.GetStationUuid(state.Plot[playerId], "trash_station")
			GlobalState.wrongOrder(playerId, {
				customerUid = uid,
				timestamp = workspace:GetServerTimeNow(),
				workerUid = workerUid,
				nextTargetUuid = trashUuid,
			})
		end
		return
	end

	if cup.drinkId == found.order then
		local playerStats = state.Stats[playerId]
		local discoveredCount = playerStats and playerStats._Count or 0
		local drinkValue =
			DrinkValue.Calculate(cup, playersStats.Upgrades, playersStats.OwnedGamePasses, discoveredCount)
		local cashReward = drinkValue.Cash
		local exp = playersStats.EXP + drinkValue.EXP
		local level = LevelConfig.GetLevel(exp)

		local plotState = state.Plot and state.Plot[playerId]
		local availableSeats = {}

		if plotState then
			local seatUuids = {}
			for uuid, item in pairs(plotState.placedItems) do
				local config = PlaceablesModule.GetConfig(item.id)
				if config and config.Category == "Seat" then
					table.insert(seatUuids, uuid)
				end
			end
			for uuid, item in pairs(plotState.spatialItems) do
				local config = PlaceablesModule.GetConfig(item.id)
				if config and config.Category == "Seat" then
					table.insert(seatUuids, uuid)
				end
			end

			local occupiedSeats = {}
			for _, c in ipairs(playersCustomers) do
				if c.targetSeatUuid then
					occupiedSeats[c.targetSeatUuid] = true
				end
			end

			for _, uuid in ipairs(seatUuids) do
				if not occupiedSeats[uuid] then
					table.insert(availableSeats, uuid)
				end
			end
		end

		local willDineIn = (math.random() > 0.5) and #availableSeats > 0
		local chosenSeatUuid = nil

		if willDineIn then
			chosenSeatUuid = availableSeats[math.random(1, #availableSeats)]
		end

		local dayKey = os.date("!%Y-%m-%d")

		-- If this serve starts a new day, flush the old day's values to its own
		-- store before the reducer zeroes the daily counters.
		if playersStats.DailyKey ~= dayKey and playersStats.DailyKey ~= "" then
			LeaderboardService.SyncStatsForDay(playerId, playersStats, playersStats.DailyKey, true)
		end

		GlobalState.serveCustomer(playerId, {
			customerUid = uid,
			cash = cashReward,
			EXP = exp,
			level = level,
			timestamp = workspace:GetServerTimeNow(),
			workerUid = workerUid,
			targetSeatUuid = chosenSeatUuid,
			perfectCup = cup.status == 3,
			dayKey = dayKey,
		})
	elseif cup.drinkId ~= found.order then
		GlobalState.wrongOrder(playerId, {
			customerUid = uid,
			timestamp = workspace:GetServerTimeNow(),
			workerUid = workerUid,
		})
	end
end

local function getValidMenu(playerId: string, state: any)
	local playerInventory = state.Inventory and state.Inventory[playerId] or {}
	local plotState = state.Plot and state.Plot[playerId] or { placedItems = {}, spatialItems = {} }

	local ownedItems = {}

	for itemId, count in pairs(playerInventory) do
		if count > 0 then
			ownedItems[itemId] = true
		end
	end

	for _, item in pairs(plotState.placedItems) do
		ownedItems[item.id] = true
	end
	for _, item in pairs(plotState.spatialItems) do
		ownedItems[item.id] = true
	end

	local validDrinks = {}

	for _, drinkConfig in ipairs(CoffeeModule.Array) do
		local canMake = true
		if drinkConfig.Ingredients then
			for _, ingId in ipairs(drinkConfig.Ingredients) do
				local requiredStationId = ingId .. "_station"
				if not ownedItems[requiredStationId] then
					canMake = false
					break
				end
			end
		end

		if canMake then
			table.insert(validDrinks, drinkConfig)
		end
	end

	if #validDrinks == 0 then
		table.insert(validDrinks, CoffeeModule.Config["espresso"])
	end

	return validDrinks
end

function CustomersService.TendCustomer(player: Player?, uid: string, workerUid: string?)
	Log("[TendCustomer]", player, uid, workerUid)
	workerUid = workerUid or "player"
	local playerId = tostring(player.UserId)
	local state = GlobalState:getState()

	local playersCustomers = state.Customers[playerId]
	if not playersCustomers then
		Log("[TendCustomer] playersCustomers is missing")
		if workerUid ~= "player" then
			GlobalState.resetWorker(playerId, { workerUid = workerUid })
		end
		return
	end

	local targetCustomer = nil
	local isBusyWithSomeoneElse = false

	for _, customer in ipairs(playersCustomers) do
		if customer.id == uid then
			targetCustomer = customer
		end

		if
			customer.id ~= uid
			and customer.servedBy == workerUid
			and (customer.customerAction == "waiting" or customer.customerAction == "queuing")
		then
			isBusyWithSomeoneElse = true
		end
	end

	if isBusyWithSomeoneElse then
		Log("[TendCustomer] Rejected! Worker/Player", workerUid, "is already busy with another customer.")
		if workerUid ~= "player" then
			GlobalState.resetWorker(playerId, { workerUid = workerUid })
		end
		return
	end

	if
		not targetCustomer
		or (targetCustomer.servedBy and targetCustomer.servedBy ~= workerUid)
		or targetCustomer.customerAction ~= "queuing"
	then
		Log("[TendCustomer] Customer missing, stolen, or not queuing.")
		if workerUid ~= "player" then
			GlobalState.resetWorker(playerId, { workerUid = workerUid })
		end
		return
	end

	local validMenu = getValidMenu(playerId, state)
	if #validMenu == 0 then
		Log("[TendCustomer] #validMenu == 0")
		if workerUid ~= "player" then
			GlobalState.resetWorker(playerId, { workerUid = workerUid })
		end
		return
	end

	local order = validMenu[math.random(1, #validMenu)]
	local recipeQueue = nil
	local nextTargetUuid = nil

	if workerUid ~= "player" then
		local WorkersService = require(script.Parent.WorkersService)
		local fullQueue = WorkersService.CalculateRecipeQueue(playerId, order.Id)

		if fullQueue and #fullQueue > 0 then
			nextTargetUuid = table.remove(fullQueue, 1)
			recipeQueue = fullQueue
		else
			Log("[TendCustomer] CalculateRecipeQueue failed to generate a queue")
			GlobalState.resetWorker(playerId, { workerUid = workerUid })
			return
		end
	end

	Log("[TendCustomer] takeCustomerOrder successfully dispatched")

	GlobalState.takeCustomerOrder(playerId, {
		order = order.Id,
		customerUid = uid,
		workerUid = workerUid,
		timestamp = workspace:GetServerTimeNow(),
		recipeQueue = recipeQueue,
		nextTargetUuid = nextTargetUuid,
	})
end

CustomersService._connections = {}
CustomersService._threads = {}
CustomersService._cleanups = {}

function CustomersService.initialize()
	table.insert(
		CustomersService._connections,
		Remotes.TendCustomer.OnServerEvent:Connect(function(player, ...)
			CustomersService.TendCustomer(player, ...)
		end)
	)
	table.insert(
		CustomersService._connections,
		Remotes.ServeCustomer.OnServerEvent:Connect(function(player, ...)
			CustomersService.ServeCustomer(player, ...)
		end)
	)

	table.insert(
		CustomersService._cleanups,
		GlobalState:observe(function(state: GlobalState.GlobalState)
			return state.Customers
		end, function(playersCustomers: { Types.CustomerEntity }, playerId: string)
			return playerId
		end, function(playersCustomers: { Types.CustomerEntity }, playerId: string)
			-- warn("> observing", playerId, `'s customers`, playersCustomers)
			local unsubPlayersCustomers = GlobalState:observe(function(state: GlobalState.GlobalState)
				return state.Customers[playerId] or {}
			end, function(customer: Types.CustomerEntity, index: number)
				return customer.id
			end, function(customer: Types.CustomerEntity, index: number)
				-- warn("> > observing", playerId, `'s customer ({index})'s object`)
				local unsubCustAction = GlobalState:subscribe(function(state: GlobalState.GlobalState)
					return state.Customers
							and state.Customers[playerId]
							and state.Customers[playerId][index]
							and state.Customers[playerId][index].customerAction
						or nil
				end, function(customerAction: string | "waiting", prev: string | "waiting")
					-- warn("prev", prev)
					-- warn("customerAction", customerAction)
					if prev == "waiting" and customerAction ~= "waiting" then
						local cashierUid = customer.targetCounterUuid
						-- warn("cashierUid", cashierUid)
						if cashierUid and lastCashierSpawnTimes[playerId] then
							lastCashierSpawnTimes[playerId][cashierUid] = workspace:GetServerTimeNow()
						end
					end
				end)

				return function()
					-- warn("< < unsubbing", playerId, `'s customer ({index})'s object`)
					unsubCustAction()
				end
			end)
			return function()
				-- warn("> unsubbing", playerId, `'s customers`)
				unsubPlayersCustomers()
			end
		end)
	)
	table.insert(
		CustomersService._cleanups,
		GlobalState:observe(function(state: GlobalState.GlobalState)
			return state.Plot
		end, function(playersPlot: Types.PlotEntity, playerId: string)
			return playerId
		end, function(playersPlot: Types.PlotEntity, playerId: string)
			lastCashierSpawnTimes[playerId] = {}
			cooldowns[playerId] = 5
			local unsubPlayersPlot = GlobalState:observe(function(state: GlobalState.GlobalState)
				local plot = state.Plot[playerId]

				if not (plot and plot.placedItems and plot.spatialItems) then
					return {}
				end

				return Sift.Dictionary.filter(
					Sift.Dictionary.merge(plot.placedItems, plot.spatialItems),
					function(v: Types.SpatialItem | Types.PlacedItem, k: string)
						return PlaceablesModule.Config[v.id].Category == "Cashier"
					end
				)
			end, function(placeable: Types.SpatialItem | Types.PlacedItem, placeableIndex: string)
				return placeableIndex
			end, function(placeable: Types.SpatialItem | Types.PlacedItem, placeableIndex: string)
				-- warn("> > observing", playerId, `'s cashier ({placeableIndex})'s object`)
				if lastCashierSpawnTimes[playerId] then
					lastCashierSpawnTimes[playerId][placeableIndex] = workspace:GetServerTimeNow()
				end
				return function()
					if lastCashierSpawnTimes[playerId] then
						lastCashierSpawnTimes[playerId][placeableIndex] = nil
					end
					-- warn("< < unobserving", playerId, `'s cashier ({placeableIndex})'s object`)
				end
			end)
			return function()
				-- warn("> unsubbing", playerId, `'s cashier`)
				if lastCashierSpawnTimes[playerId] then
					lastCashierSpawnTimes[playerId] = nil
				end
				unsubPlayersPlot()
			end
		end)
	)

	table.insert(
		CustomersService._threads,
		task.spawn(function()
			while task.wait(1) do
				local now = workspace:GetServerTimeNow()
				local state = GlobalState:getState()

				if not state.Stats then
					continue
				end

				for playerId, playerStats in pairs(state.Stats) do
					local playersCustomers = state.Customers[playerId]
					local plotState = state.Plot and state.Plot[playerId]

					if not playersCustomers or not plotState then
						continue
					end
					if playerStats.PlayerPhase ~= "playing" then
						continue
					end

					local preServeCustomerCount = 0
					local minOneCustomerWaiting = false

					for _, customer in playersCustomers do
						local action = customer.customerAction

						local cashierExists = true
						if customer.targetCounterUuid then
							if
								not plotState.placedItems[customer.targetCounterUuid]
								and not plotState.spatialItems[customer.targetCounterUuid]
							then
								cashierExists = false
							end
						end

						if
							not cashierExists and (action == "walking" or action == "queuing" or action == "waiting")
						then
							Log(
								`[CustomersService] 🚨 Cashier {customer.targetCounterUuid} was deleted! Booting customer.`
							)
							local WorkersService = require(script.Parent.WorkersService)
							local trashUuid = WorkersService.GetStationUuid(plotState, "trash_station")

							GlobalState.wrongOrder(playerId, {
								customerUid = customer.id,
								timestamp = now,
								workerUid = customer.servedBy,
								nextTargetUuid = trashUuid,
							})
							continue
						end

						if
							action == "walking"
							or action == "entering"
							or action == "queuing"
							or action == "waiting"
						then
							preServeCustomerCount += 1
						end
						if action == "waiting" or action == "queuing" then
							minOneCustomerWaiting = true
						end
					end

					if
						minOneCustomerWaiting
						and playerStats.PlayerPhase == "playing"
						and playerStats.TutorialCompleted
					then
						GlobalState.tickCustomer(playerId)
					end

					-- local lastSpawn = lastSpawnTimes[playerId] or 0
					-- local randomInterval = (
					-- 	SPAWN_INTERVAL - (rng:NextNumber() * rng:NextNumber() * rng:NextNumber() * 30) // 1
					-- )
					if
						lastCashierSpawnTimes[playerId]
						and type(lastCashierSpawnTimes[playerId]) == "table"
						and cooldowns[playerId]
						and playerStats.CafeOpen
					then
						local spawned = false
						for i, vacanSince in lastCashierSpawnTimes[playerId] do
							local secondsVacant = now - vacanSince
							-- if secondsVacant >= cooldowns[playerId] then
							if secondsVacant >= CUSTOMER_COOLDOWN then
								spawned = CustomersService.SpawnCustomer(playerId) and true or false
							else
								-- warn(
								-- 	-- `{((((now - vacanSince) * 100) // 1) / 100)} s from last empty. needs {cooldowns[playerId]}`
								-- 	`{((((now - vacanSince) * 100) // 1) / 100)} s from last empty. needs {CUSTOMER_COOLDOWN}`
								-- )
							end
						end
						if spawned then
							-- local prevCooldown = cooldowns[playerId]
							-- cooldowns[playerId] = prevCooldown < 3 and math.random() * 15
							-- 	or prevCooldown <= 5 and math.random() * 8
							-- 	or 5
						end
					else
						-- warn(`lastCashierSpawnTimes[playerId]`, lastCashierSpawnTimes[playerId])
						-- warn(`lastCashierSpawnTimes[playerId] == "table"`, type(lastCashierSpawnTimes[playerId]))
						-- warn(`playerStats.CafeOpen)`, playerStats.CafeOpen)
						-- warn(`cooldowns[playerId])`, cooldowns[playerId])
					end

					for _, customer in ipairs(playersCustomers) do
						local timeInState = now - (customer.actionStartTime or now)

						if
							customer.customerAction == "paid"
							or customer.customerAction == "emptyHanded"
							or customer.customerAction == "leaving"
						then
							if timeInState >= 30 then
								GlobalState.removeCustomer(playerId, customer.id)
								continue
							end
						end

						if customer.customerAction == "sitting" then
							local MAX_DINING_TIME = 50
							if timeInState >= MAX_DINING_TIME then
								GlobalState.finishDining(playerId, {
									customerUid = customer.id,
									timestamp = now,
								})
								continue
							end
						end

						if
							(customer.customerAction == "waiting" or customer.customerAction == "queuing")
							and customer.secondsWaited
						then
							if customer.secondsWaited > MAX_WAITING_TIME then
								GlobalState.timeOut(playerId, {
									customerUid = customer.id,
									timestamp = workspace:GetServerTimeNow(),
								})
								continue
							end
						end
					end
				end
			end
		end)
	)
end

function CustomersService.cleanup()
	for _, conn in ipairs(CustomersService._connections) do
		conn:Disconnect()
	end
	for _, t in ipairs(CustomersService._threads) do
		task.cancel(t)
	end
	for _, cleanup in ipairs(CustomersService._cleanups) do
		cleanup()
	end
	table.clear(CustomersService._connections)
	table.clear(CustomersService._threads)
end

return CustomersService
