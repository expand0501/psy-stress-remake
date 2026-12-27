# Notes - Psy Stress Remake

## Balance preset (1.11.0, numbers approved by Expand, 2026-12-24)

One preset replaces the psy damage and psy regeneration presets. Easy is close to the old Tense, Normal is Harsh / Steady, Hard is close
to Brutal / Shaken.

**MCM (preset)**, sliders behind "Custom balance":

| Value (MCM id) | Easy | Normal | Hard |
|---|---|---|---|
| Psy drain (`drain`) | 55 | 88 | 110 |
| Stress stops draining at, % (`stress_floor`) | 15 | 0 | 0 |
| Wound drain (`wounded_stress`) | 60 | 95 | 119 |
| Wounds stop draining at, % (`wound_floor`) | 35 | 25 | 15 |
| Stress from hits (`hit_stress`) | 14 | 22.4 | 28 |
| Controller damage, % (`controller_damage_multiplier`) | 40 | 50 | 75 |
| Psy anomaly damage, % (`psy_anomaly_damage`) | 20 | 35 | 45 |
| Psy emitter damage, % (`psy_emitter_damage`) | 40 | 50 | 75 |
| Psi-storm and emission hits, % (`psi_storm_damage`) | 4 | 6 | 9 |
| Emission / psi-storm drain, % per event (`emission_drain`, `psi_storm_drain`) | 20 | 40 | 60 |
| Basic regeneration (`regen`) | 32.5 | 26 | 18.2 |
| Artefact recovery, % (`artefact_recovery`) | 2 | 3 | 3 |
| Calming in a camp, % (`safe_camp_stress_reduction`) | 125 | 50 | 50 |
| Nightmare chance, % of normal (`nightmare_chance`) | 60 | 100 | 115 |
| Recovery after a nightmare, % (`nightmare_recovery`) | 90 | 75 | 50 |
| Slower stamina recovery, second stage, % (`stamina_penalty_stage_2`) | 15 | 25 | 40 |
| Guitar / cat, % (`coping_guitar`, `coping_cat`) | 10 / 7 | 8 / 5 | 5 / 3 |

The drains count only with the switch `event_drain_enabled` (off by default, never moved by a preset).
The same in every preset, slider kept: sleep 100, psy drugs 25, campfire regeneration 5, campfire calming 75, night 75, underground 33,
combat 66, cover blocks 75. Campfire regeneration does not follow the regeneration: at 3.5 a fire outside a camp restored nothing on Hard.

**Fixed** (`fixed` in `stress_mcm.script`): camp 35 m, campfire 15 m, anomaly zone 30 m, controller 50 m, emission cover 125, emission
stress 66, anomaly zone 50, anomaly nearby 50, hunger / thirst / sleepiness 10 per level, night in camps 0, TV 50, campfire company 25,
guitar / cat cooldown 1 h, zombification chance 50 %. The first-stage stamina penalty is 40 % of the second.

**2.1.0, two steps in between** (Expand asked, 2026-12-26): the midpoint of the neighbours, rounded to the slider step
(`moderate` / `tough`; values not named are the same in every preset):
- `drain`: 72 / 99
- `stress_floor`: 8 / 0
- `wounded_stress`: 77 / 107
- `wound_floor`: 30 / 20
- `hit_stress`: 18.2 / 25.2
- `controller_damage_multiplier`: 45 / 63
- `psy_anomaly_damage`: 28 / 40
- `psy_emitter_damage`: 45 / 63
- `psi_storm_damage`: 5 / 8
- `emission_drain`: 30 / 50
- `psi_storm_drain`: 30 / 50
- `regen`: 29.3 / 22.1
- `artefact_recovery`: 2.5 / 3
- `coping_guitar`: 9 / 7
- `coping_cat`: 6 / 4
- `safe_camp_stress_reduction`: 88 / 50
- `nightmare_chance`: 80 / 110
- `nightmare_recovery`: 85 / 60
- `stamina_penalty_stage_2`: 20 / 35
Artefact recovery got a 0.5 slider step: at 3 an artefact on Moderate would give more than on Easy, at 2 less than on Normal.

**2.1.0, softer drain** (Expand, 2026-12-26: "a little too hard"): drain and wound drain x0.85, night 100 -> 75, on every preset. Real minutes
from full psy health to 60 / 50 / 40 / 30 / 25 % / death, without rest: Normal by day 27/34/41/48/51/67, Normal at night with 60 % health
12/14/17/20/22/31, Hard the same 9/12/14/16/17/24.

What it means in play **before 2.1.0** (drain 65 / 104 / 130, night 100; mod's code run offline, not measured in game; % psy health per game hour = 10 real minutes):

| | Easy | Normal | Hard |
|---|---|---|---|
| Outside, day / night | -10.8 / -21.7 | -17.3 / -34.7 | -21.7 / -43.3 |
| Camp without a fire, day and night | +6.1 | -8.7 | -10.8 |
| Camp with a fire | +8.1 | +4.9 | +3.4 |
| Fire outside a camp (stress mode / regeneration mode) | -2.7 / +19.2 | -4.3 / +12.7 | -5.4 / +8.3 |
| Sleep, calm / 8 h ending in a nightmare, total | +8.1 / 35 | +6.5 / 23 | +4.5 / 11 |
| One 0.165 artefact outside, day / night | +4.0 / -6.8 | +0.5 / -16.8 | -9.2 / -30.9 |
| Whole emission in the open / closed shelter, switch on, total | 27 / 7 | 50 / 13 | 73 / 18 |
| Whole psi-storm in the open / closed shelter, switch on, total | 23 / 6 | 45 / 11 | 66 / 17 |
| Psi-storm strike next to the player, total | 8 | 12 | 18 |

On Easy a camp stops restoring once hunger, thirst and sleepiness add up to three levels.

## Effects preset and blur pulses (2.1.0, approved by Expand, 2026-12-26)

- `effects_presets` in `stress_mcm.script`: Weak / Normal / Strong fill ten sliders (plain MCM preset; no "custom" checkbox, the sliders always
  decide). Separate from the balance preset: balance already sets how soon effects come and how long they last. Camera shake moves the aim
  and phantoms cost ammo: intended.
- Start thresholds (60 / 50 / 40 / 30 / 25) belong to no preset: they also set the stamina penalty and nightmare chance. 40 and 50 match levels other
  mods hard-code (Silent Protagonist voice lines below 0.4, New Player Experience "madness" below 0.5).
- Blur: no constant blur (Expand dislikes it). Pulses in `psy_stress_effects.stress_blur_update`, pauses / hold / share **fixed** there.

## Settings moved in 1.11.0

The one page became two (`psy_stress/main`, `psy_stress/effects`). `carry_over` in `stress_mcm.script` copies values saved under
`psy_stress/<id>` once, only where the new path has no value yet. The old lines stay in `axr_options.ltx`. Not copied: the two event drains
(old 0 meant off) and removed options.
