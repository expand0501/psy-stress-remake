# Psy Stress Remake: new stress effects (design, before code)

Status: proposal, 2026-11-30. Nothing implemented. Profile names: active = `v32 - going crazy with claude`, base GAMMA = `G.A.M.M.A`.
Labels: **verified** = read in code/config, **inference** = reasoned, **unknown** = must be tested.

## Common frame (all six effects)

- **New script `psy_stress_effects.script`** (own file, no replaced files). It reads Psy Stress through public functions only.
  `arszi_psy.script` gets one small public getter `get_stress_stage()` (today the stage lives in `psy_table.current_stage`,
  readable only through `save_state`).
- **Stages used** (existing MCM sliders, defaults **verified** in `arszi_psy.script`): stage 0 = psy >= 60 %, stage 1 = 40-60 %,
  stage 2 = below 40 %, voices below 50 %, phantoms below 30 %, death scene at 0. New effects key off stage 1 / stage 2, plus one new
  slider "Severe stress threshold" (default 25 %) for the strongest versions (camera shake, worst nightmares).
- **One shared 1 s timer** for everything that needs polling (stamina, fake sounds); everything else is event-driven
  (stage change, `actor_on_sleep`, dialog open, item use). No `actor_on_update` work beyond a `time_global()` gate.
- **MCM**: new section "Stress effects" on the existing Psy Stress Remake page. Every effect: on/off + strength or frequency.
  All work without MCM (defaults table), eng + rus strings (rus cp1251).
- **Stops on**: death, death scene / zombification, sleep, cutscene, `actor_on_net_destroy`, save load (state rebuilt from the stage).
- **xrRazom**: effects are local to the player's own client (HUD, sounds, stamina); nothing shared. No special support needed (**inference**).

---

## 1. Shaking hands (B: hands, A: camera at severe stress)

**Trigger**: B from stage 1, stronger at stage 2. A (camera) only below the severe threshold (25 %).

**How**
- B: an additive HUD animation (`game.play_hud_anm(name, part, speed, power, looped, no_restart)`, **verified** in engine
  `level_script.cpp`), the same mechanism Weapon Inertia Expanded uses for its own breathing/noise sway (**verified**). Started or
  re-powered on stage change only; stopped with `game.stop_hud_anm(<our name>)`, never `stop_all_hud_anms`.
- A: a camera effector with our own id, looped while severe. Vanilla ships usable files: `camera_effects\earthquake_20.anm`,
  `camera_effects\fatigue.anm` (**verified** referenced in vanilla scripts). Removed when psy rises above the threshold.

**Interaction with sway mods** (all enabled in the active profile, most also in base GAMMA, **verified**)
| Mod | Layer | With us |
|---|---|---|
| 424- Weapon Inertia Expanded | hand HUD anims (breathing, noise, lean...) | B adds a layer on top; ours stopped by name only (**inference**: engine blends named anims) |
| Grizzy's Guns Inertia | HUD inertia defines | unaffected; inertia reacts to A's camera motion (stronger feel) |
| 462- Procedural Movement Animations | hand movement anims | B adds on top (**inference**) |
| 42- Camera Reanimation INERTIA | camera effectors, ids 1900-1912 | A uses a different id, both play (**inference**) |
| 344- Lesser Camera Sway When Hit | hit camera anms | unaffected |

**Aim**: B should be visual only (shot direction follows the camera; **inference**), except 3D scopes (3DSS, in both profiles):
the reticle sits on the weapon, so it wanders. A moves the real aim point.

**Open question**: B needs a HUD `.anm` file of our own. Options: (a) author one (hand tremor curve, small), (b) ask lizzardman
to reuse his noise anm under our name, (c) play his file only when his mod is installed (fragile: same name = same entry,
it would change his layer). I recommend (a) or (b).
**Decided 2026-12-01 (Expand): (a)**, own files written by `tools/make_tremor_anm.py`; the camera (A) uses an own anm too.

