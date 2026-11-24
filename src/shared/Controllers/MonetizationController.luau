-- Shared/Controllers/MonetizationController.luau
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local MonetizationConfig = require(ReplicatedStorage.Shared.Configs.MonetizationConfig)

local MonetizationController = {}

function MonetizationController.initialize()
	task.spawn(function()
		MonetizationConfig.PrefetchPrices()
	end)
end

return MonetizationController
