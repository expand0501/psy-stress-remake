# Test plan: Psy Stress Remake 1.11.0 (one balance preset)

For Expand, in game:
1. MCM > Psy Stress Remake: two pages, no raw text ids in English and Russian; switches and effect settings are as before the update.
2. Pick Hard, tick "Custom balance": 27 sliders appear at once with the Hard values; untick hides them. Apply, reopen: values stayed.
   Then Reset, Default and Discard.
3. Easy, friendly camp without a fire: psy health rises. Normal: it falls slowly.
   2.1.0: the list shows five presets, Easy to Hard, in both languages; Moderate and Tough fill the sliders.
   2.1.0, effects page: "Effects preset" fills the ten sliders; a slider can still be moved; texts in both languages.
   2.1.0, blur: no constant blur; a short pulse on entering 60 / 40 / 25 % psy health, then one now and then; none in sleep; strength 0 = none.
4. "Emissions and psi-storms drain psy health" on: an emission in the open takes far more than one in a house.

Autotest of 2.1.0 (profile `Claude Test`, save `claude_test`; 2026-12-29: all 9 scenarios PASS, `docs\history.md`, "2.1.0 autotest"):
`tools\autotest\run.ps1 -Suite psy -Isolated -Scenarios basics,logic,live,regen_zero,fx_basics,shake_stages,perf,presets_210,blur_pulses`
(new: `presets_210`, `blur_pulses`; what they prove: `tools\autotest\suites\psy.md`).

## 1.10.0 (emission / psi-storm drain)

Run: `tools\autotest\run.ps1 -Suite psy -Scenarios drain_emission,drain_storm` (profile `Claude Test`, save `claude_test`, one launch, about 10-12 min).

| Scenario | Setup and action | Proof | UNCLEAR when |
|---|---|---|---|
| `drain_emission` | strings and defaults; real cover zone, emission drain 40, basic drain / wound / hit stress 0; full real emission | psy lost = integral of 40 % x (1 - cover x 0.75) x protection, within 10 % | no cover zone, emission did not start |
| `drain_storm` | real psi-storm (electric hits off): slider 0, then 30 in the open, then a cover zone to the end | no drain at 0; rate in the open matches; cover score higher in the zone; psy lost matches | storm did not start |

Not automated (for Expand): MCM page look in English and Russian, a small roof compared with a bunker by eye.
