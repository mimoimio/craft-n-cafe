--!strict
-- discoveredDrinksSlice.luau
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Reflex = require(ReplicatedStorage.Packages.Reflex)
local Sift = require(ReplicatedStorage.Packages.Sift)
local Types = require(ReplicatedStorage.Shared.Types)

local Set = Sift.Dictionary.set
local RemoveKey = Sift.Dictionary.removeKey

-- /// TYPES ///
type PlayerData = Types.PlayerData

export type DiscoveredDrinksState = Types.DiscoveredDrinksState

-- /// INITIALIZATION ///
local initialState: DiscoveredDrinksState = {}

-- /// REDUCERS ///
local actions = {
	startPlayerSession = function(state: DiscoveredDrinksState, playerId: string, data: PlayerData)
		local discoveredDrinks = table.clone(data.DiscoveredDrinks or { _Count = 0 })
		discoveredDrinks._Count = discoveredDrinks._Count or 0
		return Set(state, playerId, discoveredDrinks)
	end,
	endPlayerSession = function(state: DiscoveredDrinksState, playerId: string)
		return RemoveKey(state, playerId)
	end,
	discoverDrink = function(state: DiscoveredDrinksState, playerId: string, payload: Types.DiscoverDrinkPayload)
		local playersDiscoveredDrinks = state[playerId]
		if not playersDiscoveredDrinks or not payload.drinkId then
			return state
		end

		if playersDiscoveredDrinks[payload.drinkId] == true then
			return state
		end

		local newDiscoveredDrinks = Set(playersDiscoveredDrinks, payload.drinkId, true) :: Types.DiscoveredDrinksEntity
		newDiscoveredDrinks._Count = (playersDiscoveredDrinks._Count or 0) + 1
		return Set(state, playerId, newDiscoveredDrinks)
	end,
}

return Reflex.createProducer(initialState, actions)
