# Run E - Two-Session Free Player, Value-First Build

Source: `eval/runE/runE.csv` (raw; no clean.csv)  
Sessions: **2** (17 Nov 19:56-20:16 UTC, 18 Nov 11:46-12:45 UTC)  
Active duration: **79:03** (wall-clock span 16:49, gap 15:30)  
Account: `5470482596`  
Variant: **no-pass**  
Cash purchases: **none**  
Gamepasses: **none**

> Run E is the first logged run split across two sessions. Cumulative stats survive the rejoin, but cash jumps by 1,000 at the boundary with no matching income, spend, or purchase entry. The raw CSV also contains an embedded duplicate header; this report merges the two sessions into one run.
>
> Run E was played on the older upgrade rules (`base x 75`, no station-ownership gate). The current build uses `base x 100` and a server-side station gate, so E is a pre-fix baseline for those changes.
>
> Treat this as directional, not statistical: one player, one run, and a pre-fix build.

---

## Data notes

- 174 raw rows; 172 valid stat rows after dropping a blank separator and an embedded duplicate header.
- Two session IDs: `20261117-195645-5826` (46 rows) and `20261118-114624-9172` (126 rows).
- Session 1 ends at 19:31 active with 426 cash; session 2 starts 15h 30m later with 1,426 cash. Lifetime earned, EXP, level, and customers are continuous. The extra 1,000 is not logged.
- `station_total_placed` briefly reads 6 -> 5 -> 6 at 4:01-4:31; no spend, no index change. This is a pick-up/re-place, not a lost station.

---

## At a glance

| Metric | Start | End | Peak |
|---|---:|---:|---:|
| Level | 1 | **11** | 11 |
| EXP | 0 | **1,194** | 1,194 (16 to level 12) |
| Cash | 300 | **2,178** | **5,478** at 59:32 |
| Lifetime earned | 0 | **24,423** | - |
| Cash purchased | 0 | **0** | - |
| External bonus | 0 | **2,000** | - |
| Customers served | 0 | **496** | - |
| Perfect cups | 0 | **108** | - |
| Cashiers placed | 1 | **2** | 2 |
| Stations placed | 5 | **8** | 8 |
| Ingredient progress | 3 / 12 | **6 / 12** | 6 |
| Plot size | 32 | **32** | 32 |
| Workers | 0 | **2** | 2 |
| Upgrades | none | Espresso 5, Water 5, Milk 5, Ice 5, Foam 2, Chocolate 1, Teabag 1* | - |

*Teabag station was never owned; the Teabag upgrade is dead cash.

### Rates

| Metric | Value |
|---|---:|
| Earned cash | **309.0 / min** |
| Customers served | **6.27 / min** |
| EXP | **15.10 / min** |
| Cash per customer | **49.24** |
| EXP per customer | **2.41** |
| Total purchases | **24,545** |
| Net spend excluding bonuses | **22,545** |
| Workers' share of customers | **62% overall; 73% in session 2** |

Cash reconciliation:

`24,545 spent = 300 start + 24,423 earned + 2,000 external bonus - 2,178 end`

The previous formula (start + earned - end) gives 22,545, which excludes the 2,000 bonus. The run received 1,000 from the group reward at 12:30 and another unlogged 1,000 at the session boundary. The raw `spend_delta` column sums to 23,545 because the group reward is stored as -1,000 spend; positive purchases total 24,545.

---

## Session boundary

| | Session 1 | Session 2 |
|---|---|---|
| Window | 17 Nov 19:56-20:16 UTC | 18 Nov 11:46-12:45 UTC |
| Active time | 19:31 | 59:32 |
| Level | 1 -> 5 | 5 -> 11 |
| Lifetime earned | 0 -> 1,071 | 1,071 -> 24,423 |
| Customers | 0 -> 78 | 78 -> 496 |
| Cash | 300 -> 426 | 1,426 -> 2,178 |
| End stations / index | 7 / 5 | 8 / 6 |
| End workers | 0 | 2 |

