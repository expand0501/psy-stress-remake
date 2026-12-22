-- Psy emitter damage rule of arszi_psy.actor_on_before_hit: marker, slider, difficulty, other psy hits unchanged.
local T = require("harness")

local HIT = { telepatic = 4, radiation = 3 }

-- opts: overhaul (default true), slider (default 50), difficulty type 1-4 (default 3 = x1), follow (difficulty option)
local function setup(opts)
	opts = opts or {}
	local w = { now = 1000 }
	local actor = { id = function() return 0 end, section = function() return "actor" end }
	w.actor = actor
	local antenna = {}
	function antenna.update_psy_hit(self)
		if w.now - self.hit_time > self.hit_freq then self.hit_time = w.now end
		return "ret"
	end
	local mcm = T.load_script("stress_mcm", { ui_mcm = { get = function() end } })
	local config = { telepatic_protection_overhaul = opts.overhaul ~= false, psy_emitter_damage = opts.slider,
		psy_hit_difficulty = opts.follow ~= false }
	local env = T.load_script("arszi_psy", {
		hit = HIT, AC_ID = 0, db = { actor = actor }, printf = function() end,
		clamp = function(v, a, b) return math.max(a, math.min(b, v)) end,
		time_global = function() return w.now end,
		IsAnomaly = function() return false end,
		DEV_DEBUG = false,
		RegisterScriptCallback = function() end,
		sr_psy_antenna = { PsyAntenna = antenna },
		alife_storage_manager = { get_state = function() return { diff_game = { type = opts.difficulty or 3 } } end },
		stress_mcm = { get_config = function(k)
			if config[k] ~= nil then return config[k] end
			return mcm.get_config(k)
		end },
	})
	w.env, w.health = env, 1
	env.is_actor_zombied = function() return false end
	env.is_controller = function() return false end
	env.get_telepatic_protection_total = function() return opts.protection or 0 end
	env.get_psy_health = function() return w.health end
	env.set_psy_health = function(v) w.health = v end
	env.on_game_start()
	w.zone = { hit_time = 0, hit_freq = opts.freq or 100, hit_amplitude = 1, hit_intensity = opts.power or 1, hit_type = opts.hit_type or "wound" }
	function w.fire() return antenna.update_psy_hit(w.zone) end
	function w.hit(power)
		local before = w.health
		local h = { type = 4, power = power, draftsman = actor }
		env.actor_on_before_hit(h)
		T.eq(h.power, 0, "hit power")
		return before - w.health
	end
	return w
end

T.test("emitter hit uses the slider and protection", function()
	local w = setup({ protection = 0.09, slider = 30 })
	T.eq(w.fire(), "ret")
	w.now = w.now + 16
	T.near(w.hit(1), 0.3 * 0.82)
end)

T.test("default slider is 50 %", function()
	local w = setup()
	w.fire()
	T.near(w.hit(1), 0.5)
end)

T.test("a second hit without a new emitter hit keeps 0.06", function()
	local w = setup()
	w.fire() w.hit(1)
	T.near(w.hit(1), 0.06)
end)

T.test("storm hit of another power keeps 0.06, the emitter hit after it is still found", function()
	local w = setup({ power = 0.2 })
	w.fire()
	T.near(w.hit(0.7), 0.7 * 0.06)
	T.near(w.hit(0.2), 0.1)
end)

T.test("an old marker is dropped", function()
	local w = setup()
	w.fire()
	w.now = w.now + 501
	T.near(w.hit(1), 0.06)
end)

T.test("chemical zones and zones that did not fire set no marker", function()
	local w = setup({ hit_type = "chemical" })
	w.fire()
	T.near(w.hit(1), 0.06)
	w = setup({ freq = 5000 })
	w.fire()
	T.near(w.hit(1), 0.06)
end)

T.test("overhaul off: full damage as before, slider ignored", function()
	local w = setup({ overhaul = false, protection = 0.1, slider = 30 })
	w.fire()
	T.near(w.hit(1), 0.9)
end)

T.test("slider 0: no damage", function()
	local w = setup({ slider = 0 })
	w.fire()
	T.near(w.hit(1), 0)
end)

T.test("difficulty applies once, whichever script runs first", function()
	local w = setup({ difficulty = 1 })
	w.fire()
	T.near(w.hit(1), 0.5 * 0.65)
	w.health, w.now = 1, w.now + 200
	w.fire()
	w.env.note_balancer_psy_hit()
	T.near(w.hit(0.65), 0.5 * 0.65)
end)

T.test("difficulty option off: balancer scaling is taken back", function()
	local w = setup({ difficulty = 1, follow = false })
	w.fire()
	w.env.note_balancer_psy_hit()
	T.near(w.hit(0.65), 0.5)
end)

return T.run()
