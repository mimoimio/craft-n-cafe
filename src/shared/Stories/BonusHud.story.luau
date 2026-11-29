-- BonusHud.story.luau
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local React = require(ReplicatedStorage.Packages.React)
local ReactRoblox = require(ReplicatedStorage.Packages.ReactRoblox)

local GlobalState = require(ReplicatedStorage.Shared.producers.GlobalState)
local BonusHud = require(ReplicatedStorage.Shared.ReactComponents.BonusHud)

local e = React.createElement

local function story(frame: Frame)
	local player = Players.LocalPlayer
	local playerId = player and tostring(player.UserId) or "MockUser"

	GlobalState.startPlayerSession(playerId, {
		Plot = {
			grid = {},
			placedItems = {},
			spatialItems = {},
			plotSize = 32,
			nextId = 1,
		},
		Stats = {
			EXP = 100,
			Level = 5,
			Cash = 5000,
			OwnedGamePasses = {},
			PurchasedProducts = {},
			LifetimeCash = 0,
		},
		Inventory = {},
		Ingredients = {},
		Customers = {},
		Workers = {},
		Cups = {},
		DiscoveredDrinks = {
			_Count = 3,
			espresso = true,
			americano = true,
			latte = true,
		},
	})

	local root = ReactRoblox.createRoot(frame)
	root:render(e(BonusHud))

	return function()
		root:unmount()
		GlobalState:resetState()
	end
end

return story