Lifetime, EXP, level, customers, stations, and upgrades all continue across the gap. Only cash does not reconcile: it increases by exactly 1,000 at session 2 start, while the 1,000 group reward had already been claimed at 12:30 in session 1 and `group_reward_claimed` is true on both sides. The 1,000 is not recorded as income, spend, or a cash purchase.

---

## Timeline

Cumulative active time. "S2" starts at 19:31 after the 15h 30m gap.

| Time | Sess | Level | Cash | Lifetime | Customers | Cashiers | Stations | Index | Workers | Plot | Key event |
|---:|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|
| 00:00 | S1 | 1 | 300 | 0 | 0 | 1 | 5 | 3 | 0 | 32 | Start |
| 01:15 | S1 | 2 | 319 | 19 | 5 | 1 | 5 | 3 | 0 | 32 | Level 2 |
| 03:30 | S1 | 3 | 271 | 71 | 16 | 1 | 6 | 4 | 0 | 32 | Ice station bought/placed (-100) |
| 09:00 | S1 | 4 | 417 | 217 | 36 | 1 | 6 | 4 | 0 | 32 | Level 4 |
| 09:30 | S1 | 4 | 117 | 217 | 36 | 2 | 6 | 4 | 0 | 32 | Register #2 bought (-300) |
| 10:30 | S1 | 4 | 60 | 235 | 38 | 2 | 6 | 4 | 0 | 32 | Espresso 1 (-75) |
| 12:30 | S1 | 4 | 1,148 | 323 | 47 | 2 | 6 | 4 | 0 | 32 | Group reward +1,000 |
| 13:30 | S1 | 4 | 879 | 354 | 51 | 2 | 6 | 4 | 0 | 32 | Ice/Water/Milk 1 (-300) |
| 15:30 | S1 | 5 | 1,112 | 587 | 63 | 2 | 6 | 4 | 0 | 32 | Level 5 |
| 16:30 | S1 | 5 | 78 | 603 | 64 | 2 | 6 | 4 | 0 | 32 | Espresso 2-4 (-1,050) |
| 18:01 | S1 | 5 | 160 | 805 | 73 | 2 | 7 | 5 | 0 | 32 | Foam station bought/placed (-120) |
| 19:31 | S1 | 5 | 426 | 1,071 | 78 | 2 | 7 | 5 | 0 | 32 | Session 1 ends |
| 19:31 | S2 | 5 | 1,426 | 1,071 | 78 | 2 | 7 | 5 | 0 | 32 | Session 2 starts next day; +1,000 unlogged |
| 23:31 | S2 | 6 | 1,945 | 1,590 | 97 | 2 | 7 | 5 | 0 | 32 | Level 6 |
| 24:01 | S2 | 6 | 960 | 1,605 | 99 | 2 | 7 | 5 | 1 | 32 | Worker #1 hired (-1,000) |
| 25:31 | S2 | 6 | 527 | 1,972 | 111 | 2 | 7 | 5 | 1 | 32 | Milk/Water 2 + walk 2 (-800) |
| 31:31 | S2 | 6 | 128 | 2,873 | 157 | 2 | 7 | 5 | 1 | 32 | Ice 2 + worker quality 2 (-1,300) |
| 32:01 | S2 | 6 | 139 | 2,984 | 159 | 2 | 8 | 6 | 1 | 32 | Chocolate station bought/placed (-100) |
| 32:31 | S2 | 7 | 277 | 3,122 | 163 | 2 | 8 | 6 | 1 | 32 | Level 7 |
| 34:32 | S2 | 7 | 231 | 3,676 | 178 | 2 | 8 | 6 | 1 | 32 | Milk/Water 3 (-600) |
| 40:02 | S2 | 8 | 2,169 | 5,614 | 218 | 2 | 8 | 6 | 1 | 32 | Level 8 |
| 40:32 | S2 | 8 | 337 | 5,782 | 220 | 2 | 8 | 6 | 1 | 32 | Worker quality 3 (-2,000) |
| 46:02 | S2 | 8 | 281 | 7,526 | 253 | 2 | 8 | 6 | 1 | 32 | Ice 3 + Milk/Water 4 (-1,800) |
| 46:32 | S2 | 8 | 399 | 7,794 | 257 | 2 | 8 | 6 | 1 | 32 | Foam 1 (-150) |
| 48:32 | S2 | 9 | 1,571 | 8,966 | 272 | 2 | 8 | 6 | 1 | 32 | Level 9 |
| 50:02 | S2 | 9 | 796 | 9,591 | 282 | 2 | 8 | 6 | 1 | 32 | Worker walk 3 + craft 2 (-1,400) |
| 50:32 | S2 | 9 | 571 | 9,891 | 284 | 2 | 8 | 6 | 1 | 32 | Chocolate 1 + Foam 2 (-525) |
| 57:32 | S2 | 10 | 4,441 | 13,761 | 330 | 2 | 8 | 6 | 1 | 32 | Level 10 |
| 59:32 | S2 | 10 | 5,478 | 14,798 | 344 | 2 | 8 | 6 | 1 | 32 | Peak cash |
| 60:02 | S2 | 10 | 207 | 15,027 | 347 | 2 | 8 | 6 | 2 | 32 | Worker #2 hired + walk 2 (-5,500) |
| 68:02 | S2 | 11 | 3,734 | 18,554 | 411 | 2 | 8 | 6 | 2 | 32 | Level 11 |
| 71:03 | S2 | 11 | 270 | 20,115 | 434 | 2 | 8 | 6 | 2 | 32 | Espresso 5, Water 5, Milk 5, Ice 4, Teabag 1 (-5,025) |
| 79:03 | S2 | 11 | 2,178 | 24,423 | 496 | 2 | 8 | 6 | 2 | 32 | End; Ice 5 (-2,400), 16 EXP to level 12 |