**MCM**: `hands_enabled` (on), `hands_strength` (0-200 %, 100), `camera_shake_enabled` (on), `camera_shake_strength` (0-200 %, 100),
`severe_threshold` (10-40 %, 25).

**Cost**: one anm call per stage change, one effector add/remove. Nothing per frame.

**Tests**: autotest: shot direction unchanged with B on (compare `device().cam_dir` before/after); Liz's noise still playing after
ours stops (`set_hud_anm_time` on his name). By eye (Expand): how it looks, with and without 3DSS, ADS.

---

## 2. Ragged breathing + slower stamina recovery

**Trigger**: stage 1 mild, stage 2 strong; only while stamina is below ~70 % or after sprinting (breathing at full stamina
sounds odd).

**How**
- Breathing sound: if G.A.M.M.A. Voiced Actor is present, play through `AGDD_voiced_actor.actor_speak(file, volume, cooldown, ...)`
  (**verified**: public function with a shared cooldown, already plays `tired_*` lines at stamina < 0.10). Sharing its cooldown means
  our breathing never talks over its exhaustion/pain lines. Without it: our own 2D `sound_object`, own cooldown.
  Sound files: own set (licensing) or the Voiced Actor `breath_*.ogg` when present (**verified** in `15- Voiced Actor`).
- Stamina: every 1 s compare `db.actor.power` with the last value; if it rose (recovery), take back `gain x reduction` with
  `db.actor:change_power(-x)` (**verified** engine binding `change_power`). Only gains are touched, so mods that set stamina
  directly (Body Health System sets 0 for broken legs, sleep sets 1, **verified**) are not fought. Skip while sleeping.

**Conflicts**: Voiced Actor (both profiles: `G.A.M.M.A. Voiced Actor`; active profile also `15- Voiced Actor - DesmanMetzger`,
which also ships an `arszi_psy.script`; ours wins in MO2 order, **verified** earlier). SilverBlack's Gas Mask Sounds and Precomputed
Gasmask Noise add mask breathing (**inference**: overlap with a mask on; option to mute ours under a gas mask). Skill System (Haruka)
and Powered Exos may change stamina regen (**unknown**; our clawback is a % of whatever regen they produce, so it scales).

**MCM**: `breathing_enabled` (on), `breathing_volume` (0-100 %, 60), `breathing_mute_with_mask` (on),
`stamina_recovery_penalty` stage 1 (0-50 %, 10) / stage 2 (0-75 %, 25).

**Cost**: one number compare per second; one sound every 6-15 s at most.

---

## 3. Fake sounds

**Trigger**: from stage 1 (rare) to stage 2 (more often); paused in combat, in dialogs, in safe camps (less believable there:
optional), and during emissions/psi-storms (those have their own audio).

**How**: every 1 s timer tick roll a chance (e.g. stage 1 one sound per ~4-6 min, stage 2 per ~1.5-3 min). Play one 3D sound
at a point 8-25 m away, preferably behind the player (`sound_object:play_at_pos`). No spawned objects. Categories:
footsteps, branch crack, whisper, distant shot, mutant breath/growl, someone saying the player's name (voices are already a
stage feature; this is a positional variant).

**Risks**
- **NPC/mutant reactions**: AI hearing depends on the sound file's game-type metadata (**unknown** for script-played sounds:
  test it). Pick files without AI type or verify that nobody reacts.
