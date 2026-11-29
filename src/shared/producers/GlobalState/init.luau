--!strict
-- Shared/producers/GlobalState/init.luau
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Reflex = require(ReplicatedStorage.Packages.Reflex)
local Types = require(ReplicatedStorage.Shared.Types)

local statsSlice = require(script.statsSlice)
-- local ingredientsSlice = require(script.ingredientsSlice)
local customersSlice = require(script.customersSlice)
local workersSlice = require(script.workersSlice)
local cupsSlice = require(script.cupsSlice)
local plotSlice = require(script.plotSlice)
local inventorySlice = require(script.inventorySlice)
local discoveredDrinksSlice = require(script.discoveredDrinksSlice)

export type CombinedActions = Types.CombinedActions

export type GlobalState = {
	Stats: statsSlice.StatsState,
	Workers: workersSlice.WorkersState,
	Plot: plotSlice.PlotState,
	Inventory: inventorySlice.InventoryState,
	DiscoveredDrinks: discoveredDrinksSlice.DiscoveredDrinksState,

	-- not persistent. Empty when rejoin
	Customers: customersSlice.CustomersState,
	Cups: cupsSlice.CupsState,
}

export type Stats = statsSlice.StatsState
export type PlayerData = Types.PlayerData

local producer = Reflex.combineProducers({
	Stats = statsSlice,
	Customers = customersSlice,
	Workers = workersSlice,
	DiscoveredDrinks = discoveredDrinksSlice,
	Cups = cupsSlice,
	Plot = plotSlice,
	Inventory = inventorySlice,
}) :: Reflex.Producer<GlobalState, CombinedActions>

return producer
