**Psy Stress Remake by Expand 2.1.0**

Psy Stress remake for G.A.M.M.A. by Expand, based on Psy Stress / Stressfull Zone 1.06.04 by livvan
(https://www.moddb.com/mods/stalker-anomaly/addons/psy-stress). Single version for S.T.A.L.K.E.R. Anomaly G.A.M.M.A.

**What it does (unchanged from the original)**
- Constant psy-health drain from the stress of the Zone.
- Stress increases: combat, being hit, being wounded, near active anomalies and anomaly zones, surges and psi storms, underground, at night, hunger, thirst, lack of sleep.
- Stress decreases: emission cover, non-hostile camps, lit campfires.
- Psy-health recovery: natural regeneration while calm, sleep, items with a psy booster (Psy-Block and similar), psy-protecting artefacts, anabiotic (full restore).
- Psy damage from psy fields, psy emitters and controllers, low-psy effects (short blur pulses, double vision, voices, phantoms), death or zombification at zero psy health.
- Everything configurable in MCM (Psy Stress Remake tab).

**Campfires**
- MCM > Psy Stress Remake > Settings and balance > Campfire psy effect:
  - Campfires reduce stress (default): near a lit campfire psy drain is lowered by "Campfire stress reduction" (default 75%).
  - Campfires regenerate psy health: near a lit campfire psy health goes up by "Campfire psy regeneration" (% per 10 in-game minutes, also set by the psy regeneration preset); normal drain still applies.
- Range: "Campfire calming distance" (default 15 m). Any lit campfire in range counts: an unlit campfire closer to you no longer hides a lit one.
- D.O.G.M.A.: its Campfire Healing no longer heals psy (its psy slider is ignored), so campfire psy works only through Psy Stress. D.O.G.M.A.'s body and limb healing still work.

**Phantoms**
- MCM > Psy Stress Remake > Effects and sound > Phantom appearance: Realistic mutants (default) or Classic phantoms.
- Realistic mutants use "Phantoms at low psy health" (xcvb) together with "Maybelline's Restore XCV phantoms" (both in G.A.M.M.A.): phantoms look like real mutants and vanish from one hit. Without them, classic phantoms are used.
- Both kinds appear only below the Psy Stress phantom threshold (same page), with the Psy Stress delay and max count. The xcvb mod's own automatic spawning is turned off.

**Balance**
MCM > Psy Stress Remake > Settings and balance. One preset sets all balance values:

| | Easy | Moderate | Normal (default) | Tough | Hard |
|---|---|---|---|---|---|
| Psy drain outside by day, per game hour | 9% | 12% | 15% | 17% | 18% |
| Stress alone stops at | 15% psy health | 8% | never | never | never |
| Drain from wounds stops at | 35% | 30% | 25% | 20% | 15% |
| Friendly camp without a fire | restores | almost stops the drain | slower drain | slower drain | slower drain |
| Controller / psy anomaly / psy emitter damage | 40 / 20 / 40% | 45 / 28 / 45% | 50 / 35 / 50% | 63 / 40 / 63% | 75 / 45 / 75% |
| Strongest psi-storm strike | 8% | 10% | 12% | 16% | 18% |
| 8 hours of calm sleep | 65% | 59% | 52% | 44% | 36% |

- At night the drain outside is 75% higher; in camps and at fires nights are as calm as days.
- Custom balance (off by default) shows the sliders and lets them decide instead of the preset: psy loss, psy recovery, surroundings, nightmares and stamina. Picking a preset sets them all; sliders saved earlier keep their values until you do.
- Emissions and psi-storms drain psy health (off by default): a whole emission or storm takes 20 / 30 / 40 / 50 / 60% (from Easy to Hard) on the surface, in cover or not. Camps and campfires don't cancel it; psy drugs and artefacts still restore; psy protection reduces it (with the overhauled calculation on); it stops where stress stops. The better the shelter, the less you take, up to 75% (measured by Dynamic Emission Cover, G.A.M.M.A.). Without that mod cover does not matter.
- Psy artefacts restore slowly: on Normal a medium one about cancels daytime stress. Psy-Block fills psy health in about 4 minutes. Anabiotic always restores it fully. Artefacts with negative psy protection don't drain psy health (as in G.A.M.M.A. Psy rework); they only weaken your protection.
- The damage values for emitters and psi-storms work with "Overhauled calculation for psy-protection" on (default).

**Stress effects**
Switches are in MCM > Psy Stress Remake > Settings and balance, sounds and visuals in Effects and sound, where one preset (Weak / Normal / Strong) sets their strength. Percentages below are for the Normal preset.
- Nightmares: sleeping while stressed can end in a nightmare. Chance per sleep: 20% at the first stress stage, 50% at the second, 80% below "Severe stress" (default 25% psy health); none when calm. A nightmare ends the sleep after 40-90% of the chosen hours (sleeps under 3 hours and sleeps G.A.M.M.A. already ended early are not cut), the sleep restores 75% of its normal psy recovery, and you wake with a camera jolt, a flash and a heartbeat. Options: chance, early wake-up, forced sleep, recovery %, "Nightmares hurt" (no recovery, -5% psy health), wake-up effect.
- Works with the sleep dialog of G.A.M.M.A. Sleep Balance and Sleep Animation (wraps get_immersive_sleep_hours). With another sleep mod a nightmare halves the psy recovery instead of waking you early.
- Fake sounds: under stress you hear things that aren't there, from behind you: footsteps coming closer, rustling in the bushes, eerie noises, distant shots, mutant howls (underground: banging and noises of the deep). About one every 5 minutes at the first stress stage, every 2-3 minutes at the second, more often at severe stress, at least 45 s apart. NPCs and mutants don't hear them. Paused in combat, menus and dialogs, during emissions and psi-storms, while sleeping, and (option) in friendly camps. Options: frequency, volume, mutant sounds, camps. Uses vanilla sound files only.
- Stamina and breathing: under stress stamina recovers slower (first stage 10%, second stage 25%; only recovery, running costs the same), so the game's own heavy breathing also lasts longer. While catching your breath (stamina 40-70%, standing or walking) you breathe unevenly, with the game's breathing sounds; silent under a gas mask (option) and when the game's "Mask breathing sound" option is off. Options: penalty (Custom balance), breathing on/off, volume, gas mask.
- Shaking hands: under stress your hands tremble, a little at the first stress stage, more at the second, most at severe stress. Only the hands and weapon move, not your view. At severe stress the camera trembles slightly too, which does move your aim. Works together with weapon sway mods (Weapon Inertia Expanded). Options: hands on/off and strength, camera shake on/off and strength.
- Reading counts as rest: the hours spent reading journals, magazines or playing cards (G.A.M.M.A. Books Pass Time) restore psy health like sleep instead of draining it as time out in the Zone.
- Coping habits: calm activities help against stress. Playing a guitar or harmonica song to the end restores 8% psy health (+50% with a companion nearby), petting the hideout cat 5%; each at most once per game hour. A hideout TV that is on within 6 m lowers stress by 50%, a lit campfire with a companion within 15 m by another 25%. Not in combat. Each works only with its mod (Guitar Animation and Hideout Cat are in G.A.M.M.A.; the TV needs Functional TV for Hideout Furniture). Options: on/off, amount for the guitar and the cat (Custom balance).
- NPCs notice: when you open a dialog while stressed (from the second stage by default), the stalker may say something about how you look, one line in the dialog window: friendly, neutral, traders, medics and each faction have their own lines, and at severe stress everyone sounds worried. Hostile NPCs, the Zombified, Monolith and Sin never do. When your stress gets worse, a companion nearby may say something through the PDA. Text only, nothing else changes. Options: on/off, from which stage, chance, cooldown per NPC, companion comments.

**Changes from the original**
- G.A.M.M.A. hit fix: GAMMA's Actor Damage Balancer cancels engine hits on the player, so being shot or bitten never caused psy stress. psy_stress_gamma_hit_patch.script forwards the real damage to Psy Stress.
- One balance preset in MCM with five levels from Easy to Hard, or your own numbers.
- Radiation fields cause no hit stress: inside one you take about 10 small hits per second, which used to count as being wounded. Option "Radiation hits cause stress" (off by default) brings the original behavior back.
- Controllers, psi-storms and psy emitters deal psy damage x the G.A.M.M.A. difficulty multiplier (0.65 on the easiest to 1.2 on the hardest), like all other damage; before, it depended on which script happened to run first. Option "Psy attacks follow the difficulty" (on by default). Psy anomalies already used it.
- Psy emitter zones (Yantar, X16, Radar, Pripyat, CNPP): damage = the zone's power x "Psy emitter damage" (default 50%), lowered by psy protection. Works with "Overhauled calculation for psy-protection" on (default); with it off, emitters deal full damage. Bring a psy helmet or psy protection.
- Double vision at the second stress stage (double vision, pulsing colors, film grain): off by default because of "Compatibility with voice/sound mods". Turn that option off to see it; "Double vision strength" sets how strong it is.
- Surviving the psy-death scene (Monolith players, the "Radiotherapy" achievement, god mode) leaves you at 10% psy health, so you can recover.
- Perk-Based Artefacts (G.A.M.M.A.): the Signet near a lit campfire and the Chain near friends run extra psy ticks; those now only add recovery. Before, under stress they multiplied the drain (up to 3 extra drain ticks per Signet).
- Removed: installer, ARX and EFPv4 versions, and the optional smokes/alcohol item rebalance. This mod changes no item stats.

**Version history**
- 0.1.0: original mod + installer + GAMMA hit patch (superseded).
- 0.2.0: GAMMA-only core mod, hit fix built in, no item changes.
- 0.3.0: first psy damage / regeneration presets (1x-10x).
- 0.4.0: new presets - damage 3x-15x, regen 0.1x-1x.
- 0.5.0: regen list ordered easiest first; 1x preset renamed to Steady. Mod renamed to PsyStressOverhaulByExpand.
- 0.5.1: MCM tab renamed to "Psy Stress Overhaul"; author line (Expand) at the top of the MCM page.
- 0.6.0: presets now move the MCM sliders instead of multiplying them in the background; wider slider ranges; slider defaults match the default presets (Uneasy / Steady).
- 0.6.1: fixed presets not moving the sliders - now uses MCM's built-in preset option (MCM 1.7.1+); with older MCM the presets are plain lists.
- 0.6.2: preset lists use text keys instead of numbers (fix for regeneration presets not moving the sliders).
- 0.7.0: "Phantom appearance" option (classic phantoms / realistic mutants via the xcvb phantoms mod); xcvb's own phantom spawning turned off, all phantoms follow the Psy Stress threshold; fixed phantoms appearing at high psy health with "Maybelline's Restore XCV phantoms" (get_ppe_intensity now uses the G.A.M.M.A. Psy rework scale).
- 0.7.1: new defaults - realistic phantoms, Harsh psy damage preset, voice/sound mods compatibility on; Russian name of the MCM tab ("Переработка пси-стресса"); campfire regeneration fallback without MCM matches the MCM default.
- 0.8.0: performance pass, same gameplay. Main loop gated by real time; anomaly zone, safe camp, campfire, hunger/thirst/sleep and night checks run once per real second; anomaly zone positions cached and compared with squared distance; one campfire search per second instead of two per tick (none for Cozy Campfires bonus when it is off); artefact psy immunity cached per section; no new closures every tick; debug logging no longer evaluated when debug is off; non-psy hits leave the hit handler immediately; anomaly zone list rebuilt per level.
- 0.8.1: review fixes - slow environment checks every 0.5 s (faster reaction); realistic phantoms only when their squads can be tracked (needs Maybelline's Restore XCV phantoms), otherwise classic; 3-second grace period before an offline phantom squad is released (new squads were at risk of vanishing before appearing); xcvb takeover re-applied on every load; get_psy_health safe if another mod calls it before the save is loaded; per-camp debug text only built in debug mode; consistent campfire fallback value.
- 0.8.2: fixed psy attacks (controllers, psy fields, phantom hits) sometimes doing double psy damage: the G.A.M.M.A. damage balancer and Psy Stress both subtracted psy health for the same hit, depending on callback order. Psy hits now skip the balancer's psy subtraction; its heartbeat sound and screen effect stay.
- 0.8.3: stability and cleanup - a save made during the psy death scene no longer leaves input disabled or NPCs ignoring the player; psy health functions are safe when another mod calls them before the player exists; no global variables left in the scripts.
- 0.8.4: mod renamed from PsyStressOverhaulByExpand to Psy Stress Remake: MCM tab "Psy Stress Remake" (Russian: "Ремейк пси-стресса"), zip name, log lines "[Psy Stress Remake]". Gameplay unchanged; MCM settings keep their IDs, so your settings are kept.
- 0.8.5: test build, not released (changes are listed under 0.8.6).
- 0.8.6: the psy damage preset now also sets Controller psy damage (Uneasy 30%, Tense 40%, Harsh 50%, Brutal 75%, Nightmare 100%; default was 40%). New "Psy anomaly damage" slider: psy anomalies deal a % of the base G.A.M.M.A. psy anomaly damage (calculated by G.A.M.M.A.'s Actor Damage Balancer with its psy protection), set by the preset from 10% (Uneasy) over 20% / 35% (Harsh, default) / 45% to 70% (Nightmare). Covers psy fields, other psy anomalies and the psy aura of Dynamic Anomalies Overhaul / Arrival (new psy_stress_dao_patch.script; the aura's direct psy damage no longer bypasses Psy Stress). Russian MCM tab name: "Пси-стресс ремейк". Saved MCM values are kept: pick the psy damage preset again (and Accept) to get the new values.
- 0.8.7: new Stress Stages defaults - first stage (blur) at 60% psy health (was 75%), second stage at 40% (was 50%), voices at 50% (was 70%), phantoms at 30% (was 25%). New "Screen blur strength" slider (0-100%, default 100% = as before; applies live). Stage descriptions in MCM now say what each stage really does. Saved MCM values are kept: set the sliders by hand to get the new defaults.
- 0.8.8: test build, not released (changes are listed under 1.0.0).
- 0.8.9: test build, not released (changes are listed under 1.0.0).
- 1.0.0: first stable release. Campfire psy effect is now a choice in MCM (Gameplay Modes > Campfire psy effect): "Campfires reduce stress" (default, as before; "Campfire stress reduction" slider, default 75%) or "Campfires regenerate psy health" ("Campfire psy regeneration" slider, set by the psy regeneration preset). It replaces the "Use Cozy Campfires by Voland33" checkbox, which was this same built-in regen mode and not a compatibility option: if you had it on, pick the regen mode again. D.O.G.M.A. compatibility: D.O.G.M.A.'s Campfire Healing no longer heals psy (new psy_stress_dogma_patch.script; Psy Stress already cancelled it, but the psy bar could twitch and D.O.G.M.A.'s orange tint showed); its body and limb healing still work. Without MCM the campfire distance is now 15 m like the MCM default (was 4 m).
- 1.0.1: fixed two cases where the psy death scene never ended (black screen, no input, NPCs ignoring the player): psy health restored above 0 while the scene runs, and a second psy death in the same session after one that did not kill (god mode, Marked by the Zone, a revive mod). Psy health above 5% now ends the scene and the player survives; a small gradual restore (a cigarette) does not interrupt it. Input is given back before the death, so revive mods can take over.
- 1.0.2: fixed cover not calming during emissions and psi-storms. New Safe Zones and Dynamic Emission Cover (both in G.A.M.M.A.) report a sheltered player as "underground"; Psy Stress took that as a real underground level, skipped the cover and camp stress reduction and added the underground stress. Underground is now read from the level; shelter found by those two mods counts as emission cover too. While sheltered, the emission stress still applies, the cover reduction outweighs it.
- 1.0.3: fixed waking up zombified or dead after sleeping or fast travel at full psy health. Some sleep mods end the "sleeping" state before telling other mods how long the player slept, so Psy Stress applied the awake stress drain for every hour slept; sleep now always restores psy health. Time skips while awake (fast travel, waiting, sleep mods that skip time on their own) can still restore psy health, but drain at most 10 in-game minutes worth.
- 1.0.4: the two new log lines of 1.0.3 (time skip, sleep) now show their numbers. Gameplay same as 1.0.3.
- 1.1.0: new MCM section "Stress effects". Nightmares: sleeping under stress can wake you early, gives less psy recovery and wakes you with a jolt. Reading books (G.A.M.M.A. Books Pass Time) now counts as rest instead of time out in the Zone.
- 1.2.0: fake sounds under stress (steps, rustling, eerie noises, distant shots, mutants) from behind the player; NPCs don't hear them. New options in Stress effects.
- 1.3.0: stamina recovers slower under stress; uneven breathing while catching your breath. New options in Stress effects.
- 1.3.1: readme text fixes only (wrong version labels next to features). Gameplay same as 1.3.0.
- 1.4.0: shaking hands under stress; camera shake at severe stress. New options in Stress effects.
- 1.5.0: coping habits: guitar songs, the hideout cat, a hideout TV and a campfire with companions calm you. New options in Stress effects. Fixed: artefacts with negative psy protection drained psy health, faster the higher the basic psy regeneration slider was set; now they only weaken psy protection, as in G.A.M.M.A. Psy rework.
- 1.6.0: NPCs notice your stress: stalkers comment on how you look when you talk to them, companions speak up when it gets worse. New options in Stress effects.
- 1.7.0: radiation fields no longer cause hit stress; controller, psi-storm and psy emitter attacks follow the G.A.M.M.A. difficulty; any lit campfire in range counts (an unlit one nearby used to hide it); Perk-Based Artefacts' Signet and Chain only add psy recovery instead of multiplying the drain under stress. Two new options.
- 1.7.1: fixed input cleanup when physical death interrupts the psy-death scene, and kept psi-storm and emitter hits separate from DAO/Arrival aura damage. Extra artefact ticks preserve the pending anomaly stress. Delayed remarks stay with their own dialogue. Voices at a start threshold of 20% or lower use the configured maximum volume.
- 1.7.2: the psy-death scene waits for known input locks on older engines. Sleep and reading use basic and artefact recovery, without extending short-lived boosters or a nearby campfire over the time skip. The psy penalty from a nightmare survives loading the sleep autosave. Voice volume sliders use percentage gain, and voice/sound compatibility applies immediately in stress stage 2.
- 1.7.3: hit stress fixes - damage beyond the health the player had left no longer counts (a downing or fatal hit at low health could take half the psy bar); with damage balancers that let the engine hit through (Obrien's GAMMA Overhaul for bullets) a hit no longer counts twice, the second time with its power before armor. Controller / psi-storm psy hits are scaled by difficulty once, whichever damage-balancer callback runs first. Nightmares wake the player early with SleepAnimationImSleep too (sleep dialog, forced sleep and alarm-watch sleep). One defaults table for every script (stress_mcm.script); MCM defaults read from it.
- 1.8.0: psy emitter zones (Yantar, X16, Radar, Pripyat, CNPP) are dangerous again. With "Overhauled calculation for psy-protection" on (default) they did only 6% of the zone's power; the new "Psy emitter damage" slider sets it (Harsh, default: 50%, about 8 times more than before; Uneasy 30%, Nightmare 100%), and the psy damage preset moves it. Your saved preset does not change, but the new slider starts at 50%: select your preset again to get its value. New "Double vision strength" slider for the shock effect of the second stress stage (works when "Compatibility with voice/sound mods" is off). Fixed: a player who survives the psy-death scene (Monolith, the "Radiotherapy" achievement, god mode) stayed at zero psy health with no regeneration; now you recover to 10%, and the death message is not shown.
- 1.9.0: balance update with seven new MCM sliders. Psy artefacts restore psy health at 3% of the old speed and psy drugs at 25%: before, one artefact outweighed all stress in the game and one Psy-Block filled the bar in under a minute. Their protection against psy attacks is unchanged. Nights in camps and at campfires are as calm as days (before, even a camp with a fire drained you at night). The drain from wounds stops at 25% psy health; stress, hits and psy attacks still go lower. New sliders: recovery from sleep, artefacts and psy drugs, night stress in camps, psi-storm and emission damage (6%, as before), and the psy health at which stress (off by default) and wounds stop draining. "Campfires regenerate psy health" mode is stronger: 5% per 10 game minutes (was 1.8%), regeneration presets scaled to match; a saved value stays, select the preset again to get the new one. The new sliders start at these defaults for everyone; to play as before set artefacts, drugs and night stress to 100%, wounds to 0%. MCM page regrouped into "Psy Loss" and "Psy Recovery" (your settings are kept); corrected the text of the wound slider, which promised far more drain than it caused.
- 1.10.0: emissions and psi-storms can drain psy health even in cover (two new MCM sliders, off by default); a third slider sets how much good cover reduces it.

**Requirements**
- MCM 1.7.1 or newer for the balance preset (GAMMA ships MCM by RavenAscendant).

**Installation (MO2)**
- Install the zip as a new mod.
- Place it below "G.A.M.M.A. Psy rework" (both replace arszi_psy.script).
- Disable any previous Psy Stress install (including Psy Stress GAMMA edition gamma1-gamma5) and the separate GAMMA hit patch.
- No new game needed. Your saved switches and effect settings are kept when you update.

**Check**
After loading a save, the log (F:\Anomaly\appdata\logs) should contain:
"hit stress forwarded from GAMMA damage balancer to Psy Stress".
- 1.11.0: one balance preset. Easy / Normal / Hard replaces the psy damage and psy regeneration presets, and "Custom balance" shows 27 sliders when you want your own numbers. Normal plays exactly like the old defaults (Harsh / Steady). Easy: slower drain, stress alone stops at 15% psy health, any friendly camp restores psy health even without a fire. Hard: close to the old Brutal / Shaken, with stronger psi-storms, more nightmares and slower stamina. New checkbox "Emissions and psi-storms drain psy health" (off by default) replaces setting those two sliders above 0. Visual, sound, phantom and NPC settings moved to their own page, "Effects and sound". Sixteen rarely used sliders (distances, hunger, thirst, anomalies, hideout TV and similar) are gone and keep their default values.
  - After the update your switches and effect settings are kept. Your old balance sliders and presets stop counting: pick Easy, Normal or Hard, or turn on "Custom balance" to use your old slider values again. If you used the emission or psi-storm drain, turn on its new checkbox.
- 2.0.0: the balance overhaul of 1.10.0 and 1.11.0 as a major version. No gameplay changes since 1.11.0; if you update from 1.9.0 or older, read those two entries.
- 2.1.0: two more balance presets, "Moderate" (halfway between Easy and Normal) and "Tough" (halfway between Normal and Hard). Psy health falls more slowly on every preset: stress and wounds drain 15% less, and night adds 75% to the drain instead of 100%. Normal is therefore milder than in 2.0.0. The screen no longer stays blurred: short blur pulses come now and then, longer and more often as psy health falls. New "Effects preset" (Weak / Normal / Strong) on the "Effects and sound" page sets the strength of all visual and sound effects and the number of phantoms. Clearer hints for the stress stages. The "artefact recovery" slider moves in steps of 0.5.
  - After the update your effect settings are kept until you pick an effects preset. With "Custom balance" on, your sliders keep their saved values.
