--StatsService.luau
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local Reflex = require(ReplicatedStorage.Packages.Reflex)
local GlobalState = require(ReplicatedStorage.Shared.producers.GlobalState)
local Types = require(ReplicatedStorage.Shared.Types)
local StatsService = {}
StatsService._cleanups = {}

function StatsService.initialize()
	Remotes.ToggleCafeOpen.OnServerEvent:Connect(function(player)
		local state = GlobalState:getState()
		local pId = tostring(player.UserId)
		local playerstats = state.Stats[pId]

		warn("playerstats.CafeOpen", playerstats.CafeOpen)
		GlobalState.toggleCafeOpen(pId)
		warn("playerstats.CafeOpen", playerstats.CafeOpen)
	end)
	Remotes.ToggleSfx.OnServerEvent:Connect(function(player)
		GlobalState.toggleSfx(tostring(player.UserId))
	end)
	Remotes.ToggleMusic.OnServerEvent:Connect(function(player)
		GlobalState.toggleMusic(tostring(player.UserId))
	end)
	Remotes.ToggleParticle.OnServerEvent:Connect(function(player)
		GlobalState.toggleParticle(tostring(player.UserId))
	end)
	Remotes.CompleteTutorial.OnServerEvent:Connect(function(player)
		GlobalState.completeTutorial(tostring(player.UserId))
	end)
	Remotes.SetSfxVolume.OnServerEvent:Connect(function(player, volume: number)
		if not volume then
			return
		end
		GlobalState.setSfxVolume(tostring(player.UserId), volume)
	end)
	Remotes.SetMusicVolume.OnServerEvent:Connect(function(player, volume: number)
		if not volume then
			return
		end
		GlobalState.setMusicVolume(tostring(player.UserId), volume)
	end)
	Remotes.Play.OnServerEvent:Connect(function(player)
		GlobalState.setPlayerPhase(tostring(player.UserId), "playing")
	end)
	Remotes.MarkFeedbackPrompted.OnServerEvent:Connect(function(player)
		GlobalState.markFeedbackPrompted(tostring(player.UserId), os.time())
	end)

	-- DiscoveredDrinksSlice
	local getPlayerId = function(pdd: { Types.DiscoveredDrinksEntity }, playerId: string)
		return playerId
	end
	local selectPlayersDDById = function(playerId)
		return function(state: GlobalState.GlobalState)
			local dd = state.DiscoveredDrinks[playerId]
			local count = dd and dd._Count or 0
			return count
		end
	end
	local function unlockedNew(count: number, prev: number?)
		if not (count and prev) then
			return
		end
		return count > prev
	end

	-- StatsSlice
	local selectDDbyId = function(state: GlobalState.GlobalState)
		return state.DiscoveredDrinks
	end

	local selectPlayersStatsById = function(playerId)
		local dependencies = {
			function(state: GlobalState.GlobalState)
				return state.Stats[playerId] and state.Stats[playerId].Cash
			end,
			function(state: GlobalState.GlobalState)
				return state.Stats[playerId] and state.Stats[playerId].EXP
			end,
			function(state: GlobalState.GlobalState)
				return state.Stats[playerId] and state.Stats[playerId].PerfectCupsServed
			end,
			function(state: GlobalState.GlobalState)
				return state.Stats[playerId] and state.Stats[playerId].PlayerCustomersServed
			end,
			function(state: GlobalState.GlobalState)
				return state.Stats[playerId] and state.Stats[playerId].DailyPerfectCups
			end,
			function(state: GlobalState.GlobalState)
				return state.Stats[playerId] and state.Stats[playerId].DailyPlayerCustomers
			end,
		}
		return Reflex.createSelector(
			dependencies,
			function(Cash, EXP, PerfectCupsServed, PlayerCustomersServed, DailyPerfectCups, DailyPlayerCustomers)
				return {
					Cash = Cash,
					EXP = EXP,
					PerfectCupsServed = PerfectCupsServed,
					PlayerCustomersServed = PlayerCustomersServed,
					DailyPerfectCups = DailyPerfectCups,
					DailyPlayerCustomers = DailyPlayerCustomers,
				}
			end
		)
	end
	table.insert(
		StatsService._cleanups,
		GlobalState:observe(selectDDbyId, getPlayerId, function(pdd, playerId: string)
			local selectDDCount = selectPlayersDDById(playerId)
			local selectStats = selectPlayersStatsById(playerId)
			local initialState = GlobalState:getState()

			local unsub = GlobalState:subscribe(selectDDCount, unlockedNew, function(count)
				if not count then
					return
				end
				GlobalState.patchPublic(playerId, {
					DiscoveredDrinks = count,
				})
			end)

			local unsub2 = GlobalState:subscribe(
				selectStats,
				function(stats: Types.StatsEntity, prev: Types.StatsEntity)
					if not stats then
						return
					end
					local filteredStats = {
						Cash = (stats.Cash ~= prev.Cash or not prev) and stats.Cash or nil,
						EXP = (stats.EXP ~= prev.EXP or not prev) and stats.EXP or nil,
						PerfectCupsServed = (stats.PerfectCupsServed ~= prev.PerfectCupsServed or not prev)
								and stats.PerfectCupsServed
							or nil,
						PlayerCustomersServed = (stats.PlayerCustomersServed ~= prev.PlayerCustomersServed or not prev)
								and stats.PlayerCustomersServed
							or nil,
						DailyPerfectCups = (stats.DailyPerfectCups ~= prev.DailyPerfectCups or not prev)
								and stats.DailyPerfectCups
							or nil,
						DailyPlayerCustomers = (stats.DailyPlayerCustomers ~= prev.DailyPlayerCustomers or not prev)
								and stats.DailyPlayerCustomers
							or nil,
					}
					GlobalState.patchPublic(playerId, filteredStats)
				end
			)

			local stats = selectStats(initialState)
			local patch = {
				Cash = stats.Cash,
				EXP = stats.EXP,
				PerfectCupsServed = stats.PerfectCupsServed,
				PlayerCustomersServed = stats.PlayerCustomersServed,
				DailyPerfectCups = stats.DailyPerfectCups,
				DailyPlayerCustomers = stats.DailyPlayerCustomers,
				DiscoveredDrinks = selectDDCount(initialState),
			}

			GlobalState.patchPublic(playerId, patch)
			return function()
				unsub()
				unsub2()
			end
		end)
	)
end
function StatsService.cleanup()
	for _, cleanup in ipairs(StatsService._cleanups) do
		cleanup()
	end
end
return StatsService
