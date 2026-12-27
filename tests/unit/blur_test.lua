-- 2.1.0 blur pulses (psy_stress_effects.stress_blur_update): stages, pauses, sleep, strength 0.
local T = require("harness")

local function setup(strength)
	local w = { now = 1000, stage = 0, psy = 1, added = {}, factor = nil, on = false, infos = {} }
	local actor = { alive = function() return not w.dead end, has_info = function(_, i) return w.infos[i] or false end }
	w.env = T.load_script("psy_stress_effects", {
		db = { actor = actor }, time_global = function() return w.now end, printf = function() end,
		clamp = function(v, a, b) return math.max(a, math.min(b, v)) end,
		RemoveTimeEvent = function() end, RegisterScriptCallback = function(name, f) if name == "actor_on_first_update" then w.start = f end end,
		stress_mcm = { get_config = function(key) return key == "blur_strength" and (strength or 100) or key == "severe_threshold" and 25 or 1 end },
		arszi_psy = { get_stress_stage = function() return w.stage end, get_psy_health = function() return w.psy end },
		level = {
			add_pp_effector = function() w.on = true w.added[#w.added + 1] = w.now end,
			remove_pp_effector = function() w.on = false end,
			set_pp_effector_factor = function(_, f) w.factor = f end,
		},
	})
	w.env.on_game_start()
	w.start()
	function w.run(ms, seen)
		for _ = 1, ms / 100 do
			w.now = w.now + 100
			w.env.stress_blur_update()
			if seen then seen() end
		end
	end
	return w
end

T.test("calm: no blur", function()
	local w = setup()
	w.run(200000)
	T.eq(#w.added, 0)
end)

T.test("each stage: pauses, length and strength", function()
	for i, c in ipairs({ { 1, 0.5, 60, 90, 0.6, 900 }, { 2, 0.3, 35, 60, 0.8, 1200 }, { 2, 0.2, 20, 35, 1, 1500 } }) do
		local w = setup()
		w.stage, w.psy = c[1], c[2]
		local on_ms, total = 0, 1200000
		w.run(total, function() if w.on then on_ms = on_ms + 100 end end)
		T.near(w.factor, c[5], 1e-9)
		for k = 2, #w.added do
			local pause = (w.added[k] - w.added[k - 1]) / 1000
			T.eq(pause >= c[3] and pause <= c[4] + 1.1, true, "stage " .. i .. " pause " .. pause)
		end
		T.near(on_ms / #w.added, c[6], 110)
	end
end)

T.test("a deeper stage starts with a pulse, at least 20 s after the last one", function()
	local w = setup()
	w.run(30000)
	w.stage, w.psy = 1, 0.55
	w.run(1100)
	T.eq(#w.added, 1)
	w.stage, w.psy = 2, 0.35
	w.run(15000)
	T.eq(#w.added, 1)
	w.run(6000)
	T.eq(#w.added, 2)
end)

T.test("sleep, death, strength 0 and calming down: none, a running pulse ends", function()
	local w = setup()
	w.run(30000)
	w.stage, w.psy = 2, 0.2
	w.run(1100)
	T.eq(w.on, true)
	w.infos.sleep_active = true
	w.run(100000)
	T.eq(#w.added, 1)
	T.eq(w.on, false)
	w.infos.sleep_active, w.dead = nil, true
	w.run(100000)
	T.eq(#w.added, 1)
	local off = setup(0)
	off.stage, off.psy = 2, 0.2
	off.run(100000)
	T.eq(#off.added, 0)
end)

return T.run()
