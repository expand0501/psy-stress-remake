# Test plan: Psy Stress Remake 1.11.0 (one balance preset)

For Expand, in game:
1. MCM > Psy Stress Remake: two pages, no raw text ids in English and Russian; switches and effect settings are as before the update.
2. Pick Hard, tick "Custom balance": 27 sliders appear at once with the Hard values; untick hides them. Apply, reopen: values stayed.
   Then Reset, Default and Discard.
3. Easy, friendly camp without a fire: psy health rises. Normal: it falls slowly.
4. "Emissions and psi-storms drain psy health" on: an emission in the open takes far more than one in a house.

Autotest: `tools\autotest\run.ps1 -Suite psy` (the runner reads the 1.11.0 settings since 2026-12-24, not run yet).

## 1.10.0 (emission / psi-storm drain)

Run: `tools\autotest\run.ps1 -Suite psy -Scenarios drain_emission,drain_storm` (profile `Claude Test`, save `claude_test`, one launch, about 10-12 min).

| Scenario | Setup and action | Proof | UNCLEAR when |
|---|---|---|---|
| `drain_emission` | strings and defaults; real cover zone, emission drain 40, basic drain / wound / hit stress 0; full real emission | psy lost = integral of 40 % x (1 - cover x 0.75) x protection, within 10 % | no cover zone, emission did not start |
| `drain_storm` | real psi-storm (electric hits off): slider 0, then 30 in the open, then a cover zone to the end | no drain at 0; rate in the open matches; cover score higher in the zone; psy lost matches | storm did not start |

Not automated (for Expand): MCM page look in English and Russian, a small roof compared with a bunker by eye.
