# Review: standing in a psy field does not lower psy health

- Mod: Psy Stress Remake 1.7.3 (`caa2022`) + uncommitted double vision slider
- MO2 profile: Claude Test. Base GAMMA compared: `gamma-main` (Psy rework `arszi_psy.script` is identical in `gamma-dev2`)
- Date: 2026-12-22. Code and log reading only; **not reproduced in game**. The report did not say which field it was.
- Settings used in the examples: preset Uneasy (psy anomaly damage 10 %), regeneration Steady, overhauled protection on.

## Status (2026-12-22, later the same day)
Finding 1: fixed in code with the "Psy emitter damage" slider, offline tests pass, not tested in game. Finding 2: left as it is.
Correction: not every emitter hits every 5 s; `pri_a25_psy_effect_restrictor` (Pripyat) hits every 0.1 s with power 0.006.

## Summary
No path gives exactly zero for a normal field with normal gear. Two effects make the loss invisible: emitter zones do about
1/10 or less of base GAMMA's damage, and the regeneration from psy artefacts or psy drugs is larger than what is left.

## Finding 1 (high): emitter zones are far too weak
Zones run by `sr_psy_antenna` (Yantar, X16, Radar, Pripyat, CNPP) hit every 5 s with power `hit_intensity / 100`.

- Code: `arszi_psy.actor_on_before_hit`, `damage_multiplier = 0.06` when "Overhauled calculation for psy-protection" is on
  (default). Damage = power x 0.06 x (1 - 2 x protection) x difficulty (**verified**).
- Base GAMMA: at least power - protection (**verified**).

| Zone power, protection 0.09, difficulty x1 | Base GAMMA, per hit | Psy Stress, per hit |
|---|---|---|
| 0.2 (Yantar outskirts) | 11 % or more | 1.0 % |
| 1.0 (X16, Radar core, no helmet) | 91 % or more | 4.9 % |

- Consequence: a zone that kills in one or two hits in base GAMMA takes over a minute and a half here.
- Cause: 0.06 is in the first commit (0.8.3), before 0.8.6 moved anomaly fields to the GAMMA balancer. It fits fields that hit
  10 times per second, not one hit per 5 s (**inference** about the intent).
- The same factor applies to every other psy hit that is not from an anomaly or a controller: psi-storms, emissions, phantoms.
- Smallest fix: a separate factor for emitter hits. They must be told apart from storm and emission hits, which also have the
  player as source or none; whether a flag set in `PsyAntenna:update_psy_hit` survives until the hit callback is **unknown**.

## Finding 2 (high): regeneration cancels the remaining damage
`get_psy_health_regeneration` adds belt psy immunity / 100 and active psy booster / 25 per game second. At time factor 6
(vanilla value; the saved game's own value was not read):

| Source | Regeneration per real second |
|---|---|
| belt artefacts, total psy immunity 0.30 | 1.8 % |
| psy drug, booster 0.10 (`drug_psy_blockade`) | 2.4 % |

| Field | Loss per real second, before regeneration |
|---|---|
| emitter, power 0.2, no protection | 0.24 % |
| emitter, power 1.0, no protection | 1.2 % |
| weak anomaly field at 10 %, centre, no protection, difficulty x1 | about 3.8 % |
| same, with the 0.30 artefacts | about 2.8 %, half of that at the edge |

- A total psy immunity of about 0.04 already cancels a 0.2 emitter, and about 0.14 cancels a 1.0 emitter (**verified**
  arithmetic, given the time factor).
- A weak anomaly field at 10 % can be cancelled near its edge by strong artefacts or a psy drug, and in the centre on the
  easiest difficulty (x0.65, applied twice).
- Partly intended: psy gear should protect. Fixing finding 1 restores the balance for strong zones.

## Not the cause
- Anomaly fields (`zone_field_psychic_*`): the engine code is the same class as radiation fields, whose hits were seen in game
  with a zone source. Protection is limited to 0.65-0.90 in the balancer, so damage never reaches 0.
- The hit patch is active: `hit stress forwarded ...` is in the log after all three loads of the 2026-12-22 session.
- `at_effects_resolver` only changes hits from stalkers.
- Arrival: `anomalies_hit_functions` has no psy field entry; its cached psy table is bypassed by `psy_stress_dao_patch`.
- Zones with `hit_intensity` 0 (e.g. Yantar and Radar with a psy helmet) show the effect and do no damage in vanilla either.
- `G.A.M.M.A. Psy Fields in the North`: about 23 s of warning without damage, then death. Base GAMMA behavior.

## Double vision slider (uncommitted)
No problem found: applied live, off at 0 %, strength refreshed in stage 2. `mod-check`: 0 errors, 1 known warning
(the mod replaces `arszi_psy.script`). Not tested in game.

## Recommended order
1. Decide the emitter damage rule, then code it (finding 1).
2. In game with `psy_debug`: a real `zone_field_psychic_weak` and a Yantar emitter, each with and without a psy artefact.
   Expected: loss without the artefact in both. No `HIT POWER` line in the field would disprove this review.

## Not covered
Real field and emitter hits in play, the player's gear at the time, the time factor and difficulty of the save.
