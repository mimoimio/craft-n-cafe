-- Shared/Controllers/SunriseSoundController.luau
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Remotes = require(ReplicatedStorage.Shared.Remotes)
local SoundController = require(ReplicatedStorage.Shared.Controllers.SoundController)

local SunriseSoundController = {}

function SunriseSoundController.initialize()
	Remotes.SunriseBell.OnClientEvent:Connect(function()
		SoundController.Sound("clock_bell")
	end)
end

return SunriseSoundController