- **Misleading in a real fight**: paused while in combat or while enemies are near (reuse Psy Stress's combat flag).
- Overlap with `19- Horror Overhaul` (psi-storm/antenna ambient, **verified** file list) and Dark Signal ambient: different
  triggers, mild overlap only.

**MCM**: `fake_sounds_enabled` (on), `fake_sounds_frequency` (0-200 %, 100), `fake_sounds_volume` (0-100 %, 80),
`fake_sounds_mutants` (on: growls; off for players who hate false alarms), `fake_sounds_in_camps` (off).

**Cost**: one random roll per second; a sound every few minutes.

**Tests**: autotest: frequency per stage (count plays over N minutes with time sped up), no NPC within 30 m changes state
(alert/danger) after a fake sound. By ear (Expand): volume and choice of files.

---

## 4. Nightmares

**What the "scare effect" is**: the moment of waking from a nightmare, shown in 2-3 s: a sharp camera jolt
(vanilla `camera_effects\pripyat_horror.anm` or `hit_front.anm`, **verified** files exist), a short heartbeat + gasp sound,
a brief dark/white flash post-effect, and a line on screen ("You wake up in a cold sweat"). Purely presentational; no damage.

**Trigger**: on `actor_on_sleep` (the callback we just made robust in 1.0.3), chance by psy health before sleeping:
stage 0 none, stage 1 ~20 %, stage 2 ~50 %, severe ~80 %.

**What a nightmare does**
- **Wakes the player early.** GAMMA already rolls an early wake-up: `ui_sleep_dialog.get_immersive_sleep_hours(hours)`
  (Immersive Sleep code inside G.A.M.M.A. Sleep Balance; chance = 2 % per hour slept, -20 % with a sleeping bag, -30 % with bag +
  bedspread; wakes after 63-100 % of the hours and shows "Woke up early after N hours"). **Verified** in the winning copy
  (`Sleep Animation`, profiles `Claude Test` / active) and in GAMMA `main` and `dev2` (same function, line 249; `dream_callback`
  calls it unqualified at line 341, so the module global can be wrapped). Order in `dream_callback`: hours from the slider ->
  `get_immersive_sleep_hours` -> `level.change_game_time(hours)` -> `actor_on_sleep(hours)`.
  Our wrapper: call the original (its own roll and comfort bonus stay), then, if a nightmare is rolled and GAMMA did not already
  wake the player, cut the hours to 40-90 % of what was left (at least 1 h; sleeps of 1-2 h are not cut) and replace its message
  with ours ("You wake up from a nightmare after N hours", same `actor_menu.set_msg(1, ...)` slot, so it overwrites theirs).
  The cut hours then flow into the time change, the sleepiness reduction (Sleep Balance uses the same `actor_on_sleep` hours)
  and our own psy recovery: less rest, less recovery, without touching their code.
- Not for forced sleep (`sleep_forced`: passing out from exhaustion, `GUI.forced` set): their hours stay; the scare effect may
  still play. Optional (MCM), off by default.
- If another mod replaces `ui_sleep_dialog` without this function (e.g. the unknown `[SLEEP_PATCH]` mod of the 1.0.3 bug report),
  the wrapper is not installed (one log line) and nightmares fall back to: recovery x0.5 + scare effect.
- Psy recovery of a nightmare sleep x0.75 on top of the shorter sleep (MCM; 1.0 = only the shorter sleep counts).
- Optional small psy loss on waking instead of only a smaller gain (off by default).
- The scare effect above.

**Conflicts**: Sleep Balance, Immersive Sleep, Sleep Animation, Sleeping Ironman, Revival System sleep places, the unknown
`[SLEEP_PATCH]` mod of the bug report. We only listen to `actor_on_sleep`; effects start after `dream_callback2` (UI back) with a
short delay so they don't fight the wake-up fade. Sleeping Ironman / YACS save on sleep: our state is not saved mid-effect.

**MCM**: `nightmares_enabled` (on), `nightmare_chance` (0-200 %, 100), `nightmare_wake_early` (on),
`nightmare_forced_sleep` (off), `nightmare_recovery` (0-100 %, 75), `nightmare_psy_loss` (off), `nightmare_scare_effect` (on).

**Cost**: event only (once per sleep).

**Tests**: autotest: wrapper installed; with chance 100 % an 8 h sleep through the real dialog (`-Isolated`, it writes `<name> - sleep`)
ends after 3-7 h with our message, the game clock moved by the cut hours, psy recovery matches the cut hours; forced sleep not cut;
GAMMA's own early wake-up not cut twice.

---

## 5. NPCs notice

**Trigger**: dialog opened with a stalker while the player is at stage 2 (MCM: from stage 1).

**How the line is shown**: as an extra NPC phrase inside the dialog window, with the NPC's name and portrait, using the engine
call `db.actor:give_talk_message2(caption, text, icon, "iconed_answer_item")` (**verified** in engine
`script_game_object_inventory_owner.cpp`: adds an iconed message to the open talk window, does nothing when it is closed).
Vanilla uses the same call for "task received / item received" lines in dialogs (`news_manager.script`, **verified**), so dialog
UI mods already have to handle it. Caption = `npc:character_name()`, icon = `npc:character_icon()`. No dialog XML is changed.
(Rejected: a news popup, which is less readable during a dialog; injecting phrases into dialog XML, which conflicts with
Dialogues Expanded / LASS Dialogue Redone.)

**When**: the dialog-open hook Dialog Greetings uses: `GUI_on_show("Dialog")` + `GetEvent("used_npc_id")` (**verified** in its
notes; works for traders too). Shown ~0.3 s after opening (`CreateTimeEvent`), so it comes after the NPC's start phrase
(order **unknown**, to test).

**Who says what** (eng + rus string groups, several variants each, picked at random):
| Group | Example |
|---|---|
| friendly (goodwill high) | "Easy, brother. You're shaking. Sit by the fire a while." |
| neutral | "You look like hell, stalker. The Zone getting into your head?" |
| trader | "I don't trade with ghosts. Get some sleep, then we talk." (text only, prices unchanged) |
| medic (doctors) | "Your eyes... that's the Zone talking. Psy-Block, or rest. Now." |
| Duty / Freedom / Clear Sky / Ecologists / Military | faction flavour (Duty strict, Freedom "have a smoke", Ecologists clinical) |
| companion | "Hey. You're not alone out here, alright?" |
| severe (below 25 %) | darker lines: "Who are you talking to? There's nobody there." |
Not for: hostile NPCs, zombified, Monolith/Sin (they can't talk, or would rather welcome it: optional eerie lines),
story NPCs with scripted openings (list), anyone during scripted scenes.

**Limits**: chance per dialog (35 %), per-NPC cooldown (1 in-game day; session table, not saved), only one line per dialog.

**Companions outside dialogs**: on entering stage 2 (and severe), one nearby companion may comment through a news message with
their portrait (`give_game_news`), long cooldown. Useful Idiots and RUDE have their own barks on other triggers (**inference**).

**Conflicts** (active profile): Dialog Greetings + Monolith Voice Greetings play the greeting sound at the same moment: our line
is text, no clash. Dynamic Dialog UI (Demonized) restyles the dialog window: must show the iconed line (**unknown**, test; vanilla
task lines go through the same call). LASS Dialogue Redone, Dialogues Expanded, RUDE: they change phrases/barks, not added lines
(**inference**). No voice: no vanilla sound theme fits psy stress (**inference**); possible later with recorded lines.

**MCM**: `npc_notice_enabled` (on), `npc_notice_from_stage` (2), `npc_notice_chance` (0-100 %, 35), `npc_notice_cooldown_hours` (24),
`companion_comments` (on).

**Cost**: event only (one hook on dialog open).

**Tests**: autotest: stage 2 + chance 100 % -> dialog with a trader / a stalker -> line present (wrap `give_talk_message2`),
caption = NPC name; stage 0 -> none; cooldown; hostile -> none. By eye (Expand): line order and look with Dynamic Dialog UI.

---

## 6. Coping habits

**Idea**: calm activities lower psy stress directly, so players have tools beyond campfires, camps and pills.
(Smoking and drinking stay in Smokes and Alcohol Psy Relief.)

| Activity | Hook | Effect (defaults) |
|---|---|---|
| Playing guitar / harmonica | wrap `guitar_anim.play_guitar_anim` / `harmonica_anim.play_harmonica_anim` (item functors, **verified** in `382- Guitar Animation`; harmonica is removed by `G.A.M.M.A. No harmonica`) | +8 % psy per song, +4 % extra if companions are near; cooldown 1 game hour |
| Reading (journal, cards, magazines) | wrap `Wait.wait` (`G.A.M.M.A. Books Pass Time`, **verified**: it skips 60-180 game minutes) | that time counts as resting (sleep-rate recovery) instead of the current awake drain |
| Petting the hideout cat | `473- Hideout Cat` (active profile; base GAMMA **unknown**) interaction, if it has a hook | +5 %, cooldown |
| Watching TV in the hideout | `Functional TV for Hideout Furniture` (active profile only) | small stress multiplier reduction while watching |
| Sitting at a campfire with companions | existing campfire logic + count of companions nearby | extra calming on top of the campfire setting |

Notes
- **Reading is a real bug today**: books skip 1-3 h while awake, so outside a camp they drain psy. 1.0.3 caps that drain at
  10 minutes; with this feature reading becomes rest.
- Only optional integrations: each hook checks that the other mod's function exists; missing mod = activity simply absent.
- Guitar/harmonica: check whether vanilla items already carry a psy boost (**unknown**) so it isn't counted twice.

**MCM**: `coping_enabled` (on), `coping_guitar` (8 %), `coping_reading_rest` (on), `coping_cat` (5 %), `coping_tv` (on),
`coping_cooldown_hours` (1).

**Cost**: events only.

---

## Roadmap (approved 2026-11-30: all six effects)

Every step = its own version, autotest scenarios, mod-check/ALAO, build, in-game check by Expand before the next one.

0. **1.0.4 out first** (sleep / fast-travel fix): Expand confirms in game, commit + tag.
1. **1.1.0: frame + nightmares + reading as rest**
   - `psy_stress_effects.script`, `arszi_psy.get_stress_stage()`, MCM section "Stress effects", eng/rus strings, defaults table.
   - Nightmares: chance roll, `get_immersive_sleep_hours` wrapper (cut hours + message), recovery factor, scare effect.
   - Reading: `Wait.wait` wrapper, book time counts as sleep-rate rest.
   - Tests: wrapper, real sleep through the dialog (`-Isolated`), forced sleep not cut, book time.
2. **1.2.0: fake sounds**
   - First a test-only probe: do NPCs/mutants react to a script-played 3D sound? Pick files from the answer.
   - Timer roll per stage, placement behind the player, pauses (combat, dialog, emission), MCM.
   - Tests: frequency per stage, no NPC reaction. By ear: Expand.
3. **1.3.0: breathing + stamina**
   - Voiced Actor route (`actor_speak`) with own-sound fallback; gas mask mute.
   - 1 s stamina clawback of gains only.
   - Tests: recovery reduced by the set %, BHS / sleep stamina writes untouched.
4. **1.4.0: shaking hands**
   - Decision before: own tremor `.anm` (make) or lizzardman's permission.
   - B: hands HUD anim by stage; A: camera effector below the severe threshold.
   - Tests: shot direction unchanged with B, Weapon Inertia Expanded layers keep playing. By eye: Expand (3DSS, ADS).
5. **1.5.0: coping habits**
   - Guitar (functor wrapper), hideout cat, TV, campfire with companions; each only when its mod is present.
   - Tests per activity; missing mod = no error.
6. **1.6.0: NPCs notice**
   - Dialog-open hook, `give_talk_message2` line, string groups (eng/rus), filters, cooldown, companion comments.
   - Tests: line present / absent per stage, hostile, cooldown. By eye: order and look with Dynamic Dialog UI.
7. **After all**: full psy suite in `Claude Test` and in `G.A.M.M.A` (`-Isolated`), performance check in a busy base,
   readme/Discord descriptions, release.
