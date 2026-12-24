-- emission / psi-storm drain: share per event, cover score from Dynamic Emission Cover, psy protection, calm places.
local T = require("harness")

-- rates in % per 6 game hours
local function pct(rate) return rate * 2160000 end
local function full(share, seconds) return share / (seconds * 10) * 2160000 end

local function dec_mod(score)
	local ray_table = { 1, 2, 3, 4 }
	local points_table = { score, score, score, score }
	return { actor_on_update = function() return ray_table, points_table end }
end

local function setup(config, w)
	w = w or {}
	local actor = { psy_health = 1, health = 1, id = function() return 0 end, section = function() return "actor" end }
	function actor.has_info() return false end
	function actor.position() return { distance_to_sqr = function() return 0 end } end
	local mcm = T.load_script("stress_mcm", {})
	local read = mcm.get_config
	function mcm.get_config(key)
		if config and config[key] ~= nil then return config[key] end
		return read(key)
	end
	local env = T.load_script("arszi_psy", {
		hit = { telepatic = 4, radiation = 3 }, AC_ID = 0, db = { actor = actor }, printf = function() end, DEV_DEBUG = false,
		clamp = function(v, a, b) return math.max(a, math.min(b, v)) end,
		time_global = function() return 1000 end, IsAnomaly = function() return false end,
		GetEvent = function(name) return name == w.event end, level_weathers = { bLevelUnderground = w.underground or false },
		level = { get_time_hours = function() return 12 end, present = function() return false end, get_time_factor = function() return 10 end },
		xr_combat_ignore = { fighting_with_actor_npcs = {} }, is_not_empty = function(t) return next(t) ~= nil end,
		actor_status = { get_satienty = function() return 0 end },
		actor_status_thirst = { get_water_deprivation = function() return 0 end },
		actor_status_sleep = { get_sleep_deprivation = function() return 0 end },
		bind_campfire = { campfires_all = {} },
		ui_mcm = {}, psy_stress_effects = false, stress_mcm = mcm,
		surge_manager = false, psi_storm_manager = false,
		dynamic_emission_cover_mcm = w.cover and dec_mod(w.cover) or false,
	})
	env.is_in_safe_camp = function() return w.camp or false end
	env.is_anomaly_zone_close = function() return false end
	env.get_telepatic_protection_booster = function() return w.booster or 0 end
	env.get_telepatic_protection_artefacts = function() return 0 end
	env.get_telepatic_protection_total = function() return w.protection or 0 end
	env.on_game_load()
	env.update_psy_env_state()
	return env
end

local on = { emission_drain = 20, psi_storm_drain = 10, surge_stress_increase = 0, emission_cover_stress_reduction = 0 }
local function drain(w, config)
	local c = {}
	for k, v in pairs(on) do c[k] = v end
	for k, v in pairs(config or {}) do c[k] = v end
	return setup(c, w).get_event_drain() * 2160000
end

T.test("off by default", function()
	T.near(setup(nil, { event = "surge" }).get_event_drain(), 0)
end)

T.test("share per event, none without an event or underground", function()
	T.near(drain({ event = "surge" }), full(0.2, 216))
	T.near(drain({ event = "psi_storm" }), full(0.1, 103))
	T.near(drain({}), 0)
	T.near(drain({ event = "surge", underground = true }), 0)
end)

T.test("cover and psy protection", function()
	T.near(drain({ event = "surge", cover = 1 }), full(0.2 * 0.25, 216))
	T.near(drain({ event = "surge", cover = 0.4 }), full(0.2 * 0.7, 216))
	T.near(drain({ event = "surge", cover = 1.05 }, { cover_blocking = 100 }), 0)
	T.near(drain({ event = "surge", cover = 1 }, { cover_blocking = 0 }), full(0.2, 216))
	T.near(drain({ event = "surge", protection = 0.25 }), full(0.1, 216))
	T.near(drain({ event = "surge", protection = 0.25 }, { telepatic_protection_overhaul = false }), full(0.2, 216))
end)

T.test("a camp doesn't cancel it, a psy drug still works, the stress floor stops it", function()
	local c = { emission_drain = 20, safe_camp_stress_reduction = 200 }
	local camp = setup(c, { event = "surge", camp = true })
	T.near(pct(camp.get_psy_health_regeneration()), -full(0.2, 216))
	local drug = setup(c, { event = "surge", camp = true, booster = 0.1 })
	T.eq(pct(drug.get_psy_health_regeneration()) > 0, true)
	local floor = setup({ emission_drain = 20, stress_floor = 40, safe_camp_stress_reduction = 200 }, { event = "surge", camp = true })
	floor.set_psy_health(0.4)
	T.near(floor.get_psy_health_regeneration(), 0)
end)

return T.run()
