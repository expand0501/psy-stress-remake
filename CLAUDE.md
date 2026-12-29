# Psy Stress Remake

Renamed from "Psy Stress Overhaul" / PsyStressOverhaulByExpand to "Psy Stress Remake" (2026-11-13; zip `Psy_Stress_Remake_by_Expand_<version>.zip` from 0.8.4 on). Workspace folder and GitHub repo renamed to `psy-stress-remake` the same day.

Remake of livvan's Psy Stress / Stressfull Zone 1.06.04 for G.A.M.M.A. Single GAMMA-only version.
Shipped readme: `src/readme.md` (full feature list, presets, version history, install notes).

## Files
- `src/gamedata/scripts/arszi_psy.script`: main mod (replaces the same file from "G.A.M.M.A. Psy rework";
  must load below it in MO2).
- `src/gamedata/scripts/psy_stress_dao_patch.script`: DAO / Arrival psy aura follows the psy anomaly slider.
- `src/gamedata/scripts/psy_stress_gamma_hit_patch.script`: forwards real damage from GAMMA's Actor Damage
  Balancer to Psy Stress (capped at the health before the hit; `arszi_psy.balancer_hit_stress` marks the frame so the
  engine hit callback of the same hit is skipped: Obrien's GAMMA Overhaul lets bullet hits through with raw power);
  makes psy hits skip the balancer's own psy subtraction and reports a psy hit it already scaled by difficulty
  (`arszi_psy.note_balancer_psy_hit`).
- `src/gamedata/scripts/psy_stress_dogma_patch.script`: turns off D.O.G.M.A. Campfire Healing's psy heal.
- `src/gamedata/scripts/psy_stress_effects.script` (1.1.0): stress effects of `docs/design-stress-effects.md`. Nightmares wrap
  `ui_sleep_dialog.get_immersive_sleep_hours` (roll + cut + message); with SleepAnimationImSleep (no such function)
  `UISleep.OnButtonSleep` (cuts `GUI.time_track` / `GUI.forced`) and `begin_anim_sleep(h, m)` (alarm sleep), message on waking; `arszi_psy.actor_on_sleep` asks
  `psy_stress_effects.get_sleep_recovery_factor(hours)` (roll fallback when the dialog wrapper didn't run); wake-up effect by
  time event after `sleep_active` / `actor_is_sleeping` are gone. Reading wraps `Wait.wait` (Books Pass Time), measures the
  game-time jump (engine moves the clock at once, **verified** `alife_time_manager_inline.h`) and calls `arszi_psy.rest_time_skip`.
  Cam effector id 5610, ppe id 5611. Shaking (1.4.0): HUD anim layer `psy_stress\hands_tremor.anm` (part 2, looped,
  power per stress level 0.5 / 1.0 / 1.6 x strength), camera effector id 5612 with `psy_stress\camera_tremor.anm` below the
  severe threshold; own 1 s tick `stress_shake_update`, engine calls only when the target power changes.
- `src/gamedata/anims/psy_stress/{hands,camera}_tremor.anm` (1.4.0): our own tremor curves, written by `tools/make_tremor_anm.py`
  (sums of sines that loop in 4 s; format from xray-monolith `motion.cpp` / `envelope.h`). Re-run it after changing amplitudes.
- `src/gamedata/scripts/psy_stress_npc.script` (1.6.0): NPCs notice. Hook `GUI_on_show("Dialog")`, partner via `actor:get_talking_npc()` else `GetEvent("used_npc_id")`; line via `db.actor:give_talk_message2` (only while talking); companion comment via `give_game_news` from `actor_on_update` gated 2 s. Nothing saved. Strings `configs/text/{eng,rus}/st_psy_stress_npc.xml` (`st_psy_stress_npc_<group>_<n>`, 46 lines).
- `src/gamedata/scripts/stress_mcm.script`: MCM menu (tab "Psy Stress Remake" / "Пси-стресс ремейк", pages `psy_stress/main` and
  `psy_stress/effects`) and all settings: tables `default` (switches, effects), `presets` (balance), `fixed` (no option). Every script reads
  only `get_config(key)`. String ids come from `hint = "psy_stress_<id>"`, without the page. `carry_over` copies settings of 1.10.0 once.
- `src/gamedata/configs/text/{eng,rus}/st_psy_stress_mcm.xml`: strings (rus = Windows-1251).

## Version
Scheme 0.x.y, bumped every delivered iteration. The version appears in: `mod.json`, `src/readme.md` (title +
history), header line of every script, author line (`ui_mcm_psy_stress_author_info`) in eng and rus xml.
No version labels next to features ("Fake sounds (1.2.0)", "new in ..."): bumps used to rewrite them (fixed in 1.3.1;
`tools\bump.ps1` now leaves such labels alone and warns). The version history says when a feature came.

## Decisions (keep)
- Keep all original psy-lowering and psy-raising logic (combat, hits, wounds, anomalies, surges, night, hunger,
  camps, campfires, sleep, regen, anabiotic) **except smokes/drinks**: this mod changes no item stats.
  Smokes & alcohol go to a separate mod (see ROADMAP.md).
- Items with a psy booster (Psy-Block etc.) still restore psy health.
- ARX and EFP variants dropped; no installer.
- One preset (Expand, 2026-12-24, 1.11.0): Easy / Moderate / Normal / Tough / Hard (the two midpoints: 2.1.0, 2026-12-26) + "Custom balance" (27 sliders). Numbers, fixed values and what they mean in
  play: `docs/notes.md`. Balance presets never move switches, effects or sound.
- Effects preset (Expand, 2026-12-26, 2.1.0): Weak / Normal / Strong fills the ten strength sliders of the effects page, not the start thresholds.
  Blur comes only as short pulses. `docs/notes.md`, "Effects preset and blur pulses".
- Psy anomaly hits (draftsman is an anomaly zone) go through GAMMA's Actor Damage Balancer `shit_booster` (exact base
  GAMMA damage), scaled by the slider in `arszi_psy.apply_gamma_anomaly_psy_hit`; without the balancer, Psy Stress's
  own formula x slider. DAO (`zone_mine_radar`) / Arrival (`zone_mine_cdf`) use one handler installed in
  `drx_da_main.anomalies_near_actor_functions`. It sends the queued hit from the anomaly zone and passes the direct
  drain to Psy Stress. Actor-sourced psi-storm and emission hits follow the regular hit calculation (x0.06 with overhauled protection).
- Psy emitter zones (`sr_psy_antenna`; Expand, 2026-12-22): overhauled protection on = zone power x `psy_emitter_damage` slider x
  (1 - 2 x protection) x difficulty; off = full damage as before, slider unused. `arszi_psy.patch_psy_emitters` wraps
  `PsyAntenna.update_psy_hit` and remembers power + time; `take_emitter_hit` matches the queued hit once (500 ms, same power).
- Name everywhere: "Psy Stress Remake"; Russian MCM tab "Пси-стресс ремейк" (0.8.6).
- "Phantom appearance": realistic mutants (default, via xcvb's phantoms mod) or classic phantoms; all phantoms
  follow the Psy Stress threshold; xcvb's own spawning is turned off.
- Author credit "Expand" at the top of the MCM page.
- Campfire psy effect: MCM list `campfire_psy_mode` = stress (default, slider `campfire_stress_reduction`) / regen (slider
  `campfire_regen`, 5 in every preset).
- D.O.G.M.A. Campfire Healing must not touch psy: `psy_stress_dogma_patch.script` wraps `__dogma_mcm.float` so
  `dogma/game/campfire_healing` `psy_pct` reads 0 (patched at script load, before D.O.G.M.A.'s on_game_start reads it).
  Body/limb healing untouched. Same in D.O.G.M.A. 0.6.5 and DOGMA_Russian_by_Expand 0.6.5.2.
- 1.0.1 scene rules (keep): counter starts at 0 for every scene; psy above 5 % ends it (player survives), below it goes on; cleanup
  (`end_psy_death_scene`) runs before the kill, because Revival System disables input itself.
- Immune survivor of the scene (`level_environment.is_actor_immune`: Monolith, "Radiotherapy", god mode): psy health is set to 10 %
  (fixed, `c_psy_survival`), no death message (1.8.0).

- Floors (`stress_floor`, `wound_floor`): each stops only its own drain; hits go lower. New top-level values in `arszi_psy.script` go into its
  table `tune` (Lua limits).

- Emission / psi-storm drain (Expand, 2026-12-23, 1.10.0): `emission_drain` / `psi_storm_drain` (% psy health per whole event, set by the preset) count only with the switch `event_drain_enabled` (off by default); `cover_blocking` 75. `get_event_drain`: whole event on the surface, in cover or not; calm recovery (stress, natural regen, campfire) is off while it drains, psy drugs and artefacts still restore; overhauled protection x (1 - 2p); stops at `stress_floor`. Cover score = Dynamic Emission Cover's `ray_table` / `points_table` upvalues (Expand chose its data over own rays, 8 m range included); unreadable = full drain.

## Check in game
After loading a save the log should contain:
`hit stress forwarded from GAMMA damage balancer to Psy Stress`; with DAO or Arrival also
`DAO / Arrival psy aura follows the Psy Stress psy anomaly damage slider`; with D.O.G.M.A. also
`[psy_stress_dogma_patch] D.O.G.M.A. Campfire Healing psy heal turned off`.

## Open items
- 2.1.0: autotest passed (`docs/history.md`, "2.1.0 autotest"). For Expand: feel of the blur pulses, how mild Normal is now, look of both MCM pages.
- 1.11.0 is only partly tested in game (`basics`, `hits`, `drain_emission` pass; `docs/history.md`, "1.11.0 autotest"). Not tested: MCM pages in both
  languages, settings kept after the update, the five presets in play.  Offline tests: `tests/unit/`, workspace `tools/lua-test/mcm_balance_test.lua`.
- Design question from the 1.0.1 tests (ask Expand): psy anomalies scale with difficulty twice (base GAMMA balancer). Details:
  `docs/history.md`, "Open items and test log", item "Found".
- 1.8.0 (never released alone) and 1.9.0 are not tested in game; offline tests pass (`tests/unit/`). To test: a real emitter (Yantar or
  X16), the Pripyat antenna zone (`pri_a25_psy_effect_restrictor`, hits every 0.1 s) and a `zone_field_psychic_weak`, each with and
  without a psy artefact (artefact recovery no longer hides their damage); a psi-storm; autotest scenario `second_death`. The psy autotest
  suite runs with the new sliders at their old behaviour. Reviews: `docs/reviews/2026-12-22-*.md`.

- 1.10.0: emission and psi-storm drain passed in game (runs `20261223-230300`, `-232144`; `docs/history.md`, "1.10.0 autotest"). Cover measured in game: part roof 0.5-0.67, house or bunker about 1.0. MCM page seen in both languages (English section headers in the Russian game come from the MCM option "Force English MCM names").

## More detail (read only the section the task needs)
- `docs/notes.md`: "Balance preset", "Effects preset and blur pulses", "Settings moved in 1.11.0"
- `docs/history.md` (versions, build progress, test runs, regression plans): "Open items and test log (until 1.7.2)"; "1.7.1 regression plan"; "1.7.2 regression plan"; "1.9.0 balance"