---

## Level milestones

| Level | Reached at |
|---:|---:|
| 2 | 01:15 |
| 3 | 03:30 |
| 4 | 09:00 |
| 5 | 15:30 |
| 6 | 23:31 |
| 7 | 32:31 |
| 8 | 40:02 |
| 9 | 48:32 |
| 10 | 57:32 |
| 11 | 68:02 |

Current EXP is **1,194**. The level 11->12 threshold is 1,210, so level 12 is **16 EXP away** - about one minute at the run's rate. At 15.1 EXP/min, level 13 would have landed around **95:00**, roughly 9 minutes ahead of Run D's 104:01.

Run E reached level 6 slower than Run D (23:31 vs 17:31), but then passed D: level 9 at 48:32 vs 58:31, level 11 at 68:02 vs 84:31. The value-first build is slower to open but much faster once the upgrades compound.

The run ended mid-action: the final logged purchase is Ice 5 at 79:03, not a natural stopping point. Cash was 2,178 and the next level was seconds away.

---

## Ingredient / station milestones

IngredientsConfig order:

`espresso -> water -> milk -> ice -> foam -> chocolate -> teabag -> icecream -> matcha -> lemon -> boba -> carbonator`

| Ingredient index | Reached at | Notes |
|---:|---:|---|
| 4 (ice) | 03:30 | Bought/placed |
| 5 (foam) | 18:01 | Bought/placed |
| 6 (chocolate) | 32:01 | Bought/placed |
| 7 (teabag) | never | Station costs 2,500; never bought. Teabag upgrade 1 bought at 71:03 (225 wasted). |
| 8 (icecream) | never | Station costs 2,000; never bought. |
| 9+ | never | Run ended at level 11 |

The player finished with **8/12** stations. The last station purchase was at 32:01; the player then played **47:02** without buying another station. Stations were **320 (1.3%)** of all spend. The 6 -> 5 -> 6 placed-station blip at 4:01-4:31 is a pick-up/re-place, not a sale.

---

## Major purchases

