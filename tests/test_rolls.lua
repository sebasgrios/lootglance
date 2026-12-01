local addon = {}
assert(loadfile("addon/LootGlance/Rolls.lua"))("LootGlance", addon)
local Rolls = addon.Rolls
local states = { NeedMainSpec = 0, NeedOffSpec = 1, Greed = 3, NoRoll = 4, Pass = 5 }
local link = "|cff0070dd|Hitem:42:0:1|h[Test item]|h|r"
local key = Rolls.itemKey(link)

local grouped = Rolls.snapshot({
  { playerGUID = "one", playerName = "Ada", state = 0 },
  { playerGUID = "one", playerName = "Ada", state = 3 },
  { playerGUID = "two", playerName = "Bea", state = 1 },
  { playerGUID = "three", state = 4 },
  { playerGUID = "four", state = 5 },
  { playerGUID = "five", state = 5, isAutoPass = true },
  { playerGUID = "six", state = 5, isAutoPass = false },
  { playerName = "Missing identity", state = 0 },
}, states, { two = "Bea Stone" })

assert(#grouped.need == 1 and grouped.need[1].name == "Bea Stone")
assert(#grouped.greed == 1 and grouped.greed[1].name == "Ada")
assert(#grouped.pass == 1)

local active = { [10] = { item = key, started = 100 } }
local info = { itemHyperlink = link, startTime = 100.2 }
local id, exact = Rolls.match(active, 4, 5, info)
assert(id == 10 and exact == false)
assert(not Rolls.match(active, 4, 5, { itemHyperlink = link, startTime = 97 }))
assert(not Rolls.match(active, 4, 5, { itemHyperlink = link, startTime = 100, rollID = 99 }))

active[11] = { item = key, started = 100.5 }
assert(not Rolls.match(active, 4, 5, info))
active[10].ambiguous, active[11].ambiguous = true, true
active[11].nativeEncounter, active[11].nativeDrop = 4, 5
id, exact = Rolls.match(active, 4, 5, info)
assert(id == 11 and exact == true)
active[10].nativeEncounter, active[10].nativeDrop = 4, 5
assert(not Rolls.match(active, 4, 5, info))
print("PASS: decisions, timeouts, deduplication and exact or unambiguous roll bindings")
