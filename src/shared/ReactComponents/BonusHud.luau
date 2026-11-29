-- Shared/ReactComponents/BonusHud.luau
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local React = require(ReplicatedStorage.Packages.React)
local GlobalState = require(ReplicatedStorage.Shared.producers.GlobalState)
local SmallText = require(ReplicatedStorage.Shared.ReactComponents.ui.SmallText)

local e = React.createElement
local useState = React.useState
local useEffect = React.useEffect

local player = Players.LocalPlayer
local playerId = player and tostring(player.UserId) or "MockUser"
local useBreakpoint = require(ReplicatedStorage.Shared.Hooks.useBreakpoint)

local BONUS_PER_DRINK = 5

local function BonusHud()
	local discoveredDrinks, setDiscoveredDrinks = useState(nil)

	useEffect(function()
		local unsub = GlobalState:subscribe(function(state: GlobalState.GlobalState)
			return state.DiscoveredDrinks[playerId]
		end, setDiscoveredDrinks)

		setDiscoveredDrinks(GlobalState:getState().DiscoveredDrinks[playerId])
		return unsub
	end, {})

	local xs, sm, md, lg, xl = useBreakpoint()
	local mobile = xs or sm or md
	local count = discoveredDrinks and discoveredDrinks._Count or 0
	local percent = count * BONUS_PER_DRINK

	return e("Frame", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
	}, {
		e("UIPadding", {
			PaddingLeft = UDim.new(0, 20),
			PaddingBottom = UDim.new(0, 20),
		}),
		e(SmallText, {
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.new(0, 0, 1, 0),
			Text = `Discovery Bonus: {percent}%`,
			TextSize = mobile and 18 or 24,
			TextColor3 = Color3.fromRGB(255, 238, 164),
		}),
	})
end

return BonusHud