| Time | Purchase | Cost |
|---:|---|---:|
| 03:30 | Ice station | 100 |
| 09:30 | Register #2 | 300 |
| 10:30 | Espresso 1 | 75 |
| 13:30 | Ice 1 + Water 1 + Milk 1 | 300 |
| 16:30 | Espresso 2-4 | 1,050 |
| 18:01 | Foam station | 120 |
| 24:01 | Worker #1 | 1,000 |
| 25:31 | Milk/Water 2 + worker walk 2 | 800 |
| 31:31 | Ice 2 + worker quality 2 | 1,300 |
| 32:01 | Chocolate station | 100 |
| 34:32 | Milk/Water 3 | 600 |
| 40:32 | Worker quality 3 | 2,000 |
| 46:02 | Ice 3 + Milk/Water 4 | 1,800 |
| 46:32 | Foam 1 | 150 |
| 50:02 | Worker walk 3 + craft 2 | 1,400 |
| 50:32 | Chocolate 1 + Foam 2 | 525 |
| 60:02 | Worker #2 + walk 2 | 5,500 |
| 71:03 | Espresso 5 + Water 5 + Milk 5 + Ice 4 + Teabag 1 | 5,025 |
| 79:03 | Ice 5 | 2,400 |

The group reward +1,000 at 12:30 and the unlogged +1,000 at session 2 start are not purchases.

### Spending split

| Category | Spend | Share |
|---|---:|---:|
| Worker hires (2) | 6,000 | 24.4% |
| Worker stat upgrades | 5,400 | 22.0% |
| Ingredient upgrades | 12,525 | 51.0% |
| Stations | 320 | 1.3% |
| Register #2 | 300 | 1.2% |
| Plot expansion | 0 | 0% |
| Furniture / decor / walls / seats | 0 | 0% |
| **Total** | **24,545** | **100%** |

### Ingredient upgrade breakdown

| Ingredient | Level | Spend | Share of upgrade spend |
|---|---:|---:|---:|
| Espresso | 5 | 2,325 | 18.6% |
| Water | 5 | 2,325 | 18.6% |
| Milk | 5 | 2,325 | 18.6% |
| Ice | 5 | 4,650 | 37.1% |
| Foam | 2 | 450 | 3.6% |
| Chocolate | 1 | 225 | 1.8% |
| Teabag | 1* | 225 | 1.8% |
| **Total** | | **12,525** | **100%** |

*Teabag station was never owned, so this 225 did nothing.

E's purchases match the old `base x 75` curve exactly (Espresso 1 = 75, Espresso 2-4 = 1,050, the final five-upgrade bundle = 5,025). At the current `base x 100` prices, the same upgrades would cost **16,700** (+4,175, +33%). At E's old prices, Ice alone is 4,650 because its base price is 2.

---

## Run A vs B vs C vs D vs E

| Metric | Run A | Run B | Run C | Run D | Run E |
|---|---:|---:|---:|---:|---:|
| Duration | 23:31 | 50:01 | 44:01 | 107:03 | **79:03** |
| Cash purchased | 2,000 | 0 | 8,590 | 0 | **0** |
| Level | 6 | 8 | 8 | 13 | **11** |
| Level 6 time | 21:30 | 20:30 | 24:30 | 17:31 | **23:31** |
| Level 11 time | - | - | - | 84:31 | **68:02** |
| Customers | 112 | 260 | 254 | 671 | **496** |
| Customers/min | 4.76 | 5.20 | 5.77 | 6.27 | **6.27** |
| Lifetime earned | 1,083 | 4,375 | 12,505 | 32,052 | **24,423** |
| Cash/min | 46.1 | 87.5 | 284.1 | 299.4 | **309.0** |
| Cash/customer | 9.67 | 16.83 | 49.23 | 47.77 | **49.24** |
| Ingredient index | 5 | 6 | 8 | 6 | **6** |
| Plot size | 32 | 32 | 48 | 48 | **32** |
| Registers | 2 | 2 | 2 | 2 | **2** |
| Workers | 1 | 1 | 1 | 2 | **2** |

E also received **2,000 external bonus cash** (not purchased): 1,000 group reward and 1,000 unlogged session-boundary cash. The lifetime, cash/min, customers, and level comparisons use earned stats and are not affected by the bonus.

### Run E vs Run D at matched active time

| Active time | D lifetime | E lifetime | D cash/customer | E cash/customer | D level | E level |
|---:|---:|---:|---:|---:|---:|---:|
| 20:00 | 1,022 | 1,071 | 10.02 | 13.73 | 6 | 5 |
| 40:00 | 2,567 | 5,340 | 14.18 | 25.07 | 7 | 7 |
| 60:00 | 6,988 | 14,798 | 22.84 | 43.02 | 9 | 10 |
| 79:00 | 12,654 | 24,197 | 29.70 | 49.08 | 10 | 11 |

