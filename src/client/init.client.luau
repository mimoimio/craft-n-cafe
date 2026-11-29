local CollectionService = game:GetService("CollectionService")
local Sift = require(game.ReplicatedStorage.Packages.Sift)
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DispatchEvent = require(ReplicatedStorage.Shared.Controllers.DispatchEvent)
local Reflex = require(ReplicatedStorage.Packages.Reflex)
local GlobalState = require(ReplicatedStorage.Shared.producers.GlobalState)
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local React = require(game.ReplicatedStorage.Packages.React)
local e = React.createElement
local ReactRoblox = require(game.ReplicatedStorage.Packages.ReactRoblox)
local App = require(game.ReplicatedStorage.Shared.ReactComponents.App)
StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, false)

type DispatchedAction = {
	arguments: {},
	name: string,
}

local player = Players.LocalPlayer
local playerId = player and tostring(player.UserId)
local receiver = Reflex.createBroadcastReceiver({
	start = function()
		game.ReplicatedStorage.Shared.Events:WaitForChild("start"):FireServer()
	end,
})

game.ReplicatedStorage.Shared.Events.dispatch.OnClientEvent:Connect(function(actions: { DispatchedAction })
	-- for i, action in actions do
	-- warn("action", action.name, action.arguments)
	-- end

	receiver:dispatch(actions)

	local relevantActions = {}
	for _, action in actions do
		-- i worry not adding hydrate here may desync. but beforehydrate is up there, should i worry?
		if action.name == `__hydrate__` then
			-- table.concat(
			-- 	Sift.Array.reduce(function(u, t, i)
			-- 		table.insert(u, ``)
			-- 		return u
			-- 	end, { `HYDRATE PLAYER "{playerId}". ARGUMENTS:` }),
			-- 	",\n"
			-- )
		end
		if action.arguments[1] == playerId then
			table.insert(relevantActions, action)
		end
	end
	DispatchEvent.OnActionsDispatched(actions)
end)

GlobalState:applyMiddleware(receiver.middleware)
local controllerModules = game.ReplicatedStorage.Shared.Controllers:GetChildren()

print([[controllers initialization]])
for i, d in controllerModules do
	if d:IsA("ModuleScript") then
		shared[d.Name] = require(d)
	end
end

local initializecontrollers = {}
for i, s in shared do
	if s.initialize and type(s.initialize) == "function" then
		table.insert(initializecontrollers, { name = i, fn = s.initialize })
	end
end
for i, s in initializecontrollers do
	s.fn()
end

local startcontrollers = {}
for i, s in shared do
	if s.start and type(s.start) == "function" then
		table.insert(startcontrollers, { name = i, fn = s.start })
	end
end
for i, s in startcontrollers do
	s.fn()
end

for i, d: Instance in game.ReplicatedStorage.Shared.ReactComponents:GetDescendants() do
	pcall(function()
		require(d)
	end)
end

local ScreenGui, root
local isLoadedOnce
local localPlayerId = tostring(game:GetService("Players").LocalPlayer.UserId)

local function loadApp(character: Model)
	if ScreenGui then
		ScreenGui:Destroy()
	end
	if root then
		root:unmount()
	end

	ScreenGui = Instance.new("ScreenGui", game:GetService("Players").LocalPlayer.PlayerGui)
	ScreenGui.ResetOnSpawn = false
	ScreenGui.Name = "ReactRoot"
	ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	root = ReactRoblox.createRoot(ScreenGui)
	root:render(e(App))
	isLoadedOnce = true
end

local secs = 0
loadApp()

task.spawn(function()
	while not isLoadedOnce do
		secs += 1
		task.wait(1)
		if secs >= 3 then
			-- warn("FORCE LOAD. LOAD ONCE DOESNT WORK")
			loadApp()
		end
	end
end)
