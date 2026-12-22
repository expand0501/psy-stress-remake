-- End of the psy death scene (arszi_psy.manage_zombification): an immune player survives with psy health above 0.
local T = require("harness")

local function setup(immune)
	local w = { psy = 0, killed = 0, input = 0 }
	local actor = { psy_health = 1, health = 1 }
	function actor.character_community() return "actor_stalker" end
	function actor.has_info() return false end
	function actor.is_talking() return false end
	function actor.kill() w.killed = w.killed + 1 end
	local mcm = T.load_script("stress_mcm", { ui_mcm = { get = function() end } })
	local env = T.load_script("arszi_psy", {
		db = { actor = actor }, printf = function() end, DEV_DEBUG = false,
		clamp = function(v, a, b) return math.max(a, math.min(b, v)) end,
		level = { add_pp_effector = function() end, remove_pp_effector = function() end,
			disable_input = function() w.input = w.input - 1 end, enable_input = function() w.input = w.input + 1 end },
		game = { translate_string = function(s) return s end },
		actor_menu = { is_hud_free = function() return true end, set_msg = function(_, s) w.msg = s end },
		aaa_revival_system = false, psy_stress_effects = false,
		level_environment = { is_actor_immune = function() return immune end },
		stress_mcm = { get_config = function(k)
			if k == "zombfication_enabled" then return false end
			return mcm.get_config(k)
		end },
	})
	w.env = env
	env.on_game_load()
	env.set_psy_health(0)
	function w.scene()
		for _ = 1, 25 do env.manage_zombification() end
	end
	return w
end

T.test("immune player: not killed, psy health 10 %, no death message, input released", function()
	local w = setup(true)
	w.scene()
	T.eq(w.killed, 0)
	T.near(w.env.get_psy_health(), 0.10)
	T.eq(w.msg, nil)
	T.eq(w.input, 0)
end)

T.test("immune player: a second psy death starts a new scene", function()
	local w = setup(true)
	w.scene()
	w.env.manage_zombification()
	w.env.set_psy_health(0)
	w.env.manage_zombification()
	T.eq(w.env.get_stress_stage(), 8)
	w.scene()
	T.near(w.env.get_psy_health(), 0.10)
	T.eq(w.input, 0)
end)

T.test("other players die as before", function()
	local w = setup(false)
	w.scene()
	T.eq(w.killed, 1)
	T.eq(w.msg, "st_psy_death_scene")
	T.eq(w.env.get_psy_health(), 0)
end)

return T.run()