E earned **1.9x** D by the same active minute. The gap is mostly value per customer, not customer count: E served 16% more customers but earned 91% more. D catches up later with Worker #2 and reaches 32,052 by 107:03; E ended at 79:03 with 24,423 and the next level seconds away.

---

## Run D findings vs Run E data

| Run D finding | Run E result |
|---|---|
| 1. Registers feel useless; worker synergy is the real lever | **Still true in behavior.** E never bought Register #3 and stayed at 2. Worker #2 raised the customer rate from 6.88/min to 7.84/min. The data still cannot prove Register #3 is useless because it was never tested. |
| 2. Everything non-station unlocks by level 5 | **Pre-fix baseline.** E spent 0 on building. The current build spreads many unlocks to levels 6-13; E cannot validate that change. |
| 3. Shop red dots, previous/next, store caching | **Not covered by the log.** UI polish. |
| 4. Teabags and extra stations are not worth it | **Strongly confirmed.** E spent only 320 (1.3%) on stations, never bought Teabag or Icecream, and put 12,525 (51%) into ingredient upgrades. |
| 5. Expansion prompt | **Strongly confirmed.** E never expanded the plot. Expansion was first affordable at 55:02, and cash peaked at 5,478 at 59:32; the player still chose Worker #2 and upgrades. |
| 6. Worker stat button black at $400 | **Not reproducible from the log.** No UI evidence in E. |
| 7. Route insufficient-cash buttons to Premium; remove StorePanel | **Not covered.** |
| 8. Upgrades feel okay | **Confirmed, but value may be too strong.** E spent 51% on upgrades and out-earned D 1.9x at matched time. |
| 9. Upgrade images | Cosmetic. Not covered. |
| 10. RecipePanel + discovered-drinks slice | Not covered. |
| 11. Workers stronger than the player | **Confirmed.** In session 2, workers served 306 of 418 customers (73%); overall 306 of 496 (62%). No nerf is indicated. |
| 12. Upgrading Teabag/Icecream without owning the station | **Still present in E.** At 71:03 the player bought Teabag 1 while at index 6 and 8 stations; 225 was wasted. E predates the current server-side gate, so this is the exact pre-fix behavior the gate targets. |

## Run E checks from the pre-launch plan

| Check | Result |
|---|---|
| Multi-session persistence | **Works.** Lifetime, EXP, level, customers, stations, and upgrades all survive the 15h 30m rejoin. The only break is the unlogged +1,000 cash at the boundary. |
| New CSV columns | **Present.** `perfect_cups_served`, `player_customers_served`, `daily_perfect_cups`, `daily_player_customers`, `daily_key`, `group_reward_claimed`, and `feedback_prompted_at` all populate. |
| Player-only counters ignore workers | **Pass.** Session 1: 78 total = 78 player (no workers). Session 2: 418 total = 112 player + 306 worker. `daily_player_customers` ends at 112, so worker-served customers did not raise the player-only counter. |
| Daily rollover | **Pass.** `daily_key` changes from 2026-11-17 to 2026-11-18. Daily counters reset at session 2 start (0/0) and end at 64 perfect / 112 player. Overall totals continue to 108/190. |
| Group reward | **Claimed at 12:30** for 1,000; `group_reward_claimed` goes false -> true. The extra 1,000 at session 2 start is not explained by this flag. |
| Feedback prompt | **Not triggered.** `feedback_prompted_at` stays 0, matching the auto-prompt-off setup. |
| Perfect-cup definition | **Counters work, definition caveat remains.** E logs 108 perfect cups out of 190 player-served customers (56.8%); workers cannot earn them. The plan still calls for confirming whether `status == 3` should mean a full bar. |

Run E covers the admin account only. The planned non-owner group-reward check, the Ranks panel, and the board behavior still need a separate test.

### What E adds

