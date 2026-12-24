-- 1.9.0 balance sliders: recovery per source, calm nights in camps and at fires, stress and wound floors, psi-storm damage.
local T = require("harness")

-- rates in % per 6 game hours
local function pct(rate) return rate * 2160000 end

local function setup(config, w)
	w = w or {}
	config = config or {}
	w.now = 1000
	local actor = { psy_health = 1, health = w.health or 1, id = function() return 0 end, section = function() return "actor" end }
	function actor.has_info() return false end
	function actor.position() return { distance_to_sqr = function() return 0 end } end
	local mcm = T.load_script("stress_mcm", {})
	-- balance values given here count as sliders of "Custom balance"; values without an option replace the fixed ones
	local read = mcm.get_config
	function mcm.get_config(key)
		if config[key] ~= nil then return config[key] end
		return read(key)
	end
	local fire = { campfire = { is_on = function() return w.fire end }, object = { position = function() end } }
	local env = T.load_script("arszi_psy", {
		hit = { telepatic = 4, radiation = 3 }, AC_ID = 0, db = { actor = actor }, printf = function() end, DEV_DEBUG = false,
		clamp = function(v, a, b) return math.max(a, math.min(b, v)) end,
		time_global = function() return w.now end, IsAnomaly = function() return false end,
		GetEvent = function() return false end, level_weathers = { bLevelUnderground = false },
		level = { get_time_hours = function() return w.night and 23 or 12 end, present = function() return false end },
		xr_combat_ignore = { fighting_with_actor_npcs = {} }, is_not_empty = function(t) return next(t) ~= nil end,
		actor_status = { get_satienty = function() return 0 end },
		actor_status_thirst = { get_water_deprivation = function() return 0 end },
		actor_status_sleep = { get_sleep_deprivation = function() return 0 end },
		bind_campfire = { campfires_all = { fire } },
		alife_storage_manager = { get_state = function() return { diff_game = { type = 3 } } end },
		ui_mcm = {}, psy_stress_effects = false,
		stress_mcm = mcm,
	})
	env.is_in_safe_camp = function() return w.camp or false end
	env.is_anomaly_zone_close = function() return false end
	env.is_actor_zombied = function() return false end
	env.is_controller = function() return false end
	env.get_telepatic_protection_booster = function() return w.booster or 0 end
	env.get_telepatic_protection_artefacts = function() return w.artefact or 0 end
	env.get_telepatic_protection_total = function() return 0 end
	env.on_game_load()
	env.update_psy_env_state()
	function w.rate(...) return pct(env.get_psy_health_regeneration(...)) end
	function w.tick(psy, seconds)
		env.set_psy_health(psy)
		env.manage_psy_health(seconds)
		return env.get_psy_health()
	end
	w.env = env
	return w
end

T.test("defaults: day, night, artefact, drug, sleep", function()
	T.near(setup().rate(), -104)
	T.near(setup(nil, { night = true }).rate(), -208)
	T.near(setup(nil, { artefact = 0.165 }).rate(), 0.165 * 21600 * 0.03 - 104)
	T.near(setup(nil, { booster = 0.075 }).rate(), 26 + 0.075 * 86400 * 0.25 - 104)
	T.near(setup().rate(true, true), 39)
end)

T.test("recovery sliders scale only their own source", function()
	local c = { sleep_recovery = 200, artefact_recovery = 100, booster_recovery = 100 }
	T.near(setup(c, { artefact = 0.1 }).rate(), 2160 - 104)
	T.near(setup(c, { booster = 0.1 }).rate(), 26 + 8640 - 104)
	T.near(setup(c, { artefact = 0.1 }).rate(true, true), 78 + 2160)
end)

T.test("night is calm in a camp and at a fire, in both campfire modes", function()
	T.near(setup(nil, { night = true, camp = true, fire = true }).rate(), 26 + 13 * 0.25)
	T.near(setup(nil, { night = true, camp = true }).rate(), -52)
	T.near(setup(nil, { night = true, fire = true }).rate(), -26)
	T.near(setup({ campfire_psy_mode = "regen" }, { night = true, fire = true }).rate(), 180 - 104)
	T.near(setup({ calm_night_stress = 100 }, { night = true, camp = true, fire = true }).rate(), -78)
end)

T.test("wounds stop at 25 %, stress goes on", function()
	local w = setup(nil, { health = 0.5 })
	w.env.set_psy_health(0.5)
	T.near(w.rate(), -104 - 0.25 * 112 * 3.6, 1e-6)
	w.env.set_psy_health(0.25)
	T.near(w.rate(), -104)
	T.near(w.tick(0.26, 600), 0.25)
	T.eq(w.tick(0.25, 600) < 0.25, true)
end)

T.test("wounds alone never go below their floor", function()
	local w = setup({ drain = 0 }, { health = 0.1 })
	local p = 0.3
	for _ = 1, 50 do p = w.tick(p, 600) end
	T.near(p, 0.25)
end)

T.test("stress floor: a long time skip stops there, wounds go on below it", function()
	local w = setup({ stress_floor = 40, wound_floor = 10 }, { health = 0.5 })
	T.near(w.tick(0.401, 600), 0.40)
	T.near(w.tick(0.40, 600), 0.40 - 0.25 * 112 / 600000 * 600, 1e-6)
	T.near(w.tick(0.1001, 600), 0.10)
	T.near(w.tick(0.10, 600), 0.10)
end)

T.test("both floors off: drains to zero", function()
	local w = setup({ stress_floor = 0, wound_floor = 0 }, { health = 0.5 })
	T.near(w.tick(0.001, 600), 0)
end)

T.test("psi-storm slider, live change, hits go below the floors", function()
	local c = {}
	local w = setup(c)
	local function hit(power)
		w.env.set_psy_health(0.2)
		w.env.actor_on_before_hit({ type = 4, power = power, draftsman = w.env.db.actor })
		return 0.2 - w.env.get_psy_health()
	end
	T.near(hit(2), 0.12)
	c.psi_storm_damage = 0
	w.env.apply_sound_config = function() end
	w.env.mcm_reinitialization()
	T.near(hit(2), 0)
end)

return T.run()
