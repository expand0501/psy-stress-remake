-- 1.11.0 settings: presets, "Custom balance", fixed values, the emission drain switch, settings moved from 1.10.0.
-- The MCM page itself (hidden sliders, clicks, Default) is tested with MCM's own code: tools\lua-test\mcm_balance_test.lua.
local T = require("harness")

-- store: axr_options.ltx as a table of typed values
local function setup(store)
	store = store or {}
	local w = { store = store, saves = 0 }
	local built, page = false, nil
	local config = {
		r_value = function(_, _, k) return store[k] end,
		w_value = function(_, _, k, v) store[k] = v end,
		save = function() w.saves = w.saves + 1 end,
	}
	local mcm = {}
	mcm.get = function(path)
		if not built then
			built, page = true, {}
			for _, p in ipairs(w.env.on_mcm_load().gr) do
				for _, o in ipairs(p.gr) do if o.def ~= nil then page["psy_stress/" .. p.id .. "/" .. o.id] = o end end
			end
		end
		if not page[path] then error("bad path " .. path) end
		if store[path] == nil then return page[path].def end
		return store[path]
	end
	w.env = T.load_script("stress_mcm", { ui_mcm = mcm, axr_main = { config = config }, printf = function() end,
		RegisterScriptCallback = function() end, clamp = function(v, a, b) return math.max(a, math.min(b, v)) end })
	w.get = w.env.get_config
	return w
end
local MAIN, FX = "psy_stress/main/", "psy_stress/effects/"

T.test("Normal = the defaults of 1.10.0", function()
	local w = setup()
	local old = { drain = 104, stress_floor = 0, wounded_stress = 112, wound_floor = 25, hit_stress = 22.4, controller_damage_multiplier = 50,
		psy_anomaly_damage = 35, psy_emitter_damage = 50, psi_storm_damage = 6, emission_drain = 0, psi_storm_drain = 0, cover_blocking = 75,
		regen = 26, sleep_recovery = 100, artefact_recovery = 3, booster_recovery = 25, campfire_regen = 5, coping_guitar = 8, coping_cat = 5,
		safe_camp_stress_reduction = 50, campfire_stress_reduction = 75, nighttime_stress_increase = 100, ungerground_stress_increase = 33,
		combat_stress_increase = 66, nightmare_chance = 100, nightmare_recovery = 75, stamina_penalty_stage_1 = 10, stamina_penalty_stage_2 = 25,
		calm_night_stress = 0, coping_tv = 50, coping_campfire_company = 25, coping_cooldown_hours = 1, zombfication_chance = 50,
		safe_distance_to_camp = 35, campfire_distance = 15, danger_distance_static_anomaly = 30, controller_damage_max_distance = 50,
		emission_cover_stress_reduction = 125, surge_stress_increase = 66, azone_close_stress_increase = 50, anomaly_sense_stress_increase = 50,
		hunger_stress_increase = 10, thirst_stress_increase = 10, sleepness_stress_increase = 10, stage_1 = 60, severe_threshold = 25 }
	for k, v in pairs(old) do T.near(w.get(k), v, 1e-9, k) end
end)

T.test("presets decide, saved sliders only with Custom balance", function()
	local s = { [MAIN .. "balance"] = "hard", [MAIN .. "drain"] = 7 }
	local w = setup(s)
	T.eq(w.get("drain"), 130)
	T.near(w.get("stamina_penalty_stage_1"), 16)
	s[MAIN .. "balance"] = "easy"
	T.eq(w.get("safe_camp_stress_reduction"), 125)
	T.near(w.get("stamina_penalty_stage_1"), 6)
	s[MAIN .. "custom_balance"] = true
	T.eq(w.get("drain"), 7)
	s[MAIN .. "balance"] = "gone"
	s[MAIN .. "custom_balance"] = false
	T.eq(w.get("drain"), 104, "unknown preset name")
end)

T.test("emission drain follows its switch, in presets and in Custom balance", function()
	local s = { [MAIN .. "balance"] = "hard" }
	local w = setup(s)
	T.eq(w.get("emission_drain"), 0)
	s[MAIN .. "event_drain_enabled"] = true
	T.eq(w.get("emission_drain"), 60)
	T.eq(w.get("psi_storm_drain"), 60)
	s[MAIN .. "custom_balance"], s[MAIN .. "psi_storm_drain"] = true, 5
	T.eq(w.get("psi_storm_drain"), 5)
end)

T.test("settings of 1.10.0 move once, false and list values too", function()
	local s = { ["psy_stress/phantoms_enabled"] = false, ["psy_stress/blur_strength"] = 35, ["psy_stress/npc_notice_from_stage"] = 1,
		["psy_stress/campfire_psy_mode"] = "regen", ["psy_stress/drain"] = 500, ["psy_stress/emission_drain"] = 0 }
	local w = setup(s)
	T.eq(w.get("phantoms_enabled"), false)
	T.eq(w.get("blur_strength"), 35)
	T.eq(w.get("npc_notice_from_stage"), 1)
	T.eq(w.get("campfire_psy_mode"), "regen")
	T.eq(w.get("drain"), 104, "old slider without Custom balance")
	T.eq(s[MAIN .. "drain"], 200, "limited to the slider")
	T.eq(s[MAIN .. "emission_drain"], nil, "old 0 = off is not a drain amount")
	T.eq(w.saves, 2, "one save per page")
	s[FX .. "blur_strength"] = 80
	local again = setup(s)
	T.eq(again.get("blur_strength"), 80, "a later choice is kept")
	T.eq(again.saves, 0)
end)

T.test("every option of 1.10.0 still has a value; no option is on both pages", function()
	local w, seen = setup(), {}
	for _, p in ipairs(w.env.on_mcm_load().gr) do
		for _, o in ipairs(p.gr) do
			if o.def ~= nil then
				T.eq(seen[o.id], nil, o.id .. " twice")
				seen[o.id] = true
				T.ok(w.get(o.id) ~= nil, o.id)
			end
		end
	end
end)

return T.run()