- **Session continuity works, but the boundary cash does not.** Lifetime, EXP, level, customers, and upgrades all survive a 15h 30m rejoin. The +1,000 at the boundary is unlogged and matches the group reward, which was already claimed. Treat this as a duplicate reward or a telemetry gap, not normal progression.
- **Value-first is the fastest free build so far.** Core ingredients to level 5 plus early worker stats produced 24.4k lifetime by 79 minutes, 1.9x Run D at the same active time. E was level 11 and 16 EXP from level 12 when it stopped.
- **Worker #2 is the throughput switch.** Customer rate went 4.12/min before Worker #1, 6.88/min between Worker #1 and Worker #2, and 7.84/min after Worker #2. Workers handled 73% of session 2 customers even though Worker #2 stayed at 2/1/1.
- **The current changes target E's two biggest economy gaps.** The `base x 100` cost change adds 4,175 to the same upgrade list, shrinking the value-first advantage; the station gate blocks the 225 Teabag trap. Both need a validation run on the current build.

---

## My thoughts

### 1. Free-player progression is faster than D, but less balanced

In this dataset, E is the fastest free-player progression on active time so far. It reached level 11 at 68:02 with 18,554 lifetime, while D needed 84:31 and 15,720 to reach level 11. If E's 15.1 EXP/min rate held, level 13 would land around 95:00, roughly 9 minutes ahead of D's 104:01.

That is mostly not because E served more customers per minute - both runs finish at 6.27/min - but because E's ingredient upgrades made each customer worth much more: 14.18 cash/customer for D at 40 minutes vs 25.07 for E; 29.70 vs 49.08 at 79 minutes. The value-first build front-loads income.

It also sharpens the bingeability concern: a 95-minute path to level 13 is below the 7-day x 15-minute total of 105:00 and fits inside a single session. The current `base x 100` price increase is the right lever to test, but one run is not enough to confirm it.

### 2. Stations still fail the "why buy this?" test

E spent 320 on stations (1.3%) and 12,525 on ingredient upgrades (51%). It never bought Teabag (2,500) or Icecream (2,000), despite being level 7-11 with thousands of cash. It even bought a Teabag upgrade without owning the station.

The old `base x 75` ingredient curve is a large part of the problem: core ingredients to level 5 cost 2,325 each, and ice costs 4,650, while a station adds menu breadth only. The current `base x 100` change adds 4,175 to the same upgrade list, which helps, but D's conclusion still stands: stations need value, not just a price cut.

### 3. The plot expansion is still invisible

E never expanded the plot, even though expansion was affordable from 55:02 and cash peaked at 5,478 at 59:32. The player preferred Worker #2 (5,500) and a 5,025 upgrade bundle. If expansion is supposed to matter, it needs a prompt or a real bonus. D's one-time prompt recommendation is still the right fix.

### 4. Register #3 is still unbought

At levels 9-10, with 4,000-5,000 cash multiple times, the player still stayed at 2 registers. E confirms the player will hire a second worker before buying a third register. The data cannot prove Register #3 is bad because it was never tested; moving the register goal or teaching the worker-register synergy is still the right direction.

### 5. The station-ownership gate is the correct fix

E's Teabag 1 purchase at 71:03 is exactly the 225-cash trap D described. The current build adds a server-side ownership check and a UI lock. Validate it in the next run. Also validate the new unlock pacing, because E predates that too.

### 6. Fix the session-boundary cash before the next run

The only new integrity issue is the +1,000 at session 2 start. It is not logged as income, spend, or a purchase; the group reward was already claimed. If this is a rejoin duplication, it gives free cash and distorts every future comparison. Add a join-time reconciliation check or an explicit "bonus cash" log entry.

### 7. Workers remain the real progression system

Worker #2 was left at 2/1/1 while Worker #1 reached 3/2/3, yet workers still served 73% of session 2 customers. That supports D's "workers stronger than the player" conclusion and explains why the player skipped plot and registers: workers plus ingredient value are simply better per dollar. No nerf is needed yet.

### 8. The next run should be a validation run, not another 79-minute tuning run

E already answers the free-player progression question and sets the pre-fix baseline. The current build changes the two biggest levers (upgrade cost and station ownership) and the building unlock pacing. One shorter run on the current build should be enough to confirm that the Teabag trap is closed, that stations become competitive, and that the new unlock pacing is visible to the player.
