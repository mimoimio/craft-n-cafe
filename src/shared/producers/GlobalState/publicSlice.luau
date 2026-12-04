--!strict
-- publicSlice.luau
-- not persistent.
-- unlike other slices, the actions here shouldn't be mixed with others.
--
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Reflex = require(ReplicatedStorage.Packages.Reflex)
local Sift = require(ReplicatedStorage.Packages.Sift)
local Types = require(ReplicatedStorage.Shared.Types)

local Set = Sift.Dictionary.set
local Merge = Sift.Dictionary.merge
local RemoveKey = Sift.Dictionary.removeKey

-- /// TYPES ///
type PlayerData = Types.PlayerData

export type PublicState = Types.PublicState

-- /// INITIALIZATION ///
local initialState: PublicState = {}

-- /// REDUCERS ///
local actions = {
	startPlayerSession = function(state: PublicState, playerId: string, data: PlayerData)
		return Set(state, playerId, {
			Cash = data and data.Stats and data.Stats.Cash or 0,
			EXP = data and data.Stats and data.Stats.EXP or 0,
			PerfectCupsServed = data and data.Stats and data.Stats.PerfectCupsServed or 0,
			PlayerCustomersServed = data and data.Stats and data.Stats.PlayerCustomersServed or 0,
			DailyPerfectCups = data and data.Stats and data.Stats.DailyPerfectCups or 0,
			DailyPlayerCustomers = data and data.Stats and data.Stats.DailyPlayerCustomers or 0,
			DiscoveredDrinks = data and data.DiscoveredDrinks and data.DiscoveredDrinks._Count or 0,
		})
	end,
	patchPublic = function(state: PublicState, playerId: string, payload: Types.PublicProfilePatch)
		local playersPublic = state[playerId]
		if not playersPublic then
			return Set(state, playerId, payload)
		end
		return Set(state, playerId, Merge(playersPublic, payload))
	end,

	endPlayerSession = function(state: PublicState, playerId: string)
		return RemoveKey(state, playerId)
	end,
}

return Reflex.createProducer(initialState, actions)
