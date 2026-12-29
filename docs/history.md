# Psy Stress Remake: history

Version notes, build progress, test runs and regression plans, moved from `CLAUDE.md` on 2026-12-08.
New entries: a dated section at the end. Read only when a task needs the past.

## Open items and test log (until 1.7.2)
- **1.6.0 NPCs notice + 1.7.0 (2026-12-02), built, autotested, not yet played by Expand.** Zips `dist\old\psy-stress-remake\Psy_Stress_Remake_by_Expand_1.6.0.zip`,
  `dist\current\Psy_Stress_Remake_by_Expand_1.7.0.zip`. Not committed, no GitHub Release (ask first). 1.7.0: `manage_psy_health()` without a time (Perk-Based
  Artefacts' Signet / Chain extra ticks) only applies a positive rate; `find_lit_campfire` walks every `bind_campfire.campfires_all` entry (same reach as
  vanilla: squared distance + 4) for any lit one; radiation hits give no hit stress (hit type remembered in `actor_on_before_hit` for 200 ms, or a
  source section with `radioactive` / `zone_radiation`; option `hit_stress_radiation`, default off); non-anomaly psy hits x G.A.M.M.A. difficulty
  (0.65 / 0.8 / 1.0 / 1.2 from `alife_storage_manager.get_state().diff_game.type`, option `psy_hit_difficulty`, default on; **verified** before: our
  `actor_on_before_hit` runs before the balancer's, so these hits never got the factor). New runner file `zzz_claude_autotest_psy2.script`
  (scenarios `npc_basics`, `npc_groups`, `npc_notice`, `npc_companion`, `pba_ticks`, `campfire_lookup`, `hit_rules`, `perf`), all tests on the 1.7.0 `src`
  through the live link. Runs: `20261202-021354` (profile `Claude Test`, save `claude_test`, QUARK): 10 of 12 PASS, `pba_ticks` / `hit_rules` failed
  only on log-line checks (runner bugs, **verified**: the extra-tick line is written only on the throttled debug tick; the radiation line has no "psy" for
  the runner's printf filter); `20261202-021942` (profile `G.A.M.M.A`, save `claude_test2`, `-Isolated`): 11 of 12 PASS, `logic`'s `sleep` failed on a
  runner bug (**verified**: the effects' fallback nightmare roll at psy 0.3 scales the sleep recovery x0.75: 0.310 vs 0.313; passed on 1.5.0 by chance;
  runner now turns nightmares off there); re-run `20261202-022425` (`Claude Test`): `logic` 61, `pba_ticks` 7, `hit_rules` 13, `npc_notice` 23,
  `npc_companion` 12, all PASS. Lua errors: ours 0 in all three; G.A.M.M.A run only the known base GAMMA `mags_patches`, `zz_ui_inventory_better_stats_bars`.
  0 FATAL. **Verified**: a real dialog opened with `run_talk_dialog` shows the line (caption = NPC name, icon = portrait) after 0.3 s, cooldown / chance 0 /
  calm / stage option / severe / enemy / option off behave; companion comment 0.5 s after stage 2, then the 3 h cooldown; PBA's `manage_psy_health`
  upvalue is ours; real campfires: an unlit one at ~2 m and a lit one at 7 m count as lit (vanilla returned the lit one in that order, so the old
  bug was not reproduced in game, only with stand-in lists); psy hit x0.65 at difficulty 1; real engine psy hit at difficulty 3 = formula.
  Perf (os.clock, 500 calls): env refresh 16 us on Cordon (46 campfires, 8 stalkers within 100 m), 4 us on Trucks Cemetery; regeneration 2 us; tick
  2-4 us. Not covered: Russian text in game (file checked only), how the dialog line / PDA comment look, the Signet / Chain items themselves (test
  characters have none), a real radiation field, real controllers / psi-storms with the new factor, a long session in a crowded base.
- **Negative artefact psy protection fix (in 1.5.0, 2026-12-02, player report on 1.0.4)**: "basic psy regeneration 100 drains
  like crazy, 0 regenerates fast". Cause (**verified** in code): `get_psy_health_regeneration` used the belt's summed
  `telepatic_immunity` (negative for many GAMMA artefacts, e.g. -0.123 = ~25x the basic drain) x `psy_regen_ratio` (slider / 26).
  Base GAMMA Psy rework clamps that term at 0 (**verified** `gamma-main`); ours never did (since 0.8.3). Fix: `math.max(.., 0)`,
  Expand's choice. "0 regenerates fast" is **unknown** (at 0 only campfire regen mode can add psy). Repro: belt an artefact with
  negative psy protection (GAMMA final values: Ice -0.13, Medusa / Glass -0.069; Gravi is 0), slider 26 vs 100: before the fix
  psy falls, faster at 100. Autotest (profile `Claude Test`, live link = 1.5.0 `src`, save `claude_test`, QUARK): run
  `20261202-012300` `basics` 17, `logic` 61, `live` 6 PASS; `neg_artefact` and `sandbox_fix` failed on runner bugs only
  (tolerance ignored wound stress from af_ice lowering health; `src_version` hard-coded 1.0.3), fixed; re-run `20261202-012633`
  `neg_artefact` 19, `sandbox_fix` 12 PASS. 0 Lua errors, 0 FATAL. **Verified**: af_ice alone on the belt (sum -0.043, part
  condition) gives exactly the empty-belt rate at slider 26 and 100; 60 game s at slider 100 changed psy -0.00293 (clamped
  expectation -0.00291, the old code -0.105). Runner's own formulas in `logic` / `live` / `sleep_noinfo` / `sandbox_fix` now clamp too.
  "0 regenerates fast": scenario `regen_zero` (run `20261202-013402`, 11 PASS): at slider 0 the mod's rate is never positive
  (stressed, night, cover, camp, campfire, all calm, asleep = 0; campfire regen mode uses its own slider); live 60 game s at 0
  psy -0.00226, all of it the mod's own tick, nothing else wrote psy (test belt af_kevlar, af_eye, hide_boar). **Verified**:
  our code can't regenerate at 0. **Inference** for the player: another source, e.g. Perk-Based Artefacts (base GAMMA) adds
  psy directly (Lucifer, Scar) or runs our `manage_psy_health` 3x per Signet near a lit campfire / 2x per Chain (read in its
  code, not tested: the test character has none of them). Ask the player for the belt and a log with psy debug on.
- **1.5.0 coping, real paths (2026-12-02)**: run `20261202-013402` + re-run `20261202-013758` (profile `Claude Test`, live link,
  save `claude_test`): `coping_guitar_real` 5 (guitar_a via the inventory use functor `guitar_anim.play_guitar_anim`, real song
  38 s, +0.080, input locked and given back), `coping_cat_real` 6 (Hideout Furniture `use_callback_simple` = the use key path,
  +0.050; radial menu `use_callback` right after = cooldown), `coping_tv_load` 6 (TV placed, saved, loaded: indexed after the
  load, calming 0.5; the inference "wrapper installed before objects bind" is now **verified**), `coping_campfire_real` 10 (real
  `campfire` zone spawned like Placeable Campfires, lit via its bind_campfire binder; a squad recruited with
  `dialogs_axr_companion.become_actor_companion`: calming 0.25, 0 with the fire out). The first campfire run failed only because
  the runner lit it with the game object's `turn_on` (no effect); lit through the binder it passes. 0 Lua errors, 0 FATAL.
  Known limit (original logic, not seen in tests): vanilla `get_nearby_campfire` returns the first campfire in range, lit or not,
  so an unlit campfire listed first could hide a lit one nearby.
- **1.5.0 in profile `G.A.M.M.A` (2026-12-02)**: Expand disabled 1.0.2 and enabled the live link there. Run `20261202-014257`
  (save `claude_test2`, `-Isolated`, QUARK): `basics` 16, `logic` 61, `live` 6, `neg_artefact` 13, `sandbox_fix` 12, `coping_basics` 25,
  `coping_guitar_real` 5 (song 56 s, +0.080), `coping_cat_real` 6, `coping_campfire_real` 10 (two unlit level campfires at 12.8 / 20 m,
  ours listed first), `regen_zero` 11: all PASS, 0 FATAL. Skips: `neg_on_belt` (the new-game character has no belt slot, af_ice
  could not go on the belt: the stubbed formula part passed, the real-belt part ran only in `Claude Test`), TV hook (Functional TV
  not in base GAMMA, expected). Lua errors: only the 4 known base GAMMA ones (`a_faction_prices`, `mags_patches`,
  `zz_ui_inventory_better_stats_bars`, `zzz_mspizza_godis_zoomcalc`), none of ours. `regen_zero` there: empty belt, psy falls at
  slider 0 and 100 (stressed), nothing but our tick writes psy. After the tests MO2 stays on profile `G.A.M.M.A`.
- **1.5.0 coping habits (2026-12-01), released 2026-12-02**: commit `ace9aea`, tag `v1.5.0`, GitHub Release v1.5.0 (Latest; notes
  list 1.1.0-1.4.0 too, never released separately). Zip `dist\current\Psy_Stress_Remake_by_Expand_1.5.0.zip` with the artefact fix
  above. Autotested only (real paths included, both profiles); not played by Expand before the release. Run
  `20261202-010628` (profile `Claude Test`, live link, save `claude_test`, QUARK): `coping_basics` 26, `coping_music` 8, `coping_cat` 5,
  `coping_tv` 9, `coping_campfire` 6, `coping_save` 2; all PASS, 0 Lua errors, 0 FATAL. **Verified**: song +0.080 / +0.120 with a
  companion / slider 20 = +0.200, cooldown also after a save and load, cat +0.050 on a spawned cat, a spawned TV gets indexed and
  calms 0.5 (neutral stress multiplier 0.500), campfire + companion 0.25. Not covered: a TV already placed when a save loads
  (the test TV was spawned after the load), the real guitar item use (input lock / sound / timers were stubbed), the real
  cat interaction key, a real campfire and a recruited companion, profile `G.A.M.M.A`.
  Reading as rest shipped in 1.1.0.
  Rewards (psy once, cooldown `coping_cooldown_hours` in game hours, saved in m_data `psy_stress_effects` v1 as CTime tables):
  guitar/harmonica song played to the end (wraps `guitar_anim.play_guitar` / `holster_guitar`, called by name in their module;
  < 10 s = nothing; +50 % with a companion within 15 m), hideout cat (wraps `bind_hideout_cat.toggle_hideout_cat`, Hideout
  Furniture resolves `ui_on_interaction` through `_G` per call, **verified** `bind_hf_base.get_function_from_field`; reward only
  for section `placeable_hideout_cat`). Calming (stress multiplier, like a campfire): new `arszi_psy.set_coping_calming` term in
  `get_stress_multiplier`, sent once per second by `coping_update`: TV on within 6 m (TV ids indexed by wrapping
  `bind_furniture_tv.init`; its own TV list is a local), lit campfire (`arszi_psy.is_campfire_lit_near`, both campfire modes) with a
  companion (`axr_companions.non_task_companions`) within 15 m. Off in combat. Base GAMMA 0.9.5 ships Guitar Animation and Hideout
  Cat (**verified** modlist); the TV mod only Expand's build. Vanilla guitar gives no psy (**verified** `items_anim.ltx`).
  Inference to prove: the binder wrapper is installed before TV objects bind (on_game_start before level objects).
- **1.4.0 shaking hands (2026-12-01), built (`dist\current\Psy_Stress_Remake_by_Expand_1.4.0.zip`), autotested, confirmed
  working in game by Expand 2026-12-01; committed and tagged `v1.4.0`**. GitHub Release not published (ask first). Decision (Expand): our own tremor `.anm`,
  no reuse of lizzardman's files. The camera also uses our own anm (vanilla `camera_effects` files live in the .db archives
  and can't be checked here). Engine facts (**verified** in xray-monolith): a missing `.anm` is a FATAL (the mod checks
  `$game_anims$` first); HUD layers are found by name, `power` scales rotation and offset, stop fades out in 0.4 s; the
  player_hud is rebuilt with every level, the effector with the actor, so net_destroy only resets state. mod-check 0 errors,
  ALAO nothing new. New autotest scenarios `shake_basics`, `shake_stages`, `shake_aim`, `shake_stop` (README).
  Run `20261201-010247` (profile `Claude Test`, live link = `src\gamedata`, save `claude_test`, QUARK): `shake_basics` 16,
  `shake_stages` 25, `shake_aim` 6, `shake_stop` 7; all PASS, 0 Lua errors, 0 FATAL. The engine loaded both generated `.anm`
  files (no FATAL). **Verified**: hands x2 alone change `device().cam_dir` by 0.00000 in 2 s, the camera shake by 0.00378;
  engine effector factor follows the strength slider (0.5); Weapon Inertia Expanded's noise layer still plays after ours
  stops. Not tested: default GAMMA engine, profile `G.A.M.M.A`, real death (only the code path), level change. For Expand's eyes: how
  the tremor looks per stage, with and without 3DSS, ADS; whether 1.6 at severe is too much.
- **Test setup moves to a live link (2026-11-30)**: until now the workspace build ran in profile `Claude Test` as
  copies in `tools\autotest\mod\gamedata` (`arszi_psy`, `psy_stress_effects`, `psy_stress_dao_patch`,
  `psy_stress_dogma_patch`, `psy_stress_gamma_hit_patch`, `stress_mcm`, `st_psy_stress_mcm.xml` eng+rus). **Don't
  copy files there any more** (skill `gamma-autotest`). Steps: Expand runs `tools\link-mod.ps1 -Mod psy-stress-remake
  -Apply` and enables `Psy Stress Remake (Claude live)` in `Claude Test`; then (with Expand's OK) the 8 copies are
  removed from `tools\autotest\mod\gamedata`, and `link-mod.ps1 -Mod psy-stress-remake` must show no `Claude Autotest`
  entry. Until then those copies are what the tests load: keep them equal to `src`.
  **Done 2026-11-30**: `Psy Stress Remake (Claude live)` exists and is enabled in `Claude Test` (its gamedata = this
  `src\gamedata`, checked with a diff); the copies in `tools\autotest\mod\gamedata` are gone. The 1.3.0 runs below
  still used the copies (equal to `src` then). From now on tests load the live link only; Claude never installs into
  `F:\GAMMA`.
- **1.3.0 (2026-11-30), breathing + stamina, built, autotested, not yet checked by Expand**:
  `dist\current\Psy_Stress_Remake_by_Expand_1.3.0.zip`, not installed; tested as copies in `Claude Autotest` (top of
  profile `Claude Test`, 1.0.2 disabled), save `claude_test`, QUARK. Runs `20261130-223731` (7 scenarios),
  `20261130-224447`, `20261130-230619` (re-runs after runner fixes). Final: `basics` 17, `fx_basics` 21, `body_basics` 18,
  `fake_rate` 7, `nightmare_sleep` 7, `stamina_regen` 3, `breathing` 4; all PASS, 0 Lua errors, 0 FATAL.
  Measured: stage 2 stamina regen = 0.812 x calm (25 % penalty expected 0.75; within 0.62-0.88). Something outside the mod
  drains 0.035 stamina in 2.5 s at full stamina while calm too; the mod took back 0.000 of a direct 0.65 jump (**verified**,
  runner wrapper on `stamina_clawback`). The 3 earlier FAILs were runner bugs (**verified**): the `"stress breathing"` pattern
  also matched the "silent: ..." lines; the profile has the game option breathing sound **off** and the test character wears
  a mask, so breathing was correctly silent (runner now stubs the option on and sets `breathing_mute_with_mask` off in
  memory); `direct_set_kept` lacked the calm control. For Expand's ears: breathing volume, how the inhale/exhale pairs and
  the pauses sound, whether stage 1 vs stage 2 files differ enough; the feel of slower stamina regen. Not tested: the
  Voiced Actor "voice" block, the "moving" block, base profile `G.A.M.M.A`.
- **1.2.0 (2026-11-30), fake sounds, built, autotested, not yet heard by Expand**: `dist\current\Psy_Stress_Remake_by_Expand_1.2.0.zip`.
  NPCs can't hear them: one-argument `sound_object` = game type 0, dropped before AI hearing (**verified** engine
  `SoundRender_Emitter.cpp:81`, and in game: a stalker 3 m from three of the sounds got no danger, no enemy). Installed by Claude (Expand's OK) as
  MO2 mod `Psy_Stress_Remake_by_Expand_1.2.0`, top of profile `Claude Test` (Expand had removed the 1.0.3 / 1.1.0 folders; backup
  `reports\modlist-Claude-Test-before-1.2.0.txt`). Run `20261130-221345` (save `claude_test`, QUARK): `basics` 17, `fx_basics` 21,
  `fake_files` 14 (all 163 candidate files exist: steps 14, bushes 6, spooks 37, shots 37, mutants 40, below 29), `fake_rate` 7 (per simulated
  hour: stage 2 = 20, stage 1 = 9, calm 0, x2 = 30, off / frequency 0 = 0, menu / combat pause 0), `fake_play` 5, `nightmare_sleep` 7,
  `reading_rest` 6; all PASS, 0 Lua errors, 0 FATAL. For Expand's ears: volume, choice of files, whether the steps sound like someone
  coming closer, distances (6-30 m), feel over a longer stretch at low psy. Not tested: underground plays (only file existence), camp pause.
- **1.1.0 (2026-11-30), built, autotested, not yet checked by Expand**: `dist\current\Psy_Stress_Remake_by_Expand_1.1.0.zip`, installed by
  Claude (Expand's OK) as MO2 mod `Psy_Stress_Remake_by_Expand_1.1.0`, enabled in profile `Claude Test` only (1.0.3 disabled there; modlist
  backup `reports\modlist-Claude-Test-before-1.1.0.txt`). New autotest scenarios `fx_basics`, `nightmare_sleep`, `nightmare_rules`,
  `reading_rest` (direct calls, no real sleep dialog, no save written). Run `20261130-215609` (save `claude_test`, QUARK engine): `basics`
  17/17, `fx_basics` 21/21, `nightmare_sleep` 7/7 (8 h -> 5 h, wake-up flash 5611 seen), `nightmare_rules` 11/11 (forced 6 h -> 4 h with
  the option, psy loss 0.300 -> 0.255), `reading_rest` 6/6 (log `reading: 120 min counted as rest, psy +2.981` = sleep rate x 7200 s),
  `time_skip` 3/3; 0 Lua errors, 0 FATAL. MCM file afterwards: only the 9 new defaults added (MCM writes them on start). Weak spot: the test
  character's artefact regen fills psy to 1.0, so `recovery_x075` / `reading_restores` compare capped values; the x0.75 factor is proven by
  the log line only. Not covered automatically: the real sleep dialog / Sleep Animation flow (wake-up timing after the
  get-up animation, message overwrite), how the jolt/flash/heartbeat look and sound, base GAMMA profile `G.A.M.M.A` (Sleep Balance
  wins there, Sleep Animation off). Runner fix in the same step: its printf capture now reads `printf("%s", text)` lines (1.0.4 log
  format), so `time_skip`'s `skip_logged` check works again on 1.0.4+.
- **1.0.3 (2026-11-30), player report**: full psy, sleep 1 h or fast travel -> zombie / death, even on Uneasy / Steady. Player log:
  `[SLEEP_PATCH] Generic Map Zone Detected ...` then `Psy health restored from sleeeping: -10` (**verified**). A negative sleep value is only
  possible with the awake rate, so that player's sleep mod (source unknown, not in `F:\GAMMA\mods` or `D:\Gamma Files`; it also prints
  `Sleepie time for` / `Adjusted hours`) sends `actor_on_sleep` after `actor_is_sleeping` is gone (**inference** from the code; base GAMMA's
  `ui_sleep_dialog.dream_callback` sends it while the info is set, **verified**). Fast travel (`level.change_game_time`) while awake applied
  hours of drain in one tick (**verified** in code). Fix: `actor_on_sleep` uses `get_psy_health_regeneration(true)` (new optional arg; rate
  below 0 -> 0, hours clamped 0-24); `manage_psy_health` caps a negative change over a jump > 600 game s to 600 s (positive kept).
  Tests: autotest scenarios `sleep_noinfo`, `time_skip` (loaded build; FAIL expected on 1.0.2) and `sandbox_fix` (workspace copy loaded in its
  own env). Run 2026-11-30, profile `Claude Test`, save `claude_test`, installed 1.0.3 (= build): run `20261130-193019` `basics` PASS 17/17;
  run `20261130-193219` (test drain 2000 in memory: the test character's artefact psy regen outweighs drain 200) `sleep_noinfo` PASS 3/3,
  `sandbox_fix` PASS 12/12, `time_skip` PASS 3/3 (real 5 h `change_game_time`: psy 1.000 -> 0.673, uncapped would be -9.5). No Lua errors,
  no FATAL. Not run on 1.0.2 (the FAIL there is expected from the code, not shown in game). Not tested: the player's own sleep mod (unknown),
  Fair Fast Travel itself (only `level.change_game_time`, which it calls).
- 1.0.4: the game's `printf` only fills `%s` (**verified**: the 1.0.3 lines came out with raw `%.0f`); both new lines use `string.format`.
  Also seen: my `sed -i` edit turned `arszi_psy.script` to LF; restored to CRLF; 1.0.4 zip rebuilt (CRLF) before delivery.
- Discord descriptions (eng/rus, rules: skill `gamma-discord-description`): `docs/discord_en.md`, `docs/discord_ru.md` (1.0.0).
- In-game tests 2026-11-24 (`tools\autotest`, `-Suite psy`, profile `Claude Test`, installed 0.8.9 = 1.0.0 code, only version
  texts differ). Two bugs, both **verified** in game, fixed in 1.0.1 (**verified** in game 2026-11-24; `arszi_psy.script`, `manage_zombification`):
  1. Psy health raised above 0 during the death scene (`change_psy_health(0.3)`): the counter stops, so input stays
     disabled, `psy_death_scene` stays true (NPCs ignore the player) and stage 8 stays while psy < stage 2.
  2. `arszi_zombification_time_counter` is reset only on first update, the scene ends only at exactly 25: a second psy
     death without a load between (first one did not kill: immune, revive mod) never ends. Tested with
     `level_environment.is_actor_immune` forced true; with Revival System **inference**.
- Not tested in game: the default GAMMA engine (QUARK is installed), MCM page clicks / preset buttons, anything judged by eye or ear.
- 1.0.1 scene rules (keep): counter starts at 0 for every scene; psy above 5 % ends it (player survives), below it goes on; cleanup
  (`end_psy_death_scene`) runs before the kill, because Revival System disables input itself.
- 1.0.1 retest (installed 1.0.1, profile `Claude Test`): all 12 scenarios, 118 checks, PASS; `scene_interrupted`, `second_death` and
  `scene_load` failed on 0.8.9. No Lua errors or FATAL in the logs of the `death` and regression launches.
- 1.0.1 more tests (2026-11-24, profile `Claude Test`, no Lua errors or FATAL in the triaged logs): Revival System + psy death twice, PASS;
  difficulties 1-4, PASS; real psi-storm (its electric hits off) PASS; real emission in the open PASS (psy 0, real death, no stuck scene);
  `level` PASS on Cordon, Garbage, Agroprom, Rostok, Bar, Army Warehouses, Pripyat, Trucks Cemetery. Emission in cover: one FAIL (next).
- **Found (1 fixed in 1.0.2, **verified** in game 2026-11-24; 2 and 3 open, ask Expand):**
  1. Until 1.0.1 cover did not calm during an emission; it works before one. Base GAMMA's `125- New Safe Zones` and `426- Dynamic Emission Cover` set the event `underground`
     to true while the player is in cover during an emission; `update_psy_env_state` takes that as a real underground level, so `surface` is
     false: cover and camp calming are skipped and +0.33 is added. **Verified**: multiplier -0.75 before, 1.33 for the whole emission, and
     the code of both mods. Cause **verified** with 1.0.2: event true, level flag false in cover. In a spot outside every real safe zone: Dynamic Emission Cover (**verified**, 1.0.2); New Safe Zones has no
     coordinates for Trucks Cemetery (read in its code). `actor_status` then copies the event into `current_safe_cover` as `true` (a real zone gives its number). Both are enabled in `G.A.M.M.A` and `Claude Test`. Same code in 0.8.9.
     Fix: underground = `level_weathers.bLevelUnderground` (event only when nil); the event during a surge / psi-storm on a surface
     level counts as cover. Surge stress still applies in cover (original logic): 1 - 1.25 + 0.66. Test: `logic`, `emission_cover`, `storm_cover`.
  2. Radiation zone hits (`zone_field_radioactive_weak`, 10 per s) each count as hit stress: -0.045 psy per 10 s on Harsh (**verified**,
     Agroprom). Original logic (every engine hit counts); a design question.
  3. Non-anomaly psy hits (no draftsman; controllers and storms: **inference**) get no difficulty factor on any difficulty (**verified**; reason, callback order before the
     balancer, **inference**). Psy anomalies scale with difficulty twice (base GAMMA balancer). Hit stress follows real damage.
- In the psi-storm the electric hits (Momopate's Improved Pulses, base GAMMA, radius 100 m) killed the player of `claude_test` (no test god mode)
  at psy 0.34-0.57 in four runs.
- 1.0.2 retest (installed 1.0.2 = build, profile `Claude Test`): all scenarios PASS, no Lua errors or FATAL, except `revival` with phantoms
  (next). In cover -0.75 -> -0.09 -> -0.75 for emission and psi-storm. `level` only on Trucks Cemetery; the other levels were 1.0.1.
- 1.0.2 (2026-11-24, profile `Claude Test`, no Lua errors or FATAL): `shelter_dynamic` PASS, real spot on Trucks Cemetery that only Dynamic Emission Cover
  shelters (GAMMA's setting 95 %): 1.00 -> 0.41 -> 1.00, whole emission survived, psy 1.00. `ug_agroprom` and `ug_x18` PASS after a real level
  change: level flag and event true, underground +0.33 and no cover calming (1.58 difference to the flag off, = 0.33 + 1.25), regen, hits,
  death scene. Other underground levels: not tested. An emission while underground: not tested.
- **Revival System + realistic phantoms** (Revival System 0.6.55, **verified**): the phantoms are ordinary mutant sections, Revival System
  counts them as fighters; 2 of 2 runs with phantoms on 1.0.2 ended in a lost calculated fight and a real death, with phantoms off
  (`phantoms_enabled`) the rescue passes twice. Not caused by 1.0.2 (that code is unchanged). Scenario `revival_phantoms` = phantoms on.
- 1.0.2 in profile **`G.A.M.M.A`** (2026-11-24/25, new game on Cordon, save `claude_test2`, installed 1.0.2 = build, QUARK engine, separate save
  folder): all psy scenarios except the Revival ones (Revival disabled) and the save-bound ones (`level_military`, `level_pripyat`), no Psy Stress Lua
  errors. Some checks failed on the first try, all explained by the test or the place, none by the mod: `zombie` (a camp shoots a zombified
  player, hits by `sim_default_stalker_0` seen in the log; `zombie_away` passes), `live_rate` underground (the test counted the mod's own negative rate as
  an outside drain), `storm_ended` (no psy protection, psy 0, real death), `multiplier_back` in `shelter_dynamic` (NPCs pushed the player into a real safe zone;
  -1.25 is right; check adjusted, scenario not rerun). `shelter_dynamic` there on Cordon: the cover flag and -0.59 **verified**.
- After a real death, loading crashed in `G.A.M.M.A` too (Ledge Grabbing line 244, `db.actor` nil; 1 of 1 there): not Psy Stress, same as before.
  Base GAMMA Lua errors in that profile, not ours: `a_faction_prices`, `mags_patches`, `zz_ui_inventory_better_stats_bars`, `zzz_mspizza_godis_zoomcalc`.

## 1.7.1 regression plan

- Psy-death input: interrupt the zero-psy scene with a physical death and reload a pre-scene save. Verify the scene releases its input lock before revival or teardown and does not release an existing lock. Repeat with Revival enabled. If another system ends the scene first, mark the interruption test inconclusive.
- Aura attribution: use Arrival in Test Profile and DAO in G.A.M.M.A with the 1.7.1 live link. Compare isolated aura damage to 1.7.0, then deliver a separate actor-sourced telepathic hit while the aura is active at 0% and 100% anomaly damage. Verify the second hit keeps its regular damage. A run with only one received hit is inconclusive for overlap.
- Artefact ticks: mark anomaly sense, run a no-argument recovery tick with a non-positive rate, then run two timed ticks. Verify that only the first timed tick uses the pending anomaly stress.
- Dialog remarks: use two friendly stalkers, 100% remark chance, and zero cooldown. Close the first dialog and open the second before the remark timer fires. Verify that the next line belongs to the second stalker. Keep the existing cooldown rule for all attempts.
- Voices: at 19%, 20%, 21%, and the default 50% start threshold, verify finite volume and the expected endpoint. Audible onset is a listening check.

2026-12-04, run 20261204-235601, Test Profile, isolated claude_test, live link to 1.7.1, AnomalyDX11AVX.exe
(Quark 1.5.2, modded exes 2026.11.21). Six scenarios, 76 passing checks, no failures. The Arrival handler queued
a real aura hit from an online anomaly source alongside a self-sourced psy hit. At 0% aura damage the self hit
drained 0.0519 with or without the aura. An extra artefact tick preserved the pending anomaly stress (1.0 to 1.5).
The psy scene released input after psy health was restored. The rapid switch check was inconclusive because the
second dialog did not open in the same update. Local Lua fixtures passed for input cleanup callbacks, both aura
section handlers, a timed tick consuming pending anomaly stress, timer cancellation, and finite voice volume.
Physical death and reload, authentic DAO in G.A.M.M.A, audible voice onset, and the default GAMMA engine remain
open for in-game testing. After the launch, the NPC enemy callback's inactive-scene early return was moved ahead
of its actor lookup and rechecked with the Lua fixture.

## 1.7.2 regression plan

- Input: on Quark or the GAMMA baseline with no capture API, reach zero psy while a sleep animation, dialog, instrument, or Revival System owns input. Verify the psy scene waits, starts once control returns, and releases its own lock on recovery or physical death. Repeat on dev2 with native input capture.
- Rest: compare one-hour sleep and reading at the same psy health with no booster and with a timed psy booster. Check that the rest gain stays on the basic/artefact rate, while ordinary ticks still gain from the booster. Repeat near a lit fire in both campfire MCM modes.
- Nightmare: force a nightmare with Nightmares hurt enabled, wake, and reload the generated sleep autosave. Each timeline deducts 5 percentage points once. Save after the loss and reload to check that it is not repeated. Repeat with the option off and with a pre-1.7.2 save.
- Audio: verify 4% and 40% gain at the two ends of the voices ramp, including a start threshold at 20%. In stage 2, apply sound compatibility off and on without changing psy health. The shock effect appears once and is removed immediately.

2026-12-06: LuaJIT 2.0 compiled all seven packaged scripts. Isolated Lua fixtures passed for known input owners, sleep and the Books Pass Time entry point, the pending nightmare penalty across save/load, and live voice settings. The ZIP matches source byte for byte. Mod-check reported zero errors and the expected GAMMA script override warning. The engine/UI regression plan above has not been run for 1.7.2.

## HUD psy bar probe (2026-12-08, 1.7.3 live link)
Profile `Claude Test`, Quark exe, save `test_cordon` (-Isolated; `claude_test` no longer loads: spawn GUID mismatch), run 20261208-130346, scenario `psy_bar`: 3 PASS, 0 FAIL. GetPsyBar 0.700 = psy health; m_ui_psy_bar_show true; bar IsShown true at 15,642.5 size 71.2x6 (next to the BHS HUD "PSY" label, UI Rework maingame_16.xml), progress 99.8 three seconds after psy 1.0 -> 0.7 (engine eases the bar). Texture region ui_actor_hint_wnd.dds 678,180..186 is opaque gray, only one texture id definition. **Verified**: Psy Stress feeds the bar and the engine shows it; why it is not seen on screen is **unknown** (drawing/overlay side, not Psy Stress). Loading test_cordon made SMR write respawn_idle / stalker_pop_factor into axr_options.ltx (backup reports\mcm-backup\axr_options_20261208-130346.ltx).

## 1.7.3 autotest run (2026-12-08)
Profile `Claude Test`, live link, Quark exe, save `test_rostok` (-Isolated), run 20261208-213511, 13 scenarios: 9 PASS, 4 FAIL (5 checks), 0 UNCLEAR. No Lua errors from Psy Stress (only missing footstep sounds in Audio Expansion). axr_options.ltx unchanged (md5).
All 5 failed checks are runner errors (**verified** from code and the xray log), not fixed yet:
- `logic` `mult_all_bad`, `sense_resets`: anomaly sense is now cleared by the timed tick, not by one read; the earlier case's +0.5 stays.
- `hits` `anomaly_100`: expects GAMMA's difficulty factor; Obrien's balancer table is 1.0 (dropped 0.1799 = 0.2 x 0.9).
- `nightmare_rules` `psy_loss_applied`: looks for the text "psy loss true"; the log says "psy loss 0.05", psy 0.300 -> 0.250.
- `hit_cap` `dedupe_same_frame`: tolerance 1e-9 against the engine's float psy value. `dedupe_logged`: the runner's printf filter drops the line, which is in the xray log.
- `hit_dedupe_real`: reported SKIP for the engine part for the same filter reason. The xray log shows a real bullet counted once and then "engine hit 0.300: already forwarded by the damage balancer" (**verified**).
Skipped: `controller_hit` (no AI node 25 m away at this spot). Not covered: a real overkill hit, a real SleepAnimationImSleep sleep, profile `G.A.M.M.A`.

Rerun after fixing those runner checks, same profile and save, run 20261208-214252 (`logic`, `hits`, `nightmare_rules`, `hit_cap`, `hit_dedupe_real`): 5 PASS, 0 FAIL, 0 UNCLEAR; `controller_hit` still skipped. The engine part of `hit_dedupe_real` now passes on a real bullet.

2026-12-08: Expand confirmed 1.7.3 works and asked for the public stable release.

## 1.9.0 balance
Calculated from the code, not measured in game. % psy health per 6 game hours (= 1 real hour at time factor 6), full health, no hunger.

| Situation | Uneasy | Tense | Harsh | Brutal | Nightmare |
|---|---|---|---|---|---|
| Day / night outside | -39 / -78 | -65 / -130 | -104 / -208 | -130 / -260 | -195 / -390 |
| Camp + fire, stress mode | +29 | +29 | +29 | +29 | +29 |
| Fire only, regen mode at 5 | +141 | +115 | +76 | +50 | -15 |
| Camp + fire, regen mode at 5 | +160 | +148 | +128 | +115 | +82 |

- Artefacts: protection sum x 21600 x slider. At 3 %: 0.11 = 71, 0.165 = 107, 0.30 = 194 (before: 2376, 3564, 6480).
- Drugs: booster x 86400 x slider. At 25 %: Psy-Block (0.075, 1248 s real) = 1620; boost_time counts real seconds (engine `ActorCondition.cpp`).
- Wound drain: (lost health)^2 x slider / 1000 per 10 game minutes (112 at half health: 2.8 %); the old label said X % per 10 % lost.
- Psi-storm strike: power up to 2 at the player, so up to 12 % at slider 6; emission: up to 1/30 per hit, first wave 2.5.

## 1.10.0 autotest (2026-12-23, live link, uncommitted)

Profile `Claude Test`, save `claude_test`, Quark, run `20261223-230300` (`drain_emission,drain_storm`).
PASS 1, FAIL 0, UNCLEAR 0, `drain_storm` not run. No Psy Stress Lua errors (**verified**, log-triage).

- `drain_emission` PASS, 11 checks: drain slider 40, cover score 0.05 -> 1.00, lost 0.1110 psy, expected 0.1055.
- `drain_storm`: the game crashed in the load before it (access violation, `QUARK-ENGINE\ERROR\CRASH-LOG-51.log`).
  Lua stack: `fatal_error_mcm.script:659` `process_pda_call` -> `SetActiveSubdialog` (mod `fatal-error-1796test`);
  no Psy Stress frame (**verified**). That a PDA entering its slot during the load triggers it is **inference**.
- Untested: psi-storm drain, MCM page look, a small roof against a bunker.

Rerun of the storm alone, same day, same build and profile, run `20261223-232144` (`drain_storm`): PASS 1 (8 checks),
FAIL 0, UNCLEAR 0, no Psy Stress Lua errors, no crash. No drain at slider 0; rate in the open as expected (cover 0.05);
in the cover zone score 1.00, lost 0.0307 psy, expected 0.0306 (**verified**).
Untested: MCM page look, a small roof against a bunker.

### Small roof against a bunker (2026-12-23, live link, `claude_test`, Cordon)

Mod's cover score read at each spot (DEC rays on), drain factor = 1 - score x 0.75 (**verified** by numbers and screenshots):
open 0.05 (0.96); under tree canopies 0.09-0.31 (0.93-0.77); part-roofed ruins and a concrete shelter open on one side
0.43-0.67 (0.68-0.50; the 0.43 spot is by a wire fence); houses with windows 0.98-1.00 (0.26); Sidorovich's bunker 0.99 (0.26).
A small roof and a bunker are told apart. Screenshots: `reports\shots-cover_spots*`, `shots-cover_bunker`.

### MCM page look (2026-12-24, live link, scripted screenshots)

Seen in English and Russian (**verified**): all options, the three 1.10.0 sliders and hints show, no clipped or broken text.
Open: in the Russian game the section headers show in English. `game.translate_string` returns English for
`ui_mcm_menu_psy_stress_title_*` there while other strings of the same `rus` file come back Russian; the file defines
them in Russian and no enabled mod defines them again. Cause (Expand, 2026-12-24): the MCM option "Force English MCM names" is on; not a mod bug. English header typo "Addtional options" fixed in 1.10.0.
Screenshots: `reports\shots-mcm_en` (Russian, despite the name), `shots-mcm_eng` (English).

## 1.11.0 autotest (2026-12-24, live link)

Profile `Claude Test`, save `claude_test`, Quark, `-Isolated`.
- Run `20261224-135242` (13 other launch-1 scenarios plus `hits`): 13 PASS, `hits` FAIL (`psy_hit_flat`). The suite run was cut short after it.
- Run `20261224-140342` (`basics,hits,drain_emission`): PASS 2 (18 and 11 checks), FAIL 1 (`hits`, same check).
- `psy_hit_flat`: **test bug** (verified by numbers): dropped 0.3028 = (0.6 - protection 0.134) x difficulty 0.65; the runner expects
  0.6 x 0.65 - protection or no factor, which agree only at protection 0. The formula is the same as in v1.9.0.
- Both runs warned that mod files changed during the run.
- Not run: psi-storm drain, effects, sounds, habits, NPC lines, death scenes. Not covered by the suite: MCM pages, Easy / Hard.
- Runner's `psy_hit_flat` fixed (difficulty after protection); run `20261224-141704` (`hits`): PASS 1 (12 checks), FAIL 0.

## 2.1.0 autotest (2026-12-29, live link)

Profile `Claude Test`, save `claude_test`, Quark, `-Isolated`, code of commit `d6d6289`. 9 scenarios, 184 checks: PASS 9, FAIL 0, UNCLEAR 0.
- Run `20261229-120620`: `presets_210` 19, `blur_pulses` 17.
- Run `20261229-121052`: `basics` 18, `logic` 60, `live` 6, `regen_zero` 11, `fx_basics` 21, `shake_stages` 25, `perf` 7 (blur update 2 us per call).
- Lua errors of the mod: 0 (only `footstep_script` of Audio Expansion). The triage's "FATAL blocks" are the load line `[GHOST] Fatal Error patch`
  (verified in the first run; one per load in both).
- Blur on screen (`reports\shots-psy210_blur`): sharpness of one crop 3.3 before, 1.7 during a severe pulse, 1.9 about 0.5 s later.
- Real minutes from 100 to 60 % psy health, unhurt by day: Easy 44, Moderate 33, Normal 27, Tough 24, Hard 22.
- Not tested: how the blur feels in play, look of the MCM pages, a real emission or psi-storm, blur during sleep and after death
  (offline test only), profile `G.A.M.M.A`.
