# Code review: full mod + uncommitted changes

- Mod: Psy Stress Remake 1.7.3 (`caa2022`) + uncommitted work (psy emitter damage slider, double vision slider, unit test)
- MO2 profiles checked: `Claude Test` (active), `G.A.M.M.A`. Also `gamma-dev2` (damage balancer: no difference from `gamma-main`)
- Date: 2026-12-22. Code reading, `mod-check`, offline tests. **Nothing was run in game.**

## Status (2026-12-22, later the same day)
- Finding 1: fixed in 1.8.0 (psy health 10 %, no death message); offline tests `death_scene_test.lua` pass, not run in game. The
  autotest scenario `second_death` no longer sets psy health by hand after the first scene.
- Findings 2 and 3: done (readmes, changelog, `CLAUDE.md`, version 1.8.0).

## Result
No crash, save or input-lock problem found. The new sliders work as designed on paper. One gameplay bug that was there
before (finding 1), and documentation to finish before a release (findings 2 and 3).

## Finding 1 (medium, inherited): a player who survives the psy death scene stays at zero psy health
- Where: `src/gamedata/scripts/arszi_psy.script:1170-1193` (end of the scene), `:1144` (start condition), `:1280` (no regeneration at 0).
- Trigger: psy health reaches 0, the player is not zombified, and `level_environment.is_actor_immune()` is true. That is:
  - always for a player of the Monolith faction,
  - about 1 in 4 deaths with the "Radiotherapy" achievement,
  - god mode, or the quest flag `surge_immuned`.
- Consequence (**verified** in code): the scene ends without the kill, but psy health stays 0 and `current_stage` stays 8. From
  then on `manage_psy_health` returns early (no regeneration from camps, artefacts or drugs), no new scene can start, and the blur is
  gone while voices and the "severe" effects go on. The "psy death" message is shown although the player lives. Only
  a direct restore (sleep, Anabiotic, a coping reward) ends this state; a save load plays the scene again.
- Origin: base G.A.M.M.A. Psy rework has the same immunity check without a restore. The stronger emitters of this version
  make zero psy health more likely.
- Why the tests missed it: the autotest scenario `second_death` forces immunity, but sets psy health to 0.2 by hand after the scene.
- Smallest fix: in the immune branch set psy health to a small value above `c_psy_scene_recovery` (5 %), for example 10 %
  (**fixed** constant), and skip the death message. The value is a gameplay decision.
- Check: `second_death` without the manual 0.2: psy health must be above 0 and rise in a calm place.

## Finding 2 (low, uncommitted work): player-facing texts are incomplete
- `src/readme.md` and `README.md` don't mention the double vision slider; `src/readme.md` names the emitter damage only in the
  preset line. No version history or changelog entry yet.
- Players should be told that emitters get much stronger: on Harsh the factor goes from 0.06 to 0.50 (about 8 times), on
  Nightmare to 1.00 (about 17 times).
- The files still say 1.7.3: a new version number is needed before a build.

## Finding 3 (low): two "open items" in `CLAUDE.md` are already solved
- Item 1 (radiation hits count as hit stress): since 1.7.0 there is the option `hit_stress_radiation`, default off.
- Item 2 (no difficulty factor for controllers and storms): since 1.7.0 there is `psy_hit_difficulty`, default on. Only its second
  half (psy anomalies scale with difficulty twice) is still true.

## Note: the double vision slider does nothing with default settings
"Compatibility with voice/sound mods" is on by default and turns the whole effect off, so the slider at 100 % shows nothing until
that is switched off. The hint says so. No bug; a design choice to confirm.

## Checked, no problem found
Emitter change:
- The patch target exists in the installed winner (`19- Horror Overhaul`, both profiles) and in vanilla. Base GAMMA's
  X10 spawn rebalance patches the same class the same way (`update_sound`), so the method of patching is proven.
- The engine passes the hit power to the script callback before belt artefacts change it, so the power comparison holds.
- Callback order: with the balancer first, its difficulty factor is divided out before the comparison and applied once.
- Hits with another power, old markers, chemical zones (Underpass, every 25 ms) and hits dropped by the after-load protection don't
  take the marker wrongly.
- Slider, preset values, defaults table, MCM reload and both languages agree. Russian file is still Windows-1251, all CRLF.

Double vision change: live apply, 0 %, stage changes and cleanup are consistent.

Rest of the mod: hit forwarding, DAO / Arrival and D.O.G.M.A. patches, nightmares, reading, fake sounds, stamina, shaking, coping, NPC
remarks, save / load, callbacks. Regular work is limited to 1-2 s ticks or the 33 ms gate; no object scan per frame.

Static: `mod-check` 0 errors, 2 known warnings (50 of 60 upvalues in `mcm_reinitialization`; the mod replaces `arszi_psy.script`).
Offline tests: 10 of 10 pass. They use a mocked emitter and can't prove the real event queue timing.

## Not covered
- In game: a real emitter hit reaching the slider path. This is the main open risk of the new code.
- Pripyat antenna quest zone (`pri_a25_psy_effect_restrictor`, 0.006 every 0.1 s): on Harsh, difficulty x1, no protection, the loss goes
  from about 0.4 % to 3 % per second, so about 33 s from full to zero before regeneration (arithmetic, not measured).
- How the double vision strengths look on screen.

## Recommended order
1. Decide and fix finding 1.
2. In-game test: Yantar or X16 emitter, the Pripyat antenna zone, and finding 1. With debug mode (`-dbg`) and `psy_debug` the
   log must show `psy emitter hit: x0.50` on Harsh; `HIT POWER` lines without it mean the marker missed.
3. Texts and `CLAUDE.md` (findings 2 and 3), then the version bump.
